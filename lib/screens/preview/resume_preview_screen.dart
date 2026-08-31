import 'package:flutter/material.dart';
import 'package:resume_builder/models/resume_model.dart';
import 'package:resume_builder/services/pdf_service.dart';

class ResumePreviewScreen extends StatefulWidget {
  final ResumeModel resume;

  const ResumePreviewScreen({super.key, required this.resume});

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  bool _isExporting = false;

  void _exportPdf() async {
    setState(() => _isExporting = true);
    try {
      await PdfService().generateAndSharePdf(widget.resume);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate PDF: $e')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Preview'),
        actions: [
          IconButton(
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _isExporting ? null : _exportPdf,
            tooltip: 'Export PDF',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildResumePreview(widget.resume),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _isExporting ? null : _exportPdf,
              icon: const Icon(Icons.download),
              label: _isExporting
                  ? const Text('Generating PDF...')
                  : const Text('Export as PDF'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResumePreview(ResumeModel resume) {
    switch (resume.selectedTemplate) {
      case 'modern':
        return _ModernTemplate(resume: resume);
      case 'classic':
        return _ClassicTemplate(resume: resume);
      case 'minimal':
        return _MinimalTemplate(resume: resume);
      default:
        return _ModernTemplate(resume: resume);
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Modern Template
// ─────────────────────────────────────────────────────────────
class _ModernTemplate extends StatelessWidget {
  final ResumeModel resume;
  const _ModernTemplate({required this.resume});

  static const Color primary = Color(0xFF1E3A5F);
  static const Color accent = Color(0xFF2E86AB);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sidebar
            Container(
              width: 130,
              color: primary,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    resume.fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resume.targetRole,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sidebarHeading('CONTACT'),
                  const SizedBox(height: 6),
                  _sidebarItem(Icons.email_outlined, resume.email),
                  _sidebarItem(Icons.phone_outlined, resume.phone),
                  _sidebarItem(Icons.location_on_outlined, resume.location),
                  if (resume.linkedin.isNotEmpty)
                    _sidebarItem(Icons.link, 'LinkedIn'),
                  if (resume.github.isNotEmpty)
                    _sidebarItem(Icons.code, 'GitHub'),
                  if (resume.skills.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _sidebarHeading('SKILLS'),
                    const SizedBox(height: 6),
                    ...resume.skills.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '• $s',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 10,
                            ),
                          ),
                        )),
                  ],
                ],
              ),
            ),
            // Main content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (resume.summary.isNotEmpty) ...[
                      _sectionHeading('SUMMARY', accent),
                      const SizedBox(height: 8),
                      Text(resume.summary, style: const TextStyle(fontSize: 11, height: 1.5)),
                      const SizedBox(height: 16),
                    ],
                    if (resume.experience.isNotEmpty) ...[
                      _sectionHeading('EXPERIENCE', accent),
                      const SizedBox(height: 8),
                      ...resume.experience.map((e) => _expItem(e)),
                    ],
                    if (resume.education.isNotEmpty) ...[
                      _sectionHeading('EDUCATION', accent),
                      const SizedBox(height: 8),
                      ...resume.education.map((e) => _eduItem(e)),
                    ],
                    if (resume.projects.isNotEmpty) ...[
                      _sectionHeading('PROJECTS', accent),
                      const SizedBox(height: 8),
                      ...resume.projects.map((p) => _projectItem(p)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF2E86AB),
        fontWeight: FontWeight.bold,
        fontSize: 9,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white54, size: 10),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 9),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String text, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 11,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(height: 1.5, width: 32, color: color),
      ],
    );
  }

  Widget _expItem(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(e['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          Text('${e['company']} | ${e['startDate']} – ${e['endDate']}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 10)),
          if ((e['description'] ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(e['description'] ?? '', style: const TextStyle(fontSize: 10, height: 1.5)),
            ),
        ],
      ),
    );
  }

  Widget _eduItem(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(e['degree'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          Text('${e['institution']} | ${e['startYear']} – ${e['endYear']}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _projectItem(Map<String, dynamic> p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          if ((p['technologies'] ?? '').isNotEmpty)
            Text(p['technologies'] ?? '', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
          if ((p['description'] ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(p['description'] ?? '', style: const TextStyle(fontSize: 10, height: 1.5)),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Classic Template
// ─────────────────────────────────────────────────────────────
class _ClassicTemplate extends StatelessWidget {
  final ResumeModel resume;
  const _ClassicTemplate({required this.resume});

  static const Color primary = Color(0xFF2D2D2D);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              resume.fullName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: primary,
                letterSpacing: 1,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              resume.targetRole,
              style: const TextStyle(fontSize: 13, color: Color(0xFF555555)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Contact row
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                if (resume.email.isNotEmpty) _contactChip(resume.email),
                if (resume.phone.isNotEmpty) _contactChip(resume.phone),
                if (resume.location.isNotEmpty) _contactChip(resume.location),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(thickness: 2, color: primary),
            if (resume.summary.isNotEmpty) ...[
              const SizedBox(height: 12),
              _sectionHeader('PROFESSIONAL SUMMARY'),
              const SizedBox(height: 6),
              Text(resume.summary, style: const TextStyle(fontSize: 11, height: 1.5)),
            ],
            if (resume.experience.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionHeader('EXPERIENCE'),
              const SizedBox(height: 8),
              ...resume.experience.map((e) => _expItem(e)),
            ],
            if (resume.education.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionHeader('EDUCATION'),
              const SizedBox(height: 8),
              ...resume.education.map((e) => _eduItem(e)),
            ],
            if (resume.skills.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionHeader('SKILLS'),
              const SizedBox(height: 8),
              Text(resume.skills.join('  •  '), style: const TextStyle(fontSize: 11)),
            ],
            if (resume.projects.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionHeader('PROJECTS'),
              const SizedBox(height: 8),
              ...resume.projects.map((p) => _projectItem(p)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _contactChip(String text) {
    return Text(text, style: const TextStyle(fontSize: 10, color: Color(0xFF555555)));
  }

  Widget _sectionHeader(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5, color: primary)),
          const SizedBox(height: 4),
          const Divider(color: Color(0xFF555555)),
        ],
      ),
    );
  }

  Widget _expItem(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                Text(e['company'] ?? '', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 10, color: Color(0xFF555555))),
                if ((e['description'] ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(e['description'] ?? '', style: const TextStyle(fontSize: 10, height: 1.5)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('${e['startDate']} – ${e['endDate']}',
              style: const TextStyle(fontSize: 10, color: Color(0xFF555555))),
        ],
      ),
    );
  }

  Widget _eduItem(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e['degree'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                Text(e['institution'] ?? '', style: const TextStyle(fontSize: 10, color: Color(0xFF555555))),
              ],
            ),
          ),
          Text('${e['startYear']} – ${e['endYear']}',
              style: const TextStyle(fontSize: 10, color: Color(0xFF555555))),
        ],
      ),
    );
  }

  Widget _projectItem(Map<String, dynamic> p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(p['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              if ((p['technologies'] ?? '').isNotEmpty) ...[
                const Text(' – ', style: TextStyle(fontSize: 11)),
                Expanded(
                  child: Text(p['technologies'] ?? '', style: const TextStyle(fontSize: 10, color: Color(0xFF555555))),
                ),
              ],
            ],
          ),
          if ((p['description'] ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(p['description'] ?? '', style: const TextStyle(fontSize: 10, height: 1.5)),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Minimal Template
// ─────────────────────────────────────────────────────────────
class _MinimalTemplate extends StatelessWidget {
  final ResumeModel resume;
  const _MinimalTemplate({required this.resume});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              resume.fullName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w300,
                color: Color(0xFF333333),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              resume.targetRole,
              style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
            ),
            const SizedBox(height: 12),
            // Contact
            Wrap(
              spacing: 16,
              children: [
                if (resume.email.isNotEmpty) _contactItem(resume.email),
                if (resume.phone.isNotEmpty) _contactItem(resume.phone),
                if (resume.location.isNotEmpty) _contactItem(resume.location),
              ],
            ),
            const SizedBox(height: 20),
            if (resume.summary.isNotEmpty) ...[
              _section('Summary'),
              const SizedBox(height: 6),
              Text(resume.summary, style: const TextStyle(fontSize: 11, height: 1.6, color: Color(0xFF444444))),
              const SizedBox(height: 20),
            ],
            if (resume.skills.isNotEmpty) ...[
              _section('Skills'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: resume.skills.map((s) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(s, style: const TextStyle(fontSize: 10, color: Color(0xFF444444))),
                )).toList(),
              ),
              const SizedBox(height: 20),
            ],
            if (resume.experience.isNotEmpty) ...[
              _section('Experience'),
              const SizedBox(height: 8),
              ...resume.experience.map((e) => _expItem(e)),
            ],
            if (resume.education.isNotEmpty) ...[
              _section('Education'),
              const SizedBox(height: 8),
              ...resume.education.map((e) => _eduItem(e)),
            ],
            if (resume.projects.isNotEmpty) ...[
              _section('Projects'),
              const SizedBox(height: 8),
              ...resume.projects.map((p) => _projectItem(p)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _contactItem(String text) {
    return Text(text, style: const TextStyle(fontSize: 10, color: Color(0xFF888888)));
  }

  Widget _section(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 10,
            letterSpacing: 2,
            color: Color(0xFF888888),
          ),
        ),
        const SizedBox(height: 4),
        const Divider(color: Color(0xFFE0E0E0), height: 1),
      ],
    );
  }

  Widget _expItem(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(e['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
              Text('${e['startDate']} – ${e['endDate']}', style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
            ],
          ),
          Text(e['company'] ?? '', style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
          if ((e['description'] ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(e['description'] ?? '', style: const TextStyle(fontSize: 10, height: 1.5, color: Color(0xFF444444))),
            ),
        ],
      ),
    );
  }

  Widget _eduItem(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(e['degree'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
              Text(e['institution'] ?? '', style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
            ],
          ),
          Text('${e['startYear']} – ${e['endYear']}', style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
        ],
      ),
    );
  }

  Widget _projectItem(Map<String, dynamic> p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(p['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
              if ((p['technologies'] ?? '').isNotEmpty)
                Text(p['technologies'] ?? '', style: const TextStyle(fontSize: 9, color: Color(0xFF888888))),
            ],
          ),
          if ((p['description'] ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(p['description'] ?? '', style: const TextStyle(fontSize: 10, height: 1.5, color: Color(0xFF444444))),
            ),
        ],
      ),
    );
  }
}
