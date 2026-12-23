import 'package:flutter/material.dart';

import '../../models/course_content_models.dart';
import '../../services/course_content_service.dart';
import 'assignments_page.dart';

/// Instructor: build the course content - modules, and materials inside them.
class CourseContentPage extends StatefulWidget {
  const CourseContentPage({super.key, required this.course});

  final Map<String, dynamic> course;

  @override
  State<CourseContentPage> createState() => _CourseContentPageState();
}

class _CourseContentPageState extends State<CourseContentPage> {
  final CourseContentService _service = CourseContentService();
  String get _courseId => widget.course['id'].toString();

  Future<void> _addModule(List<CourseModule> modules) async {
    final titleController = TextEditingController();
    bool published = true;

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('New module'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Module title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Visible to students'),
                        value: published,
                        onChanged:
                            (value) => setDialogState(() {
                              published = value;
                            }),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Add'),
                    ),
                  ],
                ),
          ),
    );

    if (save == true && titleController.text.trim().isNotEmpty) {
      await _service.addModule(
        courseId: _courseId,
        title: titleController.text,
        order: modules.length + 1,
        published: published,
      );
    }
    titleController.dispose();
  }

  Future<void> _addMaterial(List<CourseModule> modules) async {
    if (modules.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a module first.')),
      );
      return;
    }

    final titleController = TextEditingController();
    final urlController = TextEditingController();
    String moduleId = modules.first.id;
    String type = 'link';
    bool published = true;

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('New material'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: moduleId,
                          decoration: const InputDecoration(
                            labelText: 'Module',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              modules
                                  .map(
                                    (module) => DropdownMenuItem(
                                      value: module.id,
                                      child: Text(module.title),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              (value) => setDialogState(() {
                                moduleId = value ?? moduleId;
                              }),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'link', child: Text('Link')),
                            DropdownMenuItem(value: 'video', child: Text('Video')),
                            DropdownMenuItem(value: 'file', child: Text('File')),
                          ],
                          onChanged:
                              (value) => setDialogState(() {
                                type = value ?? type;
                              }),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: urlController,
                          decoration: const InputDecoration(
                            labelText: 'URL',
                            helperText: 'Paste the link to the material',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Visible to students'),
                          value: published,
                          onChanged:
                              (value) => setDialogState(() {
                                published = value;
                              }),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Add'),
                    ),
                  ],
                ),
          ),
    );

    if (save == true &&
        titleController.text.trim().isNotEmpty &&
        urlController.text.trim().isNotEmpty) {
      await _service.addMaterial(
        courseId: _courseId,
        moduleId: moduleId,
        title: titleController.text,
        type: type,
        url: urlController.text,
        published: published,
      );
    }
    titleController.dispose();
    urlController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.course['code']} content'),
        actions: [
          TextButton.icon(
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => InstructorAssignmentsPage(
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
        stream: _service.modulesStream(_courseId),
        builder: (context, moduleSnapshot) {
          final modules = moduleSnapshot.data ?? const <CourseModule>[];
          if (moduleSnapshot.hasError) {
            return Center(
              child: Text('Could not load modules: ${moduleSnapshot.error}'),
            );
          }
          if (!moduleSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<List<CourseMaterial>>(
            stream: _service.materialsStream(_courseId),
            builder: (context, materialSnapshot) {
              final materials =
                  materialSnapshot.data ?? const <CourseMaterial>[];

              return Column(
                children: [
                  Expanded(
                    child:
                        modules.isEmpty
                            ? const Center(
                              child: Text(
                                'No modules yet. Add the first one below.',
                              ),
                            )
                            : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: modules.length,
                              itemBuilder: (context, index) {
                                final module = modules[index];
                                final moduleMaterials =
                                    materials
                                        .where((m) => m.moduleId == module.id)
                                        .toList();

                                return Card(
                                  child: ExpansionTile(
                                    title: Text(module.title),
                                    subtitle: Text(
                                      '${moduleMaterials.length} material(s) · '
                                      '${module.published ? 'visible' : 'hidden'}',
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip:
                                              module.published
                                                  ? 'Hide from students'
                                                  : 'Show to students',
                                          icon: Icon(
                                            module.published
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                          ),
                                          onPressed:
                                              () => _service.setModulePublished(
                                                courseId: _courseId,
                                                moduleId: module.id,
                                                published: !module.published,
                                              ),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete module',
                                          icon: const Icon(Icons.delete_outline),
                                          onPressed:
                                              () => _service.deleteModule(
                                                courseId: _courseId,
                                                moduleId: module.id,
                                              ),
                                        ),
                                      ],
                                    ),
                                    children:
                                        moduleMaterials.isEmpty
                                            ? const [
                                              Padding(
                                                padding: EdgeInsets.all(16),
                                                child: Text('No materials yet.'),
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
                                                    subtitle: Text(
                                                      material.url,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                    trailing: IconButton(
                                                      icon: const Icon(
                                                        Icons.delete_outline,
                                                      ),
                                                      onPressed:
                                                          () => _service.deleteMaterial(
                                                            courseId: _courseId,
                                                            materialId: material.id,
                                                          ),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                  ),
                                );
                              },
                            ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _addModule(modules),
                            icon: const Icon(Icons.create_new_folder_outlined),
                            label: const Text('New module'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _addMaterial(modules),
                            icon: const Icon(Icons.add_link),
                            label: const Text('New material'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
