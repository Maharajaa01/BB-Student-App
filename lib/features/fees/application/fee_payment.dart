import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/json.dart';
import '../../home/application/dashboard.dart';
import '../data/fees_models.dart';
import 'fees_providers.dart';

/// Razorpay checkout runs on Android and iOS only.
bool get onlinePaymentSupported =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// How a payment attempt ended, as the parent should hear it.
sealed class PayOutcome {
  const PayOutcome();
}

/// Paid and invoiced: the receipt is ready.
class PaySucceeded extends PayOutcome {
  const PaySucceeded(this.receipt);
  final Receipt receipt;
}

/// The money went through but the receipt is not out yet (confirmation lost,
/// or the office has to look at it). Never ask the parent to pay again.
class PayReceived extends PayOutcome {
  const PayReceived({required this.amount, this.needsOffice = false});
  final double amount;
  final bool needsOffice;
}

/// The parent closed the checkout.
class PayCancelled extends PayOutcome {
  const PayCancelled();
}

class PayFailed extends PayOutcome {
  const PayFailed([this.message]);

  /// Razorpay's or the server's text, when there is one.
  final String? message;
}

final feePaymentProvider = Provider<FeePayment>(FeePayment.new);

/// start_payment -> Razorpay checkout -> confirm_payment.
///
/// The server decides the amounts and creates the Fee Invoice; this only
/// carries the order to the checkout and the result back. A payment whose
/// confirmation is lost is still invoiced by the server (webhook / hourly).
class FeePayment {
  FeePayment(this._ref);

  final Ref _ref;

  Future<PayOutcome> pay({required String student, required List<String> months, required String themeColor}) async {
    final api = _ref.read(apiClientProvider);
    final order = J.of(await api.post(Endpoints.startPayment, body: {'student': student, 'months': months}));
    final orderId = order.str('order_id');
    final key = order.str('key');
    if (orderId == null || key == null) return const PayFailed();
    final amount = (order.integer('amount') ?? 0) / 100;

    final result = await _checkout({
      'key': key,
      'order_id': orderId,
      'amount': order.integer('amount'),
      'currency': order.str('currency') ?? 'INR',
      'name': order.str('name') ?? 'BB Academy',
      'description': order.str('description') ?? '',
      'prefill': {'contact': order.obj('prefill').str('contact') ?? '', 'name': order.obj('prefill').str('name') ?? ''},
      'readonly': {'contact': true},
      'theme': {'color': themeColor},
      'retry': {'enabled': true, 'max_count': 3},
      'send_sms_hash': true,
    });

    final PayOutcome outcome;
    switch (result) {
      case _CheckoutSuccess(:final paymentId, :final signature):
        outcome = await _confirm(student, orderId, amount, paymentId: paymentId, signature: signature);
      case _CheckoutError(:final cancelled, :final message):
        // Checkout can report a failure after the money moved (app killed by
        // UPI, flaky network). Ask the server before telling the parent.
        final check = await _confirm(student, orderId, amount, quiet: true);
        outcome = check is PayFailed ? (cancelled ? const PayCancelled() : PayFailed(message)) : check;
    }
    _refresh(student);
    return outcome;
  }

  Future<PayOutcome> _confirm(
    String student,
    String orderId,
    double amount, {
    String? paymentId,
    String? signature,
    bool quiet = false,
  }) async {
    final api = _ref.read(apiClientProvider);
    ApiException? last;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final r = J.of(
          await api.post(
            Endpoints.confirmPayment,
            body: {'student': student, 'order_id': orderId, 'payment_id': paymentId, 'signature': signature},
          ),
        );
        final paid = r.dbl('amount') ?? amount;
        return switch (r.str('status')) {
          'Invoiced' when r.str('receipt_no') != null => PaySucceeded(
            Receipt(
              receiptNo: r.str('receipt_no')!,
              date: DateTime.now(),
              amount: paid,
              paymentMethod: 'Razorpay',
              download: r.str('download'),
            ),
          ),
          'Invoiced' || 'Paid' => PayReceived(amount: paid),
          'Needs Attention' => PayReceived(amount: paid, needsOffice: true),
          // Not captured yet: with a success from checkout it is on its way.
          _ => paymentId != null ? PayReceived(amount: paid) : const PayFailed(),
        };
      } on ApiException catch (e) {
        last = e;
        if (!e.isTransient) break;
        await Future<void>.delayed(Duration(seconds: 2 << attempt));
      }
    }
    if (quiet) return const PayFailed();
    // Checkout said paid but the server could not be reached: the server
    // settles it by itself, so this is "received", not "failed".
    return paymentId != null ? PayReceived(amount: amount) : PayFailed(last?.message);
  }

  void _refresh(String student) {
    _ref.invalidate(feesProvider(student));
    _ref.invalidate(dashboardProvider(student));
  }

  Future<_CheckoutResult> _checkout(Map<String, dynamic> options) {
    final razorpay = Razorpay();
    final done = Completer<_CheckoutResult>();
    void finish(_CheckoutResult r) {
      if (!done.isCompleted) done.complete(r);
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      finish(_CheckoutSuccess(r.paymentId, r.signature));
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      finish(_CheckoutError(cancelled: r.code == Razorpay.PAYMENT_CANCELLED, message: _checkoutMessage(r)));
    });
    // Wallets that pay outside the checkout come back through the server
    // (webhook / hourly check), so treat it like an unfinished checkout.
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
      finish(const _CheckoutError(cancelled: true));
    });
    try {
      razorpay.open(options);
    } catch (e) {
      finish(const _CheckoutError(cancelled: false));
    }
    return done.future.whenComplete(razorpay.clear);
  }

  static String? _checkoutMessage(PaymentFailureResponse r) {
    final raw = r.message;
    if (raw == null || raw.isEmpty) return null;
    // Razorpay sends {"error": {"description": ...}} as a string on Android.
    final match = RegExp(r'"description"\s*:\s*"([^"]+)"').firstMatch(raw);
    return match?.group(1) ?? (raw.trimLeft().startsWith('{') ? null : raw);
  }
}

sealed class _CheckoutResult {
  const _CheckoutResult();
}

class _CheckoutSuccess extends _CheckoutResult {
  const _CheckoutSuccess(this.paymentId, this.signature);
  final String? paymentId;
  final String? signature;
}

class _CheckoutError extends _CheckoutResult {
  const _CheckoutError({required this.cancelled, this.message});
  final bool cancelled;
  final String? message;
}
