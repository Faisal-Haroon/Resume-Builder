import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:resume_builder/models/resume_model.dart';

class PdfService {
  Future<void> generateAndSharePdf(ResumeModel resume) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final fontBold = await PdfGoogleFonts.nunitoBold();

    switch (resume.selectedTemplate) {
      case 'modern':
        _buildModernPdf(pdf, resume, font, fontBold);
        break;
      case 'classic':
        _buildClassicPdf(pdf, resume, font, fontBold);
        break;
      case 'minimal':
        _buildMinimalPdf(pdf, resume, font, fontBold);
        break;
      default:
        _buildModernPdf(pdf, resume, font, fontBold);
    }

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${resume.fullName.replaceAll(' ', '_')}_Resume',
    );
  }

  // ── Modern Template ──────────────────────────────────────────
  void _buildModernPdf(
    pw.Document pdf,
    ResumeModel resume,
    pw.Font font,
    pw.Font fontBold,
  ) {
    const primary = PdfColor.fromInt(0xFF1E3A5F);
    const accent = PdfColor.fromInt(0xFF2E86AB);
    const white = PdfColors.white;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Sidebar
              pw.Container(
                width: 160,
                constraints: const pw.BoxConstraints(minHeight: 800),
                color: primary,
                padding: const pw.EdgeInsets.all(20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      resume.fullName,
                      style: pw.TextStyle(
                        font: fontBold,
                        color: white,
                        fontSize: 14,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      resume.targetRole,
                      style: pw.TextStyle(
                        font: font,
                        color: PdfColor.fromInt(0xFFB0C4D8),
                        fontSize: 10,
                      ),
                    ),
                    pw.SizedBox(height: 20),
                    _pdfSideLabel('CONTACT', fontBold, accent),
                    pw.SizedBox(height: 6),
                    if (resume.email.isNotEmpty)
                      _pdfSideItem(resume.email, font),
                    if (resume.phone.isNotEmpty)
                      _pdfSideItem(resume.phone, font),
                    if (resume.location.isNotEmpty)
                      _pdfSideItem(resume.location, font),
                    if (resume.skills.isNotEmpty) ...[
                      pw.SizedBox(height: 20),
                      _pdfSideLabel('SKILLS', fontBold, accent),
                      pw.SizedBox(height: 6),
                      ...resume.skills.map(
                        (s) => pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 4),
                          child: pw.Text(
                            '• $s',
                            style: pw.TextStyle(font: font, color: white, fontSize: 9),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Main content
              pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(24),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (resume.summary.isNotEmpty) ...[
                        _pdfSectionHeading('SUMMARY', fontBold, accent),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          resume.summary,
                          style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 4),
                        ),
                        pw.SizedBox(height: 14),
                      ],
                      if (resume.experience.isNotEmpty) ...[
                        _pdfSectionHeading('EXPERIENCE', fontBold, accent),
                        pw.SizedBox(height: 6),
                        ...resume.experience.map((e) => _pdfExpItem(e, font, fontBold)),
                      ],
                      if (resume.education.isNotEmpty) ...[
                        _pdfSectionHeading('EDUCATION', fontBold, accent),
                        pw.SizedBox(height: 6),
                        ...resume.education.map((e) => _pdfEduItem(e, font, fontBold)),
                      ],
                      if (resume.projects.isNotEmpty) ...[
                        _pdfSectionHeading('PROJECTS', fontBold, accent),
                        pw.SizedBox(height: 6),
                        ...resume.projects.map((p) => _pdfProjectItem(p, font, fontBold)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Classic Template ──────────────────────────────────────────
  void _buildClassicPdf(
    pw.Document pdf,
    ResumeModel resume,
    pw.Font font,
    pw.Font fontBold,
  ) {
    const primary = PdfColor.fromInt(0xFF2D2D2D);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Header
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  resume.fullName,
                  style: pw.TextStyle(font: fontBold, fontSize: 22, color: primary, letterSpacing: 1),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  resume.targetRole,
                  style: pw.TextStyle(font: font, fontSize: 12, color: PdfColor.fromInt(0xFF555555)),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  [resume.email, resume.phone, resume.location].where((s) => s.isNotEmpty).join('  |  '),
                  style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF555555)),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Divider(thickness: 2, color: primary),
          if (resume.summary.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            _pdfClassicHeading('PROFESSIONAL SUMMARY', fontBold, primary),
            pw.SizedBox(height: 6),
            pw.Text(resume.summary, style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 4)),
          ],
          if (resume.experience.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _pdfClassicHeading('EXPERIENCE', fontBold, primary),
            pw.SizedBox(height: 6),
            ...resume.experience.map((e) => _pdfClassicExpItem(e, font, fontBold)),
          ],
          if (resume.education.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _pdfClassicHeading('EDUCATION', fontBold, primary),
            pw.SizedBox(height: 6),
            ...resume.education.map((e) => _pdfEduItem(e, font, fontBold)),
          ],
          if (resume.skills.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _pdfClassicHeading('SKILLS', fontBold, primary),
            pw.SizedBox(height: 6),
            pw.Text(resume.skills.join('  •  '), style: pw.TextStyle(font: font, fontSize: 10)),
          ],
          if (resume.projects.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _pdfClassicHeading('PROJECTS', fontBold, primary),
            pw.SizedBox(height: 6),
            ...resume.projects.map((p) => _pdfProjectItem(p, font, fontBold)),
          ],
        ],
      ),
    );
  }

  // ── Minimal Template ──────────────────────────────────────────
  void _buildMinimalPdf(
    pw.Document pdf,
    ResumeModel resume,
    pw.Font font,
    pw.Font fontBold,
  ) {
    const dark = PdfColor.fromInt(0xFF333333);
    const grey = PdfColor.fromInt(0xFF888888);
    const light = PdfColor.fromInt(0xFF444444);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (context) => [
          pw.Text(
            resume.fullName.toUpperCase(),
            style: pw.TextStyle(font: fontBold, fontSize: 20, color: dark, letterSpacing: 3),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            resume.targetRole,
            style: pw.TextStyle(font: font, fontSize: 11, color: grey),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            [resume.email, resume.phone, resume.location].where((s) => s.isNotEmpty).join('   '),
            style: pw.TextStyle(font: font, fontSize: 9, color: grey),
          ),
          pw.SizedBox(height: 20),
          if (resume.summary.isNotEmpty) ...[
            _pdfMinimalHeading('Summary', fontBold, grey),
            pw.SizedBox(height: 6),
            pw.Text(resume.summary, style: pw.TextStyle(font: font, fontSize: 10, color: light, lineSpacing: 4)),
            pw.SizedBox(height: 16),
          ],
          if (resume.skills.isNotEmpty) ...[
            _pdfMinimalHeading('Skills', fontBold, grey),
            pw.SizedBox(height: 6),
            pw.Wrap(
              spacing: 10,
              runSpacing: 4,
              children: resume.skills
                  .map((s) => pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: const pw.BoxDecoration(
                          color: PdfColor.fromInt(0xFFF0F0F0),
                          borderRadius: pw.BorderRadius.all(pw.Radius.circular(3)),
                        ),
                        child: pw.Text(s, style: pw.TextStyle(font: font, fontSize: 9, color: dark)),
                      ))
                  .toList(),
            ),
            pw.SizedBox(height: 16),
          ],
          if (resume.experience.isNotEmpty) ...[
            _pdfMinimalHeading('Experience', fontBold, grey),
            pw.SizedBox(height: 6),
            ...resume.experience.map((e) => _pdfMinimalExpItem(e, font, fontBold, dark, grey, light)),
          ],
          if (resume.education.isNotEmpty) ...[
            _pdfMinimalHeading('Education', fontBold, grey),
            pw.SizedBox(height: 6),
            ...resume.education.map((e) => _pdfMinimalEduItem(e, font, fontBold, dark, grey)),
          ],
          if (resume.projects.isNotEmpty) ...[
            _pdfMinimalHeading('Projects', fontBold, grey),
            pw.SizedBox(height: 6),
            ...resume.projects.map((p) => _pdfProjectItem(p, font, fontBold)),
          ],
        ],
      ),
    );
  }

  // ── Shared PDF helper widgets ─────────────────────────────────

  pw.Widget _pdfSideLabel(String text, pw.Font fontBold, PdfColor color) {
    return pw.Text(
      text,
      style: pw.TextStyle(font: fontBold, fontSize: 8, color: color, letterSpacing: 1.5),
    );
  }

  pw.Widget _pdfSideItem(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, color: PdfColors.white, fontSize: 9),
      ),
    );
  }

  pw.Widget _pdfSectionHeading(String text, pw.Font fontBold, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          text,
          style: pw.TextStyle(font: fontBold, color: color, fontSize: 10, letterSpacing: 1.5),
        ),
        pw.SizedBox(height: 3),
        pw.Container(height: 1.5, width: 28, color: color),
        pw.SizedBox(height: 8),
      ],
    );
  }

  pw.Widget _pdfClassicHeading(String text, pw.Font fontBold, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(text, style: pw.TextStyle(font: fontBold, fontSize: 10, letterSpacing: 1.5, color: color)),
        pw.Divider(color: PdfColor.fromInt(0xFF555555)),
      ],
    );
  }

  pw.Widget _pdfMinimalHeading(String text, pw.Font fontBold, PdfColor grey) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          text.toUpperCase(),
          style: pw.TextStyle(font: fontBold, fontSize: 9, letterSpacing: 2, color: grey),
        ),
        pw.SizedBox(height: 4),
        pw.Divider(color: PdfColor.fromInt(0xFFE0E0E0)),
      ],
    );
  }

  pw.Widget _pdfExpItem(Map<String, dynamic> e, pw.Font font, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(e['title'] ?? '', style: pw.TextStyle(font: fontBold, fontSize: 10)),
          pw.Text(
            '${e['company']}  |  ${e['startDate']} – ${e['endDate']}',
            style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF666666)),
          ),
          if ((e['description'] ?? '').isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 3),
              child: pw.Text(
                e['description'] ?? '',
                style: pw.TextStyle(font: font, fontSize: 9, lineSpacing: 3),
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _pdfClassicExpItem(Map<String, dynamic> e, pw.Font font, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(e['title'] ?? '', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                pw.Text(
                  e['company'] ?? '',
                  style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF555555)),
                ),
                if ((e['description'] ?? '').isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 3),
                    child: pw.Text(
                      e['description'] ?? '',
                      style: pw.TextStyle(font: font, fontSize: 9, lineSpacing: 3),
                    ),
                  ),
              ],
            ),
          ),
          pw.Text(
            '${e['startDate']} – ${e['endDate']}',
            style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF555555)),
          ),
        ],
      ),
    );
  }

  pw.Widget _pdfMinimalExpItem(
    Map<String, dynamic> e,
    pw.Font font,
    pw.Font fontBold,
    PdfColor dark,
    PdfColor grey,
    PdfColor light,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(e['title'] ?? '', style: pw.TextStyle(font: fontBold, fontSize: 10, color: dark)),
              pw.Text(
                '${e['startDate']} – ${e['endDate']}',
                style: pw.TextStyle(font: font, fontSize: 9, color: grey),
              ),
            ],
          ),
          pw.Text(e['company'] ?? '', style: pw.TextStyle(font: font, fontSize: 9, color: grey)),
          if ((e['description'] ?? '').isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 3),
              child: pw.Text(
                e['description'] ?? '',
                style: pw.TextStyle(font: font, fontSize: 9, color: light, lineSpacing: 3),
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _pdfEduItem(Map<String, dynamic> e, pw.Font font, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(e['degree'] ?? '', style: pw.TextStyle(font: fontBold, fontSize: 10)),
              pw.Text(
                e['institution'] ?? '',
                style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF666666)),
              ),
            ],
          ),
          pw.Text(
            '${e['startYear']} – ${e['endYear']}',
            style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF666666)),
          ),
        ],
      ),
    );
  }

  pw.Widget _pdfMinimalEduItem(
    Map<String, dynamic> e,
    pw.Font font,
    pw.Font fontBold,
    PdfColor dark,
    PdfColor grey,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(e['degree'] ?? '', style: pw.TextStyle(font: fontBold, fontSize: 10, color: dark)),
              pw.Text(e['institution'] ?? '', style: pw.TextStyle(font: font, fontSize: 9, color: grey)),
            ],
          ),
          pw.Text('${e['startYear']} – ${e['endYear']}',
              style: pw.TextStyle(font: font, fontSize: 9, color: grey)),
        ],
      ),
    );
  }

  pw.Widget _pdfProjectItem(Map<String, dynamic> p, pw.Font font, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Text(p['name'] ?? '', style: pw.TextStyle(font: fontBold, fontSize: 10)),
              if ((p['technologies'] ?? '').isNotEmpty)
                pw.Text(
                  '  –  ${p['technologies']}',
                  style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF666666)),
                ),
            ],
          ),
          if ((p['description'] ?? '').isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 3),
              child: pw.Text(
                p['description'] ?? '',
                style: pw.TextStyle(font: font, fontSize: 9, lineSpacing: 3),
              ),
            ),
        ],
      ),
    );
  }
}
