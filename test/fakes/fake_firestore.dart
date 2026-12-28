// Firestore's reference and snapshot classes are marked @sealed; a fake for
// tests is the one good reason to implement them.
// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

typedef Json = Map<String, dynamic>;

/// A small in-memory Firestore for repository tests, with the behaviour the
/// phone's local copy depends on:
/// - a write shows at once in the phone's cache and waits in a queue while
///   [online] is false; its `commit()` finishes only when the server answers;
/// - a listener first gets the cache (when it has something, or offline),
///   then the server's answer (`isFromCache` false);
/// - a refused write ([refuseWrites]) is undone.
///
/// Only what the repositories use is there; anything else throws.
class FakeFirestore extends Fake implements FirebaseFirestore {
  /// The server's documents, by path.
  final Map<String, Json> server = {};

  /// What the phone got from the server.
  Map<String, Json> _cache = {};
  final List<_FakeBatch> _queue = [];
  final List<_Listener> _listeners = [];
  bool _online = true;
  var _nextId = 0;

  /// Makes the server refuse every write.
  bool refuseWrites = false;

  /// Makes every `get()` fail.
  bool failReads = false;

  bool get online => _online;
  int get queuedWrites => _queue.length;

  set online(bool value) {
    _online = value;
    if (!value) return _notify();
    _flush();
  }

  /// A change made on another phone.
  void changeOnServer(String path, Json? data) {
    data == null ? server.remove(path) : server[path] = _stored(data);
    if (_online) _pull();
  }

  /// Forgets what the phone got from the server (a cleared cache).
  void clearCache() => _cache = {};

  /// Sends every listener [documents] as the current state, whatever it
  /// really is: a snapshot that was taken earlier and arrives late.
  void sendLateSnapshot(
    Map<String, Json> documents, {
    required bool isFromCache,
  }) {
    for (final listener in [..._listeners]) {
      listener.send(documents, isFromCache: isFromCache);
    }
  }

  /// The phone's documents: the cache with the queued writes on top.
  Map<String, Json> get view {
    final documents = {..._cache};
    for (final batch in _queue) {
      batch.applyTo(documents);
    }
    return documents;
  }

  void _pull() {
    _cache = {...server};
    _notify();
  }

  void _enqueue(_FakeBatch batch) {
    _queue.add(batch);
    _notify();
    if (_online) scheduleMicrotask(_flush);
  }

  void _flush() {
    if (!_online) return;
    final sent = [..._queue];
    _queue.clear();
    for (final batch in sent) {
      if (refuseWrites || !batch.canApplyTo(server)) {
        batch.done.completeError(
          FirebaseException(plugin: 'cloud_firestore', code: 'refused'),
        );
      } else {
        batch.applyTo(server);
        batch.done.complete();
      }
    }
    _pull();
  }

  void _notify() {
    for (final listener in [..._listeners]) {
      listener.send(view, isFromCache: !_online);
    }
  }

  static Json _stored(Json data) => data.map(
    (key, value) =>
        MapEntry(key, value is DateTime ? Timestamp.fromDate(value) : value),
  );

  @override
  CollectionReference<Json> collection(String path) =>
      _FakeCollection(this, path);

  @override
  WriteBatch batch() => _FakeBatch(this);
}

class _FakeBatch extends Fake implements WriteBatch {
  _FakeBatch(this._db);

  final FakeFirestore _db;
  final _writes = <(String kind, String path, Json data)>[];
  final done = Completer<void>();

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _writes.add((
        options?.merge == true ? 'merge' : 'set',
        document.path,
        FakeFirestore._stored(data as Json),
      ));

  @override
  void update<T>(DocumentReference<T> document, T data) => _writes.add((
    'update',
    document.path,
    FakeFirestore._stored(data as Json),
  ));

  @override
  void delete(DocumentReference document) =>
      _writes.add(('delete', document.path, const {}));

  @override
  Future<void> commit() {
    _db._enqueue(this);
    return done.future;
  }

  /// False when it updates a document that does not exist: Firestore then
  /// refuses the whole batch.
  bool canApplyTo(Map<String, Json> documents) {
    final paths = documents.keys.toSet();
    for (final (kind, path, _) in _writes) {
      if (kind == 'update' && !paths.contains(path)) return false;
      kind == 'delete' ? paths.remove(path) : paths.add(path);
    }
    return true;
  }

