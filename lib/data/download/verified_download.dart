import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:sqlite3/sqlite3.dart';

/// Why a download failed, so the reader is told what to do.
enum DownloadProblem {
  /// No connection: connect and try again.
  offline,

  /// The server does not have the file (or answered with an error).
  unavailable,

  /// The file arrived damaged or incomplete, or could not be read.
  damaged,

  /// The phone has no room left for it.
  noSpace;

  /// The problem behind an error thrown by [downloadVerified] (or by
  /// installing what it fetched).
  static DownloadProblem of(Object error) => switch (error) {
    FileSystemException(:final osError?) when _isDiskFull(osError) => noSpace,
    // Installing a hadith collection writes a database: SQLITE_FULL.
    SqliteException(:final resultCode) when resultCode == 13 => noSpace,
    SocketException() || http.ClientException() => offline,
    HttpException() => unavailable,
    _ => damaged,
  };

  /// "No space left on device": ENOSPC on Android and iOS; on Windows,
  /// ERROR_DISK_FULL and ERROR_HANDLE_DISK_FULL.
  static bool _isDiskFull(OSError error) => Platform.isWindows
      ? error.errorCode == 112 || error.errorCode == 39
      : error.errorCode == 28;
}

/// Streams [url] into [target] and checks its SHA-256 as it arrives, so even
/// a large file is never held in memory. [onProgress] gets 0..1 at each
/// whole percent ([expectedBytes] stands in for a missing Content-Length).
/// Throws [HttpException] for an error status and [FormatException] when
/// the file is not the one expected; [target] is then left for the caller
/// to delete.
Future<void> downloadVerified({
  required http.Client client,
  required Uri url,
  required File target,
  required String sha256Hex,
  required int expectedBytes,
  void Function(double progress)? onProgress,
}) async {
  final response = await client.send(http.Request('GET', url));
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode}', uri: url);
  }
  final total = response.contentLength ?? expectedBytes;
  final digest = _DigestSink();
  final hasher = sha256.startChunkedConversion(digest);
  final sink = target.openWrite();
  var received = 0;
  var shown = -1;
  try {
    await for (final chunk in response.stream) {
      sink.add(chunk);
      hasher.add(chunk);
      received += chunk.length;
      final percent = total > 0 ? (received * 100 ~/ total).clamp(0, 100) : 0;
      if (percent != shown) {
        shown = percent;
        onProgress?.call(percent / 100);
      }
    }
  } finally {
    await sink.close();
  }
  hasher.close();
  if (digest.value.toString() != sha256Hex) {
    throw const FormatException('The download is damaged');
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
