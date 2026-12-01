import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
class AssetRepository {
  Future<SharedPreferences> get preferences => SharedPreferences.getInstance();
  Future<void> save(List<Map<String,dynamic>> history,int balance,int principal,int peak) async {
    final p=await preferences;
    await p.setString('history',jsonEncode(history));
    await p.setInt('balance',balance);
    await p.setInt('principal',principal);
    await p.setInt('peak',peak);
  }
}
