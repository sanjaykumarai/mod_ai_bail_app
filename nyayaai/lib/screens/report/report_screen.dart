import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../core/theme/app_theme.dart';
import '../../models/case_input.dart';
import '../../models/prediction_result.dart';
import '../../providers/auth_provider.dart';
import '../../services/pdf_service.dart';
import '../../widgets/gradient_button.dart';

class ReportScreen extends ConsumerStatefulWidget {
  final PredictionResult result;
  final CaseInput        input;

  const ReportScreen({super.key, required this.result, required this.input});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  Uint8List? _pdfBytes;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      final user = ref.read(authProvider).userName;
      final bytes = await PdfService.generateReport(widget.result, widget.input, user);
      if (mounted) setState(() { _pdfBytes = bytes; _generating = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _generating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e'),
              backgroundColor: AppTheme.rejectedRed),
        );
      }
    }
  }

  Future<void> _print() async {
    if (_pdfBytes == null) return;
    await Printing.layoutPdf(onLayout: (_) async => _pdfBytes!);
  }

  Future<void> _share() async {
    if (_pdfBytes == null) return;
    final dir  = await getTemporaryDirectory();
    final file = File('${dir.path}/NyayaAI_Report_${widget.input.firNumber}.pdf');
    await file.writeAsBytes(_pdfBytes!);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'NyayaAI Bail Prediction Report — FIR: ${widget.input.firNumber}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final approved = widget.result.isApproved;
    final color    = approved ? AppTheme.approvedGreen : AppTheme.rejectedRed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Report'),
        actions: [
          if (_pdfBytes != null)
            IconButton(icon: const Icon(Icons.share_outlined),
                tooltip: 'Share', onPressed: _share),
          if (_pdfBytes != null)
            IconButton(icon: const Icon(Icons.print_outlined),
                tooltip: 'Print / Save', onPressed: _print),
        ],
      ),
      body: _generating
          ? _loadingView()
          : _pdfBytes == null
              ? _errorView()
              : _reportView(approved, color),
    );
  }

  Widget _loadingView() {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppTheme.primaryIndigo),
        const SizedBox(height: 20),
        Text('Generating PDF report…', style: GoogleFonts.inter(color: Colors.grey)),
      ],
    ));
  }

  Widget _errorView() {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 48, color: AppTheme.rejectedRed),
        const SizedBox(height: 16),
        Text('Failed to generate report', style: GoogleFonts.inter(fontSize: 16)),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _generate, child: const Text('Retry')),
      ],
    ));
  }

  Widget _reportView(bool approved, Color color) {
    final pct = widget.result.probabilityPercent.toStringAsFixed(1);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        // Preview card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Column(children: [
            Row(children: [
              const Icon(Icons.picture_as_pdf, color: AppTheme.rejectedRed, size: 36),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Bail Prediction Report', style: GoogleFonts.inter(
                  fontSize: 16, fontWeight: FontWeight.w800)),
                Text('FIR: ${widget.input.firNumber}',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(20)),
                child: Text(widget.result.prediction,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white,
                      fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _previewRow('Crime Type',   widget.input.crimeType),
            _previewRow('Severity',     widget.input.severity),
            _previewRow('Probability',  '$pct%'),
            _previewRow('Confidence',   widget.result.confidence),
            _previewRow('Risk Level',   widget.result.riskLevel),
            _previewRow('State',        widget.input.state),
          ]),
        ).animate().fadeIn().scale(),

        const SizedBox(height: 24),

        // Actions
        GradientButton(
          label: 'Print / Save as PDF',
          icon: Icons.print_outlined,
          onPressed: _print,
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _share,
          icon: const Icon(Icons.share_outlined),
          label: const Text('Share Report'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ).animate().fadeIn(delay: 300.ms),

        const SizedBox(height: 20),

        // Disclaimer
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.warning_amber_outlined, color: Colors.orange, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(
              'DISCLAIMER: This is an AI-generated advisory report and does not '
              'constitute legal advice. Bail decisions are made solely by the competent court.',
              style: GoogleFonts.inter(fontSize: 11, color: Colors.orange.shade800, height: 1.5),
            )),
          ]),
        ).animate().fadeIn(delay: 400.ms),
      ]),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
        const Spacer(),
        Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
