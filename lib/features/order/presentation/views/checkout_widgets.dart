import 'package:flutter/material.dart';
import 'package:smartcare/core/app_strings.dart';

class StepHeader extends StatelessWidget {
  const StepHeader(this.step, {super.key});
  final int step;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const labels = ['Method', 'Options', 'Review', 'Payment'];
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Column(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                    color: i <= step ? colors.primary : colors.outlineVariant,
                    borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(height: 4),
              TrText(labels[i]),
            ]),
          ),
      ]),
    );
  }
}

/// One server option (or the chosen one on review): branches, items and totals.
class OptionCard extends StatelessWidget {
  const OptionCard(this.option, {super.key, this.onTap});
  final Map option;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final missing = (option['missingProductIds'] as List? ?? []).length;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(option['type'] == 'Pickup' ? Icons.storefront : Icons.local_shipping_outlined,
                  color: colors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text('${option['type']}'.tr, style: Theme.of(context).textTheme.titleMedium)),
              Text('${option['total']} ${'EGP'.tr}',
                  style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold)),
            ]),
            for (final p in option['parcels'] as List) ...[
              const Divider(),
              Text([
                '${p['storeName']}',
                if (p['distanceKm'] != null) '${p['distanceKm']} km',
              ].join(' · ')),
              for (final l in p['lines'] as List)
                Text('${l['quantity']} × ${l['productName']}', style: Theme.of(context).textTheme.bodySmall),
            ],
            const Divider(),
            Text('${'Subtotal'.tr}: ${option['subtotal']}   ${'Delivery Fees'.tr}: ${option['deliveryFees']}'),
            if (missing > 0)
              Text('${'Unavailable items'.tr}: $missing', style: TextStyle(color: colors.error)),
          ]),
        ),
      ),
    );
  }
}
