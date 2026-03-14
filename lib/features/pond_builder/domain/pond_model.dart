enum PondShapeType { rectangular, cylindrical, custom_multi_level }

enum ModifierType { island, cutout }

class PondLevel {
  final String id;
  final double length;
  final double width;
  final double height;

  PondLevel({
    required this.id,
    required this.length,
    required this.width,
    required this.height,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'length': length,
      'width': width,
      'height': height,
    };
  }

  factory PondLevel.fromMap(Map<String, dynamic> map) {
    return PondLevel(
      id: map['id'] ?? '',
      length: (map['length'] ?? 0).toDouble(),
      width: (map['width'] ?? 0).toDouble(),
      height: (map['height'] ?? 0).toDouble(),
    );
  }
}

class PondModifier {
  final String id;
  final ModifierType type;
  final double length;
  final double width;
  final double height;
  final double startHeight;

  PondModifier({
    required this.id,
    required this.type,
    required this.length,
    required this.width,
    required this.height,
    required this.startHeight,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'length': length,
      'width': width,
      'height': height,
      'startHeight': startHeight,
    };
  }

  factory PondModifier.fromMap(Map<String, dynamic> map) {
    return PondModifier(
      id: map['id'] ?? '',
      type: ModifierType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ModifierType.island,
      ),
      length: (map['length'] ?? 0).toDouble(),
      width: (map['width'] ?? 0).toDouble(),
      height: (map['height'] ?? 0).toDouble(),
      startHeight: (map['startHeight'] ?? 0).toDouble(),
    );
  }
}

class PondModel {
  final String id;
  final String userId;
  final String name;
  final PondShapeType shape;
  final List<PondLevel> levels;
  final List<PondModifier> modifiers;
  final DateTime createdAt;
  final String? imageUrl;
  
  // Alert Thresholds
  final double maxAmmonia;
  final double maxNitrate;
  final double minTemp;
  final double maxTemp;
  final int maxDaysWithoutTest;

  PondModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.shape,
    required this.levels,
    this.modifiers = const [],
    required this.createdAt,
    this.imageUrl,
    this.maxAmmonia = 0.25,
    this.maxNitrate = 40.0,
    this.minTemp = 24.0,
    this.maxTemp = 28.0,
    this.maxDaysWithoutTest = 7,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'shape': shape.name,
      'levels': levels.map((x) => x.toMap()).toList(),
      'modifiers': modifiers.map((x) => x.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'imageUrl': imageUrl,
      'maxAmmonia': maxAmmonia,
      'maxNitrate': maxNitrate,
      'minTemp': minTemp,
      'maxTemp': maxTemp,
      'maxDaysWithoutTest': maxDaysWithoutTest,
    };
  }

  factory PondModel.fromMap(Map<String, dynamic> map, String id) {
    return PondModel(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      shape: PondShapeType.values.firstWhere(
        (e) => e.name == map['shape'],
        orElse: () => PondShapeType.rectangular,
      ),
      levels: (map['levels'] as List? ?? [])
          .map((x) => PondLevel.fromMap(x))
          .toList(),
      modifiers: (map['modifiers'] as List? ?? [])
          .map((x) => PondModifier.fromMap(x))
          .toList(),
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
      imageUrl: map['imageUrl'],
      maxAmmonia: (map['maxAmmonia'] ?? 0.25).toDouble(),
      maxNitrate: (map['maxNitrate'] ?? 40.0).toDouble(),
      minTemp: (map['minTemp'] ?? 24.0).toDouble(),
      maxTemp: (map['maxTemp'] ?? 28.0).toDouble(),
      maxDaysWithoutTest: (map['maxDaysWithoutTest'] ?? 7).toInt(),
    );
  }
}
