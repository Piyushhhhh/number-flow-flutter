import 'package:flutter/material.dart';
import 'package:flutter_number_flow/flutter_number_flow.dart';

import '../core/metrics_cache.dart';

/// Animated presenter for an individual formatted-number glyph.
class GlyphStack extends StatelessWidget {
  const GlyphStack({
    super.key,
    required this.oldGlyph,
    required this.newGlyph,
    required this.textStyle,
    required this.animation,
    required this.animationStyle,
  });

  /// Previous glyph (null if this glyph is being inserted).
  final String? oldGlyph;

  /// Current glyph (null if this glyph is being removed).
  final String? newGlyph;

  /// Text style to apply to the glyph.
  final TextStyle textStyle;

  /// Animation driving the transition.
  final Animation<double> animation;

  /// Style of animation to use.
  final NumberFlowAnimation animationStyle;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => _buildAnimatedGlyph(textScaler),
    );
  }

  Widget _buildAnimatedGlyph(TextScaler textScaler) {
    final oldValue = oldGlyph;
    final newValue = newGlyph;
    final progress = animation.value.clamp(0.0, 1.0).toDouble();

    if (oldValue == newValue) {
      return _buildStaticGlyph(newValue ?? '', textScaler);
    }
    if (oldValue == null) {
      return _buildInsertion(newValue!, progress, textScaler);
    }
    if (newValue == null) {
      return _buildDeletion(oldValue, progress, textScaler);
    }

    return _buildReplacement(oldValue, newValue, progress, textScaler);
  }

  Widget _buildStaticGlyph(String glyph, TextScaler textScaler) => SizedBox(
        width: _getGlyphWidth(glyph, textScaler),
        child: Align(
          alignment: Alignment.center,
          child: Text(glyph, style: textStyle, textScaler: textScaler),
        ),
      );

  Widget _buildInsertion(
    String glyph,
    double progress,
    TextScaler textScaler,
  ) {
    final height = _getGlyphHeight(glyph, textScaler);
    final offset = animationStyle == NumberFlowAnimation.slide
        ? Offset(0, height * (1 - progress))
        : Offset.zero;

    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: offset,
            child: Text(glyph, style: textStyle, textScaler: textScaler),
          ),
        ),
      ),
    );
  }

  Widget _buildDeletion(
    String glyph,
    double progress,
    TextScaler textScaler,
  ) {
    final remaining = 1 - progress;
    final height = _getGlyphHeight(glyph, textScaler);
    final offset = animationStyle == NumberFlowAnimation.slide
        ? Offset(0, -height * progress)
        : Offset.zero;

    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: remaining,
        child: Opacity(
          opacity: remaining,
          child: Transform.translate(
            offset: offset,
            child: Text(glyph, style: textStyle, textScaler: textScaler),
          ),
        ),
      ),
    );
  }

  Widget _buildReplacement(
    String oldValue,
    String newValue,
    double progress,
    TextScaler textScaler,
  ) {
    final oldSize = _getGlyphSize(oldValue, textScaler);
    final newSize = _getGlyphSize(newValue, textScaler);
    final width = oldSize.width + (newSize.width - oldSize.width) * progress;
    final height =
        oldSize.height > newSize.height ? oldSize.height : newSize.height;
    final slide = animationStyle == NumberFlowAnimation.slide;

    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: slide ? 1 : 1 - progress,
              child: Transform.translate(
                offset: slide ? Offset(0, -height * progress) : Offset.zero,
                child: Text(oldValue, style: textStyle, textScaler: textScaler),
              ),
            ),
            Opacity(
              opacity: slide ? 1 : progress,
              child: Transform.translate(
                offset:
                    slide ? Offset(0, height * (1 - progress)) : Offset.zero,
                child: Text(newValue, style: textStyle, textScaler: textScaler),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Size _getGlyphSize(String glyph, TextScaler textScaler) => TextMetricsCache()
      .getMetrics(glyph, textStyle, textScaler: textScaler)
      .size;

  double _getGlyphWidth(String glyph, TextScaler textScaler) =>
      _getGlyphSize(glyph, textScaler).width;

  double _getGlyphHeight(String glyph, TextScaler textScaler) =>
      _getGlyphSize(glyph, textScaler).height;
}
