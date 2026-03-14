enum ShapeType {
  rectangular,
  cylindrical,
  bowfront,
  custom,
}

abstract class ShapeVolumeStrategy {
  /// Calculates volume in Liters based on dimensions usually in cm.
  double calculateVolume(Map<String, double> dimensions);
}

class RectangularVolumeStrategy implements ShapeVolumeStrategy {
  @override
  double calculateVolume(Map<String, double> dimensions) {
    // Requires: length, width, depth (in cm)
    final length = dimensions['length'] ?? 0;
    final width = dimensions['width'] ?? 0;
    final depth = dimensions['depth'] ?? 0;
    
    // cm^3 to Liters
    return (length * width * depth) / 1000.0;
  }
}

class CylindricalVolumeStrategy implements ShapeVolumeStrategy {
  @override
  double calculateVolume(Map<String, double> dimensions) {
    // Requires: radius, depth (in cm)
    final radius = dimensions['radius'] ?? 0;
    final depth = dimensions['depth'] ?? 0;
    
    // pi * r^2 * h (cm^3 to Liters)
    return (3.14159 * radius * radius * depth) / 1000.0;
  }
}

class BowfrontVolumeStrategy implements ShapeVolumeStrategy {
  @override
  double calculateVolume(Map<String, double> dimensions) {
    // Requires: length, width (edges), depth, bowDepth (in cm)
    // Approximation for bowfront (rectangular part + cylindrical segment part)
    final length = dimensions['length'] ?? 0;
    final width = dimensions['width'] ?? 0; // side width
    final depth = dimensions['depth'] ?? 0;
    final bowDepth = dimensions['bowDepth'] ?? 0; // extra width at the center
    
    final rectangularVolume = (length * width * depth) / 1000.0;
    
    // Circle segment area approximation: (2/3) * w * h for parabola
    // Ellipse area approx: pi * (length/2) * bowDepth / 2
    final bowArea = 3.14159 * (length / 2) * bowDepth / 2;
    final bowVolume = (bowArea * depth) / 1000.0;
    
    return rectangularVolume + bowVolume;
  }
}

class VolumeCalculatorEngine {
  static double getVolume(ShapeType type, Map<String, double> dimensions) {
    ShapeVolumeStrategy strategy;
    switch (type) {
      case ShapeType.rectangular:
        strategy = RectangularVolumeStrategy();
        break;
      case ShapeType.cylindrical:
        strategy = CylindricalVolumeStrategy();
        break;
      case ShapeType.bowfront:
        strategy = BowfrontVolumeStrategy();
        break;
      case ShapeType.custom:
      default:
        // For custom, expect a direct 'volume' key or default to 0
        return dimensions['volume'] ?? 0.0;
    }
    return strategy.calculateVolume(dimensions);
  }
}

class UnitConverter {
  static double litersToUsGallons(double liters) {
    return liters * 0.264172;
  }

  static double litersToUkGallons(double liters) {
    return liters * 0.219969;
  }
}
