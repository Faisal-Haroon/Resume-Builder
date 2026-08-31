import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/screens/builder/skills_screen.dart';

class ExperienceScreen extends StatefulWidget {
  final ResumeModel resume;

  const ExperienceScreen({super.key, required this.resume});

  @override
  State<ExperienceScreen> createState() => _ExperienceScreenState();
}

class _ExperienceScreenState extends State<ExperienceScreen> {
  final List<Map<String, dynamic>> _experienceList = [];

  @override
  void initState() {
    super.initState();
    _experienceList.addAll(widget.resume.experience);
  }

  void _addExperience() {
    _showExperienceDialog();
  }

  void _editExperience(int index) {
    _showExperienceDialog(index: index, existingData: _experienceList[index]);
  }

  void _removeExperience(int index) {
    setState(() {
      _experienceList.removeAt(index);
    });
  }

  Future<void> _showExperienceDialog({int? index, Map<String, dynamic>? existingData}) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existingData?['title'] ?? '');
    final companyController = TextEditingController(text: existingData?['company'] ?? '');
    final startDateController = TextEditingController(text: existingData?['startDate'] ?? '');
    final endDateController = TextEditingController(text: existingData?['endDate'] ?? '');
    final descriptionController = TextEditingController(text: existingData?['description'] ?? '');

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(index == null ? 'Add Experience' : 'Edit Experience'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Job Title'),
                    validator: (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: companyController,
                    decoration: const InputDecoration(labelText: 'Company'),
                    validator: (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: startDateController,
                          decoration: const InputDecoration(labelText: 'Start Date'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: endDateController,
                          decoration: const InputDecoration(labelText: 'End Date'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Responsibilities & Achievements',
                      hintText: 'Describe what you did...',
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
                    'title': titleController.text.trim(),
                    'company': companyController.text.trim(),
                    'startDate': startDateController.text.trim(),
                    'endDate': endDateController.text.trim(),
                    'description': descriptionController.text.trim(),
                  };

                  setState(() {
                    if (index == null) {
                      _experienceList.add(data);
                    } else {
                      _experienceList[index] = data;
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
    widget.resume.experience = _experienceList;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SkillsScreen(resume: widget.resume),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: 0.45, // Step 3 of 6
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
                    'Step 3 of 6',
                    style: TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Work Experience',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add your relevant jobs, internships, or volunteer work.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _addExperience,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Experience'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.indigo),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _experienceList.isEmpty
                  ? Center(
                      child: Text(
                        'No experience added yet.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _experienceList.length,
                      itemBuilder: (context, index) {
                        final item = _experienceList[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(item['title'] ?? ''),
                            subtitle: Text(
                              '${item['company']} • ${item['startDate']} - ${item['endDate']}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _editExperience(index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _removeExperience(index),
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
                  child: const Text('Continue to Skills'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
