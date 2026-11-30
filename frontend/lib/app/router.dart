import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/models/question.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/flow_header.dart';
import '../features/assess/assessing/assessing_screen.dart';
import '../features/assess/diagnosis/diagnosis_screen.dart';
import '../features/assess/new_assessment/new_assessment_screen.dart';
import '../features/assess/questionnaire/questionnaire_screen.dart';
import '../features/assess/report/report_screen.dart';
import '../features/assess/scan/scan_screen.dart';
import '../features/assess/verdict/verdict_screen.dart';
import '../features/assessments/assessments_screen.dart';
import '../features/dev/components_gallery_screen.dart';
import '../features/home/home_screen.dart';
import '../features/marketplace/marketplace_screen.dart';
import '../features/profile/profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/dev/components',
      builder: (context, state) => const ComponentsGalleryScreen(),
    ),
    GoRoute(
      path: '/assess/new',
      builder: (context, state) => const NewAssessmentScreen(),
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
      path: '/assess/:id/published',
      builder: (context, state) => _PublishedPlaceholderScreen(
        assessmentId: state.pathParameters['id']!,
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

class _PublishedPlaceholderScreen extends StatelessWidget {
  const _PublishedPlaceholderScreen({required this.assessmentId});

  final String assessmentId;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Column(
        children: [
          FlowHeader(
            title: 'Offers',
            currentStep: 7,
            totalSteps: 7,
            onBack: () => context.go('/assess/$assessmentId/report'),
            onClose: () => context.go('/home'),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(Space.screenMargin),
                child: Text(
                  'Offers: coming in Phase 6',
                  style: textTheme.titleMedium?.copyWith(color: palette.muted),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
