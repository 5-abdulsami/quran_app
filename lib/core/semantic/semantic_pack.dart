import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'lexical_index.dart';

/// The smart search pack: a sentence encoder, the vectors of every ayah and
/// hadith, and a word index of them, in one file (written by
/// tool/semantic/build_semantic_pack.py). Both indexes refer to a verse or
/// hadith by its place in [entries].
///
/// Layout (little-endian): "QSEM" | u32 format | u32 header length |
/// header JSON | data. Sections start at 16-byte aligned offsets from the
/// start of data, so float sections are read in place, without copying.
class SemanticPack {
  SemanticPack._({
    required this.model,
    required this.tokenizer,
    required Map<String, PackTensor> tensors,
    required this.indexes,
    required this.entries,
    required this.lexical,
  }) : _tensors = tensors;

  /// Reads a pack from its bytes. Throws [FormatException] for a file that
  /// is not a pack this app reads.
  factory SemanticPack.parse(Uint8List bytes) {
    if (bytes.length < 12 || ascii.decode(bytes.sublist(0, 4)) != 'QSEM') {
      throw const FormatException('Not a smart search pack');
    }
    final head = ByteData.sublistView(bytes, 4, 12);
    final format = head.getUint32(0, Endian.little);
    if (format != formatVersion) {
      throw FormatException('Unsupported smart search pack format $format');
    }
    final headerLength = head.getUint32(4, Endian.little);
    final header =
        jsonDecode(utf8.decode(bytes.sublist(12, 12 + headerLength)))
            as Map<String, dynamic>;
    final data = Uint8List.sublistView(bytes, 12 + headerLength);
    if (data.offsetInBytes % 16 != 0) {
      throw const FormatException('Misaligned smart search pack');
    }

    Uint8List section(Object? json) {
      final s = json! as Map<String, dynamic>;
      return Uint8List.sublistView(
        data,
        s['offset'] as int,
        (s['offset'] as int) + (s['length'] as int),
      );
    }

    Float32List floats(Object? json) {
      final s = section(json);
      return Float32List.view(s.buffer, s.offsetInBytes, s.length ~/ 4);
    }

    Int8List int8s(Object? json) {
      final s = section(json);
      return Int8List.view(s.buffer, s.offsetInBytes, s.length);
    }

    Uint16List u16s(Object? json) {
      final s = section(json);
      return Uint16List.view(s.buffer, s.offsetInBytes, s.length ~/ 2);
    }

    Uint32List u32s(Object? json) {
      final s = section(json);
      return Uint32List.view(s.buffer, s.offsetInBytes, s.length ~/ 4);
    }

    String text(Object? json) => utf8.decode(section(json));

    final tensors = <String, PackTensor>{
      for (final MapEntry(:key, :value)
          in (header['tensors'] as Map<String, dynamic>).entries)
        key: switch (value as Map<String, dynamic>) {
          {'type': 'q8', 'shape': [final int rows, final int cols]} =>
            QuantizedMatrix(
              rows: rows,
              cols: cols,
              values: int8s(value['data']),
              scales: floats(value['scales']),
            ),
          {'type': 'f32'} => FloatTensor(floats(value['data'])),
          _ => throw FormatException('Unknown tensor $key'),
        },
    };

    final lexical = header['lexical'] as Map<String, dynamic>;
    final keys = (jsonDecode(text(lexical['keys'])) as List<dynamic>)
        .cast<String>();
    final entries = <(String, String)>[];
    for (final [String source, int count]
        in (lexical['entries'] as List<dynamic>).cast<List<dynamic>>()) {
      for (var i = 0; i < count; i++) {
        entries.add((source, keys[entries.length]));
      }
    }

    final dim = (header['model'] as Map<String, dynamic>)['hidden'] as int;
    final tokenizer = header['tokenizer'] as Map<String, dynamic>;
    return SemanticPack._(
      model: EncoderConfig.fromJson(header['model'] as Map<String, dynamic>),
      tokenizer: TokenizerSpec(
        pieces: [
          for (final [String piece, num score]
              in (jsonDecode(utf8.decode(section(tokenizer['pieces'])))
                      as List<dynamic>)
                  .cast<List<dynamic>>())
            (piece, score.toDouble()),
        ],
        unkId: tokenizer['unkId'] as int,
        bosId: tokenizer['bosId'] as int,
        eosId: tokenizer['eosId'] as int,
      ),
      tensors: tensors,
      entries: entries,
      lexical: LexicalIndex(
        terms: text(lexical['terms']).split('\n'),
        starts: u32s(lexical['starts']),
        numbers: u16s(lexical['numbers']),
        impacts: section(lexical['impacts']),
        words: {
          for (final line in text(lexical['words']).split('\n'))
            if (line.split(' ') case [final word, final count])
              word: int.parse(count),
        },
        realWords: text(lexical['realWords']).split('\n').toSet(),
      ),
      indexes: [
        for (final i
            in (header['indexes'] as List<dynamic>)
                .cast<Map<String, dynamic>>())
          PackIndex(
            source: i['source'] as String,
            entries: u16s(i['rows']),
            dim: dim,
            vectors: int8s(i['vectors']),
            scales: floats(i['scales']),
          ),
      ],
    );
  }

