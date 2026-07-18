import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/distribution/presentation/screens/distribution_screen.dart';
import '../../features/beneficiary/domain/entities/beneficiary.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/beneficiary/presentation/screens/beneficiary_list_screen.dart';
import '../../features/beneficiary/presentation/screens/add_beneficiary_screen.dart';
import '../../features/beneficiary/presentation/screens/beneficiary_scanner_screen.dart';
// Add this import:
import '../../features/beneficiary/presentation/screens/bulk_review_screen.dart';
import '../../features/stock/presentation/screens/admin_dashboard_screen.dart';
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
  path: '/admin',
  name: 'admin',
  builder: (context, state) => const AdminDashboardScreen(),
),
      GoRoute(
        path: '/dashboard', 
        name: 'dashboard',
        builder: (context, state) => const BeneficiaryListScreen(),
      ),
      GoRoute(
        path: '/beneficiary_scanner',
        name: 'beneficiary_scanner',
        builder: (context, state) => const BeneficiaryScannerScreen(),
      ),
      // The new Bulk Review Route!
      GoRoute(
        path: '/bulk_review',
        name: 'bulk_review',
        builder: (context, state) {
          final records = state.extra as List<Map<String, dynamic>>;
          return BulkReviewScreen(scannedRecords: records);
        },
      ),
      GoRoute(
        path: '/distribution',
        name: 'distribution',
        builder: (context, state) {
          // Extract the beneficiary object passed from the dashboard
          final beneficiary = state.extra as Beneficiary;
          return DistributionScreen(beneficiary: beneficiary);
        },
      ),
      GoRoute(
        path: '/add_beneficiary',
        name: 'add_beneficiary',
        builder: (context, state) {
          final initialData = state.extra as Map<String, dynamic>?;
          return AddBeneficiaryScreen(initialData: initialData);
        },
      ),
    ],
  );
});