import 'package:flutter_test/flutter_test.dart';
import 'package:mr_app/core/utils/risk_calculator.dart';

void main() {
  group('RiskCalculator (Standar Matriks 5x5 BPKP)', () {
    test('Skor Matriks 5x5 sesuai Peta Risiko BPKP', () {
      expect(RiskCalculator.calculateScore(1, 1), 1);
      expect(RiskCalculator.calculateScore(4, 4), 19);
      expect(RiskCalculator.calculateScore(5, 5), 25);
      expect(RiskCalculator.calculateScore(1, 5), 20);
      expect(RiskCalculator.calculateScore(5, 1), 9);
      expect(RiskCalculator.calculateScore(3, 3), 14);
    });

    test('Perhitungan Modus responden KKKA & Form 1.a', () {
      // Data RSO1 dari MR.xlsx: [4,5,5,4,4,4,5,4,4,4] => Modus 4
      expect(RiskCalculator.calculateMode([4, 5, 5, 4, 4, 4, 5, 4, 4, 4]), 4);
      // Data ROO1 dari MR.xlsx: [5,5,5,4,4,4,5,5,5,3] => Modus 5
      expect(RiskCalculator.calculateMode([5, 5, 5, 4, 4, 4, 5, 5, 5, 3]), 5);
      // Kosong / nol semua => 0
      expect(RiskCalculator.calculateMode([0, 0, 0]), 0);
    });

    test('Simpulan CEE Form 1.a', () {
      expect(RiskCalculator.ceeQuestionConclusion(3), 'Memadai');
      expect(RiskCalculator.ceeQuestionConclusion(4), 'Memadai');
      expect(RiskCalculator.ceeQuestionConclusion(2), 'Kurang Memadai');
      expect(RiskCalculator.ceeSubUnsurConclusion([3, 4, 3]), 'Memadai');
      expect(RiskCalculator.ceeSubUnsurConclusion([3, 2, 4]), 'Kurang Memadai');
    });
  });
}
