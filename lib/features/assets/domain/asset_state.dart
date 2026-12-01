class AssetState {
  final List<Map<String,dynamic>> history;
  final int peak,species;
  const AssetState({this.history=const [],this.peak=0,this.species=0});
  int get balance=>history.isEmpty?0:history.last['amount'] as int;
  int get principal=>history.isEmpty?0:history.last['principal'] as int;
}