  /// The pack layout this app reads.
  static const formatVersion = 2;

  final EncoderConfig model;
  final TokenizerSpec tokenizer;
  final Map<String, PackTensor> _tensors;
  final List<PackIndex> indexes;

  /// Every verse and hadith: (source, key), by number.
  final List<(String, String)> entries;
  final LexicalIndex lexical;

  T tensor<T extends PackTensor>(String name) => switch (_tensors[name]) {
    final T t => t,
    _ => throw FormatException('Missing tensor $name'),
  };
}

/// The encoder's shape.
@immutable
class EncoderConfig {
  const EncoderConfig({
    required this.hidden,
    required this.layers,
    required this.heads,
    required this.intermediate,
    required this.layerNormEps,
    required this.maxTokens,
    required this.queryPrefix,
  });

  factory EncoderConfig.fromJson(Map<String, dynamic> json) => EncoderConfig(
    hidden: json['hidden'] as int,
    layers: json['layers'] as int,
    heads: json['heads'] as int,
    intermediate: json['intermediate'] as int,
    layerNormEps: (json['layerNormEps'] as num).toDouble(),
    maxTokens: json['maxTokens'] as int,
    queryPrefix: json['queryPrefix'] as String,
  );

  final int hidden;
  final int layers;
  final int heads;
  final int intermediate;
  final double layerNormEps;

  /// The longest query, in tokens (the position table's length).
  final int maxTokens;

  /// Put before every query (the model was trained with it).
  final String queryPrefix;
}

/// The tokenizer's pieces and their log-probabilities, by id.
@immutable
class TokenizerSpec {
  const TokenizerSpec({
    required this.pieces,
    required this.unkId,
    required this.bosId,
    required this.eosId,
  });

  final List<(String, double)> pieces;
  final int unkId;
  final int bosId;
  final int eosId;
}

sealed class PackTensor {
  const PackTensor();
}

/// Float32 values, read in place.
final class FloatTensor extends PackTensor {
  const FloatTensor(this.values);

  final Float32List values;
}

/// An int8 matrix with one scale per row: value = int8 × scale.
final class QuantizedMatrix extends PackTensor {
  const QuantizedMatrix({
    required this.rows,
    required this.cols,
    required this.values,
    required this.scales,
  });

  final int rows;
  final int cols;
  final Int8List values;
  final Float32List scales;

  /// Writes row [row], restored to float32, into [out] at [offset].
  void restoreRow(int row, Float32List out, [int offset = 0]) {
    final scale = scales[row];
    final base = row * cols;
    for (var i = 0; i < cols; i++) {
      out[offset + i] = values[base + i] * scale;
    }
  }

  /// Writes the whole matrix, restored to float32, into [out].
  void restoreInto(Float32List out) {
    for (var r = 0; r < rows; r++) {
      restoreRow(r, out, r * cols);
    }
  }
}

/// One source's vectors (int8, one scale per row), with the entry each row
/// belongs to. An entry has a row per language, and more for a long text.
@immutable
class PackIndex {
  const PackIndex({
    required this.source,
    required this.entries,
    required this.dim,
    required this.vectors,
    required this.scales,
  });

  /// "quran", or a hadith collection's id.
  final String source;
  final Uint16List entries;
  final int dim;
  final Int8List vectors;
  final Float32List scales;
}
