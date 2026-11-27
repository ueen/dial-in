import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/style_settings.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/theme/roast_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Widget gallery for the owner's style review. The depth switch at the top
/// restyles the whole app.
class StyleLabScreen extends ConsumerWidget {
  const StyleLabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final depth = ref.watch(surfaceDepthSettingProvider);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.home)),
        title: Text(l10n.stylesTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Text(l10n.stylesIntro),
              const SizedBox(height: 12),
              PillToggle<SurfaceDepth>(
                selectedColor: DialInColors.yellow,
                options: [
                  PillOption(SurfaceDepth.flat, l10n.depthFlat),
                  PillOption(SurfaceDepth.satin, l10n.depthSatin),
                  PillOption(SurfaceDepth.glossy, l10n.depthGlossy),
                  PillOption(SurfaceDepth.rich, l10n.depthRich),
                ],
                selected: depth,
                onChanged: ref
                    .read(surfaceDepthSettingProvider.notifier)
                    .select,
              ),
              const StyleLabBody(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The gallery content, separate from the screen so golden tests can render
/// it at each depth.
class StyleLabBody extends StatefulWidget {
  const StyleLabBody({super.key});

  @override
  State<StyleLabBody> createState() => _StyleLabBodyState();
}

class _StyleLabBodyState extends State<StyleLabBody> {
  String _method = 'espresso';
  RoastLevel _roast = RoastLevel.medium;
  int _clicks = 9;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(l10n.stylesButtons),
        ChunkyButton.next(
          label: l10n.nextTo(l10n.workflowGrind),
          onPressed: () {},
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ChunkyButton(label: l10n.sampleButton, onPressed: () {}),
            ChunkyButton(
              label: l10n.sampleSecondary,
              color: DialInColors.lime,
              onPressed: () {},
            ),
            ChunkyButton(label: l10n.sampleDisabled, onPressed: null),
          ],
        ),
        _Section(l10n.stylesPills),
        PillToggle<String>(
          options: [
            PillOption('espresso', l10n.methodEspresso),
            PillOption('filter', l10n.methodFilter),
          ],
          selected: _method,
          onChanged: (v) => setState(() => _method = v),
        ),
        _Section(l10n.stylesCards),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ChunkyCard(
                color: DialInColors.lime,
                onTap: () {},
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.sampleCardTitle, style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text(l10n.sampleCardBody, style: text.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChunkyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('16 → 32 g', style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text('1 : 2.0 · 25–35 s', style: text.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ),
        _Section(l10n.stylesDial),
        Text(
          '${_clicks ~/ 4}.${_clicks % 4}',
          style: text.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: 280,
            child: Dial(
              value: _clicks,
              clicksPerTurn: 40,
              clicksPerLabel: 4,
              labelFor: (i) => '$i',
              minValue: 0,
              maxValue: 39,
              ghostValue: 10,
              semanticLabel: l10n.dialSemantics,
              onChanged: (v) => setState(() => _clicks = v),
            ),
          ),
        ),
        _Section(l10n.stylesRoast),
        RoastSpectrum(
          selected: _roast,
          onChanged: (r) => setState(() => _roast = r),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.roastName(_roast),
          style: text.titleMedium,
          textAlign: TextAlign.center,
        ),
        _Section(l10n.stylesIcons),
        const Wrap(
          spacing: 20,
          runSpacing: 12,
          children: [
            ComicIcon(ComicIconKind.bean),
            ComicIcon(ComicIconKind.dial),
            ComicIcon(ComicIconKind.cup),
            ComicIcon(ComicIconKind.tasteGrid),
          ],
        ),
        _Section(l10n.stylesType),
        Text(l10n.typeDisplay, style: text.displayMedium),
        const SizedBox(height: 6),
        Text(l10n.typeBody, style: text.bodyLarge),
        _Section(l10n.stylesPalette),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Swatch(DialInColors.cream, 'cream'),
            _Swatch(DialInColors.ink, 'ink'),
            _Swatch(DialInColors.yellow, 'yellow'),
            _Swatch(DialInColors.lime, 'lime'),
            _Swatch(DialInColors.orange, 'orange'),
            _Swatch(DialInColors.latte, 'latte'),
            _Swatch(DialInColors.caramel, 'caramel'),
            _Swatch(DialInColors.roast, 'roast'),
            _Swatch(DialInColors.espresso, 'espresso'),
            _Swatch(DialInColors.bitter, 'bitter'),
          ],
        ),
      ],
    );
  }
}

/// The seven glossy beans, extremely light → extremely dark. A first look at
/// the Phase 3 picker.
class RoastSpectrum extends StatelessWidget {
  const RoastSpectrum({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final RoastLevel selected;
  final ValueChanged<RoastLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = DialInTokens.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        for (final r in RoastLevel.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: r == selected,
              label: l10n.roastName(r),
              child: GestureDetector(
                onTap: () => onChanged(r),
                child: AnimatedScale(
                  scale: r == selected ? 1.25 : 0.9,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  child: AspectRatio(
                    aspectRatio: 0.8,
                    child: CustomPaint(
                      painter: BeanPainter(
                        color: r.color,
                        ink: tokens.ink,
                        depth: tokens.depth,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        letterSpacing: 1.4,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, this.name);

  final Color color;
  final String name;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: DialInColors.ink, width: 2),
        ),
      ),
      const SizedBox(height: 4),
      Text(name, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}
