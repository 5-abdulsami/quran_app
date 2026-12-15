"""Builds the smart search pack: a small multilingual sentence encoder, the
vectors of every ayah and hadith, and a word index of them, in one file the
app downloads on demand.

    python -m venv .venv && .venv/Scripts/pip install -r tool/semantic/requirements.txt
    dart run tool/semantic/prepare_passages.dart
    .venv/Scripts/python tool/semantic/build_semantic_pack.py [--verify]
    dart run tool/semantic/evaluate_search.dart

Reads what prepare_passages.dart wrote to build/semantic_pack. Writes
semantic-v2.bin there, and golden.json (query vectors the Dart encoder must
reproduce, checked by tool/semantic/verify_semantic_pack.dart).

The encoder is intfloat/multilingual-e5-small (MIT), cut down for the app:
  * the vocabulary is trimmed to the pieces the corpus uses, common English
    words, and every single character of the Latin and Arabic scripts, so a
    query still tokenizes;
  * matrices are int8 with one float32 scale per row; the app restores them
    to float32 when it loads the model;
  * positions stop at MAX_QUERY_TOKENS, and the token-type row is folded into
    them (every token has type 0).
Passages are embedded with the full-precision model; queries with the int8
one on the device (cosine between the two is checked to stay above 0.995).

Pack layout (little-endian):
  "QSEM" | u32 format | u32 header length | header JSON | padding | data
Every section starts at a 16-byte aligned offset from the start of data.
The header lists the model's shape, the tokenizer section and every tensor
and index section; see lib/core/semantic/semantic_pack.dart for the reader.

The word index: entries (each verse or hadith once) are numbered across the
sources in order. Each term has a run of postings, an entry number (u16) and
an impact (u8): the entry's whole BM25 score for that term, worked out here,
so a search only adds impacts up.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import struct
import sys
import time
from collections import Counter
from pathlib import Path

import numpy as np
from huggingface_hub import hf_hub_download
from safetensors.numpy import load_file
from tokenizers import Tokenizer

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build" / "semantic_pack"

MODEL_ID = "intfloat/multilingual-e5-small"
MODEL_REVISION = "614241f622f53c4eeff9890bdc4f31cfecc418b3"
PACK_FORMAT = 2
HADITH_RELEASE = "hadith-data-v1"

MAX_QUERY_TOKENS = 64
MAX_PASSAGE_TOKENS = 256
QUERY_PREFIX = "query: "
PASSAGE_PREFIX = "passage: "

# BM25: how soon repeating a word stops helping, and how much longer texts
# are held back.
BM25_K1 = 1.2
BM25_B = 0.6
# A term in more than this share of all entries tells them apart too little.
MAX_TERM_SHARE = 0.2

# The model lists its pieces roughly from common to rare: whole Latin words
# among the first this many are kept even if no text uses them.
COMMON_PIECES = 40_000
COMMON_WORD = re.compile("\u2581[a-z]{3,}")

# Scripts a query may be typed in: every single character piece of these is
# kept, so no query falls back to <unk>.
KEPT_SCRIPT_RANGES = (
    (0x0020, 0x024F),  # ASCII, Latin-1, Latin Extended A/B
    (0x0600, 0x06FF),  # Arabic (and Urdu)
    (0x0750, 0x077F),  # Arabic Supplement
    (0x08A0, 0x08FF),  # Arabic Extended-A
    (0x2000, 0x206F),  # General punctuation
)


# --- Model --------------------------------------------------------------------


def _erf(x: np.ndarray) -> np.ndarray:
    """Abramowitz-Stegun 7.1.26 (error < 1.5e-7): the app uses the same."""
    sign = np.sign(x)
    a = np.abs(x)
    t = 1.0 / (1.0 + 0.3275911 * a)
    y = 1.0 - (
        ((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t
        + 0.254829592
    ) * t * np.exp(-a * a)
    return sign * y


def _gelu(x: np.ndarray) -> np.ndarray:
    return 0.5 * x * (1.0 + _erf(x / math.sqrt(2.0)))


def _layer_norm(x, weight, bias, eps):
    mean = x.mean(-1, keepdims=True)
    var = ((x - mean) ** 2).mean(-1, keepdims=True)
    return (x - mean) / np.sqrt(var + eps) * weight + bias


class Encoder:
    """A BERT encoder over the pack's tensor names, with mean pooling."""

    def __init__(self, tensors: dict[str, np.ndarray], config: dict):
        self.t = tensors
        self.layers = config["layers"]
        self.heads = config["heads"]
        self.eps = config["layerNormEps"]

    def encode(self, batch: list[list[int]]) -> np.ndarray:
        t = self.t
        n = max(len(ids) for ids in batch)
        ids = np.zeros((len(batch), n), dtype=np.int64)
        mask = np.zeros((len(batch), n), dtype=np.float32)
        for i, row in enumerate(batch):
            ids[i, : len(row)] = row
            mask[i, : len(row)] = 1
        x = t["embeddings.word"][ids] + t["embeddings.position"][:n][None]
        x = _layer_norm(x, t["embeddings.norm.weight"], t["embeddings.norm.bias"], self.eps)
        b, _, h = x.shape
        d = h // self.heads
        bias = ((1.0 - mask) * -1e9)[:, None, None, :]
        for i in range(self.layers):
            p = f"layer.{i}."

            def linear(v, name):
                return v @ t[p + name + ".weight"].T + t[p + name + ".bias"]

            def split(v):
                return v.reshape(b, n, self.heads, d).transpose(0, 2, 1, 3)

            q, k, v = (split(linear(x, name)) for name in ("query", "key", "value"))
            scores = q @ k.transpose(0, 1, 3, 2) / math.sqrt(d) + bias
            scores = np.exp(scores - scores.max(-1, keepdims=True))
            scores /= scores.sum(-1, keepdims=True)
            context = (scores @ v).transpose(0, 2, 1, 3).reshape(b, n, h)
            x = _layer_norm(
                x + linear(context, "attention.output"),
                t[p + "attention.norm.weight"],
                t[p + "attention.norm.bias"],
                self.eps,
            )
            x = _layer_norm(
                x + linear(_gelu(linear(x, "intermediate")), "output"),
                t[p + "output.norm.weight"],
                t[p + "output.norm.bias"],
                self.eps,
            )
        pooled = (x * mask[..., None]).sum(1) / mask.sum(1, keepdims=True)
        return pooled / np.linalg.norm(pooled, axis=-1, keepdims=True)


