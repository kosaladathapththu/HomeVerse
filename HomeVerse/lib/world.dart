
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';
import 'theme.dart';
import 'services.dart';
import 'home_screens.dart' show BuilderScreen, RoomScreen, addRoomDialog;
import 'appliance_screens.dart' show ApplianceDetail, ApplianceForm;

// The world is drawn from the saved rooms, furniture and appliance records.
// Coordinates remain normalized and do not depend on device resolution.
Offset floorPoint(Size s, Offset p) => Offset(s.width*(.5+.40*(p.dx-p.dy)),s.height*(.31+.25*(p.dx+p.dy)));
Offset floorCoordinates(Size s, Offset p) {
  final a=(p.dx/s.width-.5)/.40, b=(p.dy/s.height-.31)/.25;
  return Offset((b+a)/2,(b-a)/2);
}
Path polygon(List<Offset> points) => Path()..addPolygon(points,true);
Color shade(Color c,double amount)=>Color.lerp(c,const Color(0xff34443b),amount)!;
void face(Canvas c,List<Offset> points,Color color,{Color? edge}) {
  final p=polygon(points);
  c.drawPath(p,Paint()..color=color);
  if(edge!=null)c.drawPath(p,Paint()..color=edge..style=PaintingStyle.stroke..strokeWidth=1);
}

class WorldRoomPainter extends CustomPainter {
  final int wall,floor;
  const WorldRoomPainter({this.wall=0,this.floor=0});
  static const walls=[Color(0xffc5def3),Color(0xffccebd0),Color(0xfff1d3be),Color(0xffdcd2f8)];
  static const floors=[Color(0xffd6a16f),Color(0xffedcf99),Color(0xffb9c4cc),Color(0xff9ec3a4)];
  @override void paint(Canvas c,Size s){
    final bg=Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xffaee4f8),Color(0xffe9f4cd)]).createShader(Offset.zero&s);
    c.drawRect(Offset.zero&s,bg);
    c.drawCircle(Offset(s.width*.83,s.height*.13),s.width*.07,Paint()..color=const Color(0xffffe19a));
    final a=floorPoint(s,const Offset(0,1)),b=floorPoint(s,Offset.zero),d=floorPoint(s,const Offset(1,1)),e=floorPoint(s,const Offset(1,0));
    final lift=s.height*.23,depth=s.height*.035;
    final aa=a.translate(0,-lift),bb=b.translate(0,-lift),ee=e.translate(0,-lift);
    final wc=walls[wall%walls.length],fc=floors[floor%floors.length];
    c.drawOval(Rect.fromCenter(center:Offset(s.width*.5,s.height*.83),width:s.width*.88,height:s.height*.13),Paint()..color=const Color(0x27718558));
    face(c,[a,d,d.translate(0,depth),a.translate(0,depth)],shade(fc,.27));
    face(c,[d,e,e.translate(0,depth),d.translate(0,depth)],shade(fc,.37));
    face(c,[b,e,d,a],fc);
    for(int i=1;i<8;i++){
      final t=i/8,pen=Paint()..color=shade(fc,.2).withOpacity(.36)..strokeWidth=.8;
      c.drawLine(floorPoint(s,Offset(t,0)),floorPoint(s,Offset(t,1)),pen);
      c.drawLine(floorPoint(s,Offset(0,t)),floorPoint(s,Offset(1,t)),pen);
    }
    face(c,[a,b,bb,aa],wc);
    face(c,[b,e,ee,bb],shade(wc,.10));
    c.drawLine(aa,bb,Paint()..color=Colors.white.withOpacity(.8)..strokeWidth=3);
    c.drawLine(bb,ee,Paint()..color=Colors.white.withOpacity(.8)..strokeWidth=3);
    Offset window(double t,double z)=>Offset.lerp(a,b,t)!.translate(0,-lift*z);
    final win=[window(.2,.30),window(.68,.30),window(.68,.83),window(.2,.83)];
    face(c,win,const Color(0xffa8e2f2));
    c.drawPath(polygon(win),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=4);
    c.drawLine(window(.44,.30),window(.44,.83),Paint()..color=Colors.white..strokeWidth=2);
    c.drawLine(window(.2,.565),window(.68,.565),Paint()..color=Colors.white..strokeWidth=2);
  }
  @override bool shouldRepaint(covariant WorldRoomPainter old)=>old.wall!=wall||old.floor!=floor;
}

