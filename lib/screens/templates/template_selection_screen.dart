import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/screens/preview/resume_preview_screen.dart';

class TemplateSelectionScreen extends StatefulWidget {
  final ResumeModel resume;

  const TemplateSelectionScreen({super.key, required this.resume});

  @override
  State<TemplateSelectionScreen> createState() => _TemplateSelectionScreenState();
}

class _TemplateSelectionScreenState extends State<TemplateSelectionScreen> {
  late String _selectedTemplate;

  @override
  void initState() {
    super.initState();
    _selectedTemplate = widget.resume.selectedTemplate;
  }

  final List<Map<String, dynamic>> _templates = [
    {
      'id': 'modern',
      'name': 'Modern',
      'description': 'Clean sidebar layout with accent color. Great for tech roles.',
      'primaryColor': Color(0xFF1E3A5F),
      'accentColor': Color(0xFF2E86AB),
    },
    {
      'id': 'classic',
      'name': 'Classic',
      'description': 'Traditional top-down layout. Professional and ATS-friendly.',
      'primaryColor': Color(0xFF2D2D2D),
      'accentColor': Color(0xFF555555),
    },
    {
      'id': 'minimal',
      'name': 'Minimal',
      'description': 'Simple, whitespace-focused design. Elegant and understated.',
      'primaryColor': Color(0xFF333333),
      'accentColor': Color(0xFF888888),
    },
  ];

  void _proceed() {
    widget.resume.selectedTemplate = _selectedTemplate;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResumePreviewScreen(resume: widget.resume),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Template'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Select a Template',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Choose the layout that best represents your style.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _templates.length,
                itemBuilder: (context, index) {
                  final template = _templates[index];
                  final isSelected = _selectedTemplate == template['id'];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTemplate = template['id'];
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? Colors.indigo : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Mini resume preview
                          Container(
                            height: 180,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                            ),
                            child: _buildTemplateMiniPreview(template),
                          ),
                          // Template info
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        template['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        template['description'],
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle, color: Colors.indigo),
                              ],
                            ),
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
              child: ElevatedButton(
                onPressed: _proceed,
                child: const Text('Preview Resume'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tiny visual representation of each template layout
  Widget _buildTemplateMiniPreview(Map<String, dynamic> template) {
    final Color primary = template['primaryColor'];
    final Color accent = template['accentColor'];
    final String id = template['id'];

    if (id == 'modern') {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Left sidebar
            Container(
              width: 60,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(4),
              ),
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _miniBlock(Colors.white.withOpacity(0.8), 24, 8),
                  const SizedBox(height: 6),
                  _miniBlock(Colors.white.withOpacity(0.5), 40, 4),
                  const SizedBox(height: 10),
                  _miniBlock(Colors.white.withOpacity(0.4), 40, 4),
                  const SizedBox(height: 4),
                  _miniBlock(Colors.white.withOpacity(0.4), 30, 4),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Right content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _miniBlock(primary, 80, 10),
                  const SizedBox(height: 6),
                  _miniBlock(accent, 50, 4),
                  const SizedBox(height: 12),
                  _miniBlock(Colors.grey.shade400, double.infinity, 4),
                  const SizedBox(height: 4),
                  _miniBlock(Colors.grey.shade300, double.infinity, 4),
                  const SizedBox(height: 4),
                  _miniBlock(Colors.grey.shade300, 100, 4),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (id == 'classic') {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: _miniBlock(primary, 100, 12)),
            const SizedBox(height: 4),
            Center(child: _miniBlock(accent, 70, 6)),
            const SizedBox(height: 8),
            Divider(color: primary, thickness: 1.5),
            const SizedBox(height: 8),
            _miniBlock(primary, 60, 6),
            const SizedBox(height: 4),
            _miniBlock(Colors.grey.shade300, double.infinity, 4),
            const SizedBox(height: 4),
            _miniBlock(Colors.grey.shade300, 120, 4),
          ],
        ),
      );
    }

    // minimal
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _miniBlock(primary, 90, 12),
          const SizedBox(height: 4),
          _miniBlock(Colors.grey.shade400, 60, 5),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniBlock(Colors.grey.shade300, 50, 4),
              const SizedBox(width: 8),
              _miniBlock(Colors.grey.shade300, 50, 4),
            ],
          ),
          const SizedBox(height: 10),
          _miniBlock(Colors.grey.shade400, 70, 5),
          const SizedBox(height: 4),
          _miniBlock(Colors.grey.shade200, double.infinity, 4),
          const SizedBox(height: 4),
          _miniBlock(Colors.grey.shade200, 110, 4),
        ],
      ),
    );
  }

  Widget _miniBlock(Color color, double width, double height) {
    return Container(
      width: width == double.infinity ? null : width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
