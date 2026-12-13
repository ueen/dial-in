import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/features/beans/beans_screen.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/brew/filter_guide_screen.dart';
import 'package:dial_in/features/brew/widgets/recipe_import.dart';
import 'package:dial_in/features/grind/grind_screen.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/styles/style_lab_screen.dart';
import 'package:dial_in/features/taste/taste_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class Routes {
  static const home = '/';
  static const styles = '/styles';

  /// Beans, opened by Grind because no bean exists yet.
  static const beansForGrind = '/beans?need=grind';

  static String workflow(Workflow w) => '/${w.name}';

  /// The filter brew, full screen (opened from Brew).
  static const filterGuide = '/brew/guide';

  /// A shared filter recipe (CLAUDE.md §6.2).
  static String sharedRecipe(String payload) => '/r/$payload';
}

/// `dialin://r/<payload>` reaches the router as `/<payload>`: the link's
/// host is dropped on phones. A lone segment that decodes to a recipe is
/// sent to the shared-recipe screen; everything else stays where it is.
String? sharedRecipeRedirect(Uri uri) {
  final segments = uri.pathSegments;
  if (segments.length != 1) return null;
  final payload = segments.single;
  if (RecipeCodec.decode(payload) == null) return null;
  return Routes.sharedRecipe(payload);
}

@riverpod
GoRouter router(Ref ref) => GoRouter(
  redirect: (context, state) => sharedRecipeRedirect(state.uri),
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
          routes: [
            GoRoute(
              path: 'guide',
              pageBuilder: (context, state) => MaterialPage(
                fullscreenDialog: true,
                child: FilterGuideScreen(getReady: state.extra == true),
              ),
            ),
          ],
        ),
        GoRoute(
          path: Workflow.taste.name,
          builder: (context, state) => const TasteScreen(),
        ),
        GoRoute(
          path: 'r/:payload',
          builder: (context, state) =>
              SharedRecipeScreen(payload: state.pathParameters['payload']!),
        ),
        GoRoute(
          path: Routes.styles.substring(1),
          builder: (context, state) => const StyleLabScreen(),
        ),
      ],
    ),
  ],
);
