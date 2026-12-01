import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'tree_painter.dart';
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
