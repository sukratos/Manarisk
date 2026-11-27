import '../constants/bpkp_constants.dart';

class RiskCalculator {
  /// Menghitung skor risiko (1-25) sesuai Matriks 5x5 BPKP.
  static int calculateScore(int likelihood, int impact) {
    final k = likelihood.clamp(1, 5);
    final d = impact.clamp(1, 5);
    return BpkpConstants.riskMatrix5x5[k - 1][d - 1];
  }

  /// Menghitung Modus (nilai yang paling sering muncul) dari daftar jawaban responden.
  /// Jika seri (tie), mengambil nilai tertinggi (pendekatan konservatif manajemen risiko).
  /// Mengembalikan 0 jika belum ada nilai valid (> 0).
  static int calculateMode(List<int> values) {
    final valid = values.where((v) => v > 0).toList();
    if (valid.isEmpty) return 0;

    final freq = <int, int>{};
    for (final v in valid) {
      freq[v] = (freq[v] ?? 0) + 1;
    }

    int bestVal = valid.first;
    int bestCount = 0;
    freq.forEach((val, count) {
      if (count > bestCount || (count == bestCount && val > bestVal)) {
        bestCount = count;
        bestVal = val;
      }
    });
    return bestVal;
  }

  /// Simpulan per pertanyaan Form 1.a:
  /// Modus 3 atau 4 => "Memadai", Modus 1 atau 2 => "Kurang Memadai", 0 => "Belum Dinilai"
  static String ceeQuestionConclusion(int mode) {
    if (mode <= 0) return 'Belum Dinilai';
    return mode >= 3 ? 'Memadai' : 'Kurang Memadai';
  }

  /// Simpulan per sub-unsur Form 1.a:
  /// "Memadai" hanya jika SEMUA pertanyaan pada sub-unsur tersebut "Memadai".
  static String ceeSubUnsurConclusion(List<int> questionModes) {
    if (questionModes.isEmpty || questionModes.every((m) => m <= 0)) {
      return 'Belum Dinilai';
    }
    if (questionModes.any((m) => m > 0 && m < 3)) {
      return 'Kurang Memadai';
    }
    if (questionModes.any((m) => m <= 0)) {
      return 'Sebagian Dinilai';
    }
    return 'Memadai';
  }

  /// Apakah risiko melampaui Selera Risiko (harus ditangani sebagai prioritas)?
  static bool exceedsAppetite(int score, {int appetite = BpkpConstants.defaultRiskAppetite}) {
    return score >= appetite;
  }
}
