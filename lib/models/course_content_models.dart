import 'package:cloud_firestore/cloud_firestore.dart';

/// A teaching module inside a course: a folder of materials that students see
/// once it is published.
class CourseModule {
  final String id;
  final String title;
  final int order;
  final bool published;
  final DateTime? createdAt;

  const CourseModule({
    required this.id,
    required this.title,
    required this.order,
    required this.published,
    this.createdAt,
  });

  factory CourseModule.fromMap(String id, Map<String, dynamic> map) {
    final dynamic created = map['createdAt'];
    return CourseModule(
      id: id,
      title: (map['title'] ?? '').toString(),
      order: (map['order'] as num?)?.toInt() ?? 0,
      published: map['published'] == true,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}

/// One item inside a module: a link, a video URL or a file in Cloud Storage.
class CourseMaterial {
  final String id;
  final String moduleId;
  final String title;
  final String type; // 'link' | 'video' | 'file'
  final String url;
  final bool published;
  final DateTime? createdAt;

  const CourseMaterial({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.type,
    required this.url,
    required this.published,
    this.createdAt,
  });

  factory CourseMaterial.fromMap(String id, Map<String, dynamic> map) {
    final dynamic created = map['createdAt'];
    return CourseMaterial(
      id: id,
      moduleId: (map['moduleId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      type: (map['type'] ?? 'link').toString(),
      url: (map['url'] ?? '').toString(),
      published: map['published'] == true,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
