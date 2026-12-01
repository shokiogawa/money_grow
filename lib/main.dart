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
  @override
  void initState() {
    super.initState();
    wind = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    load();
  }
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { balance = p.getInt('balance') ?? 0; principal = p.getInt('principal') ?? 0; peak = math.max(balance, p.getInt('peak') ?? 0); ready = true; });
  }
  @override
  void dispose() { wind.dispose(); super.dispose(); }
  Future<void> record() async {
    final a = TextEditingController(text: '$balance');
    final b = TextEditingController(text: '$principal');
    final result = await showDialog<List<int>>(context: context, builder: (ctx) => AlertDialog(title: const Text('資産を記録'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller:a, keyboardType:TextInputType.number, decoration:const InputDecoration(labelText:'評価額（円）')), TextField(controller:b, keyboardType:TextInputType.number, decoration:const InputDecoration(labelText:'元本（円）'))]), actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('取消')), TextButton(onPressed:(){final x=int.tryParse(a.text), y=int.tryParse(b.text); if(x!=null && y!=null && x>=0 && y>=0) Navigator.pop(ctx,[x,y]);},child:const Text('保存'))]));
    a.dispose(); b.dispose();
    if(result==null || !mounted) return;
    setState(() {balance=result[0]; principal=result[1]; peak=math.max(peak,balance);});
    final p=await SharedPreferences.getInstance();
    await p.setInt('balance',balance); await p.setInt('principal',principal); await p.setInt('peak',peak);
  }
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor:const Color(0xfff1f5e9),appBar:AppBar(title:const Text('Money Grow'),backgroundColor:Colors.transparent),body:SafeArea(child:Column(children:[const Text('現在の資産'),Text('¥$balance',style:Theme.of(context).textTheme.headlineLarge),Text('元本 ¥$principal   損益 ¥${balance-principal}'),Expanded(child:RepaintBoundary(child:CustomPaint(painter:TreePainter(wind,peak),child:const SizedBox.expand()))),Padding(padding:const EdgeInsets.all(24),child:FilledButton(onPressed:ready?record:null,child:const Text('資産を記録する')))])));
}
class TreePainter extends CustomPainter {
  final Animation<double> wind;
  final int peak;
  TreePainter(this.wind,this.peak):super(repaint:wind);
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
      else {for(var i=0;i<9;i++){final theta=i*2.4+seed;final center=end+Offset(math.cos(theta)*20,math.sin(theta)*16);canvas.save();canvas.translate(center.dx,center.dy);canvas.rotate(theta+math.sin(wind.value*2*math.pi+i)*.1);canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:24,height:13),Paint()..color=const [Color(0xff67955f),Color(0xff95b97b),Color(0xff4f8256)][i%3]);canvas.restore();}}
    }
    branch(Offset.zero,110,0,0,1);
  }
  @override
  bool shouldRepaint(covariant TreePainter oldDelegate)=>oldDelegate.peak!=peak||oldDelegate.wind!=wind;
}
