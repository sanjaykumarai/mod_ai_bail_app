import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/prediction/prediction_form_screen.dart';
import '../../screens/result/prediction_result_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/report/report_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../models/prediction_result.dart';
import '../../models/case_input.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash',    builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/login',     builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register',  builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/dashboard', builder: (c, s) => const DashboardScreen()),
      GoRoute(path: '/predict',   builder: (c, s) => const PredictionFormScreen()),
      GoRoute(
        path: '/result',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>;
          return PredictionResultScreen(
            result: extra['result'] as PredictionResult,
            input:  extra['input']  as CaseInput,
          );
        },
      ),
      GoRoute(
        path: '/report',
        builder: (c, s) {
          final extra = s.extra as Map<String, dynamic>;
          return ReportScreen(
            result: extra['result'] as PredictionResult,
            input:  extra['input']  as CaseInput,
          );
        },
      ),
      GoRoute(path: '/history', builder: (c, s) => const HistoryScreen()),
      GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
    ],
  );
});
