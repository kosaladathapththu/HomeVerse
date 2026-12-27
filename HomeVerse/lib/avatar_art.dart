import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'avatar_style.dart';

/// Reuse small decoded sprite variants rather than bundle duplicate large PNGs.
/// PNG byte futures are bounded; Flutter's normal image cache owns decoded art.
final _variants = <(String, double), Future<Uint8List?>>{};

Future<Uint8List?> _variant(String path, double hue) {
  final key = (path, hue);
  final old = _variants[key];
  if (old != null) return old;
  if (_variants.length >= 24) _variants.remove(_variants.keys.first);
  return _variants[key] = _recolor(path, hue);
}

Future<Uint8List?> _recolor(String path, double hue) async {
  ui.Codec? codec;
  ui.Image? original, result;
  try {
    final asset = await rootBundle.load(path);
    codec = await ui.instantiateImageCodec(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
        targetWidth: 256, allowUpscaling: false);
    original = (await codec.getNextFrame()).image;
    final raw = await original.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    if (raw == null) return null;
    final pixels = Uint8List.fromList(
        raw.buffer.asUint8List(raw.offsetInBytes, raw.lengthInBytes));
    for (var i = 0; i < pixels.length; i += 4) {
      final a = pixels[i + 3];
      if (a == 0) continue;
      final color = Color.fromARGB(a, pixels[i], pixels[i + 1], pixels[i + 2]);
      final tinted = recolorAvatarPixel(color, hue);
      // decodeImageFromPixels expects premultiplied RGBA.
      pixels[i] = (tinted.r * a).round().clamp(0, 255);
      pixels[i + 1] = (tinted.g * a).round().clamp(0, 255);
      pixels[i + 2] = (tinted.b * a).round().clamp(0, 255);
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(pixels, original.width, original.height,
        ui.PixelFormat.rgba8888, completer.complete);
    result = await completer.future;
    final png = await result.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) return null;
    return Uint8List.fromList(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes));
  } catch (_) {
    // Original art remains usable on any unsupported renderer.
    return null;
  } finally {
    result?.dispose();
    original?.dispose();
    codec?.dispose();
  }
}

class AvatarArt extends StatelessWidget {
  final String outfit, hair;
  final String? pose;
  const AvatarArt({super.key, required this.outfit, required this.hair, this.pose});

  @override
  Widget build(BuildContext context) {
    final style = avatarStyle(outfit);
    final greenOriginal = style.id == 'Green' && pose == null;
    final path = 'assets/art/${pose != null ? 'play_$pose'
        : greenOriginal ? 'habit_avatar_green'
        : hair == 'Side part' ? 'play_hair' : 'hero_avatar'}.png';
    final original = Image.asset(path, cacheWidth: 256, fit: BoxFit.contain);
    final hue = greenOriginal ? null : style.hue;
    if (hue == null) return original;
    return FutureBuilder<Uint8List?>(
      key: ValueKey((path, hue)),
      future: _variant(path, hue),
      builder: (context, snapshot) => snapshot.data == null
          ? original
          : Image.memory(snapshot.data!, fit: BoxFit.contain),
    );
  }
}
