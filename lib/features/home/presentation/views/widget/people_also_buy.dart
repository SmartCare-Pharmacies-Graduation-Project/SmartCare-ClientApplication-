import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/product_card.dart';

/// Products often bought with [productId]. Hidden when there are none.
class PeopleAlsoBuy extends StatefulWidget {
  const PeopleAlsoBuy({super.key, required this.productId});
  final String productId;
  @override
  State<PeopleAlsoBuy> createState() => _PeopleAlsoBuyState();
}

class _PeopleAlsoBuyState extends State<PeopleAlsoBuy> {
  late final Future<dynamic> _request = DioConsumer(Dio())
      .get('api/products/people-also-bought/${widget.productId}?topN=10', null);

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _request,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const LinearProgressIndicator();
          // Optional section: a failure must not disturb the product page.
          final items = snapshot.hasData ? snapshot.data['data'] as List? ?? [] : [];
          if (items.isEmpty) return const SizedBox.shrink();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TrText('People also buy', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(
              height: 290,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                itemBuilder: (context, i) => SizedBox(width: 180, child: ProductTile(items[i]['product']))
                    .animate(delay: (80 * i).ms)
                    .fadeIn()
                    .slideX(begin: .2),
              ),
            ),
          ]);
        },
      );
}
