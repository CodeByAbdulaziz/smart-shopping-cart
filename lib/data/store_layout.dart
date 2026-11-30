import 'dart:ui';

import '../models/product.dart';

class StoreShelf {
  const StoreShelf({
    required this.bounds,
    required this.department,
    required this.labelPoint,
  });

  final Rect bounds;
  final String department;
  final Offset labelPoint;
}

class StoreLocation {
  const StoreLocation({
    required this.department,
    required this.aisle,
    required this.shelf,
    required this.position,
    required this.approachNodeId,
    required this.aisleNodeId,
  });

  final String department;
  final int aisle;
  final int shelf;
  final Offset position;
  final String approachNodeId;
  final String aisleNodeId;
}

/// Central demo-floor configuration. Coordinates use a fixed, unmirrored map space.
class StoreLayout {
  const StoreLayout._();

  static StoreFloorPlan forStore(StoreId storeId) =>
      storeId == StoreId.equipment ? equipmentFloorPlan : supermarketFloorPlan;

  static const Size mapSize = Size(1000, 700);
  static const Rect floorBounds = Rect.fromLTWH(36, 36, 928, 628);
  static const String entranceNodeId = 'entrance';

  static const shelves = <StoreShelf>[
    StoreShelf(
      bounds: Rect.fromLTWH(280, 190, 60, 275),
      department: 'Dairy',
      labelPoint: Offset(310, 170),
    ),
    StoreShelf(
      bounds: Rect.fromLTWH(460, 190, 60, 275),
      department: 'Drinks',
      labelPoint: Offset(490, 170),
    ),
    StoreShelf(
      bounds: Rect.fromLTWH(640, 190, 60, 275),
      department: 'Snacks',
      labelPoint: Offset(670, 170),
    ),
  ];

  static const nodes = <String, Offset>{
    'entrance': Offset(500, 620),
    'lobby': Offset(500, 560),
    'south_west': Offset(130, 500),
    'south_a2': Offset(420, 500),
    'south_a3': Offset(600, 500),
    'south_a4': Offset(780, 500),
    'south_east': Offset(870, 500),
    'north_west': Offset(130, 145),
    'north_a2': Offset(420, 145),
    'north_a3': Offset(600, 145),
    'north_a4': Offset(780, 145),
    'north_east': Offset(870, 145),
    'a2_250': Offset(420, 250),
    'a3_220': Offset(600, 220),
    'a3_400': Offset(600, 400),
    'a4_260': Offset(780, 260),
    'a4_400': Offset(780, 400),
    'checkout': Offset(795, 135),
    'product_P001': Offset(350, 250),
    'product_P002': Offset(540, 220),
    'product_P003': Offset(540, 400),
    'product_P004': Offset(720, 260),
    'product_P005': Offset(720, 400),
  };

  static const connections = <String, List<String>>{
    'entrance': ['lobby'],
    'lobby': ['entrance', 'south_a2', 'south_a3'],
    'south_west': ['south_a2'],
    'south_a2': ['south_west', 'south_a3', 'lobby', 'a2_250'],
    'south_a3': ['south_a2', 'south_a4', 'lobby', 'a3_400'],
    'south_a4': ['south_a3', 'south_east', 'a4_400'],
    'south_east': ['south_a4'],
    'north_west': ['north_a2'],
    'north_a2': ['north_west', 'north_a3', 'a2_250'],
    'north_a3': ['north_a2', 'north_a4', 'a3_220'],
    'north_a4': ['north_a3', 'north_east', 'a4_260', 'checkout'],
    'north_east': ['north_a4'],
    'a2_250': ['south_a2', 'north_a2', 'product_P001'],
    'a3_220': ['north_a3', 'a3_400', 'product_P002'],
    'a3_400': ['a3_220', 'south_a3', 'product_P003'],
    'a4_260': ['north_a4', 'a4_400', 'product_P004'],
    'a4_400': ['a4_260', 'south_a4', 'product_P005'],
    'checkout': ['north_a4'],
    'product_P001': ['a2_250'],
    'product_P002': ['a3_220'],
    'product_P003': ['a3_400'],
    'product_P004': ['a4_260'],
    'product_P005': ['a4_400'],
  };