def load_model() -> tuple[dict[str, np.ndarray], dict, Tokenizer]:
    def fetch(name):
        return hf_hub_download(MODEL_ID, name, revision=MODEL_REVISION)

    raw = load_file(fetch("model.safetensors"))
    hf = json.loads(Path(fetch("config.json")).read_text())
    tokenizer = Tokenizer.from_file(fetch("tokenizer.json"))
    prefix = "bert." if any(k.startswith("bert.") for k in raw) else ""

    def get(name):
        return raw[prefix + name].astype(np.float32)

    tensors = {
        "embeddings.word": get("embeddings.word_embeddings.weight"),
        "embeddings.position": get("embeddings.position_embeddings.weight")
        + get("embeddings.token_type_embeddings.weight")[0],
        "embeddings.norm.weight": get("embeddings.LayerNorm.weight"),
        "embeddings.norm.bias": get("embeddings.LayerNorm.bias"),
    }
    for i in range(hf["num_hidden_layers"]):
        src, dst = f"encoder.layer.{i}.", f"layer.{i}."
        for name, hf_name in (
            ("query", "attention.self.query"),
            ("key", "attention.self.key"),
            ("value", "attention.self.value"),
            ("attention.output", "attention.output.dense"),
            ("intermediate", "intermediate.dense"),
            ("output", "output.dense"),
        ):
            tensors[dst + name + ".weight"] = get(src + hf_name + ".weight")
            tensors[dst + name + ".bias"] = get(src + hf_name + ".bias")
        for name, hf_name in (
            ("attention.norm", "attention.output.LayerNorm"),
            ("output.norm", "output.LayerNorm"),
        ):
            tensors[dst + name + ".weight"] = get(src + hf_name + ".weight")
            tensors[dst + name + ".bias"] = get(src + hf_name + ".bias")
    config = {
        "name": MODEL_ID,
        "revision": MODEL_REVISION,
        "hidden": hf["hidden_size"],
        "layers": hf["num_hidden_layers"],
        "heads": hf["num_attention_heads"],
        "intermediate": hf["intermediate_size"],
        "layerNormEps": hf["layer_norm_eps"],
        "maxTokens": MAX_QUERY_TOKENS,
        "queryPrefix": QUERY_PREFIX,
    }
    return tensors, config, tokenizer


