// Checks the app's smart search engine against the pack builder:
//
//   dart run tool/semantic/verify_semantic_pack.dart
//
// Reads build/semantic_pack/semantic-v1.bin and golden.json (written by
// build_semantic_pack.py). The Dart tokenizer must split every sample
// exactly as Python does, and the Dart encoder must give the same query
// vectors (cosine ≥ 0.9999). Then times a few searches and prints their top
// results, and prints the size and SHA-256 for SemanticPackInfo.current.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:quran_app/core/semantic/semantic_pack.dart';
import 'package:quran_app/core/semantic/sentence_encoder.dart';
import 'package:quran_app/core/semantic/unigram_tokenizer.dart';
import 'package:quran_app/data/semantic/semantic_engine.dart';

void main(List<String> args) {
  final dir = args.isEmpty ? 'build/semantic_pack' : args.first;
  final file = File('$dir/semantic-v1.bin');
  final bytes = file.readAsBytesSync();
  final load = Stopwatch()..start();
  final pack = SemanticPack.parse(bytes);
  final engine = SemanticEngine(pack);
  stdout.writeln('Loaded in ${load.elapsedMilliseconds} ms');

  final golden =
      jsonDecode(File('$dir/golden.json').readAsStringSync())
          as Map<String, dynamic>;
  var failures = 0;

  // Tokenizer parity.
  final tokenizer = UnigramTokenizer(pack.tokenizer);
  final samples = (golden['tokens'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  var mismatched = 0;
  for (final s in samples) {
    final expected = (s['ids'] as List<dynamic>).cast<int>();
    final actual = tokenizer.encode(s['text'] as String, maxTokens: 1 << 20);
    if (!_same(expected, actual)) {
      if (mismatched++ < 5) {
        stdout.writeln('  token mismatch: ${s['text']}');
        stdout.writeln('    python: $expected');
        stdout.writeln('    dart:   $actual');
      }
    }
  }
  stdout.writeln(
    'Tokenizer: ${samples.length - mismatched}/${samples.length} identical',
  );
  failures += mismatched;

  // Encoder parity.
  final encoder = SentenceEncoder(pack);
  final queries = (golden['queries'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  for (final q in queries) {
    final ids = (q['ids'] as List<dynamic>).cast<int>();
    final expected = Float32List.fromList(
      (q['vector'] as List<dynamic>)
          .cast<num>()
          .map((v) => v.toDouble())
          .toList(),
    );
    final cosine = _dot(encoder.encode(ids), expected);
    final tokens = tokenizer.encode(
      '${pack.model.queryPrefix}${q['text']}',
      maxTokens: pack.model.maxTokens,
    );
    final ok = cosine >= 0.9999 && _same(tokens, ids);
    if (!ok) failures++;
    stdout.writeln(
      '  ${ok ? 'ok  ' : 'FAIL'} ${cosine.toStringAsFixed(6)}  ${q['text']}',
    );
  }

  // Speed and answers.
  final sources = engine.sources;
  for (final q in queries) {
    final watch = Stopwatch()..start();
    final hits = engine.search(q['text'] as String, sources: sources, limit: 5)
      ..sort((a, b) => b.score.compareTo(a.score));
    stdout.writeln(
      '${q['text']} (${watch.elapsedMilliseconds} ms): '
      '${hits.take(5).map((h) => '${h.source}:${h.key} ${h.score.toStringAsFixed(3)}').join(', ')}',
    );
  }

  stdout
    ..writeln('bytes: ${bytes.length}')
    ..writeln('sha256: ${sha256.convert(bytes)}');
  if (failures > 0) {
    stderr.writeln('$failures check(s) failed');
    exitCode = 1;
  }
}

bool _same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

double _dot(Float32List a, Float32List b) {
  var sum = 0.0;
  for (var i = 0; i < a.length; i++) {
    sum += a[i] * b[i];
  }
  return sum;
}
