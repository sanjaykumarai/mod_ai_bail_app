import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = ref.read(authProvider).userName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth    = ref.watch(authProvider);
    final history = ref.watch(historyProvider);
    final isDark  = ref.watch(themeModeProvider) == ThemeMode.dark;

    final approved = history.where((r) => r.prediction == 'Approved').length;
    final rejected = history.length - approved;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [

          // Avatar
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppTheme.primaryIndigo, Color(0xFF7C4DFF)],
              ),
              boxShadow: [BoxShadow(
                color: AppTheme.primaryIndigo.withOpacity(0.4), blurRadius: 20)],
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 44),
          ).animate().scale(),

          const SizedBox(height: 12),
          Text(auth.userName.isNotEmpty ? auth.userName : 'User',
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800),
          ).animate().fadeIn(delay: 200.ms),
          Text(auth.userEmail, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey))
              .animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 24),

          // Stats
          Row(children: [
            _statTile('Predictions', '${history.length}', AppTheme.primaryIndigo),
            const SizedBox(width: 12),
            _statTile('Approved', '$approved', AppTheme.approvedGreen),
            const SizedBox(width: 12),
            _statTile('Rejected', '$rejected', AppTheme.rejectedRed),
          ]).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 24),

          // Edit name
          Card(child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Edit Profile', style: GoogleFonts.inter(
                fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier)
                      .updateProfile(_nameCtrl.text.trim());
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated!'),
                        backgroundColor: AppTheme.approvedGreen),
                  );
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Changes'),
              ),
            ]),
          )).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 16),

          // Settings
          Card(child: Column(children: [
            SwitchListTile(
              title: Text('Dark Mode', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              subtitle: Text('Toggle app theme',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: isDark,
              onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              activeColor: AppTheme.primaryIndigo,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.history_outlined),
              title: Text('View History', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/history'),
            ),
          ])).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 16),

          // App Info
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                const Icon(Icons.info_outline, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Text('About NyayaAI', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              Text(
                'NyayaAI is an AI-powered bail prediction system for legal-tech demonstrations. '
                'Predictions are advisory only and do not constitute legal advice.',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 8),
              Text('Version 1.0.0 · Built with Flutter + Flask + ML',
                style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade500)),
            ]),
          )).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: 24),

          // Logout
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (!mounted) return;
              context.go('/login');
            },
            icon: const Icon(Icons.logout, color: AppTheme.rejectedRed),
            label: const Text('Sign Out',
                style: TextStyle(color: AppTheme.rejectedRed)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: AppTheme.rejectedRed),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ).animate().fadeIn(delay: 700.ms),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _statTile(String label, String value, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Text(value, style: GoogleFonts.inter(
          fontSize: 24, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
          textAlign: TextAlign.center),
      ]),
    ));
  }
}