# --- Corpus -------------------------------------------------------------------


def prepared(name: str):
    """A file prepare_passages.dart wrote."""
    return json.loads((OUT / name).read_text(encoding="utf-8"))


# --- The word index -----------------------------------------------------------


def real_words(tokenizer: Tokenizer) -> list[str]:
    """Words the full model knows, so that a word the texts never use
    ("selfie") is not taken for a typo of one they do."""
    vocab = json.loads(tokenizer.to_str())["model"]["vocab"]
    return sorted(p[1:] for p, _ in vocab if COMMON_WORD.fullmatch(p) and len(p) > 4)


def lexical_sections(corpus: dict, real_words: list[str], writer: "PackWriter") -> dict:
    entries = [terms for source in corpus.values() for terms in source["terms"]]
    if len(entries) > 0xFFFF:
        sys.exit("Too many entries for u16 entry numbers")
    average = sum(map(len, entries)) / sum(1 for e in entries if e)
    postings: dict[str, list[tuple[int, int]]] = {}
    for number, terms in enumerate(entries):
        for term, count in Counter(terms).items():
            postings.setdefault(term, []).append((number, count))
    kept = sorted(t for t, p in postings.items() if len(p) <= MAX_TERM_SHARE * len(entries))

    starts, numbers, scores = [0], [], []
    for term in kept:
        run = postings[term]
        idf = math.log(1 + (len(entries) - len(run) + 0.5) / (len(run) + 0.5))
        for number, count in run:
            norm = BM25_K1 * (1 - BM25_B + BM25_B * len(entries[number]) / average)
            numbers.append(number)
            scores.append(idf * count * (BM25_K1 + 1) / (count + norm))
        starts.append(len(numbers))
    scale = max(scores) / 255
    words = Counter()
    for source in corpus.values():
        words.update(source["words"])
    # A word seen once may itself be a typo in a translation.
    vocabulary = sorted((w, n) for w, n in words.items() if n > 1)
    print(f"  word index: {len(kept)} terms, {len(numbers)} postings, {len(vocabulary)} words")
    return {
        "entries": [[source, len(c["keys"])] for source, c in corpus.items()],
        "keys": writer.add(json.dumps([k for c in corpus.values() for k in c["keys"]]).encode()),
        "terms": writer.add("\n".join(kept).encode()),
        "starts": writer.add(np.array(starts, dtype="<u4").tobytes()),
        "numbers": writer.add(np.array(numbers, dtype="<u2").tobytes()),
        "impacts": writer.add(np.maximum(1, np.rint(np.array(scores) / scale)).astype(np.uint8).tobytes()),
        "words": writer.add("\n".join(f"{w} {n}" for w, n in vocabulary).encode()),
        "realWords": writer.add("\n".join(real_words).encode()),
    }


# --- Vocabulary ---------------------------------------------------------------


