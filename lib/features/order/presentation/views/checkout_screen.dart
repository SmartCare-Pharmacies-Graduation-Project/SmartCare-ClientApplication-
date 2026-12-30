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
  String? _message;
  bool _busy = true;

  String get _cartId => '${context.read<CartCubit>().cartId ?? ''}';

  @override
  void initState() {
    super.initState();
    _run(() async {
      final json = await _api.get('api/Client/addresses', null);
      _addresses = AddressModel.fromJson(json).data ?? [];
      _address = _addresses.isEmpty ? null : _addresses.first;
      await _loadOptions();
    });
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
    _message = json['message'];
    _checkoutId = json['data']?['checkoutId'];
    _options = json['data']?['options'] ?? [];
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
          } else {
            await _loadOptions();
          }
          _message = json['message'];
        } on DioException catch (e) {
          if (e.response?.statusCode != 409) rethrow;
          // Price or stock changed: show fresh options.
          await _loadOptions();
          _message = e.response?.data['message'];
        }
      });

  Widget _option(Map o) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('${o['type']}'.tr, style: Theme.of(context).textTheme.titleMedium),
            for (final p in o['parcels'])
              ListTile(
                title: Text('${p['storeName']}'),
                subtitle: Text([
                  if (p['distanceKm'] != null) '${p['distanceKm']} km',
                  for (final l in p['lines']) '${l['quantity']} × ${l['productName']}',
                ].join('\n')),
                trailing: Text('${p['subtotal']} ${'EGP'.tr}'),
              ),
            if ((o['missingProductIds'] as List).isNotEmpty)
              Text('${'Unavailable items'.tr}: ${o['missingProductIds'].length}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            Text('${'Delivery Fees'.tr}: ${o['deliveryFees']} ${'EGP'.tr}'),
            ElevatedButton(
              onPressed: () => _place(o),
              child: Text('${'Order'.tr} · ${o['total']} ${'EGP'.tr}'),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppThemes.customAppBar(title: 'CHECKOUT', showBackButton: true),
        body: _busy
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.all(12), children: [
                if (_message != null) Text(_message!),
                if (_orders == null) ...[
                  if (_addresses.isNotEmpty)
                    DropdownButton<AddressDatum>(
                      isExpanded: true,
                      value: _address,
                      items: [
                        for (final a in _addresses)
                          DropdownMenuItem(value: a, child: Text(a.label ?? a.address ?? '')),
                      ],
                      onChanged: (a) {
                        _address = a;
                        _run(_loadOptions);
                      },
                    ),
                  for (final o in _options) _option(o),
                ] else
                  for (final order in _orders!)
                    Card(
                      child: ListTile(
                        title: Text(order['storeName'] ?? 'Order'.tr),
                        subtitle: Text('${order['total']} ${'EGP'.tr}'),
                        trailing: TextButton(
                          onPressed: () => showPaymentSheet(context, order['orderId']),
                          child: const TrText('Pay now'),
                        ),
                      ),
                    ),
              ]),
      );
}
