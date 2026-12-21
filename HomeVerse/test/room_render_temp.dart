import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/game.dart';
import 'package:homeverse/world.dart';
import 'package:homeverse/theme.dart';
import 'package:homeverse/home_screens.dart';
import 'package:homeverse/services.dart';
import 'habit_flow_test.dart' show MemoryStore;
void main(){
testWidgets('preview', (t) async {
  t.view.physicalSize=const Size(1200,920);
  t.view.devicePixelRatio=1;
  final key=GlobalKey();
  final c=GameController(MemoryStore(),ReminderService());
  c.game.createHome('My cozy home','House',roomTypes);
  c.game.owned['woodbed']=1;
  c.game.place('woodbed',c.game.activeRoom,.18,.14);
  await t.pumpWidget(MaterialApp(theme:homeTheme(),home: Scaffold(body:RepaintBoundary(key:key,child:Row(children:[
    SizedBox(width:390,child:HomeScreen(c,onTab:(_){ })),
    Expanded(child:Wrap(children:[for(final type in roomTypes) SizedBox.square(dimension:260,child:RoomBackdrop(type:type))]))
  ])))));
  await t.runAsync(() async {
    for(final type in roomTypes){
      await precacheImage(ResizeImage(AssetImage(roomAsset(type)),width:960),key.currentContext!);
    }
    await Future<void>.delayed(const Duration(milliseconds:500));
  });
  await t.pumpAndSettle();
  await t.runAsync(() async {
    final boundary=key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image=await boundary.toImage();
    File('build/home-preview.png').writeAsBytesSync((await image.toByteData(format:ui.ImageByteFormat.png))!.buffer.asUint8List());
  });
  await t.pumpWidget(const SizedBox());
  c.dispose();
});
}