  static const productLocations = <String, StoreLocation>{
    'P001': StoreLocation(
      department: 'Dairy',
      aisle: 2,
      shelf: 1,
      position: Offset(350, 250),
      approachNodeId: 'product_P001',
      aisleNodeId: 'a2_250',
    ),
    'P002': StoreLocation(
      department: 'Drinks',
      aisle: 3,
      shelf: 2,
      position: Offset(540, 220),
      approachNodeId: 'product_P002',
      aisleNodeId: 'a3_220',
    ),
    'P003': StoreLocation(
      department: 'Drinks',
      aisle: 3,
      shelf: 3,
      position: Offset(540, 400),
      approachNodeId: 'product_P003',
      aisleNodeId: 'a3_400',
    ),
    'P004': StoreLocation(
      department: 'Snacks',
      aisle: 4,
      shelf: 1,
      position: Offset(720, 260),
      approachNodeId: 'product_P004',
      aisleNodeId: 'a4_260',
    ),
    'P005': StoreLocation(
      department: 'Snacks',
      aisle: 4,
      shelf: 2,
      position: Offset(720, 400),
      approachNodeId: 'product_P005',
      aisleNodeId: 'a4_400',
    ),
  };

  static bool isWalkableSegment(Offset start, Offset end) =>
      supermarketFloorPlan.isWalkableSegment(start, end);

  static bool _segmentIntersects(Offset start, Offset end, Rect rect) {
    var low = 0.0;
    var high = 1.0;
    final delta = end - start;
    for (final (p, q) in [
      (-delta.dx, start.dx - rect.left),
      (delta.dx, rect.right - start.dx),
      (-delta.dy, start.dy - rect.top),
      (delta.dy, rect.bottom - start.dy),
    ]) {
      if (p == 0) {
        if (q < 0) return false;
      } else {
        final ratio = q / p;
        if (p < 0) {
          if (ratio > high) return false;
          if (ratio > low) low = ratio;
        } else {
          if (ratio < low) return false;
          if (ratio < high) high = ratio;
        }
      }
    }
    return low <= high;
  }
}

/// All floor geometry, obstacles, navigation nodes, and product positions are
/// editable here. Coordinates never change with the interface language.
class StoreFloorPlan {
  const StoreFloorPlan({
    required this.storeId,
    required this.shelves,
    required this.nodes,
    required this.connections,
    required this.productLocations,
    this.checkout = const Rect.fromLTWH(705, 55, 180, 62),
  });
  final StoreId storeId;
  final List<StoreShelf> shelves;
  final Map<String, Offset> nodes;
  final Map<String, List<String>> connections;
  final Map<String, StoreLocation> productLocations;
  final Rect checkout;
  List<Rect> get obstacles => [...shelves.map((s) => s.bounds), checkout];

  /// Reject even tangent contact with obstacles and reserve 8 map units for
  /// route stroke clearance. The graph defines the allowed walkable paths.
  bool isWalkableSegment(Offset a, Offset b) =>
      StoreLayout.floorBounds.deflate(8).contains(a) &&
      StoreLayout.floorBounds.deflate(8).contains(b) &&
      obstacles.every(
        (rect) => !StoreLayout._segmentIntersects(a, b, rect.inflate(8)),
      );
}

const supermarketFloorPlan = StoreFloorPlan(
  storeId: StoreId.supermarket,
  shelves: StoreLayout.shelves,
  nodes: StoreLayout.nodes,
  connections: StoreLayout.connections,
  productLocations: StoreLayout.productLocations,
);

