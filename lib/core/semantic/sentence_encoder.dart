import 'dart:math' as math;
import 'dart:typed_data';

import 'semantic_pack.dart';

/// The pack's BERT encoder, in plain Dart: token ids in, a unit-length
/// sentence vector out (the mean of the last layer, as the model was
/// trained).
///
/// Weights stay int8 in memory; each matrix row is restored to float32 just
/// before it is used, so the model costs about a quarter of its float size
/// in RAM. Dot products use 4-lane SIMD.
class SentenceEncoder {
  SentenceEncoder(this._pack)
    : _config = _pack.model,
      _word = _pack.tensor<QuantizedMatrix>('embeddings.word'),
      _position = _pack.tensor<FloatTensor>('embeddings.position').values,
      _row = Float32List(
        math.max(_pack.model.hidden, _pack.model.intermediate),
      ) {
    // Dot products take 4 lanes × 4 sums at a time.
    if (_config.hidden % 16 != 0 || _config.intermediate % 16 != 0) {
      throw const FormatException('Encoder widths must be multiples of 16');
    }
  }

  final SemanticPack _pack;
  final EncoderConfig _config;
  final QuantizedMatrix _word;
  final Float32List _position;

  /// One restored weight row (reused).
  final Float32List _row;

  int get dimension => _config.hidden;

  /// The sentence vector of [ids] (as the tokenizer returns them).
  Float32List encode(List<int> ids) {
    final n = ids.length;
    final h = _config.hidden;
    if (n == 0 || n > _config.maxTokens) {
      throw RangeError.range(n, 1, _config.maxTokens, 'ids.length');
    }

    var x = Float32List(n * h);
    for (var t = 0; t < n; t++) {
      _word.restoreRow(ids[t], x, t * h);
      for (var i = 0; i < h; i++) {
        x[t * h + i] += _position[t * h + i];
      }
    }
    _layerNorm(x, n, 'embeddings.norm');

    for (var l = 0; l < _config.layers; l++) {
      final p = 'layer.$l.';
      final context = _attention(
        _linear(x, n, '${p}query'),
        _linear(x, n, '${p}key'),
        _linear(x, n, '${p}value'),
        n,
      );
      x = _addAndNorm(
        x,
        _linear(context, n, '${p}attention.output'),
        n,
        '${p}attention.norm',
      );
      final inner = _linear(x, n, '${p}intermediate');
      _gelu(inner);
      x = _addAndNorm(x, _linear(inner, n, '${p}output'), n, '${p}output.norm');
    }

    // Mean over the tokens, then unit length.
    final out = Float32List(h);
    for (var t = 0; t < n; t++) {
      for (var i = 0; i < h; i++) {
        out[i] += x[t * h + i];
      }
    }
    var norm = 0.0;
    for (var i = 0; i < h; i++) {
      norm += out[i] * out[i];
    }
    final scale = norm > 0 ? 1 / math.sqrt(norm) : 0.0;
    for (var i = 0; i < h; i++) {
      out[i] *= scale;
    }
    return out;
  }

  /// x · Wᵀ + b for each of the [n] rows of [x].
  Float32List _linear(Float32List x, int n, String name) {
    final weight = _pack.tensor<QuantizedMatrix>('$name.weight');
    final bias = _pack.tensor<FloatTensor>('$name.bias').values;
    final rows = weight.rows;
    final lanes = weight.cols ~/ 4;
    final out = Float32List(n * rows);
    final x4 = Float32x4List.view(x.buffer, x.offsetInBytes, x.length ~/ 4);
    final w4 = Float32x4List.view(_row.buffer, 0, lanes);
    for (var o = 0; o < rows; o++) {
      weight.restoreRow(o, _row);
      final b = bias[o];
      for (var t = 0; t < n; t++) {
        // Four independent sums, so each add need not wait for the last.
        var a0 = Float32x4.zero();
        var a1 = Float32x4.zero();
        var a2 = Float32x4.zero();
        var a3 = Float32x4.zero();
        final base = t * lanes;
        for (var k = 0; k < lanes; k += 4) {
          a0 += x4[base + k] * w4[k];
          a1 += x4[base + k + 1] * w4[k + 1];
          a2 += x4[base + k + 2] * w4[k + 2];
          a3 += x4[base + k + 3] * w4[k + 3];
        }
        final acc = (a0 + a1) + (a2 + a3);
        out[t * rows + o] = acc.x + acc.y + acc.z + acc.w + b;
      }
    }
    return out;
  }

  /// Multi-head self-attention over all [n] tokens (a query has no padding).
  Float32List _attention(Float32List q, Float32List k, Float32List v, int n) {
    final h = _config.hidden;
    final heads = _config.heads;
    final d = h ~/ heads;
    final scale = 1 / math.sqrt(d);
    final out = Float32List(n * h);
    final scores = Float64List(n);
    for (var head = 0; head < heads; head++) {
      final offset = head * d;
      for (var i = 0; i < n; i++) {
        var max = double.negativeInfinity;
        for (var j = 0; j < n; j++) {
          var dot = 0.0;
          for (var c = 0; c < d; c++) {
            dot += q[i * h + offset + c] * k[j * h + offset + c];
          }
          scores[j] = dot * scale;
          if (scores[j] > max) max = scores[j];
        }
        var sum = 0.0;
        for (var j = 0; j < n; j++) {
          scores[j] = math.exp(scores[j] - max);
          sum += scores[j];
        }
        for (var j = 0; j < n; j++) {
          final weight = scores[j] / sum;
          for (var c = 0; c < d; c++) {
            out[i * h + offset + c] += weight * v[j * h + offset + c];
          }
        }
      }
    }
    return out;
  }

  Float32List _addAndNorm(
    Float32List residual,
    Float32List x,
    int n,
    String norm,
  ) {
    for (var i = 0; i < x.length; i++) {
      x[i] += residual[i];
    }
    _layerNorm(x, n, norm);
    return x;
  }

  void _layerNorm(Float32List x, int n, String name) {
    final weight = _pack.tensor<FloatTensor>('$name.weight').values;
    final bias = _pack.tensor<FloatTensor>('$name.bias').values;
    final h = _config.hidden;
    for (var t = 0; t < n; t++) {
      final base = t * h;
      var mean = 0.0;
      for (var i = 0; i < h; i++) {
        mean += x[base + i];
      }
      mean /= h;
      var variance = 0.0;
      for (var i = 0; i < h; i++) {
        final d = x[base + i] - mean;
        variance += d * d;
      }
      final inv = 1 / math.sqrt(variance / h + _config.layerNormEps);
      for (var i = 0; i < h; i++) {
        x[base + i] = (x[base + i] - mean) * inv * weight[i] + bias[i];
      }
    }
  }

  /// GELU with erf (Abramowitz-Stegun 7.1.26, error < 1.5e-7), in place.
  static void _gelu(Float32List x) {
    for (var i = 0; i < x.length; i++) {
      final v = x[i];
      x[i] = 0.5 * v * (1 + _erf(v * math.sqrt1_2));
    }
  }

  static double _erf(double x) {
    final a = x.abs();
    final t = 1 / (1 + 0.3275911 * a);
    final y =
        1 -
        ((((1.061405429 * t - 1.453152027) * t + 1.421413741) * t -
                        0.284496736) *
                    t +
                0.254829592) *
            t *
            math.exp(-a * a);
    return x < 0 ? -y : y;
  }
}
