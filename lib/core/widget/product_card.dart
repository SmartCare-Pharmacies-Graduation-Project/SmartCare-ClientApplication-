import 'package:smartcare/core/widget/cart_feedback.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_settings.dart';
import 'package:smartcare/features/cart/presentation/cubit/cart/cart_cubit.dart';
import 'package:smartcare/features/cart/data/model/request_add_item_model.dart';
import 'package:smartcare/features/home/presentation/views/details_screen.dart';
import 'package:flutter/material.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/app_theme.dart';

/// Reusable product card with a swipeable image slider.
class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.images, required this.name, required this.price,
      required this.onTap, required this.onAdd, this.onRemove});
  final List<String> images;
  final String name;
  final num price;
  final VoidCallback onTap, onAdd;
  final VoidCallback? onRemove;
  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Stack(alignment: Alignment.bottomCenter, children: [
              PageView(
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final url in widget.images.isEmpty ? [''] : widget.images)
                    Image.network(url, fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.medication_outlined, size: 56)),
                ],
              ),
              if (widget.images.length > 1)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < widget.images.length; i++)
                    Container(width: 6, height: 6, margin: const EdgeInsets.all(3),
                        decoration: BoxDecoration(shape: BoxShape.circle,
                            color: i == _page ? colors.primary : Palette.muted)),
                ]),
              if (widget.onRemove != null) PositionedDirectional(top: 4, end: 4,
                  child: IconButton.filledTonal(onPressed: widget.onRemove, icon: const Icon(Icons.favorite))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.name, maxLines: 2, overflow: TextOverflow.ellipsis),
              Row(children: [
                Expanded(child: Text('${widget.price} ${'EGP'.tr}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary))),
                IconButton.filled(onPressed: widget.onAdd, icon: const Icon(Icons.add_shopping_cart)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// [ProductCard] for any API product model that has `toJson()`.
class ProductTile extends StatelessWidget {
  const ProductTile(this.model, {super.key});
  final dynamic model;

  @override
  Widget build(BuildContext context) {
    final Map p = model is Map ? model : model.toJson();
    final id = '${p['productId'] ?? p['id']}';
    final arabic = AppSettings.instance.locale.languageCode == 'ar';
    return ProductCard(
      images: <String>{
        for (final k in ['mainImageUrl', 'primaryImageUrl'])
          if (p[k] != null) '${p[k]}',
        for (final i in (p['images'] ?? p['imageUrls'] ?? []) as List)
          '${i is Map ? i['url'] ?? i['imageUrl'] : i}',
      }.toList(),
      name: '${(arabic ? p['nameAr'] ?? p['productNameAr'] : null) ?? p['nameEn'] ?? p['productNameEn'] ?? p['name'] ?? ''}',
      price: p['price'] ?? 0,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(Productid: id))),
      onAdd: () {
        final cart = context.read<CartCubit>();
        addToCart(context, RequestAddItemModel(cartId: cart.cartId, productId: id, quantity: 1));
      },
    );
  }
}
