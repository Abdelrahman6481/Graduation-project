import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/course_content_models.dart';
import '../../services/course_content_service.dart';
import 'assignments_page.dart';

/// Student: the published content of one course, grouped by module.
class CourseMaterialsPage extends StatefulWidget {
  const CourseMaterialsPage({super.key, required this.course});

  final Map<String, dynamic> course;

  @override
  State<CourseMaterialsPage> createState() => _CourseMaterialsPageState();
}

class _CourseMaterialsPageState extends State<CourseMaterialsPage> {
  final CourseContentService _service = CourseContentService();
  String get _courseId => widget.course['id'].toString();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.course['code']} materials'),
        actions: [
          TextButton.icon(
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => StudentAssignmentsPage(
                          course: widget.course,
                        ),
                  ),
                ),
            icon: const Icon(Icons.assignment_outlined, size: 18),
            label: const Text('Assignments'),
          ),
        ],
      ),
      body: StreamBuilder<List<CourseModule>>(
        stream: _service.modulesStream(_courseId, onlyPublished: true),
        builder: (context, moduleSnapshot) {
          if (moduleSnapshot.hasError) {
            return Center(
              child: Text('Could not load materials: ${moduleSnapshot.error}'),
            );
          }
          if (!moduleSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final modules = moduleSnapshot.data!;
          if (modules.isEmpty) {
            return const Center(
              child: Text('Your instructor has not published content yet.'),
            );
          }

          return StreamBuilder<List<CourseMaterial>>(
            stream: _service.materialsStream(_courseId, onlyPublished: true),
            builder: (context, materialSnapshot) {
              final materials =
                  materialSnapshot.data ?? const <CourseMaterial>[];

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: modules.length,
                itemBuilder: (context, index) {
                  final module = modules[index];
                  final moduleMaterials =
                      materials.where((m) => m.moduleId == module.id).toList();

                  return Card(
                    child: ExpansionTile(
                      initiallyExpanded: index == 0,
                      title: Text(module.title),
                      subtitle: Text('${moduleMaterials.length} item(s)'),
                      children:
                          moduleMaterials.isEmpty
                              ? const [
                                Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('Nothing in this module yet.'),
                                ),
                              ]
                              : moduleMaterials
                                  .map(
                                    (material) => ListTile(
                                      leading: Icon(
                                        material.type == 'video'
                                            ? Icons.play_circle_outline
                                            : material.type == 'file'
                                            ? Icons.description_outlined
                                            : Icons.link,
                                      ),
                                      title: Text(material.title),
                                      subtitle: SelectableText(
                                        material.url,
                                        maxLines: 2,
                                      ),
                                      trailing: IconButton(
                                        tooltip: 'Copy link',
                                        icon: const Icon(Icons.copy),
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: material.url),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('Link copied'),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  )
                                  .toList(),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
