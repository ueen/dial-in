import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A big number that is changed in place: + above and − below it.
///
/// On phones it is a spinner: brown arrows above and below, and a swipe up
/// or down on the number rolls it a step at a time. On the web the arrows
/// are chunky + / − buttons. Either way a tap on the number edits it
/// inline. Holding an arrow repeats.
///
/// Steps move onto the next multiple of [step] (16.3 → 16.5, not 16.8);
/// typing allows any value between [min] and [max].
class SpinValue extends StatefulWidget {
  const SpinValue({
    required this.value,
    required this.format,
    required this.parse,
    required this.onChanged,
    required this.label,
    this.editText,
    this.step = 1,
    this.min = 0,
    this.max = 1 << 30,
    this.style,
    this.color,
    this.spinner,
    this.buttons = true,
    super.key,
  });

  final int value;

  /// The number as shown, e.g. `16.5` or `1:2`.
  final String Function(int value) format;

  /// The number to start typing from, e.g. `16.5` for `1:2`'s `2`;
  /// defaults to [format].
  final String Function(int value)? editText;

  /// Typed text to a value; `null` when it is not a number.
  final int? Function(String text) parse;
  final ValueChanged<int> onChanged;

  /// For semantics, e.g. "In (g)".
  final String label;
  final int step;
  final int min;
  final int max;
  final TextStyle? style;

  /// The number's colour, e.g. brown for a calculated value.
  final Color? color;

  /// Arrows and swipes instead of buttons; defaults to every platform but
  /// the web.
  final bool? spinner;

  /// Without them only the number shows: tap to type, swipe to step (a
  /// value box, as on the picked filter recipe).
  final bool buttons;

  /// Pixels of swipe per step.
  static const swipeStep = 18.0;

  @override
  State<SpinValue> createState() => _SpinValueState();
}

class _SpinValueState extends State<SpinValue> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _editing = false;
  double _drag = 0;

  /// The way the last change went, so the number rolls that way.
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && _editing) _commit();
    });
  }

  @override
  void didUpdateWidget(SpinValue old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      _direction = widget.value > old.value ? 1 : -1;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _spinner => widget.spinner ?? !kIsWeb;

  /// Swipes step the value with the arrows and when there are no buttons.
  bool get _swipe => _spinner || !widget.buttons;

  void _by(int steps) {
    final step = widget.step;
    var v = widget.value;
    if (steps > 0) {
      v = (v ~/ step + 1) * step;
      if (widget.value < 0 && widget.value % step != 0) v -= step;
      v += (steps - 1) * step;
    } else {
      final r = v % step;
      v = (r == 0 ? v - step : v - r) + (steps + 1) * step;
    }
    v = v.clamp(widget.min, widget.max);
    if (v == widget.value) return;
    widget.onChanged(v);
  }

  void _edit() {
    _text
      ..text = (widget.editText ?? widget.format)(widget.value)
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
    setState(() => _editing = true);
    _focus.requestFocus();
  }

  void _commit() {
    final v = widget.parse(_text.text.trim().replaceAll(',', '.'));
    setState(() => _editing = false);
    if (v != null && v != widget.value) {
      widget.onChanged(v.clamp(widget.min, widget.max));
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = (widget.style ?? Theme.of(context).textTheme.headlineLarge)
        ?.copyWith(color: widget.color);
    final shown = widget.format(widget.value);
    final number = _editing
        ? TextField(
            controller: _text,
            focusNode: _focus,
            style: style,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,:]')),
            ],
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
            ),
            onSubmitted: (_) => _focus.unfocus(),
            onTapOutside: (_) => _focus.unfocus(),
          )
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _edit,
            onVerticalDragStart: _swipe ? (_) => _drag = 0 : null,
            onVerticalDragUpdate: _swipe ? _onDrag : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 140),
                  // A new closure each build, so the outgoing number rolls the
                  // way of the latest change.
                  // ignore: unnecessary_lambdas, a tear-off would compare equal.
                  transitionBuilder: (child, animation) =>
                      _roll(child, animation),
                  child: FittedBox(
                    key: ValueKey(shown),
                    fit: BoxFit.scaleDown,
                    child: Text(shown, style: style, maxLines: 1),
                  ),
                ),
              ),
            ),
          );
    final up = StepButton(
      icon: _spinner ? Icons.keyboard_arrow_up_rounded : Icons.add_rounded,
      label: '${widget.label} +',
      size: _spinner ? 30 : 34,
      bare: _spinner,
      color: _spinner ? DialInColors.roast : null,
      onStep: widget.value >= widget.max ? null : () => _by(1),
    );
    final down = StepButton(
      icon: _spinner ? Icons.keyboard_arrow_down_rounded : Icons.remove_rounded,
      label: '${widget.label} −',
      size: _spinner ? 30 : 34,
      bare: _spinner,
      color: _spinner ? DialInColors.roast : null,
      onStep: widget.value <= widget.min ? null : () => _by(-1),
    );
    return Semantics(
      label: widget.label,
      value: shown,
      increasedValue: widget.format(
        (widget.value + widget.step).clamp(widget.min, widget.max),
      ),
      decreasedValue: widget.format(
        (widget.value - widget.step).clamp(widget.min, widget.max),
      ),
      onIncrease: () => _by(1),
      onDecrease: () => _by(-1),
      child: !widget.buttons
          ? number
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                up,
                SizedBox(height: _spinner ? 0 : 6),
                number,
                SizedBox(height: _spinner ? 0 : 6),
                down,
              ],
            ),
    );
  }

  /// A swipe up adds, a swipe down takes away, one step per
  /// [SpinValue.swipeStep] pixels.
  void _onDrag(DragUpdateDetails d) {
    _drag -= d.delta.dy;
    final steps = (_drag / SpinValue.swipeStep).truncate();
    if (steps == 0) return;
    _drag -= steps * SpinValue.swipeStep;
    _by(steps);
  }

  /// The new number rolls in from below when it went up, from above when
  /// it went down (like an odometer).
  Widget _roll(Widget child, Animation<double> animation) {
    final incoming = child.key == ValueKey(widget.format(widget.value));
    final from = incoming ? 0.6 * _direction : -0.6 * _direction;
    return SlideTransition(
      position: Tween(
        begin: Offset(0, from),
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(opacity: animation, child: child),
    );
  }
}
