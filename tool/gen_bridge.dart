import 'dart:io';

void main() {
  final lt = String.fromCharCode(60);
  final gt = String.fromCharCode(62);

  final content = '''import 'cloud_firestore_document_store.dart';
import 'firestore_admin_repository.dart';
import 'realtime_document_store.dart';

typedef RawSnapshotFetcher = Future${lt}Map${lt}String, DocumentData${gt}${gt} Function(
  String collection,
);

typedef RawDocumentWriter = Future${lt}void${gt} Function({
  required String collection,
  required String docId,
  required DocumentData data,
});

typedef RawCollectionStream = Stream${lt}Map${lt}String, DocumentData${gt}${gt} Function(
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
      final out = ${lt}String, dynamic${gt}{};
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
    Map${lt}String, DocumentData${gt} rawDocs,
  ) {
final out = ${lt}DocumentCollectionMapEntry${gt}{};
    return _buildNormalized(out, rawDocs);
  }

  static DocumentCollectionMap _buildNormalized(
    Object _,
    Map${lt}String, DocumentData${gt} rawDocs,
  ) {
    final normalized = ${lt}String, DocumentData${gt}{};
    for (final entry in rawDocs.entries) {
      final fields = ${lt}String, dynamic${gt}{};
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

typedef DocumentCollectionMapEntry = MapEntry${lt}String, DocumentData${gt};

class _FakeFirestoreTimestamp {
  final DateTime _dateTime;
  const _FakeFirestoreTimestamp(this._dateTime);
  DateTime toDate() => _dateTime;
}

Object firestoreTimestampForTest(DateTime dateTime) =>
    _FakeFirestoreTimestamp(dateTime);
''';

  File('lib/features/admin/data/firestore_sdk_bridge.dart')
      .writeAsStringSync(content);
}