import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/beans_screen.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/grind/grind_screen.dart';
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

  static String workflow(Workflow w) => '/${w.name}';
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
        ),
        GoRoute(
          path: Workflow.brew.name,
          builder: (context, state) => const BrewScreen(),
        ),
        GoRoute(
          path: Workflow.taste.name,
          builder: (context, state) => const WorkflowScaffold(
            workflow: Workflow.taste,
            body: PlaceholderBody(workflow: Workflow.taste),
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
