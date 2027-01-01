import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_stripe/flutter_stripe.dart' hide Card;
import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:url_launcher/url_launcher.dart';

/// Card (Stripe), mobile wallet (Paymob) or cash, via api/payments/orders/{id}.
void showPaymentSheet(BuildContext context, String orderId) => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _PaymentSheet(orderId),
    );

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet(this.orderId);
  final String orderId;
  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  final _api = DioConsumer(Dio());
  late final _path = 'api/payments/orders/${widget.orderId}';
  Set<String> _available = {};
  bool _busy = true, _done = false, _waiting = false;

  @override
  void initState() {
    super.initState();
    _run(() async {
      final json = await _api.get('api/payments/methods', null);
      _available = {
        for (final m in json['data'] as List)
          if (m['available'] == true) '${m['channel']}',
      };
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on StripeException {
      // The customer closed the card form.
    } catch (e) {
      final data = e is DioException ? e.response?.data : null;
      if (mounted) await showErrorDialog(context, data is Map ? data['message'] : e);
    }
    if (mounted) setState(() => _busy = false);
  }

  /// The provider webhook is the source of truth, so poll until it arrives.
  Future<void> _confirm() async {
    for (var i = 0; i < 10 && mounted; i++) {
      final json = await _api.get(_path, null);
      final payment = json['data']['paymentStatus'];
      if (json['data']['orderStatus'] != 'Pending') {
        _done = !const {'Cancelled', 'Expired', 'PaymentFailed'}.contains(json['data']['orderStatus']);
        _waiting = false;
        if (!_done) throw Exception('Payment failed, please try again');
        return;
      }
      if (payment == 'Failed') break;
      await Future.delayed(const Duration(seconds: 2));
    }
    _waiting = true;
  }

  Future<void> _online(int channel) => _run(() async {
        final json = await _api.post('$_path/sessions', {'channel': channel}, false);
        if (json['succeeded'] != true) throw Exception(json['message']);
        final session = json['data'];
        if (channel == 0) {
          Stripe.publishableKey = session['publishableKey'];
          await Stripe.instance.applySettings();
          await Stripe.instance.initPaymentSheet(
            paymentSheetParameters: SetupPaymentSheetParameters(
              paymentIntentClientSecret: session['clientSecret'],
              merchantDisplayName: 'SmartCare',
            ),
          );
          await Stripe.instance.presentPaymentSheet();
          await _confirm();
        } else {
          await launchUrl(Uri.parse(session['checkoutUrl']), mode: LaunchMode.externalApplication);
          _waiting = true;
        }
      });

  Future<void> _cash() => _run(() async {
        final json = await _api.post('$_path/cash', <String, dynamic>{}, false);
        if (json['succeeded'] != true) throw Exception(json['message']);
        _done = true;
      });

  Widget _method(IconData icon, String title, String hint, VoidCallback onTap, int order) => Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CircleAvatar(child: Icon(icon)),
          title: TrText(title),
          subtitle: TrText(hint),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ).animate(delay: (90 * order).ms).fadeIn().slideX(begin: .15);

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_busy)
                const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())
              else if (_done) ...[
                const Icon(Icons.check_circle, size: 96, color: Colors.green)
                    .animate()
                    .scale(curve: Curves.elasticOut, duration: 700.ms),
                const TrText('Order confirmed'),
                TextButton(onPressed: () => Navigator.pop(context), child: const TrText('Done')),
              ] else ...[
                TrText('Payment Method', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                if (_waiting) ...[
                  const TrText('Finish the payment, then check its status'),
                  FilledButton(onPressed: () => _run(_confirm), child: const TrText('Refresh status')),
                ],
                if (_available.contains('Card'))
                  _method(Icons.credit_card, 'Card', 'Visa or Mastercard', () => _online(0), 0),
                if (_available.contains('Wallet'))
                  _method(Icons.account_balance_wallet, 'Mobile wallet', 'Vodafone Cash and similar', () => _online(1), 1),
                _method(Icons.payments, 'Cash', 'Pay on delivery or at the pharmacy', _cash, 2),
              ],
            ]),
          ),
        ),
      );
}
