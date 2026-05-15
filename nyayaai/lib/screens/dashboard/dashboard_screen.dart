import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/api_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Map<String, dynamic>? _health;
  bool _loadingHealth = false;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  Future<void> _checkHealth() async {
    setState(() => _loadingHealth = true);
    try {
      final h = await ref.read(apiServiceProvider).getHealth();
      if (mounted) setState(() { _health = h; _loadingHealth = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingHealth = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth    = ref.watch(authProvider);
    final history = ref.watch(historyProvider);

    final approved = history.where((r) => r.prediction == 'Approved').length;
    final rejected = history.length - approved;

    return Scaffold(
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.balance, color: AppTheme.accentGold, size: 22),
          const SizedBox(width: 8),
          Text('NyayaAI', style: GoogleFonts.inter(fontWeight: FontWeight.w800)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6_outlined),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const CircleAvatar(
              radius: 14, backgroundColor: AppTheme.primaryIndigo,
              child: Icon(Icons.person, color: Colors.white, size: 16),
            ),
            onPressed: () => context.push('/profile'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _checkHealth,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Welcome
            _greeting(auth.userName)
                .animate().fadeIn().slideX(begin: -0.1),
            const SizedBox(height: 20),

            // API Status card
            _apiStatusCard()
                .animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
            const SizedBox(height: 20),

            // Stats row
            Row(children: [
              _statCard('Total Predictions', '${history.length}',
                  Icons.analytics_outlined, AppTheme.primaryIndigo),
              const SizedBox(width: 12),
              _statCard('Approved', '$approved',
                  Icons.check_circle_outline, AppTheme.approvedGreen),
              const SizedBox(width: 12),
              _statCard('Rejected', '$rejected',
                  Icons.cancel_outlined, AppTheme.rejectedRed),
            ]).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 24),

            Text('Quick Actions', style: GoogleFonts.inter(
              fontSize: 18, fontWeight: FontWeight.w700,
            )),
            const SizedBox(height: 14),

            // Action Grid
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14, mainAxisSpacing: 14,
              childAspectRatio: 0.85,
              children: [
                _actionCard(context, '⚖️ New Prediction',
                    'Analyze a bail case', '/predict', AppTheme.primaryIndigo),
                _actionCard(context, '📋 History',
                    'View past predictions', '/history', const Color(0xFF7C4DFF)),
                _actionCard(context, '👤 Profile',
                    'Manage your account', '/profile', AppTheme.accentGold),
                _trainCard(),
              ],
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 24),

            // Recent predictions
            if (history.isNotEmpty) ...[
              Text('Recent Predictions', style: GoogleFonts.inter(
                fontSize: 18, fontWeight: FontWeight.w700,
              )),
              const SizedBox(height: 12),
              ...history.take(3).map((r) => _recentTile(r))
                  .toList().animate(interval: 80.ms).fadeIn().slideX(begin: 0.1),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _greeting(String name) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$greeting,', style: GoogleFonts.inter(fontSize: 14, color: Colors.grey)),
      Text(name.isNotEmpty ? name : 'User', style: GoogleFonts.inter(
        fontSize: 26, fontWeight: FontWeight.w800,
      )),
    ]);
  }

  Widget _apiStatusCard() {
    final hasHealth = _health != null;
    final ready     = _health?['model_ready'] == true;
    
    // Determine state
    final isError = !hasHealth && !_loadingHealth;
    final color   = isError ? AppTheme.rejectedRed 
                  : ready   ? AppTheme.approvedGreen 
                  : AppTheme.rejectedRed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          color.withOpacity(0.15), color.withOpacity(0.05),
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(children: [
        Icon(_loadingHealth ? Icons.sync 
            : isError ? Icons.wifi_off_outlined
            : ready ? Icons.cloud_done_outlined
            : Icons.cloud_off_outlined, color: color, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_loadingHealth ? 'Connecting to server…'
              : isError ? 'Connection Error'
              : ready ? 'ML Model Ready' : 'Model Not Trained',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: color),
          ),
          Text(_loadingHealth ? 'Checking status…'
              : isError ? 'Cannot reach backend at ${AppConstants.baseUrl}'
              : ready ? 'Backend online · Predictions available'
              : 'Start backend & call POST /train',
            style: GoogleFonts.inter(fontSize: 11, color: color.withOpacity(0.8)),
          ),
        ])),
        if (!_loadingHealth)
          Column(children: [
            IconButton(icon: const Icon(Icons.refresh, size: 20),
              onPressed: _checkHealth, color: color),
            if (!ready && !isError)
              TextButton(
                onPressed: _trainModel,
                child: Text('Train Now', style: GoogleFonts.inter(
                  fontSize: 10, fontWeight: FontWeight.w700, color: color,
                  decoration: TextDecoration.underline,
                )),
              ),
          ]),
      ]),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.inter(
          fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
          textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ));
  }

  Widget _actionCard(BuildContext ctx, String title, String subtitle,
      String route, Color color) {
    return GestureDetector(
      onTap: () => ctx.push(route),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title.split(' ').first, style: const TextStyle(fontSize: 28)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.split(' ').sublist(1).join(' '),
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _trainCard() {
    return GestureDetector(
      onTap: _trainModel,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Colors.teal.withOpacity(0.2), Colors.teal.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.teal.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🤖', style: TextStyle(fontSize: 28)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Train Model',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                Text(
                  'Retrain ML model',
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
                  maxLines: 1,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _trainModel() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Training model… this may take ~30s'), duration: Duration(seconds: 3)),
    );
    try {
      await ref.read(apiServiceProvider).trainModel();
      await _checkHealth();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Model trained successfully!'),
            backgroundColor: AppTheme.approvedGreen),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ $e'), backgroundColor: AppTheme.rejectedRed),
      );
    }
  }

  Widget _recentTile(record) {
    final approved = record.prediction == 'Approved';
    final color = approved ? AppTheme.approvedGreen : AppTheme.rejectedRed;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(
            approved ? Icons.check_circle : Icons.cancel,
            color: color, size: 20,
          ),
        ),
        title: Text('FIR: ${record.firNumber}', style: GoogleFonts.inter(
          fontSize: 13, fontWeight: FontWeight.w600)),
        subtitle: Text('${record.crimeType} · ${record.state}',
            style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(record.prediction,
            style: GoogleFonts.inter(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}
