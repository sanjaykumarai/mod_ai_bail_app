import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/prediction_record.dart';
import '../../providers/history_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchCtrl = TextEditingController();
  String _filter    = 'All';   // All | Approved | Rejected

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allRecords = ref.watch(historyProvider);
    final filtered   = allRecords.where((r) {
      final matchFilter = _filter == 'All' || r.prediction == _filter;
      return matchFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear All',
            onPressed: filtered.isEmpty ? null : _clearAll,
          ),
        ],
      ),
      body: Column(children: [
        // Search + Filter
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (q) => ref.read(historyProvider.notifier).search(q),
              decoration: InputDecoration(
                hintText:    'Search by FIR, crime type, state…',
                prefixIcon:  const Icon(Icons.search, size: 20),
                suffixIcon:  _searchCtrl.text.isNotEmpty ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    ref.read(historyProvider.notifier).load();
                  },
                ) : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['All', 'Approved', 'Rejected'].map((f) {
                final sel = _filter == f;
                final color = f == 'Approved' ? AppTheme.approvedGreen
                    : f == 'Rejected' ? AppTheme.rejectedRed
                    : AppTheme.primaryIndigo;
                return ChoiceChip(
                  label: Text(f),
                  selected: sel,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: color.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: sel ? color : Colors.grey,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                  ),
                  side: BorderSide(color: sel ? color : Colors.grey.withOpacity(0.3)),
                );
              }).toList(),
            ),
          ]),
        ),

        // Stats summary
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Text('${filtered.length} records',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
            const Spacer(),
            Text('${allRecords.where((r) => r.prediction == "Approved").length} approved  '
                 '${allRecords.where((r) => r.prediction == "Rejected").length} rejected',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
          ]),
        ),
        const SizedBox(height: 8),

        // List
        Expanded(child: filtered.isEmpty
            ? _emptyState()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: filtered.length,
                itemBuilder: (_, i) => _recordCard(filtered[i], i),
              )),
      ]),
    );
  }

  Widget _recordCard(PredictionRecord r, int index) {
    final approved = r.prediction == 'Approved';
    final color    = approved ? AppTheme.approvedGreen : AppTheme.rejectedRed;
    final pct      = (r.probability * 100).toStringAsFixed(1);
    final date     = DateFormat('dd MMM yyyy, hh:mm a').format(r.createdAt);

    return Dismissible(
      key: Key(r.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.rejectedRed.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.rejectedRed),
      ),
      onDismissed: (_) {
        ref.read(historyProvider.notifier).delete(r.key as int);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record deleted'), duration: Duration(seconds: 2)),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(approved ? Icons.check_circle : Icons.cancel,
                      color: color, size: 14),
                  const SizedBox(width: 4),
                  Text(r.prediction, style: GoogleFonts.inter(
                      fontSize: 12, color: color, fontWeight: FontWeight.w700)),
                ]),
              ),
              const Spacer(),
              Text('$pct%', style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w800, color: color)),
              const SizedBox(width: 4),
              Text('probability', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
            ]),
            const SizedBox(height: 10),
            Text('FIR: ${r.firNumber}', style: GoogleFonts.inter(
              fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _chip(r.crimeType, Icons.gavel_outlined),
                _chip(r.severity, Icons.warning_outlined),
                _chip(r.state, Icons.location_on_outlined),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    date,
                    style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Confidence: ${r.confidence}',
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ]),
        ),
      ).animate(delay: (index * 50).ms).fadeIn().slideY(begin: 0.1),
    );
  }

  Widget _chip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 10, color: Colors.grey),
        const SizedBox(width: 3),
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
      ]),
    );
  }

  Widget _emptyState() {
    return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.history, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text('No predictions yet', style: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey)),
        const SizedBox(height: 8),
        Text('Submit a bail prediction to see results here.',
          style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => context.go('/predict'),
          icon: const Icon(Icons.add),
          label: const Text('New Prediction'),
        ),
      ],
    ));
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text('This will permanently delete all prediction records.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(historyProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear All', style: TextStyle(color: AppTheme.rejectedRed)),
          ),
        ],
      ),
    );
  }
}
