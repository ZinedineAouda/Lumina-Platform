import '../models/communication_tile.dart';

abstract class ITileRepository {
  Future<List<CommunicationTile>> getTilesByChildId(String childId, TileCategory category);
  Stream<List<CommunicationTile>> watchTiles(String childId, TileCategory category);
  Future<CommunicationTile> createTile(String childId, CommunicationTile tile);
  Future<CommunicationTile> updateTile(CommunicationTile tile);
  Future<void> deleteTile(String tileId);
  Future<void> resetToDefaults(String childId);
  Future<String> uploadTileImage(String fileName, List<int> bytes);
  Future<String> uploadAudio(String fileName, List<int> bytes);
  Future<List<CommunicationTile>> getSubTiles(String childId, String parentTileId);
  Stream<List<CommunicationTile>> watchSubTiles(String childId, String parentTileId);
  Stream<List<CommunicationTile>> watchAllTiles(String childId);
}
