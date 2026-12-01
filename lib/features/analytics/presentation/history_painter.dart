import 'package:flutter/material.dart';
import 'dart:math' as math;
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
