import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/services/resume_service.dart';
import 'package:resume_builder/screens/templates/template_selection_screen.dart';
import 'package:resume_builder/screens/ai/ai_suggestions_screen.dart';

class CareerGoalScreen extends StatefulWidget {
  final ResumeModel resume;

  const CareerGoalScreen({super.key, required this.resume});

  @override
  State<CareerGoalScreen> createState() => _CareerGoalScreenState();
}

class _CareerGoalScreenState extends State<CareerGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _roleController;
  final _resumeService = ResumeService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _roleController = TextEditingController(text: widget.resume.targetRole);
  }

  @override
  void dispose() {
    _roleController.dispose();
    super.dispose();
  }

  void _finishAndSave() async {
    if (_formKey.currentState!.validate()) {
      widget.resume.targetRole = _roleController.text.trim();
      
      setState(() {
        _isLoading = true;
      });

      try {
        await _resumeService.saveResume(widget.resume);
        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume saved!')),
        );

        // Navigate to AI suggestions first, then template selection
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AiSuggestionsScreen(resume: widget.resume),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save resume: $e')),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Goals'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: 0.9, // Step 6 of 6
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Step 6 of 6',
                  style: TextStyle(
                    color: Colors.indigo,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Career Goal',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'What job role are you targeting?',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                
                TextFormField(
                  controller: _roleController,
                  decoration: const InputDecoration(
                    labelText: 'Target Job Role',
                    hintText: 'e.g. Flutter Developer',
                  ),
                  validator: (value) => 
                      value == null || value.isEmpty ? 'Required field' : null,
                ),
                
                const SizedBox(height: 48),
                
                ElevatedButton(
                  onPressed: _isLoading ? null : _finishAndSave,
                  child: _isLoading 
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Resume & Finish'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
