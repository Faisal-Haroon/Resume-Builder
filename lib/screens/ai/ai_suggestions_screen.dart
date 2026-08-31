import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/services/ai_service.dart';
import 'package:resume_builder/services/resume_service.dart';
import 'package:resume_builder/screens/templates/template_selection_screen.dart';

class AiSuggestionsScreen extends StatefulWidget {
  final ResumeModel resume;

  const AiSuggestionsScreen({super.key, required this.resume});

  @override
  State<AiSuggestionsScreen> createState() => _AiSuggestionsScreenState();
}

class _AiSuggestionsScreenState extends State<AiSuggestionsScreen> {
  final _aiService = AiService();
  final _resumeService = ResumeService();

  // Summary state
  bool _loadingSummary = false;
  String? _generatedSummary;

  // Experience improvement state
  bool _loadingExp = false;
  String? _improvedExp;
  int? _selectedExpIndex;

  // Job role suggestions state
  bool _loadingSuggestions = false;
  String? _suggestedSkills;
  String? _resumeTips;

  // ── Summary Generation ──────────────────────────────────────

  void _generateSummary() async {
    setState(() {
      _loadingSummary = true;
      _generatedSummary = null;
    });

    try {
      final summary = await _aiService.generateSummary(
        name: widget.resume.fullName,
        targetRole: widget.resume.targetRole,
        skills: widget.resume.skills,
        experience: widget.resume.experience,
        education: widget.resume.education,
      );
      setState(() {
        _generatedSummary = summary;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _loadingSummary = false);
    }
  }

  void _applySummary() async {
    widget.resume.summary = _generatedSummary!;
    await _resumeService.saveResume(widget.resume);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Summary applied and saved!')),
    );
  }

  // ── Experience Improvement ──────────────────────────────────

  void _improveExperience() async {
    if (_selectedExpIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an experience entry first')),
      );
      return;
    }

    final exp = widget.resume.experience[_selectedExpIndex!];
    if ((exp['description'] ?? '').isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This experience has no description to improve')),
      );
      return;
    }

    setState(() {
      _loadingExp = true;
      _improvedExp = null;
    });

    try {
      final improved = await _aiService.improveExperience(
        jobTitle: exp['title'] ?? '',
        company: exp['company'] ?? '',
        rawDescription: exp['description'] ?? '',
      );
      setState(() => _improvedExp = improved);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _loadingExp = false);
    }
  }

  void _applyImprovedExp() async {
    widget.resume.experience[_selectedExpIndex!]['description'] = _improvedExp!;
    await _resumeService.saveResume(widget.resume);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Experience updated and saved!')),
    );
  }

  // ── Job Role Suggestions ────────────────────────────────────

  void _getSuggestions() async {
    setState(() {
      _loadingSuggestions = true;
      _suggestedSkills = null;
      _resumeTips = null;
    });

    try {
      final result = await _aiService.getJobRoleSuggestions(
        targetRole: widget.resume.targetRole,
        currentSkills: widget.resume.skills,
      );
      setState(() {
        _suggestedSkills = result['skills'];
        _resumeTips = result['tips'];
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _loadingSuggestions = false);
    }
  }

  // ── Build ───────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TemplateSelectionScreen(resume: widget.resume),
                ),
              );
            },
            child: const Text('Skip →', style: TextStyle(color: Colors.indigo)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Section 1: Summary ──────────────────────────────
          _sectionCard(
            icon: Icons.auto_awesome_outlined,
            title: 'Professional Summary',
            subtitle: 'Generate a polished summary based on your info.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadingSummary ? null : _generateSummary,
                  child: _loadingSummary
                      ? const _LoadingText('Generating summary...')
                      : const Text('Generate Summary'),
                ),
                if (_generatedSummary != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.indigo.shade100),
                    ),
                    child: Text(
                      _generatedSummary!,
                      style: const TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _applySummary,
                    icon: const Icon(Icons.check),
                    label: const Text('Use This Summary'),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Section 2: Improve Experience ───────────────────
          if (widget.resume.experience.isNotEmpty)
            _sectionCard(
              icon: Icons.work_outline,
              title: 'Improve Experience',
              subtitle: 'Select an experience entry and let AI improve the description.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Select Experience',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedExpIndex,
                    items: widget.resume.experience.asMap().entries.map((entry) {
                      return DropdownMenuItem<int>(
                        value: entry.key,
                        child: Text(
                          '${entry.value['title']} @ ${entry.value['company']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedExpIndex = val;
                        _improvedExp = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadingExp ? null : _improveExperience,
                    child: _loadingExp
                        ? const _LoadingText('Improving...')
                        : const Text('Improve Description'),
                  ),
                  if (_improvedExp != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.teal.shade100),
                      ),
                      child: Text(
                        _improvedExp!,
                        style: const TextStyle(fontSize: 13, height: 1.6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _applyImprovedExp,
                      icon: const Icon(Icons.check),
                      label: const Text('Apply Improvement'),
                    ),
                  ],
                ],
              ),
            ),

          if (widget.resume.experience.isNotEmpty) const SizedBox(height: 16),

          // ── Section 3: Job Role Suggestions ─────────────────
          _sectionCard(
            icon: Icons.lightbulb_outline,
            title: 'Job Role Suggestions',
            subtitle: 'Get skill and resume tips for: ${widget.resume.targetRole}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadingSuggestions ? null : _getSuggestions,
                  child: _loadingSuggestions
                      ? const _LoadingText('Fetching suggestions...')
                      : const Text('Get Suggestions'),
                ),
                if (_suggestedSkills != null) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'Suggested Skills',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _suggestedSkills!,
                    style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                  ),
                ],
                if (_resumeTips != null && _resumeTips!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'Resume Tips',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _resumeTips!,
                    style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.6),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TemplateSelectionScreen(resume: widget.resume),
                ),
              );
            },
            child: const Text('Continue to Choose Template'),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.indigo, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          child,
        ],
      ),
    );
  }
}

// Small widget for loading state inside buttons
class _LoadingText extends StatelessWidget {
  final String text;
  const _LoadingText(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Text(text),
      ],
    );
  }
}
