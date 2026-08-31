import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resume_builder/screens/builder/education_screen.dart';

class PersonalInfoScreen extends StatefulWidget {
  final ResumeModel? existingResume;

  const PersonalInfoScreen({super.key, this.existingResume});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _linkedinController;
  late TextEditingController _githubController;
  late TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.existingResume?.fullName ?? '');
    _emailController = TextEditingController(text: widget.existingResume?.email ?? '');
    _phoneController = TextEditingController(text: widget.existingResume?.phone ?? '');
    _locationController = TextEditingController(text: widget.existingResume?.location ?? '');
    _linkedinController = TextEditingController(text: widget.existingResume?.linkedin ?? '');
    _githubController = TextEditingController(text: widget.existingResume?.github ?? '');
    _summaryController = TextEditingController(text: widget.existingResume?.summary ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_formKey.currentState!.validate()) {
      // Create or update ResumeModel
      final user = FirebaseAuth.instance.currentUser;
      
      final resume = widget.existingResume ?? ResumeModel(
        id: '', // Will be assigned by Firestore later if new
        userId: user?.uid ?? '',
        updatedAt: DateTime.now(),
      );

      resume.fullName = _fullNameController.text.trim();
      resume.email = _emailController.text.trim();
      resume.phone = _phoneController.text.trim();
      resume.location = _locationController.text.trim();
      resume.linkedin = _linkedinController.text.trim();
      resume.github = _githubController.text.trim();
      resume.summary = _summaryController.text.trim();

      // Navigate to EducationScreen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EducationScreen(resume: resume),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Information'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: 0.15, // Roughly step 1 of 6
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Step 1 of 6',
                style: TextStyle(
                  color: Colors.indigo,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tell us about yourself',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) => 
                    value == null || value.isEmpty ? 'Required field' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address'),
                validator: (value) => 
                    value == null || value.isEmpty ? 'Required field' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                validator: (value) => 
                    value == null || value.isEmpty ? 'Required field' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g. New York, NY',
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _linkedinController,
                decoration: const InputDecoration(
                  labelText: 'LinkedIn Profile URL (Optional)',
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _githubController,
                decoration: const InputDecoration(
                  labelText: 'GitHub/Portfolio URL (Optional)',
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _summaryController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Professional Summary',
                  alignLabelWithHint: true,
                  hintText: 'A brief summary of your background and goals...',
                ),
              ),
              
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: _nextStep,
                child: const Text('Continue to Education'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
