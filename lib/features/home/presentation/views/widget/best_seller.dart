import 'package:flutter_animate/flutter_animate.dart';
import 'package:smartcare/core/app_strings.dart';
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

          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                const Icon(Icons.local_fire_department, color: Colors.deepOrange),
                const SizedBox(width: 6),
                TrText('Best Sellers', style: Theme.of(context).textTheme.titleLarge),
              ]),
            ),
            SizedBox(
              height: 310,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(10),
                itemCount: items.length,
                itemBuilder: (context, i) => SizedBox(
                  width: 190,
                  child: Stack(fit: StackFit.expand, children: [
                    ProductTile(items[i]),
                    PositionedDirectional(
                      top: 10,
                      start: 10,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: i < 3 ? Colors.deepOrange : Colors.blueGrey,
                        foregroundColor: Colors.white,
                        child: Text('${i + 1}'),
                      ),
                    ),
                  ]),
                ).animate(delay: (70 * (i % 5)).ms).fadeIn().slideY(begin: .15),
              ),
            ),
          ]);
        }

        return const SizedBox();
      },
    );
  }
}
