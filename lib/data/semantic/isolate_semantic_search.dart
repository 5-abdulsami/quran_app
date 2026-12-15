import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import '../../core/semantic/semantic_pack.dart';
import '../../domain/semantic/semantic_search.dart';
import 'semantic_engine.dart';

/// [SemanticSearch] in a background isolate, so the UI never waits on the
/// model. The isolate loads the pack on the first search, keeps it for the
/// next ones, and exits after [idleTimeout] without a search, giving its
/// memory back.
class IsolateSemanticSearch implements SemanticSearch {
  IsolateSemanticSearch(
    this.packFile, {
    this.idleTimeout = const Duration(minutes: 2),
  });

  final File packFile;
  final Duration idleTimeout;

  Future<_Worker>? _worker;
  Timer? _idle;
  var _running = 0;

  /// The latest answers, most recent last: asking again (from history, or
  /// coming back to a question) is instant. Answers depend only on the pack,
  /// which never changes while it is installed.
  final _answers = <String, SemanticAnswer>{};
  static const _remembered = 16;

  @override
  Future<SemanticAnswer> search(
    String query, {
    required Set<String> sources,
    int limit = 20,
  }) async {
    final key =
        '${query.trim()}\u0000${(sources.toList()..sort()).join(',')}'
        '\u0000$limit';
    if (_answers.remove(key) case final cached?) {
      return _answers[key] = cached;
    }
    _idle?.cancel();
    _running++;
    try {
      final worker = await (_worker ??= _Worker.spawn(packFile.path));
      final answer = await worker.search(query, sources, limit);
      _answers[key] = answer;
      if (_answers.length > _remembered) _answers.remove(_answers.keys.first);
      return answer;
    } on Object {
      // A broken worker (a damaged file, a crash) is not reused.
      final worker = _worker;
      _worker = null;
      unawaited(worker?.then((w) => w.close(), onError: (_) {}));
      rethrow;
    } finally {
      if (--_running == 0) _idle = Timer(idleTimeout, close);
    }
  }

  @override
  Future<void> warmUp() async {
    if (_running > 0) return;
    _idle?.cancel();
    try {
      await (_worker ??= _Worker.spawn(packFile.path));
    } on Object {
      // The search itself reports it; a failed warm-up is just forgotten.
      _worker = null;
    } finally {
      if (_running == 0) _idle = Timer(idleTimeout, close);
    }
  }

  @override
  Future<void> close() async {
    _idle?.cancel();
    _answers.clear();
    final worker = _worker;
    _worker = null;
    try {
      (await worker)?.close();
    } on Object {
      // It never started: nothing to stop.
    }
  }
}

/// The connection to one search isolate.
class _Worker {
  _Worker._(
    this._isolate,
    this._requests,
    this._port,
    Stream<Object?> messages,
  ) {
    messages.listen(_onMessage);
  }

  static Future<_Worker> spawn(String path) async {
    final responses = ReceivePort();
    final ready = Completer<SendPort>();
    late final StreamSubscription<Object?> first;
    final messages = responses.asBroadcastStream();
    first = messages.listen((message) {
      first.cancel();
      switch (message) {
        case final SendPort port:
          ready.complete(port);
        case (_failed, final String error):
          ready.completeError(FormatException(error));
        default:
          ready.completeError(StateError('The search isolate stopped'));
      }
    });
    final isolate = await Isolate.spawn(
      _main,
      (responses.sendPort, path),
      onExit: responses.sendPort,
      onError: responses.sendPort,
      debugName: 'semantic-search',
    );
    try {
      final requests = await ready.future;
      return _Worker._(isolate, requests, responses, messages);
    } on Object {
      isolate.kill();
      responses.close();
      rethrow;
    }
  }

  final Isolate _isolate;
  final SendPort _requests;

  /// Kept open, this keeps the app's own isolate alive: closed with it.
  final ReceivePort _port;
  final _pending = <int, Completer<SemanticAnswer>>{};
  var _nextId = 0;
  var _closed = false;

  Future<SemanticAnswer> search(String query, Set<String> sources, int limit) {
    if (_closed) return Future.error(StateError('The search isolate stopped'));
    final id = _nextId++;
    final completer = _pending[id] = Completer();
    _requests.send((id, query, sources.toList(), limit));
    return completer.future;
  }

  void _onMessage(Object? message) {
    switch (message) {
      case (
        final int id,
        final List<(String, String, double)> hits,
        final String? corrected,
      ):
        _pending
            .remove(id)
            ?.complete(
              SemanticAnswer([
                for (final (source, key, score) in hits)
                  SemanticHit(source: source, key: key, score: score),
              ], corrected: corrected),
            );
      case (final int id, final String error):
        _pending.remove(id)?.completeError(StateError(error));
      default:
        // The isolate exited (null) or threw outside a request ([error,
        // stack]): every waiting search fails.
        _fail();
    }
  }

  void _fail() {
    _closed = true;
    for (final c in _pending.values) {
      c.completeError(StateError('The search isolate stopped'));
    }
    _pending.clear();
  }

  void close() {
    _requests.send(null);
    _isolate.kill(priority: Isolate.beforeNextEvent);
    _port.close();
    _fail();
  }
}

const _failed = 'failed';

/// The isolate: loads the pack, then answers requests until told to stop.
Future<void> _main((SendPort, String) args) async {
  final (responses, path) = args;
  final SemanticEngine engine;
  try {
    engine = SemanticEngine(SemanticPack.parse(await File(path).readAsBytes()));
  } on Object catch (error) {
    responses.send((_failed, '$error'));
    return;
  }
  final requests = ReceivePort();
  responses.send(requests.sendPort);
  await for (final message in requests) {
    if (message case (
      final int id,
      final String query,
      final List<String> sources,
      final int limit,
    )) {
      try {
        final answer = engine.search(
          query,
          sources: sources.toSet(),
          limit: limit,
        );
        responses.send((
          id,
          [for (final h in answer.hits) (h.source, h.key, h.score)],
          answer.corrected,
        ));
      } on Object catch (error) {
        responses.send((id, '$error'));
      }
    } else {
      break;
    }
  }
  requests.close();
}
