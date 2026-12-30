import 'package:smartcare/features/products/presentation/view/browse_screen.dart';
import 'package:smartcare/core/widget/floating_nav_bar.dart';
import 'package:smartcare/features/Favourite/presentation/views/favourites_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:line_icons/line_icons.dart';
import 'package:smartcare/core/api/services/app_signalr_services.dart'
    show AppSignalRService;
import 'package:smartcare/core/api/services/cache_helper.dart';
import 'package:smartcare/features/cart/presentation/cubit/cart/cart_cubit.dart';
import 'package:smartcare/features/home/presentation/cubits/navgatie/navigationcubit%20.dart';
import 'package:smartcare/features/home/presentation/views/home_screen.dart';
import 'package:smartcare/features/products/presentation/view/products_screen.dart';
import 'package:smartcare/features/profile/presentation/views/medical_assistant_screen.dart';
import 'package:smartcare/features/stores/presentation/screens/store_screen.dart';
import 'package:smartcare/features/profile/presentation/views/profile_screen.dart';
import 'package:smartcare/core/app_color.dart';

class MainScreenView extends StatelessWidget {
  const MainScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cartCubit = context.read<CartCubit>();

      if (cartCubit.cartId == null) {
        cartCubit.makecart();
      } else {
        cartCubit.GetITem(cartCubit.cartId ?? "");
      }
    });

    // final signalRService = AppSignalRService(
    //   CacheHelper.getAccessToken() ?? "",
    // );
    // signalRService.init();

    final List<Widget> _screens = [
      const BrowseScreen(),
      const SizedBox(), // favourites: built on demand so it stays fresh
      const HomeScreen(),
      const StoreScreen(),
      const ProfileScreen(),
    ];

    return BlocProvider(
      create: (_) => NavigationCubit()..changeIndex(2),
      child: BlocBuilder<NavigationCubit, int>(
        builder: (context, currentIndex) {
          return Scaffold(
            body: currentIndex == 1
                ? const FavouritesScreen()
                : IndexedStack(index: currentIndex, children: _screens),

            extendBody: true,
            bottomNavigationBar: FloatingNavBar(
              index: currentIndex,
              onTap: context.read<NavigationCubit>().changeIndex,
            ),

            floatingActionButton: Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 12),
              child: FloatingActionButton(
                heroTag: "medical_assistant_fab",
                backgroundColor: AppColors.accentGreen,
                elevation: 8,
                shape: const CircleBorder(),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MedicalAssistantScreen(),
                    ),
                  );
                },
                child: const Icon(
                  LineIcons.robot,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),

            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          );
        },
      ),
    );
  }
}
