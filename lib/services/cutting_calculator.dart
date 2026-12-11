import '../models/design_piece.dart';

class CuttingResult {
  final double totalProfileLengthMm;
  final double totalGlassAreaSqM;
  final List<double> cutsMm;

  const CuttingResult({
    required this.totalProfileLengthMm,
    required this.totalGlassAreaSqM,
    required this.cutsMm,
  });
}

class CuttingCalculator {
  CuttingResult calculate(List<DesignPiece> pieces) {
    double totalProfile = 0;
    double totalGlass = 0;
    List<double> cuts = [];

    for (var piece in pieces) {
      double perimeter = 2 * (piece.width + piece.height);
      double area = (piece.width / 1000) * (piece.height / 1000);

      totalProfile += perimeter * piece.quantity;
      totalGlass += area * piece.quantity;

      for (int i = 0; i < piece.quantity; i++) {
        cuts.add(piece.width);
        cuts.add(piece.width);
        cuts.add(piece.height);
        cuts.add(piece.height);
      }
    }

    return CuttingResult(
      totalProfileLengthMm: totalProfile,
      totalGlassAreaSqM: totalGlass,
      cutsMm: cuts,
    );
  }
}
