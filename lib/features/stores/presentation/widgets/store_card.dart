import 'package:flutter/material.dart';
import 'package:smartcare/core/widget/branch_card.dart';

class StoreCard extends StatelessWidget {
  final dynamic store;
  const StoreCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) => BranchCard(name: '${store.name}', address: '${store.address}', phone: '${store.phone}', location: '${store.latitude},${store.longitude}');
}