class WorldAvatar extends StatelessWidget {
  final GameState game;final double size;
  const WorldAvatar(this.game,{this.size=48,super.key});
  @override Widget build(BuildContext context)=>IgnorePointer(child:CustomPaint(size:Size(size,size),painter:_AvatarPainter(game.avatarTone,game.avatarHair,game.avatarOutfit)));
}
class _AvatarPainter extends CustomPainter {
  final String tone,hair,outfit;const _AvatarPainter(this.tone,this.hair,this.outfit);
  @override void paint(Canvas c,Size size){
    c.save();c.scale(size.width/48,size.height/48);
    void oval(Rect r,Color color)=>c.drawOval(r,Paint()..color=color);
    void rr(double x,double y,double w,double h,Color col,double radius)=>c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(radius)),Paint()..color=col);
    final skin=switch(tone.toLowerCase()){'deep'=>const Color(0xff8d5336),'dark'=>const Color(0xff8d5336),'light'=>const Color(0xffffd8bc),_=>const Color(0xffeab083)};
    final shirt=switch(outfit.toLowerCase()){'green'=>green,'purple'=>purple,'pink'=>const Color(0xffec86a4),'gold'=>gold,'red'=>coral,_=>const Color(0xff397fc6)};
    oval(const Rect.fromLTWH(8,39,32,7),const Color(0x440b3d30));
    rr(14,32,9,10,forest,4);rr(25,32,9,10,forest,4);
    rr(11,21,26,15,shirt,8);rr(8,22,7,13,shirt,4);rr(33,22,7,13,shirt,4);
    oval(const Rect.fromLTWH(11,3,26,24),skin);
    final hairColor=hair.toLowerCase().contains('blond')?const Color(0xffbe8b42):const Color(0xff4b3229);
    oval(const Rect.fromLTWH(10,1,28,13),hairColor);
    if(hair.toLowerCase().contains('long')){rr(10,8,5,17,hairColor,3);rr(33,8,5,17,hairColor,3);}
    oval(const Rect.fromLTWH(18,14,3,4),ink);oval(const Rect.fromLTWH(27,14,3,4),ink);
    c.drawArc(const Rect.fromLTWH(20,16,8,6),0,math.pi,false,Paint()..color=const Color(0xff925344)..style=PaintingStyle.stroke..strokeWidth=1.2);
    c.restore();
  }
  @override bool shouldRepaint(covariant _AvatarPainter old)=>old.tone!=tone||old.hair!=hair||old.outfit!=outfit;
}

String roomProp(String type)=>switch(type){'Bedroom'=>'bed','Living room'=>'sofa','Kitchen'=>'desk','Bathroom'=>'shelf','Garden'=>'plant','Utility room'=>'wardrobe',_=>'desk'};
Widget sprite(String name,{double? width,double? height})=>Image.asset('assets/art/$name.png',width:width,height:height,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.chair_rounded,color:forest));

