import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authProvider.notifier)
        .login(_emailCtrl.text.trim(), _passwordCtrl.text);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: isDark
                ? [AppTheme.surfaceDark, const Color(0xFF0A0A2A)]
                : [const Color(0xFFE8EEFF), const Color(0xFFF4F6FF)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                // Logo
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryIndigo, Color(0xFF7C4DFF)],
                    ),
                    boxShadow: [BoxShadow(
                      color: AppTheme.primaryIndigo.withOpacity(0.4),
                      blurRadius: 20, spreadRadius: 2,
                    )],
                  ),
                  child: const Icon(Icons.balance, color: Colors.white, size: 40),
                ).animate().fadeIn().scale(),

                const SizedBox(height: 24),
                Text('Welcome Back', style: GoogleFonts.inter(
                  fontSize: 28, fontWeight: FontWeight.w800,
                )).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),

                Text('Sign in to NyayaAI', style: GoogleFonts.inter(
                  fontSize: 14, color: Colors.grey,
                )).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 40),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(children: [
                        TextFormField(
                          controller:   _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText:   'Email Address',
                            prefixIcon:  Icon(Icons.email_outlined),
                          ),
                          validator: (v) => v != null && v.contains('@')
                              ? null : 'Enter a valid email',
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller:  _passwordCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText:  'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v?.length ?? 0) >= 6
                              ? null : 'At least 6 characters',
                        ),
                        const SizedBox(height: 28),
                        GradientButton(
                          label:     'Sign In',
                          icon:      Icons.login_rounded,
                          isLoading: auth.isLoading,
                          onPressed: _login,
                        ),
                      ]),
                    ),
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text("Don't have an account? ",
                      style: GoogleFonts.inter(color: Colors.grey)),
                  GestureDetector(
                    onTap: () => context.go('/register'),
                    child: Text('Register', style: GoogleFonts.inter(
                      color: AppTheme.primaryIndigo,
                      fontWeight: FontWeight.w700,
                    )),
                  ),
                ]).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 16),
                // Demo hint
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryIndigo.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.primaryIndigo.withOpacity(0.3)),
                  ),
                  child: Text('💡 Demo: Use any email & password (6+ chars)',
                    style: GoogleFonts.inter(fontSize: 12, color: AppTheme.primaryIndigo),
                    textAlign: TextAlign.center,
                  ),
                ).animate().fadeIn(delay: 700.ms),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
