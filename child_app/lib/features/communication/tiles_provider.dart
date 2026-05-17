import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_core/shared_core.dart';
import '../../core/providers/pairing_provider.dart';

final currentChildProfileProvider = StreamProvider<Child?>((ref) {
  final pairingState = ref.watch(pairingStateProvider);
  if (pairingState.childId == null) return Stream.value(null);

  final db = ref.watch(databaseRepositoryProvider);
  return db.children.watchChild(pairingState.childId!);
});

final childStreamProvider = StreamProvider.family<Child?, String>((
  ref,
  childId,
) {
  final db = ref.watch(databaseRepositoryProvider);
  return db.children.watchChild(childId);
});

final tilesProvider =
    StreamProvider.family<List<CommunicationTile>, TileCategory>((
      ref,
      category,
    ) {
      final db = ref.watch(databaseRepositoryProvider);
      final childAsync = ref.watch(currentChildProfileProvider);

      // We use a stream to watch for changes
      return childAsync.when(
        data: (child) {
          if (child == null) {
            return Stream.value(_getDefaultTiles(category));
          }
          return _watchTilesWithFallback(db, child.id, category);
        },
        loading: () => Stream.value(_getDefaultTiles(category)),
        error: (e, _) => Stream.value(_getDefaultTiles(category)),
      );
    });

List<CommunicationTile> _getDefaultTiles(TileCategory category) {
  switch (category) {
    case TileCategory.need:
      return CommunicationTile.needs;
    case TileCategory.feeling:
      return CommunicationTile.feelings;
    case TileCategory.solution:
      return CommunicationTile.solutions;
    case TileCategory.support:
      return [];
  }
}

final subTilesProvider = StreamProvider.family<List<CommunicationTile>, String>(
  (ref, parentTileId) {
    final db = ref.watch(databaseRepositoryProvider);
    final childAsync = ref.watch(currentChildProfileProvider);

    return childAsync.when(
      data: (child) {
        if (child == null) {
          // Return defaults based on the parent ID
          return Stream.value(
            CommunicationTile.defaultSolutions[parentTileId] ?? [],
          );
        }
        return _watchSubTilesWithFallback(db, child.id, parentTileId);
      },
      loading: () =>
          Stream.value(CommunicationTile.defaultSolutions[parentTileId] ?? []),
      error: (e, _) =>
          Stream.value(CommunicationTile.defaultSolutions[parentTileId] ?? []),
    );
  },
);

Stream<List<CommunicationTile>> _watchTilesWithFallback(
  DatabaseRepository db,
  String childId,
  TileCategory category,
) async* {
  yield _getDefaultTiles(category);
  try {
    await for (final tiles in db.tiles.watchTiles(childId, category)) {
      yield tiles;
    }
  } catch (_) {
    yield _getDefaultTiles(category);
  }
}

Stream<List<CommunicationTile>> _watchSubTilesWithFallback(
  DatabaseRepository db,
  String childId,
  String parentTileId,
) async* {
  final defaults = CommunicationTile.defaultSolutions[parentTileId] ?? [];
  yield defaults;
  try {
    await for (final tiles in db.tiles.watchSubTiles(childId, parentTileId)) {
      yield tiles.isEmpty ? defaults : tiles;
    }
  } catch (_) {
    yield defaults;
  }
}
