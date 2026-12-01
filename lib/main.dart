import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MaterialApp(debugShowCheckedModeBanner:false, theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff427b50)), scaffoldBackgroundColor:const Color(0xfff7f6ef), inputDecorationTheme:const InputDecorationTheme(border:OutlineInputBorder())),home:const Garden()));
class Garden extends StatefulWidget {
  const Garden({super.key});
  @override
  State<Garden> createState() => _GardenState();
}
class _GardenState extends State<Garden> with SingleTickerProviderStateMixin {
  late final AnimationController wind;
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
    final p = await SharedPreferences.getInstance();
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
    final p = await SharedPreferences.getInstance();
    await p.setString('history',jsonEncode(history));
    await p.setInt('balance',balance);
    await p.setInt('principal',principal);
    await p.setInt('peak',peak);
  }
  Future<void> selectTree(int value) async {
    setState(() => species = value);
    final p = await SharedPreferences.getInstance();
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
class AssetDialog extends StatefulWidget {
  final int balance, principal;
  const AssetDialog({super.key, required this.balance, required this.principal});
  @override
  State<AssetDialog> createState() => _AssetDialogState();
}
class _AssetDialogState extends State<AssetDialog> {
  late final TextEditingController amount = TextEditingController(text: '${widget.balance}');
  late final TextEditingController principal = TextEditingController(text: '${widget.principal}');
  final form = GlobalKey<FormState>();
  DateTime date = DateUtils.dateOnly(DateTime.now());
  @override
  void dispose() {
    amount.dispose();
    principal.dispose();
    super.dispose();
  }
  String? validate(String? value) {
    final n = int.tryParse((value ?? '').replaceAll(',', '').trim());
    return n == null || n < 0 ? '0以上の整数を入力してください' : null;
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:AppBar(title:const Text('資産を記録')),
    body: SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child: Form(key:form, child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      ListTile(contentPadding:EdgeInsets.zero, title:const Text('記録日'), subtitle:Text(date.toIso8601String().substring(0,10)), trailing:const Icon(Icons.calendar_today), onTap:() async {
        final picked = await showDatePicker(context:context,initialDate:date,firstDate:DateTime(1900),lastDate:DateTime.now());
        if(picked != null && mounted) setState(()=>date=picked);
      }),
      TextFormField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'評価額（円）'),validator:validate,onChanged:(_)=>setState((){})),
      const SizedBox(height:20),
      TextFormField(controller:principal,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'元本（円）'),validator:validate,onChanged:(_)=>setState((){})),
      const SizedBox(height:24),
      Card(child:Padding(padding:const EdgeInsets.all(20),child:Text('運用益  ¥${(int.tryParse(amount.text.replaceAll(',',''))??0)-(int.tryParse(principal.text.replaceAll(',',''))??0)}'))),
      const SizedBox(height:24),
      TextButton(onPressed:()=>Navigator.of(context).pop(),child:const Text('取消')),
      FilledButton(onPressed:(){
        if(!form.currentState!.validate()) return;
        FocusScope.of(context).unfocus();
        Navigator.of(context).pop({'date':date.toIso8601String(),'amount':int.parse(amount.text.replaceAll(',','').trim()),'principal':int.parse(principal.text.replaceAll(',','').trim())});
      },child:const Text('保存')),
    ])))),
  );
}
class TreeSelection extends StatefulWidget {
  final Animation<double> wind;
  final int peak,selected;
  const TreeSelection({super.key,required this.wind,required this.peak,required this.selected});
  @override
  State<TreeSelection> createState()=>_TreeSelectionState();
}
class _TreeSelectionState extends State<TreeSelection>{
  late int chosen=widget.selected;
  static const names=['緑樹','桜','紅葉'];
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('木を選択')),body:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
    Expanded(child:CustomPaint(painter:TreePainter(widget.wind,math.max(widget.peak,8000000),chosen),child:const SizedBox.expand())),
    Text(names[chosen],style:Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height:16),
    Row(children:List.generate(3,(i)=>Expanded(child:Card(color:chosen==i?const Color(0xffdbe9d3):null,child:InkWell(onTap:()=>setState(()=>chosen=i),child:Column(children:[SizedBox(height:90,width:90,child:CustomPaint(painter:TreePainter(widget.wind,8000000,i))),Text(names[i]),Icon(chosen==i?Icons.check_circle:Icons.circle_outlined)])))))),
    const SizedBox(height:20),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>Navigator.pop(context,chosen),child:const Text('この木に変更')))
  ]))));
}
class TreePainter extends CustomPainter {
  final Animation<double> wind;
  final int peak;
  final int species;
  TreePainter(this.wind,this.peak,[this.species=0]):super(repaint:wind);
  @override
  void paint(Canvas canvas,Size size) {
    final unit=math.min(size.width/320,size.height/360);
    canvas.translate(size.width/2,size.height*.85);
    canvas.scale(unit);
    canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:240,height:34),Paint()..color=const Color(0xffc4d7ae));
    final growth=.12+.88*math.sqrt((peak/15000000).clamp(0.0,1.0));
    canvas.scale(growth);
    final maxDepth=peak<300000?1:peak<2000000?2:peak<8000000?3:4;
    void branch(Offset start,double length,double angle,int depth,int seed) {
      final a=angle+math.sin(wind.value*2*math.pi+seed*.7)*(.018+depth*.013);
      final end=start+Offset(math.sin(a)*length,-math.cos(a)*length);
      canvas.drawLine(start,end,Paint()..color=const Color(0xff896447)..strokeCap=StrokeCap.round..strokeWidth=14*math.pow(.58,depth).toDouble());
      if(depth<maxDepth){branch(end,length*.73,a-.52,depth+1,seed*2+1);branch(end,length*.73,a+.5,depth+1,seed*2+2);}
      else {for(var i=0;i<9;i++){final theta=i*2.4+seed;final center=end+Offset(math.cos(theta)*20,math.sin(theta)*16);canvas.save();canvas.translate(center.dx,center.dy);canvas.rotate(theta+math.sin(wind.value*2*math.pi+i)*.1);canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:24,height:13),Paint()..color=const [[Color(0xff67955f),Color(0xff95b97b),Color(0xff4f8256)],[Color(0xffe9a8bc),Color(0xfff5ced9),Color(0xffd77d9b)],[Color(0xffc55d36),Color(0xffe5a344),Color(0xffa43e30)]][species][i%3]);canvas.restore();}}
    }
    branch(Offset.zero,110,0,0,1);
  }
  @override
  bool shouldRepaint(covariant TreePainter oldDelegate)=>oldDelegate.peak!=peak||oldDelegate.wind!=wind||oldDelegate.species!=species;
}

