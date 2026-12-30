import 'package:flutter/material.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';

/// One pharmacy branch, used by the branches list and availability.
class BranchCard extends StatelessWidget {
  const BranchCard({super.key, required this.name, required this.address, required this.phone, this.quantity, this.location});
  final String name, address, phone;
  final int? quantity;
  final String? location;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final available = (quantity ?? 0) > 0;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(backgroundColor: colors.primaryContainer, child: Icon(Icons.local_pharmacy, color: colors.onPrimaryContainer)),
            title: Text(name, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(address),
            trailing: quantity == null
                ? null
                : Chip(
                    avatar: Icon(available ? Icons.check_circle : Icons.cancel, color: available ? Colors.green : colors.error),
                    label: Text(available ? '$quantity' : 'Out of stock'.tr),
                  ),
          ),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                icon: const Icon(Icons.call),
                label: Text(phone),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => launchUrl(
                    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': location ?? '$name $address'}),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.directions),
                label: const TrText('Directions'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
