import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Writes a smart search pack in the app's format (see SemanticPack), with a
/// tiny random encoder, so the engine can be tested without the real model.
class TinyPackBuilder {
  TinyPackBuilder({
    required this.pieces,
    this.hidden = 16,
    this.layers = 1,
    this.heads = 2,
    this.intermediate = 32,
    this.maxTokens = 16,
    int seed = 7,
  }) : _random = Random(seed);

  /// (piece, score) by id; 0..3 must be `<s>`, `<pad>`, `</s>`, `<unk>`.
  final List<(String, double)> pieces;
  final int hidden;
  final int layers;
  final int heads;
  final int intermediate;
  final int maxTokens;
  final Random _random;

  final _data = BytesBuilder();
  final _tensors = <String, Object>{};
  final _indexes = <Map<String, Object>>[];

  Map<String, int> _add(Uint8List bytes) {
    final pad = (16 - _data.length % 16) % 16;
    _data.add(Uint8List(pad));
    final section = {'offset': _data.length, 'length': bytes.length};
    _data.add(bytes);
    return section;
  }

  double _weight() => (_random.nextDouble() * 2 - 1) * 0.5;

  void _matrix(String name, int rows, int cols) {
    final values = Int8List(rows * cols);
    for (var i = 0; i < values.length; i++) {
      values[i] = _random.nextInt(255) - 127;
    }
    final scales = Float32List(rows);
    for (var r = 0; r < rows; r++) {
      scales[r] = 0.01 + _random.nextDouble() * 0.01;
    }
    _tensors[name] = {
      'type': 'q8',
      'shape': [rows, cols],
      'data': _add(values.buffer.asUint8List()),
      'scales': _add(scales.buffer.asUint8List()),
    };
  }

  void _floats(String name, int length, {double? fill}) {
    final values = Float32List(length);
    for (var i = 0; i < length; i++) {
      values[i] = fill ?? _weight();
    }
    _tensors[name] = {
      'type': 'f32',
      'shape': [length],
      'data': _add(values.buffer.asUint8List()),
    };
  }

  /// Adds one source's rows: each key with its (unit-length) vector.
  void index(String source, List<(String, Float32List)> rows) {
    final values = Int8List(rows.length * hidden);
    final scales = Float32List(rows.length);
    for (var r = 0; r < rows.length; r++) {
      final v = rows[r].$2;
      final max = v.fold<double>(0, (m, x) => x.abs() > m ? x.abs() : m);
      scales[r] = max == 0 ? 1 : max / 127;
      for (var i = 0; i < hidden; i++) {
        values[r * hidden + i] = (v[i] / scales[r]).round().clamp(-127, 127);
      }
    }
    _indexes.add({
      'source': source,
      'keys': [for (final (key, _) in rows) key],
      'vectors': _add(values.buffer.asUint8List()),
      'scales': _add(scales.buffer.asUint8List()),
    });
  }

  /// The encoder's tensors; call once, before [index].
  void encoder() {
    _matrix('embeddings.word', pieces.length, hidden);
    _floats('embeddings.position', maxTokens * hidden);
    _floats('embeddings.norm.weight', hidden, fill: 1);
    _floats('embeddings.norm.bias', hidden, fill: 0);
    for (var l = 0; l < layers; l++) {
      final p = 'layer.$l.';
      for (final (name, rows, cols) in [
        ('query', hidden, hidden),
        ('key', hidden, hidden),
        ('value', hidden, hidden),
        ('attention.output', hidden, hidden),
        ('intermediate', intermediate, hidden),
        ('output', hidden, intermediate),
      ]) {
        _matrix('$p$name.weight', rows, cols);
        _floats('$p$name.bias', rows);
      }
      for (final norm in ['attention.norm', 'output.norm']) {
        _floats('$p$norm.weight', hidden, fill: 1);
        _floats('$p$norm.bias', hidden, fill: 0);
      }
    }
  }

  Uint8List build({int format = 1}) {
    final vocab = _add(
      utf8.encode(
        jsonEncode([
          for (final (p, s) in pieces) [p, s],
        ]),
      ),
    );
    final header = utf8.encode(
      jsonEncode({
        'format': format,
        'model': {
          'hidden': hidden,
          'layers': layers,
          'heads': heads,
          'intermediate': intermediate,
          'layerNormEps': 1e-12,
          'maxTokens': maxTokens,
          'queryPrefix': 'query: ',
        },
        'tokenizer': {'pieces': vocab, 'unkId': 3, 'bosId': 0, 'eosId': 2},
        'tensors': _tensors,
        'indexes': _indexes,
      }),
    );
    final padded = BytesBuilder()
      ..add(header)
      ..add(List.filled((16 - (12 + header.length) % 16) % 16, 0x20));
    final head = padded.toBytes();
    final prefix = ByteData(12)
      ..setUint8(0, 0x51) // Q
      ..setUint8(1, 0x53) // S
      ..setUint8(2, 0x45) // E
      ..setUint8(3, 0x4d) // M
      ..setUint32(4, format, Endian.little)
      ..setUint32(8, head.length, Endian.little);
    return (BytesBuilder()
          ..add(prefix.buffer.asUint8List())
          ..add(head)
          ..add(_data.toBytes()))
        .toBytes();
  }
}

/// A small vocabulary: the special tokens, then word pieces.
const tinyPieces = <(String, double)>[
  ('<s>', 0),
  ('<pad>', 0),
  ('</s>', 0),
  ('<unk>', 0),
  ('▁', -3),
  ('▁who', -2),
  ('▁killed', -2),
  ('▁kill', -3),
  ('ed', -3),
  ('▁jal', -4),
  ('ut', -4),
  ('▁query:', -1),
  ('▁patience', -2),
  ('a', -5),
  ('e', -5),
  ('j', -5),
  ('l', -5),
  ('t', -5),
  ('u', -5),
  ('▁j', -5),
  ('▁p', -5),
];
