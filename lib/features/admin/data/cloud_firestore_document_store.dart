import 'firestore_admin_repository.dart';

typedef CollectionReader = Future<DocumentCollectionMap> Function(
  String collection,
);

typedef DocumentWriter = Future<void> Function({
  required String collection,
  required String docId,
  required DocumentData data,
});

/// Puente desacoplado entre AdminDocumentStore y el SDK de Cloud Firestore.
/// Permite inyectar FirebaseFirestore.instance.collection(...) en tiempo de ejecución
/// sin acoplar la lógica de dominio ni las pruebas unitarias al SDK nativo.
class DelegatedFirestoreDocumentStore implements AdminDocumentStore {
  final CollectionReader _reader;
  final DocumentWriter _writer;

  const DelegatedFirestoreDocumentStore({
    required CollectionReader reader,
    required DocumentWriter writer,
  })  : _reader = reader,
        _writer = writer;

  @override
  Future<DocumentCollectionMap> readCollection(String collection) {
    return _reader(collection);
  }

  @override
  Future<void> writeDocument({
    required String collection,
    required String docId,
    required DocumentData data,
  }) {
    return _writer(
      collection: collection,
      docId: docId,
      data: data,
    );
  }
}