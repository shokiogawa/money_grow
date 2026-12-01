import 'package:flutter/material.dart';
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
