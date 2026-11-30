import 'dart:ui';

import '../data/store_layout.dart';
import '../models/product.dart';

class StoreRoute {
  const StoreRoute(this.nodeIds, this.points);

  final List<String> nodeIds;
  final List<Offset> points;
}

class StoreRouteFinder {
  const StoreRouteFinder();

  /// A start node can be supplied by a future robot position adapter.
  /// The app currently always passes [StoreLayout.entranceNodeId].
  StoreRoute? findRoute({
    required String startNodeId,
    required String destinationNodeId,
    Map<String, Offset> nodes = StoreLayout.nodes,
    Map<String, List<String>> connections = StoreLayout.connections,
    bool Function(Offset, Offset)? isWalkable,
  }) {
    final start = nodes[startNodeId];
    final destination = nodes[destinationNodeId];
    if (start == null || destination == null) return null;
    if (startNodeId == destinationNodeId) {
      return StoreRoute([startNodeId], [start]);
    }

    final canWalk = isWalkable ?? StoreLayout.isWalkableSegment;
    final open = <String>{startNodeId};
    final previous = <String, String>{};
    final cost = <String, double>{startNodeId: 0};
    final estimate = <String, double>{
      startNodeId: (start - destination).distance,
    };

    while (open.isNotEmpty) {
      final current = open.reduce(
        (best, candidate) =>
            estimate[candidate]! < estimate[best]! ? candidate : best,
      );
      if (current == destinationNodeId) {
        final ids = <String>[current];
        while (previous.containsKey(ids.last)) {
          ids.add(previous[ids.last]!);
        }
        final routeIds = ids.reversed.toList();
        return StoreRoute(
          List.unmodifiable(routeIds),
          List.unmodifiable(routeIds.map((id) => nodes[id]!)),
        );
      }

      open.remove(current);
      final currentPoint = nodes[current]!;
      for (final neighbor in connections[current] ?? const <String>[]) {
        final neighborPoint = nodes[neighbor];
        if (neighborPoint == null || !canWalk(currentPoint, neighborPoint)) {
          continue;
        }
        final nextCost =
            cost[current]! + (currentPoint - neighborPoint).distance;
        if (nextCost >= (cost[neighbor] ?? double.infinity)) continue;
        previous[neighbor] = current;
        cost[neighbor] = nextCost;
        estimate[neighbor] = nextCost + (neighborPoint - destination).distance;
        open.add(neighbor);
      }
    }
    return null;
  }
}

StoreRoute? routeToProduct(
  String productId, {
  String startNodeId = StoreLayout.entranceNodeId,
  StoreId storeId = StoreId.supermarket,
}) {
  final layout = StoreLayout.forStore(storeId);
  final location = layout.productLocations[productId];
  if (location == null) return null;
  return const StoreRouteFinder().findRoute(
    startNodeId: startNodeId,
    destinationNodeId: location.approachNodeId,
    nodes: layout.nodes,
    connections: layout.connections,
    isWalkable: layout.isWalkableSegment,
  );
}

List<String> directionsFor(StoreRoute route, StoreLocation location) {
  final instructions = <String>['Start at the store entrance'];
  for (var index = 1; index < route.points.length; index++) {
    final nodeId = route.nodeIds[index];
    if (nodeId == location.aisleNodeId) {
      instructions.add('Continue into aisle ${location.aisle}');
    }
    if (index == route.points.length - 1) continue;
    final before = route.points[index] - route.points[index - 1];
    final after = route.points[index + 1] - route.points[index];
    final cross = before.dx * after.dy - before.dy * after.dx;
    if (cross.abs() < 0.001) continue;
    if (nodeId == location.aisleNodeId) {
      instructions.add(
        cross > 0
            ? 'Turn right toward shelf ${location.shelf}'
            : 'Turn left toward shelf ${location.shelf}',
      );
    } else {
      instructions.add(
        cross > 0
            ? 'Turn right at the cross aisle'
            : 'Turn left at the cross aisle',
      );
    }
  }
  instructions.add('Your item is at shelf ${location.shelf}');
  return List.unmodifiable(instructions);
}