const _equipmentLocations = <String, StoreLocation>{
  'E001': StoreLocation(
    department: 'Tools & workshop',
    aisle: 1,
    shelf: 1,
    position: Offset(430, 195),
    approachNodeId: 'product_E001',
    aisleNodeId: 'a1',
  ),
  'E006': StoreLocation(
    department: 'Accessories & spare parts',
    aisle: 3,
    shelf: 6,
    position: Offset(570, 415),
    approachNodeId: 'product_E006',
    aisleNodeId: 'a3',
  ),
  'E008': StoreLocation(
    department: 'Tools & workshop',
    aisle: 1,
    shelf: 1,
    position: Offset(430, 172),
    approachNodeId: 'product_E008',
    aisleNodeId: 'a1',
  ),
  'E009': StoreLocation(
    department: 'Tools & workshop',
    aisle: 1,
    shelf: 1,
    position: Offset(430, 211),
    approachNodeId: 'product_E009',
    aisleNodeId: 'a1',
  ),
  'E010': StoreLocation(
    department: 'Tools & workshop',
    aisle: 1,
    shelf: 1,
    position: Offset(430, 226),
    approachNodeId: 'product_E010',
    aisleNodeId: 'a1',
  ),
  'E011': StoreLocation(
    department: 'Computer accessories',
    aisle: 5,
    shelf: 8,
    position: Offset(430, 90),
    approachNodeId: 'product_E011',
    aisleNodeId: 'north',
  ),
  'E012': StoreLocation(
    department: 'Development boards',
    aisle: 4,
    shelf: 9,
    position: Offset(570, 506),
    approachNodeId: 'product_E012',
    aisleNodeId: 'a4',
  ),
  'E013': StoreLocation(
    department: 'Development boards',
    aisle: 4,
    shelf: 9,
    position: Offset(570, 525),
    approachNodeId: 'product_E013',
    aisleNodeId: 'a4',
  ),
  'E014': StoreLocation(
    department: 'Development boards',
    aisle: 4,
    shelf: 9,
    position: Offset(570, 545),
    approachNodeId: 'product_E014',
    aisleNodeId: 'a4',
  ),
};

const _equipmentAisleConnections = <String, List<String>>{
  'entrance': ['lobby'],
  'lobby': ['entrance', 'a4'],
  'a4': ['lobby', 'a3'],
  'a3': ['a4', 'a2'],
  'a2': ['a3', 'a1'],
  'a1': ['a2', 'north'],
  'north': ['a1', 'checkout'],
  'checkout': ['north'],
};

final equipmentFloorPlan = StoreFloorPlan(
  storeId: StoreId.equipment,
  checkout: const Rect.fromLTWH(700, 60, 180, 62),
  shelves: const [
    StoreShelf(
      bounds: Rect.fromLTWH(160, 160, 250, 70),
      department: 'Tools & workshop',
      labelPoint: Offset(285, 143),
    ),
    StoreShelf(
      bounds: Rect.fromLTWH(590, 380, 250, 70),
      department: 'Accessories & spare parts',
      labelPoint: Offset(715, 363),
    ),
    StoreShelf(
      bounds: Rect.fromLTWH(160, 65, 250, 55),
      department: 'Computer accessories',
      labelPoint: Offset(285, 48),
    ),
    StoreShelf(
      bounds: Rect.fromLTWH(590, 490, 250, 70),
      department: 'Development boards',
      labelPoint: Offset(715, 473),
    ),
  ],
  nodes: Map.unmodifiable({
    'entrance': const Offset(500, 620),
    'lobby': const Offset(500, 585),
    'a1': const Offset(500, 195),
    'a2': const Offset(500, 305),
    'a3': const Offset(500, 415),
    'a4': const Offset(500, 525),
    'north': const Offset(500, 90),
    'checkout': const Offset(680, 90),
    for (final location in _equipmentLocations.values)
      location.approachNodeId: location.position,
  }),
  connections: Map<String, List<String>>.unmodifiable({
    for (final aisle in _equipmentAisleConnections.entries)
      aisle.key: List<String>.unmodifiable([
        ...aisle.value,
        for (final location in _equipmentLocations.values)
          if (location.aisleNodeId == aisle.key) location.approachNodeId,
      ]),
    for (final location in _equipmentLocations.values)
      location.approachNodeId: List<String>.unmodifiable([
        location.aisleNodeId,
      ]),
  }),
  productLocations: _equipmentLocations,
);
