import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../domain/asset_state.dart';

class AssetRepository extends GeneratedDatabase {
  AssetRepository([QueryExecutor? executor]):super(executor??LazyDatabase(() async {
    final dir=await getApplicationDocumentsDirectory();
    return NativeDatabase.createInBackground(File(p.join(dir.path,'money_grow.sqlite')));
  }));
  @override
  int get schemaVersion=>1;
  @override
  Iterable<TableInfo<Table, dynamic>> get allTables=>const [];
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities=>const [];
  @override
  MigrationStrategy get migration=>MigrationStrategy(onCreate:(_) async {
    await customStatement('CREATE TABLE asset_records (date TEXT PRIMARY KEY, amount INTEGER NOT NULL, principal INTEGER NOT NULL)');
    await customStatement('CREATE TABLE garden_settings (id INTEGER PRIMARY KEY, peak INTEGER NOT NULL, species INTEGER NOT NULL)');
    await customStatement('INSERT INTO garden_settings VALUES (1,0,0)');
  });
  Future<AssetState> load() async {
    final rows=await customSelect('SELECT date, amount, principal FROM asset_records ORDER BY date').get();
    final settings=await customSelect('SELECT peak,species FROM garden_settings WHERE id=1').getSingle();
    return AssetState(history:rows.map((r)=>r.data).toList(),peak:settings.read<int>('peak'),species:settings.read<int>('species'));
  }
  Future<void> record(Map<String,dynamic> row) async {
    await transaction(() async {
      await customStatement('INSERT OR REPLACE INTO asset_records VALUES (?,?,?)',[(row['date'] as String).substring(0,10),row['amount'],row['principal']]);
      await customStatement('UPDATE garden_settings SET peak=max(peak,?) WHERE id=1',[row['amount']]);
    });
  }
  Future<void> selectTree(int species)=>customStatement('UPDATE garden_settings SET species=? WHERE id=1',[species]);
}