class HouseWorld extends StatefulWidget {
  final GameController c;
  const HouseWorld(this.c,{super.key});
  @override State<HouseWorld> createState()=>_HouseWorldState();
}
class _HouseWorldState extends State<HouseWorld>{
  bool entering=false;
  String? destination;
  Future<void> enter(String id)async{
    if(entering)return;
    setState((){entering=true;destination=id;});
    await Future<void>.delayed(const Duration(milliseconds:320));
    if(!mounted)return;
    await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>WorldRoomScreen(widget.c,id)));
    if(mounted)setState(()=>entering=false);
  }
  @override Widget build(BuildContext context){
    final g=widget.c.game,rooms=g.rooms;
    if(rooms.isEmpty)return const SizedBox(height:200,child:Center(child:Text('Add a room to begin.')));
    const cellW=148.0,cellH=86.0,stepX=77.0,stepY=46.0;
    final cols=rooms.length==1?1:2, rows=(rooms.length/cols).ceil();
    final width=cellW+(rows+cols-2)*stepX+24, height=cellH+(rows+cols-2)*stepY+88;
    Offset center(int i)=>Offset(12+cellW/2+(rows-1+i%cols-i~/cols)*stepX,48+cellH/2+(i%cols+i~/cols)*stepY);
    final order=List<int>.generate(rooms.length,(i)=>i)..sort((a,b)=>(a%cols+a~/cols).compareTo(b%cols+b~/cols));
    final sel=rooms.indexWhere((r)=>r['id']==destination);
    final player=center(sel<0?0:sel);
    return ClipRRect(borderRadius:BorderRadius.circular(22),child:Container(
      height:math.min(430.0,math.max(270.0,height*.95)),
      decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xffb6e8fb),Color(0xffdff0ad)])),
      child:Stack(children:[
        Positioned.fill(child:FittedBox(fit:BoxFit.contain,child:SizedBox(width:width,height:height,child:Stack(clipBehavior:Clip.none,children:[
          for(final i in order)Positioned(left:center(i).dx-cellW/2,top:center(i).dy-cellH/2-30,width:cellW,height:cellH+35,child:CustomPaint(painter:_MapTilePainter(roomColor(rooms[i]['type'].toString()),g.health(rooms[i]['id'].toString())<80))),
          for(final i in order)Builder(builder:(context){
            final r=rooms[i],id=r['id'].toString(),pt=center(i);
            final placed=g.placements.where((p)=>p['room']==id).toList();
            final type=r['type'].toString();
            return Positioned(left:pt.dx-64,top:pt.dy-41,width:128,height:95,child:Semantics(button:true,label:'Enter ${r['name']}',child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:()=>enter(id),child:Stack(clipBehavior:Clip.none,children:[
              Positioned(top:0,left:35,width:58,height:55,child:placed.isEmpty?Icon(roomIcon(type),size:40,color:forest.withOpacity(.56)):sprite(itemById(placed.first['item'].toString()).art)),
              if(g.appliances.any((a)=>a['room']==id))const Positioned(top:0,right:2,child:Icon(Icons.electrical_services_rounded,size:16,color:forest)),
              Positioned(bottom:5,left:2,right:2,child:Container(padding:const EdgeInsets.symmetric(horizontal:4,vertical:5),decoration:BoxDecoration(color:const Color(0xfffffdf7),borderRadius:BorderRadius.circular(10),boxShadow:const [BoxShadow(color:Color(0x22446633),blurRadius:5,offset:Offset(0,2))]),child:Column(mainAxisSize:MainAxisSize.min,children:[
                Text(r['name'].toString(),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:forest)),
                Text('${g.health(id)}%  •  Enter ›',style:TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:g.health(id)<80?coral:green))
              ])))
            ]))));
          }),
          AnimatedPositioned(duration:const Duration(milliseconds:300),curve:Curves.easeInOut,left:player.dx-24,top:player.dy-67,child:WorldAvatar(g,size:48)),
        ])))),
        const Positioned(left:10,top:8,child:Tag('Live home',icon:Icons.home_rounded,color:forest)),
        Positioned(bottom:8,left:8,right:8,child:Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:Colors.white.withOpacity(.93),borderRadius:BorderRadius.circular(20)),child:Text(entering?'Entering room…':'Tap a room to enter',style:const TextStyle(color:forest,fontWeight:FontWeight.w800,fontSize:12)))))
      ])
    ));
  }
}
class _MapTilePainter extends CustomPainter{
  final Color color;final bool overdue;
  const _MapTilePainter(this.color,this.overdue);
  @override void paint(Canvas c,Size s){
    final w=s.width,h=s.height;
    final a=Offset(0,h*.56),b=Offset(w*.5,h*.18),e=Offset(w,h*.56),d=Offset(w*.5,h*.94);
    final aa=a.translate(0,-h*.18),bb=b.translate(0,-h*.18),ee=e.translate(0,-h*.18);
    face(c,[a,d,d.translate(0,7),a.translate(0,7)],shade(color,.28));
    face(c,[d,e,e.translate(0,7),d.translate(0,7)],shade(color,.4));
    face(c,[a,b,e,d],color,edge:shade(color,.22));
    face(c,[a,b,bb,aa],Color.lerp(color,Colors.white,.55)!,edge:Colors.white);
    face(c,[b,e,ee,bb],shade(color,.12),edge:Colors.white);
    if(overdue)c.drawCircle(d.translate(0,-4),5,Paint()..color=coral);
  }
  @override bool shouldRepaint(covariant _MapTilePainter old)=>old.color!=color||old.overdue!=overdue;
}

