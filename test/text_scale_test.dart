import 'package:flutter/material.dart';
import 'package:flutter_number_flow/flutter_number_flow.dart';
import 'package:flutter_test/flutter_test.dart';

// Regression coverage for
// https://github.com/Piyushhhhh/number-flow-flutter/issues/4

const _fittedKey = Key('fitted');

Widget _scaledFlowApp({required double scale, required num value}) =>
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Center(
              child: FittedBox(
                key: _fittedKey,
                fit: BoxFit.scaleDown,
                child: NumberFlow(
                  value: value,
                  textStyle: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                  format: const NumberFlowFormat(
                    minimumFractionDigits: 2,
                    maximumFractionDigits: 2,
                  ),
                  enableMask: false,
                  duration: const Duration(milliseconds: 400),
                ),
              ),
            ),
          ),
        ),
      ),
    );

/// Sizes of the [FittedBox] before, during and after a transition.
Future<List<Size>> _measureTransition(
  WidgetTester tester,
  double scale,
) async {
  await tester.pumpWidget(_scaledFlowApp(scale: scale, value: 3638.43));
  final before = tester.getSize(find.byKey(_fittedKey));

  await tester.pumpWidget(_scaledFlowApp(scale: scale, value: 3638.29));
  await tester.pump(const Duration(milliseconds: 150));
  final during = tester.getSize(find.byKey(_fittedKey));

  await tester.pumpAndSettle();
  final after = tester.getSize(find.byKey(_fittedKey));

  return [before, during, after];
}

void main() {
  testWidgets('height stays stable during transitions at any text scale',
      (tester) async {
    for (final scale in [0.8, 1.0, 1.3]) {
      final sizes = await _measureTransition(tester, scale);
      final heights = sizes.map((size) => size.height).toList();

      expect(
        heights,
        everyElement(heights.first),
        reason: 'height changed during transition at scale $scale: $heights',
      );
    }
  });

  testWidgets('width follows the text scale', (tester) async {
    final widths = <double, double>{};
    for (final scale in [0.8, 1.0, 1.3]) {
      final sizes = await _measureTransition(tester, scale);
      widths[scale] = sizes.first.width;
    }

    expect(widths[0.8], lessThan(widths[1.0]!));
    expect(widths[1.3], greaterThan(widths[1.0]!));
  });
}
