import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/course_content_models.dart';

/// Course content: modules and the materials inside them.
///
/// Stored under the course itself:
///   courses/{courseId}/modules/{moduleId}
///   courses/{courseId}/materials/{materialId}
class CourseContentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _modules(String courseId) =>
      _firestore.collection('courses').doc(courseId).collection('modules');

  CollectionReference<Map<String, dynamic>> _materials(String courseId) =>
      _firestore.collection('courses').doc(courseId).collection('materials');

  Stream<List<CourseModule>> modulesStream(
    String courseId, {
    bool onlyPublished = false,
  }) {
    Query<Map<String, dynamic>> query = _modules(courseId);
    if (onlyPublished) {
      query = query.where('published', isEqualTo: true);
    }
    return query.snapshots().map((snapshot) {
      final modules =
          snapshot.docs
              .map((doc) => CourseModule.fromMap(doc.id, doc.data()))
              .toList();
      modules.sort((a, b) => a.order.compareTo(b.order));
      return modules;
    });
  }

  Stream<List<CourseMaterial>> materialsStream(
    String courseId, {
    bool onlyPublished = false,
  }) {
    Query<Map<String, dynamic>> query = _materials(courseId);
    if (onlyPublished) {
      query = query.where('published', isEqualTo: true);
    }
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map((doc) => CourseMaterial.fromMap(doc.id, doc.data()))
              .toList(),
    );
  }

  Future<void> addModule({
    required String courseId,
    required String title,
    required int order,
    required bool published,
  }) async {
    await _modules(courseId).add({
      'title': title.trim(),
      'order': order,
      'published': published,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': FirebaseAuth.instance.currentUser?.uid,
    });
  }

  Future<void> setModulePublished({
    required String courseId,
    required String moduleId,
    required bool published,
  }) async {
    await _modules(courseId).doc(moduleId).update({'published': published});
  }

  Future<void> deleteModule({
    required String courseId,
    required String moduleId,
  }) async {
    // Materials of that module go with it.
    final materials =
        await _materials(courseId)
            .where('moduleId', isEqualTo: moduleId)
            .get();
    final batch = _firestore.batch();
    for (final doc in materials.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_modules(courseId).doc(moduleId));
    await batch.commit();
  }

  Future<void> addMaterial({
    required String courseId,
    required String moduleId,
    required String title,
    required String type,
    required String url,
    required bool published,
  }) async {
    await _materials(courseId).add({
      'moduleId': moduleId,
      'title': title.trim(),
      'type': type,
      'url': url.trim(),
      'published': published,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': FirebaseAuth.instance.currentUser?.uid,
    });
  }

  Future<void> deleteMaterial({
    required String courseId,
    required String materialId,
  }) async {
    try {
      await _materials(courseId).doc(materialId).delete();
    } catch (e) {
      if (kDebugMode) debugPrint('Could not delete material: $e');
      rethrow;
    }
  }
}
