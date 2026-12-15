import 'dart:typed_data';

import 'semantic_pack.dart';

/// Cosine scores over one source's int8 vectors, scanned in full: a few tens
/// of thousands of rows take milliseconds, and exact results need no tuning.
class VectorIndex {
  VectorIndex(PackIndex index)
    : source = index.source,
      _rows = index.entries,
      _dim = index.dim,
      _vectors = index.vectors,
      _scales = index.scales {
    if (_vectors.length != _rows.length * _dim ||
        _scales.length != _rows.length) {
      throw FormatException('Index ${index.source} is incomplete');
    }
  }

  final String source;
  final Uint16List _rows;
  final int _dim;
  final Int8List _vectors;
  final Float32List _scales;

  /// Raises each entry's score in [scores] to its best row's closeness to
  /// [query] (unit length).
  void scoreInto(Float32List scores, Float32List query) {
    if (query.length != _dim) {
      throw ArgumentError.value(query.length, 'query.length', 'expected $_dim');
    }
    for (var row = 0; row < _rows.length; row++) {
      final base = row * _dim;
      // Four independent sums, so each add need not wait for the last.
      var d0 = 0.0, d1 = 0.0, d2 = 0.0, d3 = 0.0;
      var i = 0;
      for (; i + 3 < _dim; i += 4) {
        d0 += _vectors[base + i] * query[i];
        d1 += _vectors[base + i + 1] * query[i + 1];
        d2 += _vectors[base + i + 2] * query[i + 2];
        d3 += _vectors[base + i + 3] * query[i + 3];
      }
      for (; i < _dim; i++) {
        d0 += _vectors[base + i] * query[i];
      }
      final score = ((d0 + d1) + (d2 + d3)) * _scales[row];
      final entry = _rows[row];
      if (score > scores[entry]) scores[entry] = score;
    }
  }
}
