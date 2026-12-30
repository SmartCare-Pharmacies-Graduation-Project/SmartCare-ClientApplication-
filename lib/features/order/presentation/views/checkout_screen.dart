import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/features/cart/presentation/cubit/cart/cart_cubit.dart';
import 'package:smartcare/features/order/data/model/address_model/address_model.dart';
import 'package:smartcare/features/order/data/model/address_model/datum.dart';
import 'package:smartcare/features/payment/presentation/views/payment_view.dart';

import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/order/presentation/views/checkout_widgets.dart';
import 'package:smartcare/features/payment/data/repo/payment_repo_implementation.dart';
import 'package:smartcare/features/profile/presentation/views/address_screen.dart';

/// Server-driven checkout: POST api/checkout/options, then api/checkout/place.
/// Only the branches the server offers can be chosen.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _api = DioConsumer(Dio());
  List<AddressDatum> _addresses = [];
  AddressDatum? _address;
  String? _checkoutId;
  List _options = [];
  List? _orders; // set once placed
  final Map<String, int> _status = {};
  bool _pickup = false;
  int _step = 0;
  Map? _chosen;
  Timer? _poll;
  String? _message;
  bool _busy = true;

  String get _cartId => '${context.read<CartCubit>().cartId ?? ''}';

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _run(() async {
      await _loadAddresses();
    });
  }

  Future<void> _loadAddresses() async {
    final json = await _api.get('api/Client/addresses', null);
    _addresses = AddressModel.fromJson(json).data ?? [];
    _address = _addresses.isEmpty ? null : _addresses.first;
  }

  /// The webhook or cash call changes the order status on the server.
  Future<void> _refreshStatuses() async {
    final repo = PaymentRepoImpl(apiConsumer: _api);
    for (final o in _orders ?? []) {
      final id = '${o['orderId']}';
      final status = await repo.orderStatus(id);
      if (status != null) _status[id] = status;
    }
    if (mounted) setState(() {});
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      final data = e is DioException ? e.response?.data : null;
      _message = data is Map ? '${data['message']}' : 'Something went wrong'.tr;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _loadOptions() async {
    _options = [];
    final json = await _api.post('api/checkout/options', {
      'cartId': _cartId,
      'addressId': _address?.id,
      'latitude': _address?.latitude,
      'longitude': _address?.longitude,
    }, false);
    _checkoutId = json['data']?['checkoutId'];
    _options = json['data']?['options'] ?? [];
    _message = _options.isEmpty ? json['message'] : null;
  }

  Future<void> _place(Map option) => _run(() async {
    const types = ['Delivery', 'SplitDelivery', 'Pickup'];
    try {
      final json = await _api.post('api/checkout/place', {
        'checkoutId': _checkoutId,
        'cartId': _cartId,
        'type': types.indexOf(option['type']),
        'addressId': option['type'] == 'Pickup' ? null : _address?.id,
        'storeId': option['storeId'],
        'expectedTotal': option['total'],
      }, false);
      if (json['succeeded'] == true) {
        _orders = json['data']['orders'];
        _step = 3;
        _poll = Timer.periodic(
          const Duration(seconds: 6),
          (_) => _refreshStatuses(),
        );
      } else {
        await _loadOptions();
        _step = 1;
      }
      _message = json['message'];
    } on DioException catch (e) {
      if (e.response?.statusCode != 409) rethrow;
      // Price or stock changed: show fresh options.
      await _loadOptions();
      _step = 1;
      _message = e.response?.data['message'];
    }
  });

  List<Widget> _method() => [
    SegmentedButton<bool>(
      segments: [
        ButtonSegment(
          value: false,
          icon: const Icon(Icons.local_shipping),
          label: Text('Delivery'.tr),
        ),
        ButtonSegment(
          value: true,
          icon: const Icon(Icons.storefront),
          label: Text('Pickup'.tr),
        ),
      ],
      selected: {_pickup},
      onSelectionChanged: (s) => setState(() => _pickup = s.first),
    ),
    const SizedBox(height: 12),
    for (final a in _addresses)
      Card(
        child: ListTile(
          leading: Icon(
            a == _address ? Icons.check_circle : Icons.circle_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(a.label ?? ''),
          subtitle: Text(a.address ?? ''),
          onTap: () => setState(() => _address = a),
        ),
      ),
    TextButton.icon(
      icon: const Icon(Icons.add_location_alt_outlined),
      label: const TrText('Add New Address'),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddressScreen()),
        );
        if (mounted) _run(_loadAddresses);
      },
    ),
    ElevatedButton(
      onPressed: !_pickup && _address == null
          ? null
          : () => _run(() async {
              await _loadOptions();
              _step = 1;
            }),
      child: const TrText('Continue'),
    ),
  ];

  List<Widget> _choose() {
    final shown = _options
        .where((o) => (o['type'] == 'Pickup') == _pickup)
        .toList();
    return [
      if (shown.isEmpty) const Center(child: TrText('No options available')),
      for (final o in shown)
        OptionCard(
          o,
          onTap: () => setState(() {
            _chosen = o;
            _step = 2;
          }),
        ),
    ];
  }

  List<Widget> _review() => [
    OptionCard(_chosen!),
    if (!_pickup)
      ListTile(
        leading: const Icon(Icons.place_outlined),
        title: Text(_address?.address ?? ''),
      ),
    ElevatedButton(
      onPressed: () => _place(_chosen!),
      child: const TrText('Place order'),
    ),
  ];

  List<Widget> _pay() => [
    const TrText('Pay soon: items are reserved for a limited time'),
    for (final o in _orders!)
      Builder(
        builder: (context) {
          final status = _status['${o['orderId']}'] ?? 0;
          final failed = const {4, 7, 8}.contains(status);
          return Card(
            child: ListTile(
              title: Text('${o['storeName'] ?? 'Order'.tr}'),
              subtitle: Text('${o['total']} ${'EGP'.tr}'),
              trailing: status == 0
                  ? FilledButton(
                      onPressed: () =>
                          showPaymentSheet(context, '${o['orderId']}'),
                      child: const TrText('Pay now'),
                    )
                  : Icon(
                      failed ? Icons.cancel : Icons.check_circle,
                      color: failed
                          ? Theme.of(context).colorScheme.error
                          : Colors.green,
                      size: 32,
                    ),
            ),
          );
        },
      ),
    TextButton(
      onPressed: _refreshStatuses,
      child: const TrText('Refresh status'),
    ),
  ];

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == 0 || _step == 3,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _step--);
    },
    child: Scaffold(
      appBar: AppThemes.customAppBar(title: 'CHECKOUT', showBackButton: true),
      body: Column(
        children: [
          StepHeader(_step),
          Expanded(
            child: _busy
                ? const Center(child: CircularProgressIndicator())
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: ListView(
                      key: ValueKey(_step),
                      padding: const EdgeInsets.all(12),
                      children: [
                        if (_message != null && _message!.isNotEmpty)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.info_outline),
                              title: Text(friendly(_message)),
                            ),
                          ),
                        ...[_method, _choose, _review, _pay][_step](),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    ),
  );
}
