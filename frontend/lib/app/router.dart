import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../core/models/device_type.dart';
import '../core/models/question.dart';
import '../core/theme/app_palette.dart';
import '../data/providers/assessment_provider.dart';
import '../data/providers/order_provider.dart';
import '../features/assess/assessing/assessing_screen.dart';
import '../features/assess/diagnosis/diagnosis_screen.dart';
import '../features/assess/new_assessment/new_assessment_screen.dart';
import '../features/assess/questionnaire/questionnaire_screen.dart';
import '../features/assess/report/report_screen.dart';
import '../features/assess/scan/scan_screen.dart';
import '../features/assess/verdict/verdict_screen.dart';
import '../features/assessments/assessment_detail_screen.dart';
import '../features/assessments/assessments_screen.dart';
import '../features/dev/components_gallery_screen.dart';
import '../features/exchange/offers/offers_screen.dart';
import '../features/exchange/order/confirm_order_screen.dart';
import '../features/exchange/order/order_tracking_screen.dart';
import '../features/exchange/order/receipt_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/notifications_screen.dart';
import '../features/marketplace/marketplace_detail_screen.dart';
import '../features/marketplace/marketplace_screen.dart';
import '../features/profile/handlers_screen.dart';
import '../features/profile/profile_screen.dart';

const Set<String> _guardedAssessFlowSteps = {
  'scan',
  'assessing',
  'diagnosis',
  'verdict',
  'report',
  'offers',
  'order',
};

/// Redirect guard for browser Back / deep links into completed or ordered flows.
/// Never redirects away from `/home` or `/orders/:id` (unless acknowledged),
/// preventing redirect loops and preserving refresh on valid in-progress routes.
String? resolveAppRedirect(
  String path, {
  required OrderProvider orderProvider,
  required AssessmentProvider assessmentProvider,
}) {
  final segments = Uri.parse(path).pathSegments;
  if (segments.isEmpty) return null;

  if (segments[0] == 'orders' && segments.length >= 2) {
    final orderId = segments[1];
    if (orderProvider.isAcknowledged(orderId)) {
      return '/home';
    }
    return null;
  }

  if (segments[0] == 'assess' && segments.length >= 3) {
    final assessmentId = segments[1];
    final step = segments[2];
    final assessment = assessmentProvider.byId(assessmentId);

    if (step == 'offers' ||
        (step == 'order' && segments.length >= 4 && segments[3] == 'confirm')) {
      final existingOrder = orderProvider.confirmedOrderFor(assessmentId);
      if (existingOrder != null) {
        if (orderProvider.isAcknowledged(existingOrder.id) ||
            (assessment?.isClosedOrRecovered ?? false)) {
          return '/home';
        }
        return '/orders/${existingOrder.id}';
      }
    }

    if (_guardedAssessFlowSteps.contains(step) &&
        assessment != null &&
        assessment.isClosedOrRecovered) {
      return '/home';
    }
  }

  return null;
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) => resolveAppRedirect(
    state.uri.path,
    orderProvider: context.read<OrderProvider>(),
    assessmentProvider: context.read<AssessmentProvider>(),
  ),
  routes: [
    if (kDebugMode)
      GoRoute(
        path: '/dev/components',
        builder: (context, state) => const ComponentsGalleryScreen(),
      ),
    GoRoute(
      path: '/assess/new',
      builder: (context, state) {
        final typeParam = state.uri.queryParameters['type'];
        DeviceType? initialType;
        if (typeParam != null) {
          for (final t in DeviceType.values) {
            if (t.name == typeParam) {
              initialType = t;
              break;
            }
          }
        }
        return NewAssessmentScreen(initialType: initialType);
      },
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/assessments/:id',
      builder: (context, state) => AssessmentDetailScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/profile/handlers',
      builder: (context, state) => const HandlersScreen(),
    ),
    GoRoute(
      path: '/marketplace/:id',
      builder: (context, state) => MarketplaceDetailScreen(
        caseId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/assess/:id/questions/a',
      builder: (context, state) => QuestionnaireScreen(
        assessmentId: state.pathParameters['id']!,
        section: QuestionSection.a,
      ),
    ),
    GoRoute(
      path: '/assess/:id/questions/b',
      builder: (context, state) => QuestionnaireScreen(
        assessmentId: state.pathParameters['id']!,
        section: QuestionSection.b,
      ),
    ),
    GoRoute(
      path: '/assess/:id/scan',
      builder: (context, state) => ScanScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/assess/:id/assessing',
      builder: (context, state) => AssessingScreen(
        assessmentId: state.pathParameters['id']!,
        isRefresh: state.uri.queryParameters['refresh'] == '1',
      ),
    ),
    GoRoute(
      path: '/assess/:id/diagnosis',
      builder: (context, state) => DiagnosisScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/assess/:id/verdict',
      builder: (context, state) => VerdictScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/assess/:id/report',
      builder: (context, state) => ReportScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/assess/:id/offers',
      builder: (context, state) => OffersScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/assess/:id/order/confirm',
      builder: (context, state) => ConfirmOrderScreen(
        assessmentId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/orders/:id',
      builder: (context, state) => OrderTrackingScreen(
        orderId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/orders/:id/receipt',
      builder: (context, state) => ReceiptScreen(
        orderId: state.pathParameters['id']!,
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/assessments',
              builder: (context, state) => const AssessmentsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/marketplace',
              builder: (context, state) => const MarketplaceScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: palette.line, width: 0.5)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onSelectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Symbols.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Symbols.confirmation_number),
              label: 'Assessments',
            ),
            NavigationDestination(
              icon: Icon(Symbols.storefront),
              label: 'Marketplace',
            ),
            NavigationDestination(
              icon: Icon(Symbols.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
