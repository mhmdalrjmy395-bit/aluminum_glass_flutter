import 'package:flutter_test/flutter_test.dart';
import 'package:aluminum_glass_flutter/models/design_piece.dart';
import 'package:aluminum_glass_flutter/services/cutting_calculator.dart';

void main() {
  group('CuttingCalculator Tests', () {
    test('Calculates profile lengths and glass area correctly', () {
      final calculator = CuttingCalculator();
      final List<DesignPiece> pieces = [
        DesignPiece(
          id: 1,
          projectId: 1,
          type: PieceType.glass,
          name: 'نافذة زجاجية',
          x: 0,
          y: 0,
          width: 1000, // 1000 mm = 1 m
          height: 2000, // 2000 mm = 2 m
          quantity: 1,
        ),
      ];

      final result = calculator.calculate(pieces);

      // Perimeter = 2 * (1000 + 2000) = 6000 mm
      expect(result.totalProfileLengthMm, 6000.0);

      // Area = (1.0m) * (2.0m) = 2.0 sq meters
      expect(result.totalGlassAreaSqM, 2.0);

      // Cuts: width (1000) x2, height (2000) x2
      expect(result.cutsMm, [1000.0, 1000.0, 2000.0, 2000.0]);
    });
  });
}
