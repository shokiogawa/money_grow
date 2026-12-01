import 'package:flutter/material.dart';
import 'history_painter.dart';
import '../../../core/utils/currency.dart';
class AnalyticsPage extends StatelessWidget {
final int balance,principal,metric,period; final List<Map<String,dynamic>> history; final ValueChanged<int> onMetric,onPeriod;
const AnalyticsPage({super.key,required this.balance,required this.principal,required this.metric,required this.period,required this.history,required this.onMetric,required this.onPeriod});
int valueOf(Map<String,dynamic> e)=>metric==0?e['amount'] as int:metric==1?e['principal'] as int:(e['amount'] as int)-(e['principal'] as int);
@override
  Widget build(BuildContext context) {
    final rows=history;
    return Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('総資産')),ButtonSegment(value:1,label:Text('元本')),ButtonSegment(value:2,label:Text('運用益'))],selected:{metric},onSelectionChanged:(v)=>onMetric(v.first)),
      const SizedBox(height:12),Text(yen(metric==0?balance:metric==1?principal:balance-principal),style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold),textAlign:TextAlign.center),
      Wrap(alignment:WrapAlignment.center,spacing:4,children:List.generate(5,(i)=>ChoiceChip(label:Text(['1ヶ月','3ヶ月','6ヶ月','1年','全期間'][i]),selected:period==i,onSelected:(_)=>onPeriod(i)))),
      Card(child:Padding(padding:const EdgeInsets.all(12),child:SizedBox(height:160,child:rows.isEmpty?const Center(child:Text('記録がありません')):CustomPaint(painter:HistoryPainter(rows.map((e)=>{'date':e['date'],'amount':valueOf(e)}).toList()))))),
      const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Text('記録履歴',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))),
      Expanded(child:ListView.builder(itemCount:rows.length,itemBuilder:(context,i){final e=rows[rows.length-1-i];return Card(child:ListTile(leading:const Icon(Icons.calendar_today),title:Text((e['date'] as String).substring(0,10)),trailing:Text(yen(valueOf(e)),style:const TextStyle(fontWeight:FontWeight.bold))));}))
    ]));
  }
}