class HistoryPainter extends CustomPainter {
  final List<Map<String,dynamic>> history;
  HistoryPainter(this.history);
  @override
  void paint(Canvas canvas,Size size){
    final grid=Paint()..color=const Color(0xffd1dbca)..strokeWidth=1;
    final line=Paint()..color=const Color(0xff427b50)..strokeWidth=3..style=PaintingStyle.stroke;
    final maxValue=history.fold<int>(1,(m,e)=>math.max(m,e['amount'] as int));
    final minValue=history.fold<int>(0,(m,e)=>math.min(m,e['amount'] as int));
    for(int i=0;i<=4;i++){final y=12+(size.height-32)*i/4;canvas.drawLine(Offset(8,y),Offset(size.width-8,y),grid);}
    final path=Path();
    for(int i=0;i<history.length;i++){
      final x=8+(size.width-16)*i/math.max(1,history.length-1);
      final y=12+(size.height-32)*(1-((history[i]['amount'] as int)-minValue)/(maxValue-minValue));
      if(i==0){path.moveTo(x,y);}else{path.lineTo(x,y);}
      canvas.drawCircle(Offset(x,y),4,Paint()..color=const Color(0xff427b50));
    }
    canvas.drawPath(path,line);
  }
  @override
  bool shouldRepaint(covariant HistoryPainter oldDelegate)=>true;
}
