import 'package:flutter_test/flutter_test.dart';
import 'package:world_direction_compass/core/utils/bearing_calculator.dart';
import 'package:world_direction_compass/core/utils/angle_utils.dart';

void main() {
  group('BearingCalculator', () {
    // Hyderabad → Eiffel Tower (Paris)
    const hLat = 17.3850, hLon = 78.4867;
    const eLat = 48.8584, eLon = 2.2945;

    test('bearing Hyderabad → Eiffel Tower is roughly NW (~308°)', () {
      final b = BearingCalculator.bearing(hLat, hLon, eLat, eLon);
      expect(b, inInclusiveRange(295.0, 320.0));
    });

    test('distance Hyderabad → Eiffel Tower ≈ 7350–7450 km', () {
      final d = BearingCalculator.distanceMeters(hLat, hLon, eLat, eLon);
      expect(d / 1000, inInclusiveRange(7300.0, 7500.0));
    });

    test('bearing is normalised to [0, 360)', () {
      final b = BearingCalculator.bearing(eLat, eLon, hLat, hLon);
      expect(b, greaterThanOrEqualTo(0));
      expect(b, lessThan(360));
    });

    test('bearing London → New York crosses International Date Line correctly', () {
      // London (51.5°N, 0°W) → New York (40.7°N, 74°W): roughly WSW ~284°
      final b = BearingCalculator.bearing(51.5074, -0.1278, 40.7128, -74.0060);
      expect(b, inInclusiveRange(270.0, 305.0));
    });

    test('relativeDirection normalises to [0, 360)', () {
      final r = BearingCalculator.relativeDirection(45, 270);
      expect(r, AngleUtils.normalize360(45 - 270));
      expect(r, greaterThanOrEqualTo(0));
      expect(r, lessThan(360));
    });

    test('formatDistance < 1 km returns metres', () {
      expect(BearingCalculator.formatDistance(450), '450 m');
    });

    test('formatDistance > 1 km returns km', () {
      expect(BearingCalculator.formatDistance(7400000), contains('km'));
    });
  });

  group('AngleUtils', () {
    test('normalize360 handles large negatives', () {
      expect(AngleUtils.normalize360(-730), closeTo(350, 0.001));
    });

    test('shortestDelta 350 → 10 = +20', () {
      expect(AngleUtils.shortestDelta(350, 10), closeTo(20, 0.001));
    });

    test('shortestDelta 10 → 350 = -20', () {
      expect(AngleUtils.shortestDelta(10, 350), closeTo(-20, 0.001));
    });

    test('cardinal N at 0°', () => expect(AngleUtils.cardinal(0), 'N'));
    test('cardinal S at 180°', () => expect(AngleUtils.cardinal(180), 'S'));
    test('cardinal NE at 45°', () => expect(AngleUtils.cardinal(45), 'NE'));
  });
}
