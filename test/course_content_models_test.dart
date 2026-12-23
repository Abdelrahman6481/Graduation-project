import 'package:cic_hub/models/course_content_models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CourseModule.fromMap', () {
    test('reads what the instructor screen writes', () {
      final module = CourseModule.fromMap('m1', {
        'title': 'Week 1 - Introduction',
        'order': 2,
        'published': true,
      });

      expect(module.id, 'm1');
      expect(module.title, 'Week 1 - Introduction');
      expect(module.order, 2);
      expect(module.published, isTrue);
      expect(module.createdAt, isNull);
    });

    test('defaults are safe for a half-written document', () {
      final module = CourseModule.fromMap('m2', const {});

      expect(module.title, '');
      expect(module.order, 0);
      expect(module.published, isFalse);
    });

    test('treats anything but true as hidden', () {
      final module = CourseModule.fromMap('m3', {'published': 'yes'});
      expect(module.published, isFalse);
    });

    test('converts a Firestore timestamp to a DateTime', () {
      final when = DateTime.utc(2026, 12, 24, 10, 30);
      final module = CourseModule.fromMap('m4', {
        'createdAt': Timestamp.fromDate(when),
      });

      // Timestamp.toDate() returns a local DateTime for the same instant, so
      // compare the instant rather than the time zone flag.
      expect(module.createdAt!.millisecondsSinceEpoch, when.millisecondsSinceEpoch);
    });
  });

  group('CourseMaterial.fromMap', () {
    test('keeps module, type and url', () {
      final material = CourseMaterial.fromMap('mat1', {
        'moduleId': 'm1',
        'title': 'Lecture slides',
        'type': 'file',
        'url': 'https://example.com/slides.pdf',
        'published': true,
      });

      expect(material.id, 'mat1');
      expect(material.moduleId, 'm1');
      expect(material.title, 'Lecture slides');
      expect(material.type, 'file');
      expect(material.url, 'https://example.com/slides.pdf');
      expect(material.published, isTrue);
    });

    test('falls back to a plain link when the type is missing', () {
      final material = CourseMaterial.fromMap('mat2', const {});
      expect(material.type, 'link');
      expect(material.url, '');
      expect(material.published, isFalse);
    });
  });
}
