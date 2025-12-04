import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyFirestoreServices {
  // Singleton instance
  MyFirestoreServices._();
  static final instance = MyFirestoreServices._();

  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Add or update a document in Firestore
  Future<void> addOrUpdateData<T>({
    required String path,
    required T data,
    required Map<String, dynamic> Function(T) toMap,
    bool merge = true,
  }) async {
    final reference = firestore.doc(path);
    debugPrint('Saving to $path: ${toMap(data)}');
    await reference.set(toMap(data), SetOptions(merge: merge));
    
  }

  /// Delete a document
  Future<void> deleteData({required String path}) async {
    debugPrint('Deleting: $path');
    await firestore.doc(path).delete();
  }

  /// Get a real-time stream of a collection
  Stream<List<T>> collectionStream<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String documentId) builder,
    Query Function(Query query)? queryBuilder,
    int Function(T lhs, T rhs)? sort,
  }) {
    Query query = firestore.collection(path);
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }

    return query.snapshots().map((snapshot) {
      final result = snapshot.docs
          .map((doc) => builder(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      if (sort != null) result.sort(sort);
      return result;
    });
  }

  /// Get a real-time stream of a single document
  Stream<T> documentStream<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String documentId) builder,
  }) {
    return firestore.doc(path).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        throw Exception('Document at $path does not exist');
      }
      return builder(data, snapshot.id);
    });
  }

  /// Get a single document once
  Future<T> getDocument<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String documentId) builder,
  }) async {
    final snapshot = await firestore.doc(path).get();
    if (!snapshot.exists) {
      throw Exception('Document at $path does not exist');
    }
    return builder(snapshot.data() as Map<String, dynamic>, snapshot.id);
  }

  /// Get a collection once
  Future<List<T>> getCollection<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String documentId) builder,
    Query Function(Query query)? queryBuilder,
    int Function(T lhs, T rhs)? sort,
  }) async {
    Query query = firestore.collection(path);
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }

    final snapshots = await query.get();
    final result = snapshots.docs
        .map((doc) => builder(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    if (sort != null) result.sort(sort);
    return result;
  }
}
