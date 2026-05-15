import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authProvider.notifier)
        .register(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    final state = ref.read(authProvider);
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!), backgroundColor: AppTheme.rejectedRed),
      );
      ref.read(authProvider.notifier).clearError();
    } else if (state.isLoggedIn) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account'),
          leading: BackButton(onPressed: () => context.go('/login'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(children: [
              const SizedBox(height: 12),
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.accentGold, Color(0xFFFF6D00)],
                  ),
                  boxShadow: [BoxShadow(
                    color: AppTheme.accentGold.withOpacity(0.4),
                    blurRadius: 16,
                  )],
                ),
                child: const Icon(Icons.person_add, color: Colors.white, size: 34),
              ).animate().scale(),
              const SizedBox(height: 24),
              Text('Join NyayaAI', style: GoogleFonts.inter(
                fontSize: 24, fontWeight: FontWeight.w800,
              )).animate().fadeIn(),
              const SizedBox(height: 4),
              Text('Create your account to get started',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 32),
              _field(_nameCtrl,  'Full Name',     Icons.badge_outlined,
                     validator: (v) => (v?.isNotEmpty ?? false) ? null : 'Required'),
              const SizedBox(height: 14),
              _field(_emailCtrl, 'Email Address', Icons.email_outlined,
                     type: TextInputType.emailAddress,
                     validator: (v) => (v?.contains('@') ?? false) ? null : 'Invalid email'),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passCtrl, obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v?.length ?? 0) >= 6 ? null : 'Min 6 characters',
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmCtrl, obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password', prefixIcon: Icon(Icons.lock_reset_outlined),
                ),
                validator: (v) => v == _passCtrl.text ? null : 'Passwords do not match',
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: 'Create Account',
                icon: Icons.check_circle_outline,
                isLoading: auth.isLoading,
                onPressed: _register,
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Already have an account? ',
                    style: GoogleFonts.inter(color: Colors.grey)),
                GestureDetector(
                  onTap: () => context.go('/login'),
                  child: Text('Sign In', style: GoogleFonts.inter(
                    color: AppTheme.primaryIndigo, fontWeight: FontWeight.w700,
                  )),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {TextInputType? type, String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: validator,
    );
  }
}
