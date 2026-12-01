import 'package:flutter/material.dart';
import 'dart:math' as math;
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

