import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pitayapro/features/my_farm/presentation/screens/create_farm_screen.dart';

// Auth
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';

// Home
import '../../features/home/presentation/screens/home_screen.dart';

// My Farm
import '../../features/my_farm/presentation/screens/farm_dashboard_screen.dart';
import '../../features/my_farm/presentation/screens/farm_map_screen.dart';
import '../../features/my_farm/presentation/screens/blocks_list_screen.dart';
import '../../features/my_farm/presentation/screens/edit_farm_screen.dart';

// ✅ Flowering (Clean imports, NO 'hide' commands)
import '../../features/flowering/presentation/screens/flowering_list_screen.dart';
import '../../features/flowering/presentation/screens/add_flowering_screen.dart';
import '../../features/flowering/presentation/screens/edit_flowering_screen.dart';
import '../../features/flowering_event/presentation/screens/flowering_detail_screen.dart';

// Inputs / Fertilising
import '../../features/inputs/presentation/screens/fertilising_list_screen.dart';
import '../../features/inputs/presentation/screens/add_fertilising_screen.dart';
import '../../features/inputs/presentation/screens/fertilising_detail_screen.dart';
import '../../features/inputs/presentation/screens/edit_fertilising_screen.dart';

// Soil Tests
import '../../features/soil_tests/presentation/screens/soil_test_list_screen.dart';
import '../../features/soil_tests/presentation/screens/add_soil_test_screen.dart';
import '../../features/soil_tests/presentation/screens/soil_test_detail_screen.dart';

// Insights & Pruning
import '../../features/insights/presentation/screens/insights_screen.dart';
import '../../features/pruning/presentation/screens/pruning_list_screen.dart';
import '../../features/pruning/presentation/screens/add_pruning_screen.dart';
import '../../features/pruning/presentation/screens/pruning_detail_screen.dart';


import '../../features/pests/presentation/screens/pest_list_screen.dart';
import '../../features/pests/presentation/screens/add_pest_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      // ✅ YOUR EXACT LOGIC: Uses isAuthenticated, no 'status' getter needed
      final isAuthenticated = auth.isAuthenticated;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/register';

      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
          GoRoute(
  path: '/my-farm/create',
  builder: (c, s) => const CreateFarmScreen(),
),


      // My Farm Routes
      GoRoute(path: '/my-farm', builder: (c, s) => const FarmDashboardScreen()),
      GoRoute(
  path: '/my-farm/create',
  builder: (c, s) => const CreateFarmScreen(),
),
GoRoute(
  path: '/my-farm/edit/:id',
  builder: (c, s) => EditFarmScreen(
    farmId: int.parse(s.pathParameters['id']!),
  ),
),
      GoRoute(path: '/my-farm/blocks', builder: (c, s) => const BlocksListScreen()),
      GoRoute(
        path: '/my-farm/map',
        builder: (c, s) {
          final focusBlockId = s.extra as String?;
          return FarmMapScreen(focusBlockId: focusBlockId);
        },
      ),

      // Flowering Routes
      GoRoute(path: '/flowering', builder: (c, s) => const FloweringListScreen()),
      GoRoute(path: '/flowering/add', builder: (c, s) => const AddFloweringScreen()),
      GoRoute(
        path: '/flowering/edit/:id',
        builder: (c, s) => EditFloweringScreen(eventId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/flowering/:id',
        builder: (c, s) => FloweringDetailScreen(eventId: s.pathParameters['id']!),
      ),

      // Inputs Routes
      GoRoute(path: '/inputs', builder: (c, s) => const FertilisingListScreen()),
      GoRoute(path: '/inputs/add', builder: (c, s) => const AddFertilisingScreen()),
      GoRoute(
        path: '/inputs/edit/:id',
        builder: (c, s) => EditFertilisingScreen(recordId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/inputs/:id',
        builder: (c, s) => FertilisingDetailScreen(recordId: s.pathParameters['id']!),
      ),

      // Soil Tests Routes
      GoRoute(path: '/soil-tests', builder: (c, s) => const SoilTestListScreen()),
      GoRoute(path: '/soil-tests/add', builder: (c, s) => const AddSoilTestScreen()),
      GoRoute(
        path: '/soil-tests/:id',
        builder: (c, s) => SoilTestDetailScreen(recordId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/pests', builder: (c, s) => const PestListScreen()),
      GoRoute(path: '/pests/add', builder: (c, s) => const AddPestScreen()),

      // Insights & Pruning Routes
      GoRoute(path: '/insights', builder: (c, s) => const InsightsScreen()),
      GoRoute(path: '/pruning', builder: (c, s) => const PruningListScreen()),
      GoRoute(path: '/pruning/add', builder: (c, s) => const AddPruningScreen()),
      GoRoute(
        path: '/pruning/:id',
        builder: (c, s) => PruningDetailScreen(recordId: s.pathParameters['id']!),
      ),
    ],
  );
});