class GradeResult {
  final int finalScore;
  final String predicate;
  final bool passed;

  const GradeResult({required this.finalScore, required this.predicate, required this.passed});
}

class GradeRules {
  static void validateScore(num value) {
    if (!value.isFinite || value < 0 || value > 100) {
      throw ArgumentError('Nilai harus berada di antara 0 sampai 100.');
    }
  }

  static GradeResult calculate({
    required num task1, required num task2, required num task3,
    required num uts, required num uas, num kkm = 75,
  }) {
    for (final value in [task1, task2, task3, uts, uas, kkm]) {
      validateScore(value);
    }
    final averageTask = (task1 + task2 + task3) / 3;
    final score = (averageTask * 0.30 + uts * 0.30 + uas * 0.40).round();
    final predicate = score >= 90 ? 'A' : score >= 80 ? 'B' : score >= 70 ? 'C' : 'D';
    return GradeResult(finalScore: score, predicate: predicate, passed: score >= kkm);
  }

  static List<T> rank<T>({
    required List<T> items,
    required double Function(T) averageFinal,
    required double Function(T) averageUas,
  }) {
    final result = [...items];
    result.sort((a, b) {
      final byFinal = averageFinal(b).compareTo(averageFinal(a));
      if (byFinal != 0) return byFinal;
      return averageUas(b).compareTo(averageUas(a));
    });
    return result;
  }
}
