import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/world.dart';

void main() {
  testWidgets('Approved character renders without missing assets',
      (tester) async {
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WorldAvatar(GameState(), size: 100))));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
