import 'package:flutter/material.dart';
import 'app_shell.dart';
import 'core/theme/app_theme.dart';
class MoneyGrowApp extends StatelessWidget { const MoneyGrowApp({super.key}); @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,theme:appTheme,home:const Garden()); }