class WorldRoomScreen extends StatefulWidget{
  final GameController c;final String id;
  const WorldRoomScreen(this.c,this.id,{super.key});
  @override State<WorldRoomScreen> createState()=>_WorldRoomScreenState();
}
class _WorldRoomScreenState extends State<WorldRoomScreen>{
  Offset player=const Offset(.75,.75);
  GameController get c=>widget.c;
  void walk(Offset pos)=>setState(()=>player=Offset(pos.dx.clamp(.08,.92).toDouble(),pos.dy.clamp(.08,.92).toDouble()));
  void decorate()async{
    try{
      await c.change((g)=>g.selectedRoom=widget.id);
      if(mounted)await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:const Text('Decorate room')),body:BuilderScreen(c))));
    }catch(e){if(mounted)toast(context,errorText(e));}
  }
  Future<void> care()async{
    final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Care for your real room'),content:const Text('Have you actually cleaned or tidied this room today? Only confirm after completing the real-world task.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Not yet')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Done'))]));
    if(confirmed!=true||!mounted)return;
    try{bool earned=false;await c.change((g){final r=g.roomById(widget.id);if(r==null)return;r['lastCare']=dayKey();earned=g.completeMission('clean',roomId:widget.id);},reward:true);
      if(mounted)toast(context,earned?'Room cared for! +20 XP, +10 coins':'Room care updated. Daily reward already earned.');
    }catch(e){if(mounted)toast(context,errorText(e));}
  }
  void openAppliance(Map<String,dynamic> a)=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>ApplianceDetail(c,a['id'].toString())));
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:c,builder:(context,_){
    final g=c.game,r=g.roomById(widget.id);
    if(r==null)return Scaffold(appBar:AppBar(),body:const Center(child:Text('Room not found')));
    final name=r['name'].toString();
    final appliances=g.appliances.where((a)=>a['room']==widget.id).toList();
    final items=g.placements.where((p)=>p['room']==widget.id).toList()..sort((a,b)=>(asDouble(a['x'])+asDouble(a['y'])).compareTo(asDouble(b['x'])+asDouble(b['y'])));
    return Scaffold(appBar:AppBar(title:Text(name),actions:[Padding(padding:const EdgeInsets.only(right:12),child:Center(child:Tag('${g.coins}',icon:Icons.stars_rounded,color:forest)))]),body:SafeArea(child:ScreenBody([
      Row(children:[Expanded(child:Text('Room care • ${g.health(widget.id)}%',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:forest))),Tag('Lv ${g.level}',color:purple)]),
      Progress(g.health(widget.id)/100),
      ClipRRect(borderRadius:BorderRadius.circular(22),child:AspectRatio(aspectRatio:1.04,child:LayoutBuilder(builder:(context,b){
        final s=Size(b.maxWidth,b.maxHeight),pt=floorPoint(s,player),size=math.min(s.width*.23,94.0);
        return Stack(children:[
          Positioned.fill(child:CustomPaint(painter:WorldRoomPainter(wall:asInt(r['wall']),floor:asInt(r['floor'])))),
          Positioned.fill(child:GestureDetector(behavior:HitTestBehavior.opaque,onTapUp:(e){final p=floorCoordinates(s,e.localPosition);if(p.dx>=0&&p.dx<=1&&p.dy>=0&&p.dy<=1)walk(p);})),
          for(final p in items)Builder(builder:(context){
            final xy=Offset(asDouble(p['x'],.5),asDouble(p['y'],.5)),pos=floorPoint(s,xy),item=itemById(p['item'].toString());
            return Positioned(left:pos.dx-size/2,top:pos.dy-size*.83,width:size,height:size,child:Semantics(button:true,label:item.name,child:GestureDetector(onTap:(){walk(xy);showModalBottomSheet<void>(context:context,builder:(ctx)=>SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[sprite(item.art,height:92),Text(item.name,style:Theme.of(ctx).textTheme.titleLarge),const SizedBox(height:12),GameButton('Move or rotate',icon:Icons.open_with,onPressed:(){Navigator.pop(ctx);decorate();})]))));},child:Transform.rotate(angle:asInt(p['rotation'])*math.pi/2,child:sprite(item.art)))));}),
          for(int i=0;i<math.min(appliances.length,4);i++)Builder(builder:(context){
            final a=appliances[i],due=g.isDue(a),pos=floorPoint(s,Offset(.12+i*.22,.10));
            return Positioned(left:pos.dx-26,top:pos.dy-47,width:52,height:52,child:Tooltip(message:a['name'].toString(),child:GestureDetector(onTap:()=>openAppliance(a),child:Container(decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(12),border:Border.all(color:due?coral:green,width:2),boxShadow:const [BoxShadow(color:Color(0x33445533),blurRadius:4)]),child:Stack(children:[Positioned.fill(child:Padding(padding:const EdgeInsets.all(3),child:Art(applianceArt[a['type']]??'login',fit:BoxFit.contain,radius:7))),if(due)const Positioned(right:0,top:0,child:Icon(Icons.warning_rounded,color:coral,size:18))])))));}),
          AnimatedPositioned(duration:const Duration(milliseconds:420),curve:Curves.easeInOut,left:pt.dx-27,top:pt.dy-50,child:WorldAvatar(g,size:54)),
          const Positioned(top:10,left:10,child:Tag('Explore mode',icon:Icons.explore_rounded,color:forest)),
          const Positioned(bottom:10,left:10,right:10,child:Center(child:Text('Tap the floor to move • Tap objects to interact',textAlign:TextAlign.center,style:TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:forest))))
        ]);
      }))),
      Row(children:[Expanded(child:GameButton('Tidy room',icon:Icons.cleaning_services_rounded,color:gold,onPressed:care)),const SizedBox(width:9),Expanded(child:GameButton('Decorate',icon:Icons.chair_rounded,onPressed:decorate))]),
      SectionTitle('Appliances',action:'Add',onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>ApplianceForm(c,roomId:widget.id)))),
      if(appliances.isEmpty)const Text('No real appliances registered in this room yet.',style:TextStyle(color:muted)),
      for(final a in appliances)GameCard(onTap:()=>openAppliance(a),child:Row(children:[Art(applianceArt[a['type']]??'login',width:56,height:52,fit:BoxFit.contain),const SizedBox(width:10),Expanded(child:Text(a['name'].toString(),style:const TextStyle(fontWeight:FontWeight.w800))),Tag(g.isDue(a)?'Due':'Good',color:g.isDue(a)?coral:green),const Icon(Icons.chevron_right)])),
      GameButton('Room details',icon:Icons.info_outline,onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>RoomScreen(c,widget.id)))),
      GameButton('Return to home',icon:Icons.home_rounded,color:purple,onPressed:()=>Navigator.of(context).pop()),
    ])));
  });
}

class VisualRoomPicker extends StatelessWidget {
  final Set<String> selected;final ValueChanged<String> onToggle;
  const VisualRoomPicker(this.selected,this.onToggle,{super.key});
  @override Widget build(BuildContext context)=>GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:1.10,children:[
    for(final type in roomTypes)GameCard(color:selected.contains(type)?roomColor(type):Colors.white,padding:const EdgeInsets.all(9),onTap:()=>onToggle(type),child:Column(children:[
      Expanded(child:Stack(children:[Positioned.fill(child:CustomPaint(painter:WorldRoomPainter(wall:(roomIcons[type]??0)%4,floor:1))),Align(alignment:const Alignment(0,.2),child:sprite(roomProp(type),width:72,height:72)),Positioned(right:0,top:0,child:Icon(selected.contains(type)?Icons.check_circle:Icons.add_circle_outline,color:green,size:25))])),
      const SizedBox(height:5),Text(type,textAlign:TextAlign.center,style:const TextStyle(color:forest,fontWeight:FontWeight.w900)),Text(selected.contains(type)?'Included':'Tap to add',style:const TextStyle(color:muted,fontSize:11))
    ]))
  ]);
}
