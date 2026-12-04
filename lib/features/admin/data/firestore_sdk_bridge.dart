import 'cloud_firestore_document_store.dart';
import 'firestore_admin_repository.dart';
import 'realtime_document_store.dart';

typedef RawSnapshotFetcher = Future<Map<String, DocumentData>> Function(
  String collection,
);

typedef RawDocumentWriter = Future<void> Function({
  required String collection,
  required String docId,
  required DocumentData data,
});

typedef RawCollectionStream = Stream<Map<String, DocumentData>> Function(
  String collection,
);

class FirestoreSdkBridge {
  final RawSnapshotFetcher _fetchCollection;
  final RawDocumentWriter _writeDocument;
  final RawCollectionStream _streamCollection;

  const FirestoreSdkBridge({
    required RawSnapshotFetcher fetchCollection,
    required RawDocumentWriter writeDocument,
    required RawCollectionStream streamCollection,
  })  : _fetchCollection = fetchCollection,
        _writeDocument = writeDocument,
        _streamCollection = streamCollection;

  static dynamic normalizeValue(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toIso8601String();
    if (value is Map) {
      final out = <String, dynamic>{};
      for (final entry in value.entries) {
        out[entry.key.toString()] = normalizeValue(entry.value);
      }
      return out;
    }
    if (value is Iterable) {
      return value.map(normalizeValue).toList(growable: false);
    }
    try {
      final dynamic dt = (value as dynamic).toDate();
      if (dt is DateTime) {
        return dt.toIso8601String();
      }
    } catch (_) {}
    return value;
  }

  static DocumentCollectionMap normalizeCollection(
    Map<String, DocumentData> rawDocs,
  ) {
final out = <DocumentCollectionMapEntry>{};
    return _buildNormalized(out, rawDocs);
  }

  static DocumentCollectionMap _buildNormalized(
    Object _,
    Map<String, DocumentData> rawDocs,
  ) {
    final normalized = <String, DocumentData>{};
    for (final entry in rawDocs.entries) {
      final fields = <String, dynamic>{};
      for (final field in entry.value.entries) {
        fields[field.key] = normalizeValue(field.value);
      }
      normalized[entry.key] = fields;
    }
    return normalized;
  }

  RealtimeAdminDocumentStore asRealtimeStore() {
    return DelegatedRealtimeFirestoreStore(
      reader: (collection) async {
        final raw = await _fetchCollection(collection);
        return normalizeCollection(raw);
      },
      writer: ({
        required String collection,
        required String docId,
        required DocumentData data,
      }) {
        return _writeDocument(
          collection: collection,
          docId: docId,
          data: normalizeCollection({docId: data})[docId]!,
        );
      },
      watcher: (collection) {
        return _streamCollection(collection).map(normalizeCollection);
      },
    );
  }
}

typedef DocumentCollectionMapEntry = MapEntry<String, DocumentData>;

class _FakeFirestoreTimestamp {
  final DateTime _dateTime;
  const _FakeFirestoreTimestamp(this._dateTime);
  DateTime toDate() => _dateTime;
}

Object firestoreTimestampForTest(DateTime dateTime) =>
    _FakeFirestoreTimestamp(dateTime);
