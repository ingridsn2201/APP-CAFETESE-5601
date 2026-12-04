import 'dart:async';

import '../../../core/constants/firestore_paths.dart';
import 'cloud_firestore_document_store.dart';
import 'firestore_admin_repository.dart';

typedef CollectionStreamWatcher = Stream<DocumentCollectionMap> Function(
  String collection,
);

/// Almacén documental con soporte para suscripciones en tiempo real por colección.
abstract class RealtimeAdminDocumentStore implements AdminDocumentStore {
  Stream<DocumentCollectionMap> watchCollection(String collection);
}

/// Implementación en memoria con streams broadcast para pruebas y modo offline reactivo.
class ReactiveMapDocumentStore implements RealtimeAdminDocumentStore {
  final Map<String, DocumentCollectionMap> _collections = {
    FirestorePaths.collectionProductos: {},
    FirestorePaths.collectionPedidos: {},
  };

  final Map<String, StreamController<DocumentCollectionMap>> _controllers = {};

  StreamController<DocumentCollectionMap> _controllerFor(String collection) {
    return _controllers.putIfAbsent(
      collection,
      () => StreamController<DocumentCollectionMap>.broadcast(),
    );
  }

  DocumentCollectionMap _snapshotOf(String collection) {
    final target = _collections[collection] ?? const <String, DocumentData>{};
    return {
      for (final entry in target.entries)
        entry.key: DocumentData.from(entry.value),
    };
  }

  @override
  Future<DocumentCollectionMap> readCollection(String collection) async {
    return _snapshotOf(collection);
  }

  @override
  Future<void> writeDocument({
    required String collection,
    required String docId,
    required DocumentData data,
  }) async {
    final target = _collections.putIfAbsent(
      collection,
      () => <String, DocumentData>{},
    );
    target[docId] = DocumentData.from(data);

    final controller = _controllers[collection];
    if (controller != null && !controller.isClosed) {
      controller.add(_snapshotOf(collection));
    }
  }

  @override
  Stream<DocumentCollectionMap> watchCollection(String collection) async* {
    yield _snapshotOf(collection);
    yield* _controllerFor(collection).stream;
  }

  Future<void> dispose() async {
    for (final controller in _controllers.values) {
      await controller.close();
    }
    _controllers.clear();
  }
}

/// Puente reactivo desacoplado para conectar FirebaseFirestore.instance.collection(...).snapshots()
/// sin acoplar las pruebas de Dart al SDK nativo de Flutter/Firebase.
class DelegatedRealtimeFirestoreStore extends DelegatedFirestoreDocumentStore
    implements RealtimeAdminDocumentStore {
  final CollectionStreamWatcher _watcher;

  const DelegatedRealtimeFirestoreStore({
    required super.reader,
    required super.writer,
    required CollectionStreamWatcher watcher,
  }) : _watcher = watcher;

  @override
  Stream<DocumentCollectionMap> watchCollection(String collection) {
    return _watcher(collection);
  }
}