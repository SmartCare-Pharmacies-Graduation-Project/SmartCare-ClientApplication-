import 'package:smartcare/core/widget/cart_feedback.dart';
import 'package:smartcare/core/app_settings.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/core/widget/product_card.dart';
import 'package:smartcare/features/Favourite/data/favrepoimplemtaion.dart';
import 'package:smartcare/features/Favourite/presentation/cubits/favourite/favoutie_cubit.dart';
import 'package:smartcare/features/cart/data/model/request_add_item_model.dart';
import 'package:smartcare/features/cart/presentation/cubit/cart/cart_cubit.dart';
import 'package:smartcare/features/home/data/Repo/detais_product_repo.dart';
import 'package:smartcare/features/home/presentation/cubits/favourite/favourite_cubit.dart';
import 'package:smartcare/features/home/presentation/views/details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) =>
              DisplayFavoutieCubit(Favrepoimplemtaion(api: DioConsumer(Dio())))..getitmfav()),
          BlocProvider(create: (_) => FavouriteCubit(DetaisProductRepo(api: DioConsumer(Dio())))),
        ],
        child: Scaffold(
          appBar: AppThemes.customAppBar(title: 'Favourite', showBackButton: Navigator.canPop(context)),
          body: BlocBuilder<DisplayFavoutieCubit, DisplayFavoutieState>(builder: (context, state) {
            if (state is FavoutieFaliuree) return ErrorView(state.errmessage);
            if (state is! FavoutieSuceesss) return const Center(child: CircularProgressIndicator());
            final items = state.favoriteItemModel.data ?? [];
            if (items.isEmpty) return const Center(child: TrText('No Favourite Yet'));
            return RefreshIndicator(
              onRefresh: context.read<DisplayFavoutieCubit>().getitmfav,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220, childAspectRatio: .65),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  final id = item.productId ?? '';
                  return ProductCard(
                    images: [if (item.mainImageUrl != null) item.mainImageUrl!],
                    name: (AppSettings.instance.locale.languageCode == 'ar'
                            ? item.productNameAr : item.productNameEn) ?? '',
                    price: item.price ?? 0,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => DetailsScreen(Productid: id))),
                    onAdd: () {
                      final cart = context.read<CartCubit>();
                      addToCart(context, RequestAddItemModel(cartId: cart.cartId, productId: id, quantity: 1));
                    },
                    onRemove: () async {
                      final list = context.read<DisplayFavoutieCubit>();
                      await context.read<FavouriteCubit>().toggleFavItem(id);
                      if (!list.isClosed) await list.getitmfav();
                    },
                  );
                },
              ),
            );
          }),
        ),
      );
}
