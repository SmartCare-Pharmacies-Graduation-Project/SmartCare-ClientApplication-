import 'package:smartcare/core/widget/cart_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:dio/dio.dart';
import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/core/widget/product_card.dart';
import 'package:smartcare/features/cart/presentation/cubit/cart/cart_cubit.dart';
import 'package:smartcare/features/cart/data/model/request_add_item_model.dart';
import 'package:smartcare/features/home/presentation/views/details_screen.dart';

/// Categories or companies as chips, with the selected one's products below.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key, this.companies = false, this.id});
  final bool companies;
  final String? id;
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final api = DioConsumer(Dio());
  late bool companies = widget.companies;
  late String? selected = widget.id;
  List groups = [], products = [];
  Object? error;
  bool loading = true;
  int request = 0, page = 1;
  bool more = false;

  @override
  void initState() {
    super.initState();
    load(groupsToo: true);
  }

  Future<void> load({bool groupsToo = false, bool next = false}) async {
    final current = ++request;
    setState(() {
      loading = true;
      error = null;
      page = next ? page + 1 : 1;
      if (!next) products = [];
    });
    try {
      if (groupsToo) {
        final path = companies ? 'companies' : 'categories';
        final json = await api.get('api/$path/paginated?pageNumber=1&pageSize=50', null);
        if (current != request) return;
        groups = json['data']['items'] ?? [];
        selected ??= groups.isEmpty ? null : '${groups.first['id']}';
      }
      if (selected != null) {
        final key = companies ? 'CompanyId' : 'CategoryId';
        final json = await api.get('api/Products/$key?$key=$selected&pageNumber=$page&pageSize=20', null);
        if (current != request) return;
        products = [...products, ...json['data']['items'] ?? []];
        more = json['data']['hasNext'] == true;
      }
    } catch (e) {
      error = e;
      if (next) page--;
    }
    if (mounted && current == request) setState(() => loading = false);
  }

  List<String> images(Map p) => <String>{
        if (p['mainImageUrl'] != null) '${p['mainImageUrl']}',
        for (final i in p['images'] ?? []) '${i is Map ? i['url'] ?? i['imageUrl'] : i}',
      }.toList();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppThemes.customAppBar(title: 'Products', showBackButton: Navigator.canPop(context)),
        body: Column(children: [
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text('Categories'.tr)),
              ButtonSegment(value: true, label: Text('Companies'.tr)),
            ],
            selected: {companies},
            onSelectionChanged: (s) {
              companies = s.first;
              selected = null;
              load(groupsToo: true);
            },
          ),
          SizedBox(
            height: 56,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: ChoiceChip(
                    label: Text('${g['name']}'),
                    selected: selected == '${g['id']}',
                    onSelected: (_) {
                      selected = '${g['id']}';
                      load();
                    },
                  ),
                ),
            ]),
          ),
          Expanded(
            child: error != null && products.isEmpty
                ? ErrorView(error)
                : products.isEmpty
                    ? Center(child: loading ? const CircularProgressIndicator() : const TrText('No products found'))
                    : NotificationListener<ScrollNotification>(
                        onNotification: (n) {
                          if (n.metrics.extentAfter < 600 && more && !loading) load(next: true);
                          return false;
                        },
                        child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220, childAspectRatio: .65),
                        itemCount: products.length + (loading ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (i == products.length) return const Center(child: CircularProgressIndicator());
                          final p = products[i];
                          final id = '${p['productId']}';
                          return ProductCard(
                            images: images(p),
                            name: '${p['nameEn']}',
                            price: p['price'] ?? 0,
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => DetailsScreen(Productid: id))),
                            onAdd: () {
                              final cart = context.read<CartCubit>();
                              addToCart(context, RequestAddItemModel(cartId: cart.cartId, productId: id, quantity: 1));
                            },
                          );
                        },
                      )),
          ),
        ]),
      );
}
