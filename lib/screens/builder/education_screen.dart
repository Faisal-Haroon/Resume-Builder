import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/screens/builder/experience_screen.dart';

class EducationScreen extends StatefulWidget {
  final ResumeModel resume;

  const EducationScreen({super.key, required this.resume});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final List<Map<String, dynamic>> _educationList = [];

  @override
  void initState() {
    super.initState();
    // Load existing education data if available
    _educationList.addAll(widget.resume.education);
  }

  void _addEducation() {
    _showEducationDialog();
  }

  void _editEducation(int index) {
    _showEducationDialog(index: index, existingData: _educationList[index]);
  }

  void _removeEducation(int index) {
    setState(() {
      _educationList.removeAt(index);
    });
  }

  Future<void> _showEducationDialog({int? index, Map<String, dynamic>? existingData}) async {
    final formKey = GlobalKey<FormState>();
    final degreeController = TextEditingController(text: existingData?['degree'] ?? '');
    final institutionController = TextEditingController(text: existingData?['institution'] ?? '');
    final startYearController = TextEditingController(text: existingData?['startYear'] ?? '');
    final endYearController = TextEditingController(text: existingData?['endYear'] ?? '');
    final descriptionController = TextEditingController(text: existingData?['description'] ?? '');

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(index == null ? 'Add Education' : 'Edit Education'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: degreeController,
                    decoration: const InputDecoration(labelText: 'Degree / Certificate'),
                    validator: (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: institutionController,
                    decoration: const InputDecoration(labelText: 'Institution'),
                    validator: (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: startYearController,
                          decoration: const InputDecoration(labelText: 'Start Year'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: endYearController,
                          decoration: const InputDecoration(labelText: 'End Year'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description / CGPA (Optional)',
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
                    'degree': degreeController.text.trim(),
                    'institution': institutionController.text.trim(),
                    'startYear': startYearController.text.trim(),
                    'endYear': endYearController.text.trim(),
                    'description': descriptionController.text.trim(),
                  };

                  setState(() {
                    if (index == null) {
                      _educationList.add(data);
                    } else {
                      _educationList[index] = data;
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
    // Save to resume model
    widget.resume.education = _educationList;
    
    // Navigate to ExperienceScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExperienceScreen(resume: widget.resume),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Education'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: 0.3, // Step 2 of 6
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
                    'Step 2 of 6',
                    style: TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Education History',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add your relevant education, degrees, or certifications.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _addEducation,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Education'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.indigo),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _educationList.isEmpty
                  ? Center(
                      child: Text(
                        'No education added yet.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _educationList.length,
                      itemBuilder: (context, index) {
                        final item = _educationList[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(item['degree'] ?? ''),
                            subtitle: Text(
                              '${item['institution']} • ${item['startYear']} - ${item['endYear']}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _editEducation(index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _removeEducation(index),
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
                  child: const Text('Continue to Experience'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
