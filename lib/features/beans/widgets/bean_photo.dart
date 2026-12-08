import 'dart:typed_data';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/theme/roast_colors.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A bean's square picture: its label photo, or a flat bean in the roast
/// colour without one. Fills the space it is given.
class BeanImage extends StatelessWidget {
  const BeanImage({required this.roast, this.photo, super.key});

  final RoastLevel roast;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo != null) {
      return Image.memory(
        photo,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
    }
    return ColoredBox(
      color: Color.lerp(DialInColors.cream, roast.color, 0.18)!,
      child: Center(
        child: FractionallySizedBox(
          heightFactor: 0.5,
          child: AspectRatio(
            aspectRatio: 0.8,
            child: CustomPaint(
              painter: BeanPainter(
                color: roast.color,
                ink: DialInTokens.of(context).ink,
                depth: SurfaceDepth.flat,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded square with an ink outline for a [BeanImage]. The picture
/// fills the whole square and the outline is painted on top, so no corner
/// or seam of it shows past the border.
class BeanFrame extends StatelessWidget {
  const BeanFrame({required this.child, this.radius = 8, super.key});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(color: DialInTokens.of(context).ink, width: 2),
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: SizedBox.expand(child: child),
      ),
    );
  }
}

/// [BeanImage] for a saved bean, loading its photo on demand.
class BeanPhoto extends ConsumerWidget {
  const BeanPhoto({required this.bean, super.key});

  final Bean bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = bean.hasPhoto
        ? ref.watch(beanPhotoProvider(bean.id)).value
        : null;
    return BeanImage(roast: bean.roastLevel, photo: photo);
  }
}

/// "Ideal · 12 days": how fresh the beans are, as a small tilted pill.
class FreshnessChip extends StatelessWidget {
  const FreshnessChip({required this.age, this.short = true, super.key});

  final BeanAge age;

  /// "12 days" instead of "12 days since roast".
  final bool short;

  static Color colorOf(Freshness f) => switch (f) {
    Freshness.resting => DialInColors.latte,
    Freshness.ideal => DialInColors.cream,
    Freshness.fading => DialInColors.metalMid,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = switch (age.freshness) {
      Freshness.resting => l10n.freshnessResting,
      Freshness.ideal => l10n.freshnessIdeal,
      Freshness.fading => l10n.freshnessFading,
    };
    final days = short ? l10n.beanAgeShort(age.days) : l10n.beanAge(age.days);
    return Transform.rotate(
      angle: -0.03,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorOf(age.freshness),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: DialInColors.ink, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Text(
            '$name · $days',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
