import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MaterialApp(home: Garden()));
class Garden extends StatefulWidget {
  const Garden({super.key});
  @override
  State<Garden> createState() => _GardenState();
}
class _GardenState extends State<Garden> with SingleTickerProviderStateMixin {
  late final AnimationController wind;
  int balance = 0, principal = 0, peak = 0;
  bool ready = false;
  int species = 0, tab = 0;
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
    final result = await showDialog<Map<String,dynamic>>(
      context: context,
      builder: (_) => AssetDialog(balance: balance, principal: principal),
    );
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
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff1f5e9),
    appBar: AppBar(title: const Text('Money Grow'), backgroundColor: Colors.transparent),
    body: SafeArea(child: !ready ? const Center(child:CircularProgressIndicator()) : switch(tab) {
      1 => Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('資産推移',style:Theme.of(context).textTheme.headlineSmall),
        Text(yen(balance),style:Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height:16),
        SizedBox(height:210,width:double.infinity,child:CustomPaint(painter:HistoryPainter(history))),
        const SizedBox(height:12),
        Expanded(child:ListView.builder(itemCount:history.length,itemBuilder:(context,i){
          final row=history[history.length-1-i];
          return ListTile(title:Text(yen(row['amount'] as int)),subtitle:Text((row['date'] as String).substring(0,10)));
        }))
      ])),
      2 => ListView(padding:const EdgeInsets.all(16),children:List.generate(names.length,(i)=>Card(child:ListTile(
        leading:SizedBox(width:70,height:65,child:CustomPaint(painter:TreePainter(wind,8000000,i))),
        title:Text(names[i]), trailing:Icon(species==i?Icons.check_circle:Icons.circle_outlined),
        onTap:()=>selectTree(i),
      )))),
      _ => Column(children:[
        const Text('現在の資産'),
        Text(yen(balance),style:Theme.of(context).textTheme.headlineLarge),
        Text('元本 ${yen(principal)}   損益 ${yen(balance-principal)}'),
        Expanded(child:RepaintBoundary(child:CustomPaint(painter:TreePainter(wind,peak,species),child:const SizedBox.expand()))),
        Text(names[species],style:Theme.of(context).textTheme.titleLarge),
        Text('最高資産額 ${yen(peak)}'),
        Padding(padding:const EdgeInsets.all(24),child:FilledButton(onPressed:record,child:const Text('資産を記録する')))
      ])
    }),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.park),label:'ホーム'),
      NavigationDestination(icon:Icon(Icons.show_chart),label:'資産推移'),
      NavigationDestination(icon:Icon(Icons.local_florist),label:'木の選択')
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
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('資産を記録'),
    content: SingleChildScrollView(child: Form(key:form, child:Column(mainAxisSize:MainAxisSize.min,children:[
      ListTile(contentPadding:EdgeInsets.zero, title:const Text('記録日'), subtitle:Text(date.toIso8601String().substring(0,10)), trailing:const Icon(Icons.calendar_today), onTap:() async {
        final picked = await showDatePicker(context:context,initialDate:date,firstDate:DateTime(1900),lastDate:DateTime.now());
        if(picked != null && mounted) setState(()=>date=picked);
      }),
      TextFormField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'評価額（円）'),validator:validate),
      TextFormField(controller:principal,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'元本（円）'),validator:validate),
    ]))),
    actions:[
      TextButton(onPressed:()=>Navigator.of(context).pop(),child:const Text('取消')),
      FilledButton(onPressed:(){
        if(!form.currentState!.validate()) return;
        FocusScope.of(context).unfocus();
        Navigator.of(context).pop({'date':date.toIso8601String(),'amount':int.parse(amount.text.replaceAll(',','').trim()),'principal':int.parse(principal.text.replaceAll(',','').trim())});
      },child:const Text('保存')),
    ],
  );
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
    for(int i=0;i<=4;i++){final y=12+(size.height-32)*i/4;canvas.drawLine(Offset(8,y),Offset(size.width-8,y),grid);}
    final path=Path();
    for(int i=0;i<history.length;i++){
      final x=8+(size.width-16)*i/math.max(1,history.length-1);
      final y=12+(size.height-32)*(1-(history[i]['amount'] as int)/maxValue);
      if(i==0){path.moveTo(x,y);}else{path.lineTo(x,y);}
      canvas.drawCircle(Offset(x,y),4,Paint()..color=const Color(0xff427b50));
    }
    canvas.drawPath(path,line);
  }
  @override
  bool shouldRepaint(covariant HistoryPainter oldDelegate)=>true;
}
