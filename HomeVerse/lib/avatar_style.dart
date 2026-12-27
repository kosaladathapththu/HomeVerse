import 'package:flutter/material.dart';
import 'game.dart';

class AvatarStyle {
  final String id, title;
  final Color color;
  final int level;
  final double? hue;
  const AvatarStyle(this.id, this.title, this.color, this.level, {this.hue});

  bool unlocked(GameState g) => g.level >= level ||
      g.avatarOutfit == id || (id == 'Green' && g.earned(Treasure.outfit));
  String get requirement => level == 1 ? 'Starter outfit' : 'Reach level $level';
}

const avatarStyles = [
  AvatarStyle('Blue', 'Classic blue', Color(0xff325a9e), 1),
  AvatarStyle('Green', 'Homekeeper green', Color(0xff276342), 5, hue: 142),
  AvatarStyle('Rose', 'Sunset rose', Color(0xffa74262), 8, hue: 342),
  AvatarStyle('Violet', 'Evening violet', Color(0xff7451b3), 15, hue: 270),
  AvatarStyle('Teal', 'Ocean teal', Color(0xff218982), 25, hue: 178),
];

AvatarStyle avatarStyle(String id) =>
    avatarStyles.firstWhere((s) => s.id == id, orElse: () => avatarStyles.first);

bool wearAvatarStyle(GameState game, String id) {
  final style = avatarStyles.where((s) => s.id == id).firstOrNull;
  if (style == null || !style.unlocked(game)) return false;
  game.avatarOutfit = id;
  return true;
}

/// Shift blue fabric only, retaining highlights, shadows and alpha. Warm skin,
/// neutral fabric, and brown hair/pants are left unchanged.
Color recolorAvatarPixel(Color source, double hue) {
  final red = source.r, green = source.g, blue = source.b;
  if (source.a == 0 || blue < red + .035 || blue < green + .018 ||
      blue < .10) {
    return source;
  }
  final hsv = HSVColor.fromColor(source);
  if (hsv.saturation < .18 || hsv.hue < 185 || hsv.hue > 260) return source;
  return hsv.withHue(hue).toColor();
}

const avatarPoses = {
  'wave': 'Wave',
  'win': 'Celebrate',
  'reach': 'Reach',
  'step1': 'Walk',
};
