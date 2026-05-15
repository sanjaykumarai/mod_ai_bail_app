import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../models/case_input.dart';
import '../../models/prediction_result.dart';
import '../../widgets/gradient_button.dart';

class PredictionResultScreen extends ConsumerWidget {
  final PredictionResult result;
  final CaseInput        input;

  const PredictionResultScreen({
    super.key, required this.result, required this.input,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approved = result.isApproved;
    final color    = approved ? AppTheme.approvedGreen : AppTheme.rejectedRed;
    final pct      = result.probabilityPercent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction Result'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Download Report',
            onPressed: () => context.push('/report',
                extra: {'result': result, 'input': input}),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [

          // Hero verdict card
          _verdictCard(approved, color, pct)
              .animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.8, 0.8)),
          const SizedBox(height: 20),

          // Confidence + Risk row
          Row(children: [
            _metricTile('Confidence', result.confidence,
                Icons.speed_outlined, AppTheme.primaryIndigo),
            const SizedBox(width: 12),
            _metricTile('Risk Level', result.riskLevel,
                Icons.warning_amber_outlined, _riskColor(result.riskLevel)),
          ]).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 20),

          // Probability gauge chart
          _probabilityChart(pct, color)
              .animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 20),

          // Top Factors
          _factorsCard()
              .animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 16),

          // Feature Importance mini bar chart
          if (result.featureImportance.isNotEmpty)
            _importanceChart()
                .animate().fadeIn(delay: 500.ms),
          const SizedBox(height: 16),

          // AI Explanation
          _explanationCard()
              .animate().fadeIn(delay: 600.ms),
          const SizedBox(height: 16),

          // Computed Features
          _computedFeaturesCard()
              .animate().fadeIn(delay: 700.ms),
          const SizedBox(height: 24),

          // Actions
          GradientButton(
            label: 'Download PDF Report',
            icon:  Icons.download_outlined,
            onPressed: () => context.push('/report',
                extra: {'result': result, 'input': input}),
          ).animate().fadeIn(delay: 800.ms),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.go('/predict'),
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('New Prediction'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ).animate().fadeIn(delay: 900.ms),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _verdictCard(bool approved, Color color, double pct) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [color.withOpacity(0.25), color.withOpacity(0.08)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 20)],
      ),
      child: Column(children: [
        Icon(approved ? Icons.check_circle : Icons.cancel_rounded,
            color: color, size: 64)
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(end: 1.08, duration: 1200.ms),
        const SizedBox(height: 12),
        Text('BAIL ${result.prediction.toUpperCase()}',
          style: GoogleFonts.inter(
            fontSize: 30, fontWeight: FontWeight.w900, color: color, letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        Text('${pct.toStringAsFixed(1)}% Probability',
          style: GoogleFonts.inter(fontSize: 16, color: color.withOpacity(0.8))),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value:            pct / 100,
          backgroundColor: color.withOpacity(0.15),
          valueColor:       AlwaysStoppedAnimation<Color>(color),
          borderRadius:     BorderRadius.circular(4),
          minHeight:        8,
        ),
        const SizedBox(height: 8),
        Text('FIR: ${input.firNumber}  ·  ${input.crimeType}  ·  ${input.state}',
          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ]),
    );
  }

  Widget _metricTile(String label, String value, IconData icon, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.inter(
          fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
      ]),
    ));
  }

  Widget _probabilityChart(double pct, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text('Approval Probability', style: GoogleFonts.inter(
            fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: PieChart(PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 50,
              sections: [
                PieChartSectionData(
                  value: pct, color: color, radius: 28,
                  title: '${pct.toStringAsFixed(1)}%',
                  titleStyle: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                PieChartSectionData(
                  value: 100 - pct,
                  color: color.withOpacity(0.15),
                  radius: 22, title: '',
                ),
              ],
            )),
          ),
        ]),
      ),
    );
  }

  Widget _factorsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('🔍 Top Influencing Factors', style: GoogleFonts.inter(
            fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...result.topFactors.asMap().entries.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                CircleAvatar(
                  radius: 12, backgroundColor: AppTheme.primaryIndigo,
                  child: Text('${e.key + 1}',
                    style: const TextStyle(fontSize: 11, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(e.value, style: GoogleFonts.inter(fontSize: 13))),
              ]),
            );
          }),
        ]),
      ),
    );
  }

  Widget _importanceChart() {
    final top = result.featureImportance.entries.take(6).toList();
    final maxVal = top.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('📊 Feature Importance', style: GoogleFonts.inter(
            fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          ...top.map((e) {
            final ratio = maxVal > 0 ? e.value / maxVal : 0.0;
            final name  = e.key.replaceAll('_', ' ');
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                SizedBox(width: 130,
                  child: Text(name, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                    overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    backgroundColor: Colors.grey.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryIndigo),
                    minHeight: 8,
                  ),
                )),
                const SizedBox(width: 8),
                Text('${(e.value * 100).toStringAsFixed(1)}%',
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
              ]),
            );
          }),
        ]),
      ),
    );
  }

  Widget _explanationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryIndigo.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: AppTheme.primaryIndigo, size: 20),
            ),
            const SizedBox(width: 10),
            Text('AI Explanation', style: GoogleFonts.inter(
              fontSize: 15, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          Text(result.explanation, style: GoogleFonts.inter(
            fontSize: 13, height: 1.6, color: Colors.grey.shade600)),
        ]),
      ),
    );
  }

  Widget _computedFeaturesCard() {
    final cf = result.computedFeatures;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('⚙️ Computed Risk Metrics', style: GoogleFonts.inter(
            fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _cfRow('Risk Score',          cf['risk_score']),
          _cfRow('Crime Gravity Index', cf['crime_gravity_index']),
          _cfRow('Repeat Offender Idx', cf['repeat_offender_index']),
          _cfRow('IPC Severity',        cf['ipc_severity']),
        ]),
      ),
    );
  }

  Widget _cfRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
        const Spacer(),
        Text(value != null ? value.toStringAsFixed(2) : '—',
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Color _riskColor(String level) {
    switch (level) {
      case 'Critical': return AppTheme.rejectedRed;
      case 'High':     return Colors.orange;
      case 'Medium':   return AppTheme.accentGold;
      default:         return AppTheme.approvedGreen;
    }
  }
}
