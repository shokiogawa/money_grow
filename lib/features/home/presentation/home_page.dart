import 'package:flutter/material.dart';
import '../../garden/presentation/tree_painter.dart';
import '../../garden/presentation/wildlife_painter.dart';
import '../../../core/utils/currency.dart';
class HomePage extends StatelessWidget {
final int balance,peak,species; final String gain; final bool profitable; final Animation<double> wind; final VoidCallback onRecord,onTrends,onTrees;
const HomePage({super.key,required this.balance,required this.peak,required this.species,required this.gain,required this.profitable,required this.wind,required this.onRecord,required this.onTrends,required this.onTrees});
  Widget action(IconData icon,String label,VoidCallback onTap)=>Expanded(child:Card(child:InkWell(borderRadius:BorderRadius.circular(12),onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(vertical:16,horizontal:4),child:Column(children:[Icon(icon,color:const Color(0xff427b50)),const SizedBox(height:6),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:12))])))));
  @override
  Widget build(BuildContext context) {
    final milestones=[0,300000,2000000,8000000,15000000];
    final level=milestones.lastIndexWhere((n)=>peak>=n);
    final next=level==milestones.length-1?null:milestones[level+1];
    return Padding(padding:const EdgeInsets.all(16),child:Column(children:[
      const Text('総資産'),Text(yen(balance),style:const TextStyle(fontSize:36,fontWeight:FontWeight.bold)),
      Chip(label:Text(gain,style:TextStyle(color:profitable?Colors.green.shade800:Colors.red.shade800))),
      Expanded(child:Container(width:double.infinity,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xffdceef3),Color(0xffe8f0d5)])),child:RepaintBoundary(child:CustomPaint(painter:TreePainter(wind,peak,species),foregroundPainter:WildlifePainter(wind,peak),child:const SizedBox.expand())))),
      const SizedBox(height:12),
      Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
        Row(children:[Text('成長 Lv. ${level+1}',style:const TextStyle(fontWeight:FontWeight.bold)),const Spacer(),Flexible(child:Text(next==null?'最大成長':'次の成長 ${yen(next)}',textAlign:TextAlign.end))]),
        const SizedBox(height:8),LinearProgressIndicator(value:next==null?1.0:((peak-milestones[level])/(next-milestones[level])).clamp(0.0,1.0).toDouble())
      ]))),
      Row(children:[action(Icons.edit_note,'資産を記録する',onRecord),action(Icons.show_chart,'推移を見る',onTrends),action(Icons.park,'木を変更',onTrees)])
    ]));
  }
}
