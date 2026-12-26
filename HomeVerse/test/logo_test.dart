import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/theme.dart';

void main() {
  testWidgets('header keeps the cottage square at narrow widths',
      (tester) async {
    for (final width in [62.0, 145.0, 240.0]) {
      await tester.pumpWidget(MaterialApp(
          home: Center(
              child: SizedBox(
                  width: width, child: const Logo(size: 22, bright: true)))));
      final mark = tester.getSize(find.byType(Image));
      expect(mark.width, mark.height);
      expect(mark.width, greaterThan(32));
      expect(find.text('HomeVerse', findRichText: true),
          width < 100 ? findsNothing : findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
