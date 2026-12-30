import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/cart/data/model/request_add_item_model.dart';
import 'package:smartcare/features/cart/presentation/cubit/cart/cart_cubit.dart';
import 'package:smartcare/features/cart/presentation/views/cart_screen.dart';

/// Adds to the cart and always tells the user whether it worked.
Future<void> addToCart(BuildContext context, RequestAddItemModel request) async {
  final cart = context.read<CartCubit>();
  final navigator = Navigator.of(context);
  await cart.PutItem(request);
  if (!context.mounted) return;
  final state = cart.state;
  if (state is CartFailure) {
    await showErrorDialog(context, state.errmessage);
    return;
  }
  await showDialog(
    context: context,
    builder: (dialog) => AlertDialog(
      icon: const Icon(Icons.check_circle, size: 64, color: Colors.green),
      title: const TrText('Product added to cart'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const TrText('Continue shopping')),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialog);
            navigator.push(MaterialPageRoute(builder: (_) => CartScreen()));
          },
          child: const TrText('Go to cart'),
        ),
      ],
    ),
  );
}
