import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/avatar_style.dart';
import 'package:homeverse/game.dart';

void main() {
  test('locked outfit cannot replace saved outfit; unlocks follow levels', () {
    final g = GameState();
    expect(wearAvatarStyle(g, 'Rose'), isFalse);
    expect(g.avatarOutfit, 'Blue');
    expect(wearAvatarStyle(g, 'unknown'), isFalse);
    g.xp = 700;
    expect(wearAvatarStyle(g, 'Rose'), isTrue);
    expect(wearAvatarStyle(g, 'Violet'), isFalse);
    final restored = GameState.fromJson(jsonDecode(jsonEncode(g.toJson())));
    expect(restored.avatarOutfit, 'Rose');
    expect(avatarStyle(restored.avatarOutfit).unlocked(restored), isTrue);
    restored.xp = 2400;
    expect(wearAvatarStyle(restored, 'Teal'), isTrue);
    expect(restored.coins, g.coins);
  });

  test('preserve previously equipped outfits on older saves', () {
    final g = GameState(avatarOutfit: 'Green');
    expect(avatarStyle('Green').unlocked(g), isTrue);
    expect(wearAvatarStyle(g, 'Green'), isTrue);
    expect(avatarStyle('unrecognized').id, 'Blue');
  });

  test('fabric hue changes while warm skin and transparent pixels stay intact', () {
    const blue = Color(0xff325a9e);
    const skin = Color(0xffefb185);
    const hair = Color(0xff49352c);
    const neutral = Color(0xffdddddd);
    final rose = recolorAvatarPixel(blue, 342);
    expect(rose, isNot(blue));
    expect(rose.r, greaterThan(rose.b));
    for (final original in [skin, hair, neutral, Colors.transparent]) {
      expect(recolorAvatarPixel(original, 342), original);
    }
    final alpha = recolorAvatarPixel(const Color(0x80325a9e), 178);
    expect(alpha.a, closeTo(128 / 255, .001));
  });
}
