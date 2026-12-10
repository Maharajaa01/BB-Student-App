import '../../../core/utils/ist.dart';
import '../../../core/utils/json.dart';
import '../../home/data/dashboard_models.dart';

class Receipt {
  const Receipt({
    required this.receiptNo,
    this.date,
    this.amount,
    this.discount,
    this.paymentMethod,
    this.months = const [],
    this.noFee = false,
    this.download,
  });

  final String receiptNo;
  final DateTime? date;
  final double? amount;
  final double? discount;
  final String? paymentMethod;
  final List<String> months;
  final bool noFee;

  /// Server-relative PDF URL.
  final String? download;

  /// Safe file name: receipt numbers can contain "/".
  String get fileName => 'Receipt-${receiptNo.replaceAll(RegExp(r'[^\w.-]+'), '-')}.pdf';

  static Receipt? tryParse(J j) {
    final no = j.str('receipt_no');
    if (no == null) return null;
    return Receipt(
      receiptNo: no,
      date: j.date('date'),
      amount: j.dbl('amount'),
      discount: j.dbl('discount'),
      paymentMethod: j.str('payment_method'),
      months: j.strings('months'),
      noFee: j.boolean('no_fee'),
      download: j.str('download'),
    );
  }

  static List<Receipt> listFrom(J j, String key) => [
        for (final r in j.list(key))
          ?tryParse(r),
      ];
}

class FeeMonth {
  const FeeMonth({
    this.month,
    this.label,
    this.dueDate,
    this.amount,
    this.paid,
    this.discount,
    this.outstanding,
    this.paidOn,
    this.isDue = false,
    this.status,
  });

  final String? month;
  final String? label;
  final DateTime? dueDate;
  final double? amount;
  final double? paid;
  final double? discount;
  final double? outstanding;
  final DateTime? paidOn;
  final bool isDue;
  final String? status;

  factory FeeMonth.fromJson(J j) => FeeMonth(
        month: j.str('month'),
        label: j.str('label'),
        dueDate: j.date('due_date'),
        amount: j.dbl('amount'),
        paid: j.dbl('paid'),
        discount: j.dbl('discount'),
        outstanding: j.dbl('outstanding'),
        paidOn: j.date('paid_on'),
        isDue: j.boolean('is_due'),
        status: j.str('status'),
      );
}

enum FeeGroup { due, paid, upcoming }

extension FeeMonthLate on FeeMonth {
  /// Whole days the payment came after the due date; 0 when on time,
  /// unpaid, or the dates are unknown.
  int get daysLate {
    final paid = paidOn, due = dueDate;
    if (paid == null || due == null || (this.paid ?? 0) <= 0) return 0;
    final d = DateTime(paid.year, paid.month, paid.day).difference(DateTime(due.year, due.month, due.day)).inDays;
    return d > 0 ? d : 0;
  }

  bool get paidLate => daysLate > 0;

  /// Whole days an unpaid (or part-paid) month is past its due date; 0 when
  /// nothing is outstanding, it is not yet due, or the due date is unknown.
  int daysOverdue([DateTime? today]) {
    final due = dueDate;
    if (due == null || (outstanding ?? 0) <= 0) return 0;
    final now = today ?? Ist.wallClock(DateTime.now());
    final d = DateTime(now.year, now.month, now.day).difference(DateTime(due.year, due.month, due.day)).inDays;
    return d > 0 ? d : 0;
  }
}

extension FeeMonthGroup on FeeMonth {
  FeeGroup get group => switch (status) {
        'Overdue' || 'Partially paid' || 'Due today' => FeeGroup.due,
        'Upcoming' => FeeGroup.upcoming,
        _ => isDue && (outstanding ?? 0) > 0 ? FeeGroup.due : FeeGroup.paid,
      };
}

class YearlyPlan {
  const YearlyPlan({this.amount, this.pending, this.payments = const []});

  final double? amount;
  final double? pending;
  final List<({DateTime? date, double? amount})> payments;

  static YearlyPlan? tryParse(J? j) {
    if (j == null || j.isEmpty) return null;
    return YearlyPlan(
      amount: j.dbl('amount'),
      pending: j.dbl('pending'),
      payments: [for (final p in j.list('payments')) (date: p.date('date'), amount: p.dbl('amount'))],
    );
  }
}

/// Whether the parent can pay in the app, and what for.
class OnlinePayment {
  const OnlinePayment({this.enabled = false, this.payable = const [], this.yearlyAmount});

  final bool enabled;

  /// Labels of the months that can be paid, oldest first. They are paid in
  /// order: a month goes with every month before it.
  final List<String> payable;

  /// Set for a yearly fees student: what is pending on the plan.
  final double? yearlyAmount;

  bool get isYearly => yearlyAmount != null;

  bool get canPay => enabled && (isYearly ? yearlyAmount! >= 1 : payable.isNotEmpty);

  static OnlinePayment fromJson(J? j) {
    if (j == null || j.isEmpty) return const OnlinePayment();
    return OnlinePayment(
      enabled: j.boolean('enabled'),
      payable: j.strings('payable'),
      yearlyAmount: j.dbl('yearly_amount'),
    );
  }
}

class FeesData {
  const FeesData({
    this.academicYear,
    this.monthlyFee,
    this.dueDay,
    this.dueNow = 0,
    this.overdueMonths = 0,
    this.upcomingTotal,
    this.nextDue,
    this.scholarship = false,
    this.yearlyPlan,
    this.months = const [],
    this.recentReceipts = const [],
    this.onlinePayment = const OnlinePayment(),
  });

  final String? academicYear;
  final double? monthlyFee;
  final int? dueDay;
  final double dueNow;
  final int overdueMonths;
  final double? upcomingTotal;
  final NextDue? nextDue;
  final bool scholarship;
  final YearlyPlan? yearlyPlan;
  final List<FeeMonth> months;
  final List<Receipt> recentReceipts;
  final OnlinePayment onlinePayment;

  /// The months that can be paid online, oldest first.
  List<FeeMonth> get payableMonths => [
    for (final label in onlinePayment.payable) ?months.where((m) => m.label == label).firstOrNull,
  ];

  factory FeesData.fromJson(J j) {
    final s = j.obj('summary');
    return FeesData(
      academicYear: j.str('academic_year'),
      monthlyFee: s.dbl('monthly_fee'),
      dueDay: s.integer('due_day'),
      dueNow: s.dbl('due_now') ?? 0,
      overdueMonths: s.integer('overdue_months') ?? 0,
      upcomingTotal: s.dbl('upcoming_total'),
      nextDue: NextDue.tryParse(s.objOrNull('next_due')),
      scholarship: s.boolean('scholarship'),
      yearlyPlan: YearlyPlan.tryParse(s.objOrNull('yearly_plan')),
      months: j.listOf('months', FeeMonth.fromJson),
      recentReceipts: Receipt.listFrom(j, 'recent_receipts'),
      onlinePayment: OnlinePayment.fromJson(j.objOrNull('online_payment')),
    );
  }
}
