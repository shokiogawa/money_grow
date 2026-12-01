import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_shell.dart';
import 'core/theme/app_theme.dart';
import 'features/assets/presentation/asset_entry_page.dart';
import 'features/garden/presentation/tree_selection_page.dart';
class MoneyGrowApp extends StatefulWidget {
  const MoneyGrowApp({super.key});
  @override State<MoneyGrowApp> createState()=>_MoneyGrowAppState();
}
class _MoneyGrowAppState extends State<MoneyGrowApp>{
  late final router=GoRouter(routes:[
    GoRoute(path:'/',builder:(_,__)=>const Garden(),routes:[
      GoRoute(path:'record',builder:(_,s){final a=s.extra as List<int>;return AssetDialog(balance:a[0],principal:a[1]);}),
      GoRoute(path:'trees',builder:(_,s)=>s.extra as TreeSelection),
    ]),
  ]);
  @override void dispose(){router.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>MaterialApp.router(debugShowCheckedModeBanner:false,theme:appTheme,routerConfig:router);
}
