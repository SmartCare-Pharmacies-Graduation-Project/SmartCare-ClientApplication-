import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/core/widget/product_card.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/widget/build_shimmer_box.dart';
import 'package:smartcare/features/home/presentation/views/details_screen.dart';
import 'package:smartcare/features/profile/presentation/Cubits/simillar/simillarproduct_cubit.dart';
import 'package:smartcare/features/profile/presentation/Cubits/simillar/simillarproduct_state.dart';

class SimilarProductsSection extends StatelessWidget {
  const SimilarProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          "Similar Products",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Palette.ink,
          ),
        ),
        const SizedBox(height: 12),

        BlocBuilder<SimilarProductsCubit, SimilarProductsState>(
          builder: (context, state) {
            if (state is SimilarProductsLoading) {
              return buildCompanyShimmerList();
            }

            if (state is SimilarProductsFailure) {
              return ErrorView(state.error);
            }

            if (state is SimilarProductsSuccess) {
              final products = state.products;

              return SizedBox(
                height: 280,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: products!.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return SizedBox(width: 180, child: ProductTile(product));
                  },
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ],
    );
  }
}
