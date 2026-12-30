import 'package:flutter/material.dart';
import 'package:smartcare/core/widget/branch_card.dart';
import 'package:smartcare/features/check%20availability/data/model/inventory_model.dart';

class StoreCard extends StatelessWidget {
  final InventoryModel inventory;
  const StoreCard({super.key, required this.inventory});

  @override
  Widget build(BuildContext context) => BranchCard(name: inventory.storeName, address: inventory.address, phone: inventory.phone, quantity: inventory.availableQuantity);
}
