import '../../../core/security/access_policy.dart';
import '../../cafetese/cafetese_module_factory.dart';
import 'firestore_admin_repository.dart';
import 'firestore_sdk_bridge.dart';

/// Adaptador listo para conectar FirebaseFirestore.instance en Flutter:
/// ```dart
/// final db = FirebaseFirestore.instance;
/// final bundle = FirebaseFirestoreConnector.createBundle(
///   getCollectionDocs: (col) async {
///     final snap = await db.collection(col).get();
///     return {for (final d in snap.docs) d.id: d.data()};
///   },
///   setDoc: ({required collection, required docId, required data}) =>
///       db.collection(collection).doc(docId).set(data),
///   watchCollectionDocs: (col) => db.collection(col).snapshots().map(
///     (snap) => {for (final d in snap.docs) d.id: d.data()},
///   ),
///   adminRole: UserRole.admin,
///   studentRole: UserRole.alumno,
///   studentUserId: uid,
/// );
/// ```
class FirebaseFirestoreConnector {
  const FirebaseFirestoreConnector._();

  static FirestoreSdkBridge createBridge({
    required RawSnapshotFetcher getCollectionDocs,
    required RawDocumentWriter setDoc,
    required RawCollectionStream watchCollectionDocs,
  }) {
    return FirestoreSdkBridge(
      fetchCollection: getCollectionDocs,
      writeDocument: setDoc,
      streamCollection: watchCollectionDocs,
    );
  }

  static CafeteseSessionBundle createBundle({
    required RawSnapshotFetcher getCollectionDocs,
    required RawDocumentWriter setDoc,
    required RawCollectionStream watchCollectionDocs,
    required UserRole? adminRole,
    required UserRole? studentRole,
    required String studentUserId,
  }) {
    final bridge = createBridge(
      getCollectionDocs: getCollectionDocs,
      setDoc: setDoc,
      watchCollectionDocs: watchCollectionDocs,
    );

    return CafeteseModuleFactory.createFromSdkBridge(
      bridge: bridge,
      adminRole: adminRole,
      studentRole: studentRole,
      studentUserId: studentUserId,
    );
  }
}
