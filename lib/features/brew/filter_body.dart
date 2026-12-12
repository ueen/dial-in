import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/saved_recipe.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor_sheet.dart';
import 'package:dial_in/features/brew/widgets/recipe_share_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Filter in Brew (CLAUDE.md §6.2, round 11). Without a recipe it lists
/// them: the most used on top, then "Add recipe", then the rest by brewer.
/// A picked recipe shows its coffee and water, the preparation and the
/// staircase; the selector goes back to the list. Brew starts the guide.
class FilterBody extends ConsumerWidget {
  const FilterBody({required this.bean, super.key});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipe = ref.watch(filterControllerProvider(bean?.id)).recipe;
    // Picking a recipe slides it up under the selector; the list just
    // fades back in. Only the new child is shown, nothing crosses over.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (child.key != _pickedKey) return fade;
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(animation),
          child: fade,
        );
      },
      child: recipe == null
          ? _RecipeList(key: _listKey, bean: bean)
          : _Picked(key: _pickedKey, bean: bean, recipe: recipe),
    );
  }

  static const ValueKey<String> _listKey = ValueKey('list');
  static const ValueKey<String> _pickedKey = ValueKey('picked');
}

/// How many of the most used recipes go on top.
const _topCount = 5;

class _RecipeList extends ConsumerWidget {
  const _RecipeList({required this.bean, super.key});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final saved = ref.watch(savedRecipesProvider).value ?? const [];
    final top = saved.where((s) => s.uses > 0).take(_topCount).toList();
    final rest = saved.where((s) => !top.contains(s)).toList();
    final groups = <String, List<SavedRecipe>>{};
    for (final s in rest) {
      (groups[s.recipe.method] ??= []).add(s);
    }
    final methods = groups.keys.toList()
      ..sort((a, b) {
        final o = BrewMethods.order(a).compareTo(BrewMethods.order(b));
        return o != 0
            ? o
            : BrewMethods.label(a).toLowerCase().compareTo(
                BrewMethods.label(b).toLowerCase(),
              );
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (top.isNotEmpty) ...[
          Text(l10n.filterMostUsed, style: text.titleMedium),
          for (final s in top) ...[
            const SizedBox(height: 10),
            _RecipeRow(bean: bean, saved: s),
          ],
          const SizedBox(height: 14),
        ],
        ChunkyButton(
          label: l10n.filterAddRecipe,
          color: DialInColors.latte,
          expand: true,
          leading: const Icon(Icons.add_rounded),
          onPressed: () => unawaited(showRecipeEditor(context, bean: bean)),
        ),
        // Every brew method in one card, one fold each.
        if (methods.isNotEmpty) ...[
          const SizedBox(height: 10),
          ChunkyCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: Column(
                  children: [
                    for (final (i, m) in methods.indexed) ...[
                      if (i > 0)
                        const Divider(
                          height: 2,
                          thickness: 1.5,
                          indent: 14,
                          endIndent: 14,
                          color: DialInColors.ink,
                        ),
                      ExpansionTile(
                        key: PageStorageKey('filter-method-$m'),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          10,
                          0,
                          10,
                          10,
                        ),
                        title: Text(
                          BrewMethods.label(m),
                          style: text.titleMedium,
                        ),
                        subtitle: Text(
                          '${groups[m]!.length}',
                          style: text.bodySmall,
                        ),
                        children: [
                          for (final s in groups[m]!) ...[
                            _RecipeRow(bean: bean, saved: s, dense: true),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One recipe in the list: tap to brew it; edit, share or delete it from
/// its menu.
class _RecipeRow extends ConsumerWidget {
  const _RecipeRow({
    required this.bean,
    required this.saved,
    this.dense = false,
  });

  final Bean? bean;
  final SavedRecipe saved;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final r = saved.recipe;
    return PickerRow(
      leading: RecipeBadge(size: dense ? 30 : 34),
      title: r.title,
      subtitle: dense
          ? l10n.filterRecipeSummary(r)
          : '${BrewMethods.label(r.method)} · ${l10n.filterRecipeSummary(r)}',
      onTap: () =>
          ref.read(filterControllerProvider(bean?.id).notifier).select(saved),
      trailing: _SavedMenu(
        onEdit: () =>
            unawaited(showRecipeEditor(context, saved: saved, bean: bean)),
        onShare: () => unawaited(showRecipeShare(context, r)),
        onDelete: () => unawaited(_delete(context, ref)),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    await ref.read(recipeRepositoryProvider).delete(saved.id);
    // A brew picked from it keeps the recipe, no longer linked to it.
    final provider = filterControllerProvider(bean?.id);
    final draft = ref.read(provider);
    if (draft.savedId == saved.id && draft.recipe != null) {
      ref.read(provider.notifier).use(draft.recipe!);
    }
  }
}

/// The picked recipe as one card (the design canvas's "Brew filter · new
/// design"): a blue header with the name and total time (tap it to go back
/// to the list), coffee and water (optionally chained) and the temperature
/// in value boxes, the preparation under a dashed line; the staircase
/// below.
class _Picked extends ConsumerWidget {
  const _Picked({required this.bean, required this.recipe, super.key});

  final Bean? bean;
  final FilterRecipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final provider = filterControllerProvider(bean?.id);
    final draft = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final r = recipe;
    // A brew in progress keeps its recipe until it is reset or saved.
    final idle = draft.timer.isIdle;
    // The library recipe it came from, when the bean has its own amounts.
    final original = ref
        .watch(savedRecipesProvider)
        .value
        ?.where((s) => s.id == draft.savedId)
        .firstOrNull;
    final custom =
        idle &&
        original != null &&
        (original.recipe.doseDg != r.doseDg ||
            original.recipe.waterG != r.waterG);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final headHeight = _Head.heightFor(context, r, c.maxWidth);
            return ChunkySurface(
              color: DialInColors.paper,
              radius: 16,
              shadowOffset: const Offset(5, 5),
              head: (headHeight, DialInColors.water),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Head(
                    recipe: r,
                    height: headHeight,
                    onPressed: idle ? controller.clear : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (idle)
                          Row(
                            children: [
                              Expanded(
                                child: RecipeValue(
                                  key: const Key('filter-coffee'),
                                  label: l10n.filterCoffeeGrams,
                                  format: l10n.tenths,
                                  value: r.doseDg,
                                  step: 10,
                                  min: FilterRecipe.minDoseDg,
                                  max: FilterRecipe.maxDoseDg,
                                  onChanged: controller.setDose,
                                ),
                              ),
                              ChainLinkButton(
                                key: const Key('filter-link'),
                                active: draft.linked,
                                label: l10n.filterLink,
                                onPressed: controller.toggleLink,
                              ),
                              Expanded(
                                child: RecipeValue(
                                  key: const Key('filter-water'),
                                  label: l10n.filterWaterGrams,
                                  format: (v) => '$v',
                                  value: r.waterG,
                                  step: 10,
                                  min: FilterRecipe.minWaterG,
                                  max: FilterRecipe.maxWaterG,
                                  parse: wholeFrom,
                                  onChanged: controller.setWater,
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            l10n.filterInProgress,
                            style: text.titleSmall,
                            textAlign: TextAlign.center,
                          ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: custom
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Center(
                                    child: _CustomChip(
                                      original: original.recipe,
                                      onPressed: () =>
                                          controller.resetAmounts(original),
                                    ),
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        if (r.prep.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: _DashedLine(),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              r.fill(r.prep),
                              style: text.bodyMedium?.copyWith(
                                fontSize: 13,
                                height: 1.4,
                                color: DialInColors.espresso,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        ChunkyCard(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          child: PourStaircase(recipe: r),
        ),
      ],
    );
  }
}

/// The recipe card's header: the name (up to two lines) with the
/// temperature under it, the total time, and (when the recipe can be let
/// go) the way back to the list.
class _Head extends StatelessWidget {
  const _Head({required this.recipe, required this.height, this.onPressed});

  final FilterRecipe recipe;
  final double height;
  final VoidCallback? onPressed;

  static const _titleStyle = TextStyle(
    fontFamily: DialInFonts.display,
    fontWeight: FontWeight.w800,
    fontSize: 21,
    height: 1.1,
    color: DialInColors.ink,
  );

  static const _pad = EdgeInsets.fromLTRB(16, 10, 10, 10);

  /// Room for the time and the chevron beside the name.
  static const _side = 78.0;

  /// The header's height for a card [width] wide: one or two lines of
  /// name plus the detail line.
  static double heightFor(BuildContext context, FilterRecipe r, double width) {
    final name = TextPainter(
      text: TextSpan(text: r.title, style: _titleStyle),
      maxLines: 2,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: math.max(40, width - _pad.horizontal - _side));
    final detail = MediaQuery.textScalerOf(context).scale(16);
    return _pad.vertical + name.height + 2 + detail;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: onPressed != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: _pad,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        recipe.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _titleStyle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${recipe.tempC} °C',
                        maxLines: 1,
                        style: text.bodySmall?.copyWith(
                          height: 1.2,
                          color: DialInColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  clockText(Duration(seconds: recipe.totalSeconds)),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: DialInColors.espresso,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: onPressed != null
                      ? DialInColors.ink
                      : Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's dashed rule between the values and the preparation.
class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 2,
    width: double.infinity,
    child: CustomPaint(painter: _DashPainter()),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE1CFAE)
      ..strokeWidth = size.height;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 6, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Brew's bottom for filter: starts the guide full screen, or goes back to
/// a brew that is still running. Nothing until a recipe is picked.
class FilterBrewButton extends ConsumerWidget {
  const FilterBrewButton({required this.bean, super.key});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = filterControllerProvider(bean?.id);
    final draft = ref.watch(provider);
    if (draft.recipe == null) return const SizedBox.shrink();
    final idle = draft.timer.isIdle;
    return ChunkyButton(
      label: idle ? l10n.filterBrew : l10n.filterBackToBrew,
      size: ChunkyButtonSize.large,
      expand: true,
      leading: const Icon(Icons.play_arrow_rounded),
      onPressed: () {
        if (idle) ref.read(provider.notifier).start();
        unawaited(context.push(Routes.filterGuide));
      },
    );
  }
}

enum _Action { edit, share, delete }

class _SavedMenu extends StatelessWidget {
  const _SavedMenu({
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PopupMenuItem<_Action> item(_Action a, IconData icon, String label) =>
        PopupMenuItem(
          value: a,
          child: Row(
            children: [Icon(icon), const SizedBox(width: 12), Text(label)],
          ),
        );
    return PopupMenuButton<_Action>(
      icon: const Icon(Icons.more_vert_rounded, color: DialInColors.ink),
      onSelected: (a) => switch (a) {
        _Action.edit => onEdit(),
        _Action.share => onShare(),
        _Action.delete => onDelete(),
      },
      itemBuilder: (context) => [
        item(_Action.edit, Icons.tune_rounded, l10n.filterEdit),
        item(_Action.share, Icons.ios_share_rounded, l10n.filterShare),
        item(_Action.delete, Icons.delete_outline_rounded, l10n.actionDelete),
      ],
    );
  }
}

/// A little water staircase in a disc: the filter recipe's icon.
class RecipeBadge extends StatelessWidget {
  const RecipeBadge({
    this.size = 40,
    this.color = DialInColors.water,
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _BadgePainter(color)),
  );
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    final r = s / 2 - 1.5;
    final ink = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawCircle(c, r, Paint()..color = DialInColors.cream);
    final u = s / 10;
    final stairs = Path()
      ..moveTo(2 * u, 7.5 * u)
      ..lineTo(3.5 * u, 7.5 * u)
      ..lineTo(4 * u, 5.5 * u)
      ..lineTo(5.5 * u, 5.5 * u)
      ..lineTo(6 * u, 3.2 * u)
      ..lineTo(8 * u, 3.2 * u);
    final water = Path.from(stairs)
      ..lineTo(8 * u, 7.5 * u)
      ..close();
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)))
      ..drawPath(water, Paint()..color = color)
      ..restore()
      ..drawPath(stairs, ink)
      ..drawLine(Offset(2 * u, 7.5 * u), Offset(8 * u, 7.5 * u), ink)
      ..drawCircle(c, r, ink);
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.color != color;
}

/// Shows that coffee and water are the bean's own, not the recipe's: a
/// dashed pill with the recipe's amounts; tapping it goes back to them.
class _CustomChip extends StatelessWidget {
  const _CustomChip({required this.original, required this.onPressed});

  final FilterRecipe original;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final coffee = l10n.tenths(original.doseDg);
    return Transform.rotate(
      angle: -2 * math.pi / 180,
      child: Pressable(
        key: const Key('filter-reset-amounts'),
        onPressed: onPressed,
        semanticLabel: l10n.filterResetAmounts(coffee, original.waterG),
        builder: (context, pressed) => ChunkySurface(
          color: DialInColors.cream,
          radius: double.infinity,
          shadowOffset: const Offset(3, 3),
          pressed: pressed,
          dashed: true,
          padding: const EdgeInsets.fromLTRB(12, 7, 16, 7),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.undo_rounded, size: 18),
                const SizedBox(width: 6),
                Text(
                  l10n.filterCustom,
                  style: const TextStyle(
                    fontFamily: DialInFonts.display,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: DialInColors.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$coffee g · ${original.waterG} g',
                  style: text.labelMedium?.copyWith(
                    color: DialInColors.espresso,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
