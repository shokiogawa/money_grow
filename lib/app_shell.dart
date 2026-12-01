import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'features/assets/data/asset_repository.dart';
import 'features/assets/presentation/asset_entry_page.dart';
import 'features/garden/presentation/tree_selection_page.dart';
import 'features/garden/presentation/tree_painter.dart';
import 'features/analytics/presentation/history_painter.dart';
class Garden extends StatefulWidget {
  const Garden({super.key});
  @override
  State<Garden> createState() => _GardenState();
}
class _GardenState extends State<Garden> with SingleTickerProviderStateMixin {
  late final AnimationController wind;
  final repository=AssetRepository();
  int balance = 0, principal = 0, peak = 0;
  bool ready = false;
  int species = 0, tab = 0, metric = 0, period = 4;
  List<Map<String, dynamic>> history = [];
  static const names = ['緑樹', '桜', '紅葉'];
  String yen(int n) => '¥${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
  @override
  void initState() {
    super.initState();
    wind = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    load();
  }
  Future<void> load() async {
    final p = await repository.preferences;
    if (!mounted) return;
    setState(() { balance = p.getInt('balance') ?? 0; principal = p.getInt('principal') ?? 0; peak = math.max(balance, p.getInt('peak') ?? 0); species = (p.getInt('species') ?? 0).clamp(0, 2).toInt(); history = (jsonDecode(p.getString('history') ?? '[]') as List).map((e) => Map<String,dynamic>.from(e as Map)).toList(); if(history.isEmpty && balance > 0) history.add({'date':DateTime.now().toIso8601String(),'amount':balance,'principal':principal}); ready = true; });
  }
  @override
  void dispose() { wind.dispose(); super.dispose(); }
  Future<void> record() async {
    final result = await Navigator.of(context).push<Map<String,dynamic>>(MaterialPageRoute(builder: (_) => AssetDialog(balance: balance, principal: principal)));
    if(result == null || !mounted) return;
    setState(() {
      final day = (result['date'] as String).substring(0,10);
      history.removeWhere((e) => (e['date'] as String).substring(0,10) == day);
      history.add(result);
      history.sort((a,b) => (a['date'] as String).compareTo(b['date'] as String));
      balance = history.last['amount'] as int;
      principal = history.last['principal'] as int;
      peak = history.fold<int>(peak,(m,e)=>math.max(m,e['amount'] as int));
    });
    await repository.save(history,balance,principal,peak);
  }
  Future<void> selectTree(int value) async {
    setState(() => species = value);
    final p = await repository.preferences;
    await p.setInt('species', value);
  }
  int valueOf(Map<String,dynamic> e) => metric==0 ? e['amount'] as int : metric==1 ? e['principal'] as int : (e['amount'] as int)-(e['principal'] as int);
  List<Map<String,dynamic>> get visibleHistory {
    final now=DateTime.now();
    final cutoff=DateTime(now.year,now.month-[1,3,6,12,0][period],now.day);
    return history.where((e)=>period==4 || !DateTime.parse(e['date'] as String).isBefore(cutoff)).toList();
  }
  String get gain => '${balance>=principal?"+":""}${yen(balance-principal)}${principal>0?" (${((balance-principal)/principal*100).toStringAsFixed(1)}%)":""}';
  Widget action(IconData icon,String label,VoidCallback onTap)=>Expanded(child:Card(child:InkWell(borderRadius:BorderRadius.circular(12),onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(vertical:16,horizontal:4),child:Column(children:[Icon(icon,color:const Color(0xff427b50)),const SizedBox(height:6),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:12))])))));
  Widget home() {
    final milestones=[0,300000,2000000,8000000,15000000];
    final level=milestones.lastIndexWhere((n)=>peak>=n);
    final next=level==milestones.length-1?null:milestones[level+1];
    return Padding(padding:const EdgeInsets.all(16),child:Column(children:[
      const Text('総資産'),Text(yen(balance),style:const TextStyle(fontSize:36,fontWeight:FontWeight.bold)),
      Chip(label:Text(gain,style:TextStyle(color:balance>=principal?Colors.green.shade800:Colors.red.shade800))),
      Expanded(child:Container(width:double.infinity,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xffdceef3),Color(0xffe8f0d5)])),child:RepaintBoundary(child:CustomPaint(painter:TreePainter(wind,peak,species),child:const SizedBox.expand())))),
      const SizedBox(height:12),
      Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
        Row(children:[Text('成長 Lv. ${level+1}',style:const TextStyle(fontWeight:FontWeight.bold)),const Spacer(),Flexible(child:Text(next==null?'最大成長':'次の成長 ${yen(next)}',textAlign:TextAlign.end))]),
        const SizedBox(height:8),LinearProgressIndicator(value:next==null?1.0:((peak-milestones[level])/(next-milestones[level])).clamp(0.0,1.0).toDouble())
      ]))),
      Row(children:[action(Icons.edit_note,'資産を記録する',record),action(Icons.show_chart,'推移を見る',()=>setState(()=>tab=1)),action(Icons.park,'木を変更',openTrees)])
    ]));
  }
  Future<void> openTrees() async {
    final chosen=await Navigator.of(context).push<int>(MaterialPageRoute(builder:(_)=>TreeSelection(wind:wind,peak:peak,selected:species)));
    if(chosen!=null && mounted) await selectTree(chosen);
  }
  Widget trends() {
    final rows=visibleHistory;
    return Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('総資産')),ButtonSegment(value:1,label:Text('元本')),ButtonSegment(value:2,label:Text('運用益'))],selected:{metric},onSelectionChanged:(v)=>setState(()=>metric=v.first)),
      const SizedBox(height:12),Text(yen(metric==0?balance:metric==1?principal:balance-principal),style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold),textAlign:TextAlign.center),
      Wrap(alignment:WrapAlignment.center,spacing:4,children:List.generate(5,(i)=>ChoiceChip(label:Text(['1ヶ月','3ヶ月','6ヶ月','1年','全期間'][i]),selected:period==i,onSelected:(_)=>setState(()=>period=i)))),
      Card(child:Padding(padding:const EdgeInsets.all(12),child:SizedBox(height:160,child:rows.isEmpty?const Center(child:Text('記録がありません')):CustomPaint(painter:HistoryPainter(rows.map((e)=>{'date':e['date'],'amount':valueOf(e)}).toList()))))),
      const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Text('記録履歴',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))),
      Expanded(child:ListView.builder(itemCount:rows.length,itemBuilder:(context,i){final e=rows[rows.length-1-i];return Card(child:ListTile(leading:const Icon(Icons.calendar_today),title:Text((e['date'] as String).substring(0,10)),trailing:Text(yen(valueOf(e)),style:const TextStyle(fontWeight:FontWeight.bold))));}))
    ]));
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(['Money Grow','資産推移','設定'][tab]),centerTitle:true),
    body:SafeArea(child:!ready?const Center(child:CircularProgressIndicator()):switch(tab){0=>home(),1=>trends(),_=>ListView(children:[ListTile(leading:const Icon(Icons.park),title:const Text('木を変更'),subtitle:Text(names[species]),onTap:openTrees)])}),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),label:'ホーム'),
      NavigationDestination(icon:Icon(Icons.show_chart),label:'推移'),
      NavigationDestination(icon:Icon(Icons.settings_outlined),label:'設定')
    ]),
  );
}
