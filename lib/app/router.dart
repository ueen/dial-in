import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/beans_screen.dart';
import 'package:dial_in/features/grind/grind_screen.dart';
import 'package:dial_in/features/grind/grinder_setup_screen.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/styles/style_lab_screen.dart';
import 'package:dial_in/features/workflow/placeholder_body.dart';
import 'package:dial_in/features/workflow/workflow_scaffold.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class Routes {
  static const home = '/';
  static const styles = '/styles';

  /// Beans, opened by Grind because no bean exists yet.
  static const beansForGrind = '/beans?need=grind';
  static const newGrinder = '/grind/grinder/new';

  static String workflow(Workflow w) => '/${w.name}';
  static String editGrinder(int id) => '/grind/grinder/$id';
}

@riverpod
GoRouter router(Ref ref) => GoRouter(
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: Workflow.beans.name,
          builder: (context, state) => BeansScreen(
            needForGrind: state.uri.queryParameters['need'] == 'grind',
          ),
        ),
        GoRoute(
          path: Workflow.grind.name,
          builder: (context, state) => const GrindScreen(),
          routes: [
            GoRoute(
              path: 'grinder/new',
              builder: (context, state) => const GrinderSetupScreen(),
            ),
            GoRoute(
              path: 'grinder/:id',
              builder: (context, state) => GrinderSetupScreen(
                grinderId: int.tryParse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
        for (final w in [Workflow.brew, Workflow.taste])
          GoRoute(
            path: w.name,
            builder: (context, state) => WorkflowScaffold(
              workflow: w,
              body: PlaceholderBody(workflow: w),
            ),
          ),
        GoRoute(
          path: Routes.styles.substring(1),
          builder: (context, state) => const StyleLabScreen(),
        ),
      ],
    ),
  ],
);