def trim_vocabulary(tokenizer: Tokenizer, texts: list[str]) -> tuple[np.ndarray, list]:
    """The old ids kept, in order, and the kept (piece, score) pairs."""
    vocab = json.loads(tokenizer.to_str())["model"]["vocab"]
    kept = set(range(4))  # <s> <pad> </s> <unk>
    for i in range(0, len(texts), 4096):
        for enc in tokenizer.encode_batch(texts[i : i + 4096], add_special_tokens=False):
            kept.update(enc.ids)

    # Everyday words the texts never use ("music", "phone") but questions do:
    # without them a question reaches the model in fragments.
    kept.update(
        i
        for i, (piece, _) in enumerate(vocab[:COMMON_PIECES])
        if COMMON_WORD.fullmatch(piece)
    )

    def in_scripts(ch: str) -> bool:
        return any(lo <= ord(ch) <= hi for lo, hi in KEPT_SCRIPT_RANGES)

    for i, (piece, _) in enumerate(vocab):
        bare = piece.removeprefix("▁")
        if len(bare) <= 1 and all(in_scripts(c) for c in bare):
            kept.add(i)
    old_ids = np.array(sorted(kept), dtype=np.int64)
    return old_ids, [vocab[i] for i in old_ids]


# --- Quantization and the pack ------------------------------------------------


def trimmed_tokenizer(tokenizer: Tokenizer, pieces: list) -> Tokenizer:
    """The same tokenizer over the kept pieces only: what the app runs."""
    spec = json.loads(tokenizer.to_str())
    spec["model"]["vocab"] = [[p, s] for p, s in pieces]
    spec["model"]["unk_id"] = 3
    spec["truncation"] = None
    spec["padding"] = None
    return Tokenizer.from_str(json.dumps(spec))