  void applyTo(Map<String, Json> documents) {
    for (final (kind, path, data) in _writes) {
      switch (kind) {
        case 'set':
          documents[path] = data;
        case 'merge':
          documents[path] = {...?documents[path], ...data};
        case 'update':
          final old = documents[path];
          if (old != null) documents[path] = {...old, ...data};
        case 'delete':
          documents.remove(path);
      }
    }
  }
}

class _FakeCollection extends Fake implements CollectionReference<Json> {
  _FakeCollection(this._db, this.path, {this.sortField});

  final FakeFirestore _db;
  final String? sortField;

  @override
  final String path;

  @override
  DocumentReference<Json> doc([String? id]) =>
      _FakeDocument(_db, '$path/${id ?? 'new-${_db._nextId++}'}');

  @override
  Query<Json> orderBy(Object field, {bool descending = false}) =>
      _FakeCollection(_db, path, sortField: field as String);

  List<_FakeSnapshot> documentsIn(Map<String, Json> documents) {
    final found = [
      for (final MapEntry(:key, :value) in documents.entries)
        if (key.startsWith('$path/') &&
            !key.substring(path.length + 1).contains('/'))
          _FakeSnapshot(_db, key, value),
    ];
    final field = sortField;
    if (field != null) {
      found.sort(
        (a, b) =>
            (a.data()[field] as Comparable<Object?>).compareTo(b.data()[field]),
      );
    }
    return found;
  }

  @override
  Future<QuerySnapshot<Json>> get([GetOptions? options]) async {
    final needsServer = options?.source == Source.server;
    if (_db.failReads || (needsServer && !_db.online)) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    if (_db.online) _db._cache = {..._db.server};
    return _FakeQuerySnapshot(documentsIn(_db.view), isFromCache: !_db.online);
  }

  @override
  Stream<QuerySnapshot<Json>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    late final _Listener listener;
    listener = _Listener(
      this,
      onListen: () {
        _db._listeners.add(listener);
        final cached = _db.view;
        if (!_db.online || documentsIn(cached).isNotEmpty) {
          listener.send(cached, isFromCache: true);
        }
        if (_db.online) {
          _db._cache = {..._db.server};
          listener.send(_db.view, isFromCache: false);
        }
      },
      onCancel: () => _db._listeners.remove(listener),
    );
    return listener.out.stream;
  }
}

class _Listener {
  _Listener(
    this._query, {
    required void Function() onListen,
    required void Function() onCancel,
  }) {
    out = StreamController(onListen: onListen, onCancel: onCancel);
  }

  final _FakeCollection _query;
  late final StreamController<QuerySnapshot<Json>> out;

  void send(Map<String, Json> documents, {required bool isFromCache}) {
    final docs = _query.documentsIn(documents);
    out.add(_FakeQuerySnapshot(docs, isFromCache: isFromCache));
  }
}

class _FakeDocument extends Fake implements DocumentReference<Json> {
  _FakeDocument(this._db, this.path);

  final FakeFirestore _db;

  @override
  final String path;

  @override
  String get id => path.split('/').last;

  @override
  CollectionReference<Json> collection(String name) =>
      _FakeCollection(_db, '$path/$name');
}

class _FakeSnapshot extends Fake implements QueryDocumentSnapshot<Json> {
  _FakeSnapshot(this._db, this._path, this._data);

  final FakeFirestore _db;
  final String _path;
  final Json _data;

  @override
  String get id => _path.split('/').last;

  @override
  Json data() => _data;

  @override
  DocumentReference<Json> get reference => _FakeDocument(_db, _path);
}

class _FakeQuerySnapshot extends Fake implements QuerySnapshot<Json> {
  _FakeQuerySnapshot(this.docs, {required bool isFromCache})
    : metadata = _FakeMetadata(isFromCache);

  @override
  final List<QueryDocumentSnapshot<Json>> docs;

  @override
  final SnapshotMetadata metadata;
}

class _FakeMetadata extends Fake implements SnapshotMetadata {
  _FakeMetadata(this.isFromCache);

  @override
  final bool isFromCache;
}
