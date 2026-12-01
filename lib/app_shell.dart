import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'features/assets/data/asset_repository.dart';
import 'features/assets/presentation/asset_entry_page.dart';
import 'features/garden/presentation/tree_selection_page.dart';
import 'features/analytics/presentation/analytics_page.dart';
import 'features/home/presentation/home_page.dart';
import 'core/utils/currency.dart';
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
  List<Map<String,dynamic>> get visibleHistory {
    final now=DateTime.now();
    final cutoff=DateTime(now.year,now.month-[1,3,6,12,0][period],now.day);
    return history.where((e)=>period==4 || !DateTime.parse(e['date'] as String).isBefore(cutoff)).toList();
  }
  String get gain => '${balance>=principal?"+":""}${yen(balance-principal)}${principal>0?" (${((balance-principal)/principal*100).toStringAsFixed(1)}%)":""}';
  Future<void> openTrees() async {
    final chosen=await Navigator.of(context).push<int>(MaterialPageRoute(builder:(_)=>TreeSelection(wind:wind,peak:peak,selected:species)));
    if(chosen!=null && mounted) await selectTree(chosen);
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(['Money Grow','資産推移','設定'][tab]),centerTitle:true),
    body:SafeArea(child:!ready?const Center(child:CircularProgressIndicator()):switch(tab){0=>HomePage(balance:balance,peak:peak,species:species,gain:gain,profitable:balance>=principal,wind:wind,onRecord:record,onTrends:()=>setState(()=>tab=1),onTrees:openTrees),1=>AnalyticsPage(balance:balance,principal:principal,metric:metric,period:period,history:visibleHistory,onMetric:(v)=>setState(()=>metric=v),onPeriod:(v)=>setState(()=>period=v)),_=>ListView(children:[ListTile(leading:const Icon(Icons.park),title:const Text('木を変更'),subtitle:Text(names[species]),onTap:openTrees)])}),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),label:'ホーム'),
      NavigationDestination(icon:Icon(Icons.show_chart),label:'推移'),
      NavigationDestination(icon:Icon(Icons.settings_outlined),label:'設定')
    ]),
  );
}
