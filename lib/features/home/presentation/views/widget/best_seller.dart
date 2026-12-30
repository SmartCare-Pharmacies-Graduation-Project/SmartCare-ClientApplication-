import 'package:smartcare/core/widget/product_card.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/features/home/presentation/cubits/best_seller/best_seller_cubit.dart';
import 'package:smartcare/features/home/presentation/views/details_screen.dart';
import 'package:smartcare/features/home/presentation/views/widget/bestseller_favouriteitem.dart';
import 'package:smartcare/features/home/presentation/views/widget/common_section.dart';

class BestSellerView extends StatelessWidget {
  const BestSellerView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BestSellerCubit, BestSellerState>(
      builder: (context, state) {
        if (state is BestSellerLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is BestSellerFailure) {
          return ErrorView(state.errMessage);
        }

        if (state is BestSellerSuccess) {
          final items = state.bestSellerModel.data!.items ?? [];

          return BestSellerSection(
            title: 'Best Sellers',
            items: items
                .map(
                  (item) => ProductTile(item),
                )
                .toList(),
          );
        }

        return const SizedBox();
      },
    );
  }
}
