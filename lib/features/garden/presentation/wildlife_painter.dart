import 'dart:math' as math;
import 'package:flutter/material.dart';

class WildlifePainter extends CustomPainter {
  final Animation<double> wind;
  final int peak;
  WildlifePainter(this.wind,this.peak):super(repaint:wind);
  @override
  void paint(Canvas canvas,Size size){
    final u=math.min(size.width/320,size.height/360);
    final t=wind.value*2*math.pi;
    canvas.save();
    canvas.translate(size.width/2,size.height*.85);
    canvas.scale(u);
    void oval(double x,double y,double w,double h,Color c)=>canvas.drawOval(Rect.fromCenter(center:Offset(x,y),width:w,height:h),Paint()..color=c);
    void line(double x,double y,double a,double b,Color c,double w)=>canvas.drawLine(Offset(x,y),Offset(a,b),Paint()..color=c..strokeWidth=w..strokeCap=StrokeCap.round);
    const brown=Color(0xff996b48),dark=Color(0xff49372d),cream=Color(0xfff4e5cd);
    void at(double x,double y,void Function() draw){canvas.save();canvas.translate(x,y);draw();canvas.restore();}
    // Butterfly: paired wings flap while following a looping flight path.
    at(-70+28*math.sin(t),-58+12*math.cos(2*t),(){
      final w=3+5*math.sin(4*t).abs();
      oval(-w/2,-2,w,10,const Color(0xffe6b85e));oval(w/2,-2,w,10,const Color(0xffe6b85e));line(0,-5,0,4,dark,1);
    });
    if(peak>=300000) {
      at(-78+18*math.sin(t),7-9*math.pow(math.sin(2*t),2).toDouble(),(){
      oval(0,0,22,14,cream);oval(8,-7,12,12,cream);oval(5,-17,4,14,cream);oval(10,-17,4,14,cream);oval(-12,-2,7,7,Colors.white);oval(11,-8,2,2,dark);
      });
    }
    if(peak>=1000000) {
      at(35+10*math.sin(t),-5-24*math.pow(math.sin(t),2).toDouble(),(){
      oval(10,-9,13,23,brown);oval(0,0,14,19,brown);oval(-5,-10,12,11,brown);oval(-7,-16,5,6,brown);oval(-8,-11,2,2,dark);oval(-3,3,7,10,cream);
      });
    }
    if(peak>=3000000) {
      at(85*math.cos(t),-100+17*math.sin(t),(){
      const blue=Color(0xff648c9e);
      oval(0,0,16,9,blue);oval(7,-4,8,8,blue);oval(10,-4,2,2,dark);
      line(11,-3,15,-2,const Color(0xffd9a14e),2);
      line(-2,0,-10,-8*math.cos(4*t),blue,4);
      });
    }
    if(peak>=5000000) {
      at(83+17*math.sin(t),5,(){
      for(var i=0;i<4;i++){final x=-12+i*7.0;line(x,0,x+3*math.sin(2*t+i*math.pi),14,brown,2.5);}
      oval(0,-6,33,17,brown);line(11,-8,17,-24,brown,8);oval(20,-25,14,9,brown);oval(15,-32,5,8,brown);oval(23,-26,2,2,dark);oval(-17,-10,6,6,cream);
      });
    }
    if(peak>=10000000) {
      at(-105+12*math.cos(t),-10,(){
      const fur=Color(0xff795b49);
      for(var i=0;i<4;i++){final x=-13+i*8.0;line(x,4,x+3*math.sin(2*t+i*math.pi),14,fur,6);}
      oval(0,-4,38,23,fur);oval(18,-10,19,18,fur);oval(12,-20,7,7,fur);oval(23,-20,7,7,fur);oval(25,-7,9,7,cream);oval(23,-13,2,2,dark);oval(29,-8,3,3,dark);
      });
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant WildlifePainter oldDelegate)=>oldDelegate.peak!=peak||oldDelegate.wind!=wind;
}
