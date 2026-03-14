import 'dart:math';
import '../../features/pond_builder/domain/pond_model.dart';

class AdvancedVolumeCalculator {
  /// Calculate volume of a rectangular prism (cm -> Liters).
  static double _rectVolume(double l, double w, double h) {
    return (l * w * h) / 1000.0;
  }

  /// Calculate volume of a cylinder (cm -> Liters). radius is l/2.
  static double _cylVolume(double d, double h) {
    final radius = d / 2.0;
    return (pi * radius * radius * h) / 1000.0;
  }

  /// Calculates the volume up to a specific water level `z` (cm) from the bottom.
  static double volumeAtHeight(PondModel pond, double z) {
    if (z <= 0) return 0.0;

    double grossVolume = 0.0;
    double currentBaseZ = 0.0;

    // Calculate level additions up to Z
    for (final level in pond.levels) {
      if (currentBaseZ >= z) break;

      final double levelTopZ = currentBaseZ + level.height;
      final double effectiveHeightInLevel = min(levelTopZ, z) - currentBaseZ;

      if (effectiveHeightInLevel > 0) {
        if (pond.shape == PondShapeType.cylindrical) {
          grossVolume += _cylVolume(level.length, effectiveHeightInLevel);
        } else {
          grossVolume += _rectVolume(level.length, level.width, effectiveHeightInLevel);
        }
      }
      currentBaseZ = levelTopZ;
    }

    // Subtract modifier displacement up to Z
    double displacement = 0.0;
    for (final mod in pond.modifiers) {
      if (mod.startHeight >= z) continue;

      final double modTopZ = mod.startHeight + mod.height;
      final double effectiveModHeight = min(modTopZ, z) - mod.startHeight;

      if (effectiveModHeight > 0) {
        // Assume modifiers are rectangular for simplicity, or we can use type logic later
        displacement += _rectVolume(mod.length, mod.width, effectiveModHeight);
      }
    }

    return max(0.0, grossVolume - displacement);
  }

  /// Calculate total physical gross volume (Liters)
  static double getGrossVolume(PondModel pond) {
    final double maxZ = pond.levels.fold(0.0, (sum, level) => sum + level.height);
    return volumeAtHeight(pond, maxZ);
  }

  /// Estimated Net Volume accounts for decor, substrate, etc. (Approx ~90% of gross)
  static double getEstimatedNetVolume(PondModel pond) {
    return getGrossVolume(pond) * 0.90;
  }

  /// Recommends a filter turnover rate per hour based on gross volume.
  static String getFilterTurnoverRecommendation(PondModel pond) {
    final v = getGrossVolume(pond);
    final minGph = v * 2; // For ponds/large setups, 2x to 4x is good
    final maxGph = v * 5; // For heavy stock or tanks, up to 5x
    return '${minGph.toStringAsFixed(0)}L - ${maxGph.toStringAsFixed(0)}L per hour';
  }

  /// Find height drop to drain X liters
  /// Use binary search or algebraic mapping since Area changes per level piecewise.
  /// A step-size binary search over height is the most robust generalized algorithm here.
  static double calculateDrainHeight(PondModel pond, double litersToRemove) {
    final maxZ = pond.levels.fold(0.0, (sum, level) => sum + level.height);
    final totalVolume = volumeAtHeight(pond, maxZ);
    final targetVolumeToKeep = max(0.0, totalVolume - litersToRemove);
    return _binarySearchWaterHeight(pond, targetVolumeToKeep, maxZ);
  }

  /// Find water height needed to contain exactly Y liters
  static double calculateWaterHeightToKeep(PondModel pond, double keepLiters) {
    final maxZ = pond.levels.fold(0.0, (sum, level) => sum + level.height);
    return _binarySearchWaterHeight(pond, keepLiters, maxZ);
  }

  static double _binarySearchWaterHeight(PondModel pond, double targetLiters, double maxZ) {
    final totalVolume = volumeAtHeight(pond, maxZ);
    if (targetLiters >= totalVolume) return maxZ;
    if (targetLiters <= 0) return 0.0;

    double low = 0.0;
    double high = maxZ;
    double currentZ = maxZ;

    // 50 iterations limit easily achieves float precision for heights under 100 meters
    for (int i = 0; i < 50; i++) {
      currentZ = (low + high) / 2.0;
      final vol = volumeAtHeight(pond, currentZ);
      
      if (vol < targetLiters) {
        low = currentZ;
      } else {
        high = currentZ;
      }
    }
    return currentZ; // in cm
  }
}
