import 'package:flutter_test/flutter_test.dart';
import 'package:uas_rapor_sd/logic/grade_rules.dart';

void main() {
  group('GradeRules', () {
    test('menghitung nilai akhir, predikat B, dan tuntas sesuai contoh', () {
      final result = GradeRules.calculate(task1: 80, task2: 90, task3: 85, uts: 78, uas: 82);
      expect(result.finalScore, 82);
      expect(result.predicate, 'B');
      expect(result.passed, isTrue);
    });

    test('nilai akhir 74 dengan KKM 75 tidak tuntas', () {
      final result = GradeRules.calculate(task1: 74, task2: 74, task3: 74, uts: 74, uas: 74, kkm: 75);
      expect(result.finalScore, 74);
      expect(result.passed, isFalse);
    });

    test('menolak nilai di atas 100', () {
      expect(() => GradeRules.validateScore(105), throwsArgumentError);
    });

    test('menolak nilai negatif', () {
      expect(() => GradeRules.validateScore(-1), throwsArgumentError);
    });

    test('predikat A untuk nilai 90', () {
      final result = GradeRules.calculate(task1: 90, task2: 90, task3: 90, uts: 90, uas: 90);
      expect(result.predicate, 'A');
    });

    test('predikat C untuk nilai 70 dan D untuk nilai di bawah 70', () {
      expect(GradeRules.calculate(task1: 70, task2: 70, task3: 70, uts: 70, uas: 70).predicate, 'C');
      expect(GradeRules.calculate(task1: 60, task2: 60, task3: 60, uts: 60, uas: 60).predicate, 'D');
    });

    test('ranking mengutamakan rata-rata UAS jika nilai akhir sama', () {
      final items = ['A', 'B'];
      final ranked = GradeRules.rank<String>(
        items: items,
        averageFinal: (_) => 85,
        averageUas: (s) => s == 'A' ? 80 : 90,
      );
      expect(ranked, ['B', 'A']);
    });
  });
}
