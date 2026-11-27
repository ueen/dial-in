import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/styles/style_lab_screen.dart';
import 'package:dial_in/features/workflow/workflow_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class Routes {
  static const home = '/';
  static const styles = '/styles';

  static String workflow(Workflow w) => '/${w.name}';
}

@riverpod
GoRouter router(Ref ref) => GoRouter(
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const HomeScreen(),
      routes: [
        for (final w in Workflow.values)
          GoRoute(
            path: w.name,
            builder: (context, state) => WorkflowScreen(workflow: w),
          ),
        GoRoute(
          path: Routes.styles.substring(1),
          builder: (context, state) => const StyleLabScreen(),
        ),
      ],
    ),
  ],
);
