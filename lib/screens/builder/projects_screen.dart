import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/screens/builder/career_goal_screen.dart';

class ProjectsScreen extends StatefulWidget {
  final ResumeModel resume;

  const ProjectsScreen({super.key, required this.resume});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final List<Map<String, dynamic>> _projectsList = [];

  @override
  void initState() {
    super.initState();
    _projectsList.addAll(widget.resume.projects);
  }

  void _addProject() {
    _showProjectDialog();
  }

  void _editProject(int index) {
    _showProjectDialog(index: index, existingData: _projectsList[index]);
  }

  void _removeProject(int index) {
    setState(() {
      _projectsList.removeAt(index);
    });
  }

  Future<void> _showProjectDialog({int? index, Map<String, dynamic>? existingData}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existingData?['name'] ?? '');
    final descriptionController = TextEditingController(text: existingData?['description'] ?? '');
    final techController = TextEditingController(text: existingData?['technologies'] ?? '');
    final linkController = TextEditingController(text: existingData?['link'] ?? '');

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(index == null ? 'Add Project' : 'Edit Project'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Project Name'),
                    validator: (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: techController,
                    decoration: const InputDecoration(
                      labelText: 'Technologies Used',
                      hintText: 'e.g. Flutter, Firebase',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: linkController,
                    decoration: const InputDecoration(
                      labelText: 'Project Link (Optional)',
                      hintText: 'e.g. GitHub URL',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Project Description',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final data = {
                    'name': nameController.text.trim(),
                    'description': descriptionController.text.trim(),
                    'technologies': techController.text.trim(),
                    'link': linkController.text.trim(),
                  };

                  setState(() {
                    if (index == null) {
                      _projectsList.add(data);
                    } else {
                      _projectsList[index] = data;
                    }
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _nextStep() {
    widget.resume.projects = _projectsList;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CareerGoalScreen(resume: widget.resume),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: 0.75, // Step 5 of 6
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Step 5 of 6',
                    style: TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Projects',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add relevant personal or academic projects.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _addProject,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Project'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.indigo),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _projectsList.isEmpty
                  ? Center(
                      child: Text(
                        'No projects added yet.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _projectsList.length,
                      itemBuilder: (context, index) {
                        final item = _projectsList[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(item['name'] ?? ''),
                            subtitle: Text(item['technologies'] ?? ''),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _editProject(index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _removeProject(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextStep,
                  child: const Text('Continue to Career Goals'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
