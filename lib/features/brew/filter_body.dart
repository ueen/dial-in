import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/core/widgets/spin_value.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Transform.rotate(
          angle: -0.6 * math.pi / 180,
          child: ChunkySurface(
            color: DialInColors.paper,
            radius: 16,
            shadowOffset: const Offset(5, 5),
            head: (_headHeight, DialInColors.water),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(
                  recipe: r,
                  onPressed: idle ? controller.clear : null,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (idle)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: _ValueBox(
                                key: const Key('filter-coffee'),
                                label: l10n.filterCoffee,
                                unit: 'g',
                                child: SpinValue(
                                  value: r.doseDg,
                                  format: l10n.tenths,
                                  parse: RecipeValue.tenthsFrom,
                                  label: l10n.filterCoffeeGrams,
                                  step: 10,
                                  min: FilterRecipe.minDoseDg,
                                  max: FilterRecipe.maxDoseDg,
                                  style: _valueStyle,
                                  buttons: false,
                                  onChanged: controller.setDose,
                                ),
                              ),
                            ),
                            ChainLinkButton(
                              key: const Key('filter-link'),
                              active: draft.linked,
                              label: l10n.filterLink,
                              onPressed: controller.toggleLink,
                            ),
                            Expanded(
                              child: _ValueBox(
                                key: const Key('filter-water'),
                                label: l10n.filterWater,
                                unit: 'g',
                                child: SpinValue(
                                  value: r.waterG,
                                  format: (v) => '$v',
                                  parse: wholeFrom,
                                  label: l10n.filterWaterGrams,
                                  step: 10,
                                  min: FilterRecipe.minWaterG,
                                  max: FilterRecipe.maxWaterG,
                                  style: _valueStyle,
                                  buttons: false,
                                  onChanged: controller.setWater,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 62,
                              child: _ValueBox(
                                label: l10n.filterTemp,
                                unit: '°',
                                child: Text(
                                  '${r.tempC}',
                                  style: _valueStyle,
                                  semanticsLabel: '${r.tempC} °C',
                                ),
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
                      if (r.prep.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const _DashedLine(),
                        const SizedBox(height: 10),
                        Text(
                          r.fill(r.prep),
                          style: text.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.4,
                            color: DialInColors.espresso,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ChunkyCard(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          child: PourStaircase(recipe: r),
        ),
      ],
    );
  }

  static const _headHeight = 46.0;

  static const _valueStyle = TextStyle(
    fontFamily: DialInFonts.display,
    fontWeight: FontWeight.w800,
    fontSize: 26,
    height: 1,
    color: DialInColors.ink,
  );
}

/// The recipe card's header: the name, the total time, and (when the
/// recipe can be let go) the way back to the list.
class _Head extends StatelessWidget {
  const _Head({required this.recipe, this.onPressed});

  final FilterRecipe recipe;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onPressed != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        height: _Picked._headHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 10, 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  recipe.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: DialInFonts.display,
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                    color: DialInColors.ink,
                  ),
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
              if (onPressed != null)
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: DialInColors.ink,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A labelled value in a sunken box: `COFFEE` over `15 g`.
class _ValueBox extends StatelessWidget {
  const _ValueBox({
    required this.label,
    required this.unit,
    required this.child,
    super.key,
  });

  final String label;
  final String unit;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: DialInColors.caramel,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Container(
        height: 42,
        decoration: BoxDecoration(
          color: DialInColors.dialFace,
          border: Border.all(color: DialInColors.ink, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: child),
            const SizedBox(width: 3),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: ExcludeSemantics(
                child: Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: DialInColors.espresso,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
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