def quantize_rows(m: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    scale = np.abs(m).max(axis=1) / 127.0
    scale[scale == 0] = 1.0
    q = np.clip(np.rint(m / scale[:, None]), -127, 127).astype(np.int8)
    return q, scale.astype(np.float32)


def is_matrix(name: str) -> bool:
    return name == "embeddings.word" or name.endswith(".weight") and ".norm." not in name


class PackWriter:
    def __init__(self):
        self.data = bytearray()

    def add(self, blob: bytes) -> dict:
        self.data += b"\0" * (-len(self.data) % 16)
        section = {"offset": len(self.data), "length": len(blob)}
        self.data += blob
        return section

    def write(self, path: Path, header: dict):
        head = json.dumps(header, ensure_ascii=False, separators=(",", ":")).encode()
        head += b" " * (-(12 + len(head)) % 16)
        path.write_bytes(b"QSEM" + struct.pack("<II", PACK_FORMAT, len(head)) + head + self.data)


def passage_session():
    """The official ONNX export, for embedding passages in bulk: the numpy
    Encoder matches it (checked with --verify) but is far slower."""
    import onnxruntime as ort

    return ort.InferenceSession(
        hf_hub_download(MODEL_ID, "onnx/model.onnx", revision=MODEL_REVISION),
        providers=["CPUExecutionProvider"],
    )


def encode_texts(session, tokenizer: Tokenizer, texts: list[str], label: str) -> np.ndarray:
    tokenizer.enable_truncation(MAX_PASSAGE_TOKENS)
    ids = [e.ids for e in tokenizer.encode_batch(texts)]
    tokenizer.no_truncation()
    order = sorted(range(len(ids)), key=lambda i: len(ids[i]))
    inputs = {i.name for i in session.get_inputs()}
    out = None
    budget = 8192  # padded tokens per batch; sorted by length, so little padding
    done = 0
    start = time.time()
    while done < len(order):
        end = done + 1
        while end < len(order) and (end - done + 1) * len(ids[order[end]]) <= budget:
            end += 1
        chunk = order[done:end]
        n = max(len(ids[j]) for j in chunk)
        batch = np.zeros((len(chunk), n), dtype=np.int64)
        mask = np.zeros((len(chunk), n), dtype=np.int64)
        for row, j in enumerate(chunk):
            batch[row, : len(ids[j])] = ids[j]
            mask[row, : len(ids[j])] = 1
        feed = {"input_ids": batch, "attention_mask": mask}
        if "token_type_ids" in inputs:
            feed["token_type_ids"] = np.zeros_like(batch)
        hidden = session.run(None, feed)[0]
        pooled = (hidden * mask[..., None]).sum(1) / mask.sum(1, keepdims=True)
        pooled /= np.linalg.norm(pooled, axis=-1, keepdims=True)
        if out is None:
            out = np.zeros((len(ids), pooled.shape[1]), dtype=np.float32)
        out[chunk] = pooled
        done = end
        print(f"\r  {label}: {done}/{len(order)} ({time.time() - start:.0f} s)", end="", flush=True)
    print()
    return out


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--verify", action="store_true", help="check the encoder against the official ONNX model")
    parser.add_argument("--limit", type=int, default=0, help="embed only the first N passages per source (a quick dry run)")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)

    print("Loading the model")
    tensors, config, tokenizer = load_model()
    full = Encoder(tensors, config)

    sources = prepared("passages.json")
    arabic = prepared("arabic.json")
    if args.limit:
        sources = {k: v[: args.limit] for k, v in sources.items()}

    print("Trimming the vocabulary")
    texts = [PASSAGE_PREFIX + t for v in sources.values() for _, t in v]
    old_ids, pieces = trim_vocabulary(tokenizer, texts + arabic + [QUERY_PREFIX])
    print(f"  {len(old_ids)} of {tokenizer.get_vocab_size()} pieces kept")
    device_tokenizer = trimmed_tokenizer(tokenizer, pieces)

    trimmed = dict(tensors)
    trimmed["embeddings.word"] = tensors["embeddings.word"][old_ids]
    trimmed["embeddings.position"] = tensors["embeddings.position"][:MAX_QUERY_TOKENS]

    # The int8 model, as the app restores it.
    quantized, device = {}, {}
    for name, value in trimmed.items():
        if is_matrix(name):
            q, s = quantize_rows(value)
            quantized[name] = (q, s)
            device[name] = q.astype(np.float32) * s[:, None]
        else:
            device[name] = value
    device_encoder = Encoder(device, config)

    trimmed_encoder = Encoder(trimmed, config)

    def query_ids(text: str) -> list[int]:
        ids = device_tokenizer.encode(QUERY_PREFIX + text).ids[:MAX_QUERY_TOKENS]
        if len(ids) == MAX_QUERY_TOKENS:
            ids[-1] = 2
        return ids

    probes = [
        "who killed jalut",
        "Who killed Goliath?",
        "Dawood aur Jalut",
        "جالوت کو کس نے قتل کیا",
        "patience in hardship",
        "reward of deeds depends on intentions",
        "نماز کی فضیلت",
        "rights of parents",
        "الصبر",
        "what did the prophet say about honesty in trade",
        "honour your mother",
        "punishment for lying",
        "story of the people of the cave",
        "namaz ki fazilat",
        "صبر",
    ]
    if args.verify:
        verify_against_onnx(full, tokenizer, probes)

    def worst(a, b):
        return min(float(a(p) @ b(p)) for p in probes)

    def original(p):
        return full.encode([tokenizer.encode(QUERY_PREFIX + p).ids[:MAX_QUERY_TOKENS]])[0]

    def trimmed_float(p):
        return trimmed_encoder.encode([query_ids(p)])[0]

    def on_device(p):
        return device_encoder.encode([query_ids(p)])[0]

    print(f"  trimmed vocabulary vs original, worst cosine: {worst(original, trimmed_float):.4f}")
    agreement = worst(trimmed_float, on_device)
    print(f"  int8 vs float32, worst cosine: {agreement:.4f}")
    if agreement < 0.995:
        sys.exit("The int8 model drifts too far from the original")

    print("Embedding passages")
    session = passage_session()
    writer = PackWriter()
    corpus = prepared("corpus.json")
    # Every verse and hadith's number, across the sources.
    number = {}
    for source, entries in corpus.items():
        for key in entries["keys"]:
            number[source, key] = len(number)
    indexes = []
    vectors_by_source = {}
    for source, passages in sources.items():
        texts = [PASSAGE_PREFIX + t for _, t in passages]
        # Passage vectors depend only on the texts and the model: cached, so
        # tuning the pack does not embed everything again.
        digest = hashlib.sha256(
            ("\0".join(texts) + MODEL_REVISION + str(MAX_PASSAGE_TOKENS)).encode()
        ).hexdigest()[:16]
        cache = OUT / f"cache-{source}-{digest}.npy"
        if cache.exists():
            vectors = np.load(cache)
        else:
            vectors = encode_texts(session, tokenizer, texts, source)
            np.save(cache, vectors)
        vectors_by_source[source] = (passages, vectors)
        q, s = quantize_rows(vectors)
        indexes.append({
            "source": source,
            "rows": writer.add(np.array([number[source, key] for key, _ in passages], dtype="<u2").tobytes()),
            "vectors": writer.add(q.tobytes()),
            "scales": writer.add(s.tobytes()),
        })

    print("Writing the pack")
    lexical = lexical_sections(corpus, real_words(tokenizer), writer)
    tensor_table = {}
    for name, value in trimmed.items():
        if name in quantized:
            q, s = quantized[name]
            tensor_table[name] = {
                "type": "q8",
                "shape": list(q.shape),
                "data": writer.add(q.tobytes()),
                "scales": writer.add(s.tobytes()),
            }
        else:
            tensor_table[name] = {
                "type": "f32",
                "shape": list(value.shape),
                "data": writer.add(value.astype(np.float32).tobytes()),
            }
    vocab = writer.add(json.dumps([[p, float(sc)] for p, sc in pieces], ensure_ascii=False).encode())
    header = {
        "format": PACK_FORMAT,
        "model": config,
        "tokenizer": {"pieces": vocab, "unkId": 3, "bosId": 0, "eosId": 2},
        "tensors": tensor_table,
        "indexes": indexes,
        "lexical": lexical,
        "hadithPacks": HADITH_RELEASE,
    }
    pack = OUT / f"semantic-v{PACK_FORMAT}.bin"
    writer.write(pack, header)
    print(f"  {pack} ({pack.stat().st_size / 1e6:.1f} MB)")

    golden = [{"text": p, "ids": query_ids(p), "vector": device_encoder.encode([query_ids(p)])[0].round(6).tolist()} for p in probes]
    # Tokenizer parity: real passages (every language) and the probes, as the
    # app must split them.
    sample = [t for v in sources.values() for _, t in v[::97]] + probes
    golden_tokens = [
        {"text": t, "ids": device_tokenizer.encode(t).ids}
        for t in sample
    ]
    (OUT / "golden.json").write_text(
        json.dumps({"queries": golden, "tokens": golden_tokens}, ensure_ascii=False),
        encoding="utf-8",
    )

    print("Top results")
    for p in probes:
        query = device_encoder.encode([query_ids(p)])[0]
        hits = []
        for source, (passages, vectors) in vectors_by_source.items():
            scores = vectors @ query
            best = {}
            for (key, _), score in zip(passages, scores):
                best[key] = max(best.get(key, -1), float(score))
            hits += [(score, source, key) for key, score in best.items()]
        hits.sort(reverse=True)
        print(f"  {p!r}: " + ", ".join(f"{s}:{k} {sc:.3f}" for sc, s, k in hits[:5]))


def verify_against_onnx(encoder: Encoder, tokenizer: Tokenizer, texts: list[str]):
    import onnxruntime as ort

    session = ort.InferenceSession(hf_hub_download(MODEL_ID, "onnx/model.onnx", revision=MODEL_REVISION))
    names = {i.name for i in session.get_inputs()}
    worst = 1.0
    for text in texts:
        ids = tokenizer.encode(QUERY_PREFIX + text).ids
        feed = {"input_ids": np.array([ids]), "attention_mask": np.ones((1, len(ids)), dtype=np.int64)}
        if "token_type_ids" in names:
            feed["token_type_ids"] = np.zeros((1, len(ids)), dtype=np.int64)
        hidden = session.run(None, feed)[0][0]
        reference = hidden.mean(0)
        reference /= np.linalg.norm(reference)
        worst = min(worst, float(reference @ encoder.encode([ids])[0]))
    print(f"  numpy vs ONNX cosine, worst: {worst:.6f}")
    if worst < 0.9999:
        sys.exit("The numpy encoder does not match the official model")


if __name__ == "__main__":
    main()
