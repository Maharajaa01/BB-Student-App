import 'package:bb_academy_parent/features/fees/data/fees_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeeMonth.daysLate', () {
    FeeMonth month({DateTime? due, DateTime? paidOn, double paid = 3000}) =>
        FeeMonth(dueDate: due, paidOn: paidOn, paid: paid, amount: 3000, status: 'Paid');

    test('paid after the due date counts the days late', () {
      final m = month(due: DateTime(2026, 11, 5), paidOn: DateTime(2026, 11, 12));
      expect(m.daysLate, 7);
      expect(m.paidLate, isTrue);
    });

    test('paid on or before the due date is on time', () {
      expect(month(due: DateTime(2026, 11, 5), paidOn: DateTime(2026, 11, 5)).paidLate, isFalse);
      expect(month(due: DateTime(2026, 11, 5), paidOn: DateTime(2026, 11, 4)).paidLate, isFalse);
    });

    test('unpaid or unknown dates are never late', () {
      expect(month(due: DateTime(2026, 11, 5)).paidLate, isFalse);
      expect(month(paidOn: DateTime(2026, 11, 12)).paidLate, isFalse);
      expect(month(due: DateTime(2026, 11, 5), paidOn: DateTime(2026, 11, 12), paid: 0).paidLate, isFalse);
    });
  });
}
