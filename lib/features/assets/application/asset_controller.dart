import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/asset_repository.dart';
import '../domain/asset_state.dart';

final assetRepositoryProvider=Provider<AssetRepository>((ref){
  final repository=AssetRepository();
  ref.onDispose(()=>repository.close());
  return repository;
});
final assetControllerProvider=AsyncNotifierProvider<AssetController,AssetState>(AssetController.new);
class AssetController extends AsyncNotifier<AssetState>{
  AssetRepository get repository=>ref.read(assetRepositoryProvider);
  @override
  Future<AssetState> build()=>ref.watch(assetRepositoryProvider).load();
  Future<void> record(Map<String,dynamic> row) async {
    await repository.record(row);
    state=AsyncData(await repository.load());
  }
  Future<void> selectTree(int species) async {
    await repository.selectTree(species);
    state=AsyncData(await repository.load());
  }
}
