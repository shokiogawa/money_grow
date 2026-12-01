import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/assets/application/asset_controller.dart';
import 'features/assets/domain/asset_state.dart';
import 'features/garden/presentation/tree_selection_page.dart';
import 'features/analytics/presentation/analytics_page.dart';
import 'features/home/presentation/home_page.dart';
import 'core/utils/currency.dart';
class Garden extends ConsumerStatefulWidget {
  const Garden({super.key});
  @override
  ConsumerState<Garden> createState() => _GardenState();
}
class _GardenState extends ConsumerState<Garden> with SingleTickerProviderStateMixin {
  late final AnimationController wind;
  AssetState get assets=>ref.read(assetControllerProvider).value??const AssetState();
  int get balance=>assets.balance;
  int get principal=>assets.principal;
  int get peak=>assets.peak;
  int get species=>assets.species;
  List<Map<String,dynamic>> get history=>assets.history;
  int tab=0,metric=0,period=4;
  static const names=['緑樹','桜','紅葉'];
  @override
  void initState(){
    super.initState();
    wind=AnimationController(vsync:this,duration:const Duration(seconds:8))..repeat();
  }
  @override
  void dispose(){wind.dispose();super.dispose();}
  Future<void> record() async {
    final result=await context.push<Map<String,dynamic>>('/record',extra:[balance,principal]);
    if(result!=null && mounted) await ref.read(assetControllerProvider.notifier).record(result);
  }
  Future<void> selectTree(int value)=>ref.read(assetControllerProvider.notifier).selectTree(value);
  List<Map<String,dynamic>> get visibleHistory {
    final now=DateTime.now();
    final cutoff=DateTime(now.year,now.month-[1,3,6,12,0][period],now.day);
    return history.where((e)=>period==4 || !DateTime.parse(e['date'] as String).isBefore(cutoff)).toList();
  }
  String get gain => '${balance>=principal?"+":""}${yen(balance-principal)}${principal>0?" (${((balance-principal)/principal*100).toStringAsFixed(1)}%)":""}';
  Future<void> openTrees() async {
    final chosen=await context.push<int>('/trees',extra:TreeSelection(wind:wind,peak:peak,selected:species));
    if(chosen!=null && mounted) await selectTree(chosen);
  }
  @override
  Widget build(BuildContext context){
    final state=ref.watch(assetControllerProvider);
    return Scaffold(
    appBar:AppBar(title:Text(['Money Grow','資産推移','設定'][tab]),centerTitle:true),
    body:SafeArea(child:state.hasError?Center(child:Text('読み込みに失敗しました: ${state.error}')):state.isLoading?const Center(child:CircularProgressIndicator()):switch(tab){0=>HomePage(balance:balance,peak:peak,species:species,gain:gain,profitable:balance>=principal,wind:wind,onRecord:record,onTrends:()=>setState(()=>tab=1),onTrees:openTrees),1=>AnalyticsPage(balance:balance,principal:principal,metric:metric,period:period,history:visibleHistory,onMetric:(v)=>setState(()=>metric=v),onPeriod:(v)=>setState(()=>period=v)),_=>ListView(children:[ListTile(leading:const Icon(Icons.park),title:const Text('木を変更'),subtitle:Text(names[species]),onTap:openTrees)])}),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),label:'ホーム'),
      NavigationDestination(icon:Icon(Icons.show_chart),label:'推移'),
      NavigationDestination(icon:Icon(Icons.settings_outlined),label:'設定')
    ]),
  );
  }
}
