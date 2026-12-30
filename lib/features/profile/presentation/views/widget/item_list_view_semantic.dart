import 'package:smartcare/core/widget/product_card.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/features/home/presentation/views/details_screen.dart';
import 'package:smartcare/features/profile/data/Model/semantic_model/datum.dart'
    show SemanticDatum;
import 'package:smartcare/features/profile/presentation/Cubits/semanticsearch/semanticsearch_cubit.dart';
import 'package:smartcare/features/profile/presentation/views/widget/build_error_widget.dart';
import 'package:smartcare/features/profile/presentation/views/widget/item_card_semantic.dart';

class ItemListViewSemantic extends StatelessWidget {
  const ItemListViewSemantic();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SemanticsearchCubit, SemanticsearchState>(
      builder: (context, state) {
        if (state is Semanticsearchloading) {
          return Center(child: CircularProgressIndicator());
        }
        if (state is SemanticsearchSuccess) {
          final items = state.semanticModel.data;

          return ListView.separated(
            itemCount: items!.length,
            itemBuilder: (context, index) => SizedBox(height: 290, child: ProductTile(items[index])),
            separatorBuilder: (_, __) => const SizedBox(height: 10),
          );
        }

        if (state is VoiceSemanticsearchSuccess) {
          final items = state.voiceSemanticSearch;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) => SizedBox(height: 290, child: ProductTile(items[index])),
            separatorBuilder: (_, __) => const SizedBox(height: 10),
          );
        }
        if (state is SemanticsearchFailure) {
           return buildErrorWidget(state.errMessage);
        }
        if (state is VoiceSemanticsearchFailure) {
          return buildErrorWidget(state.errMessage);
        }
        return Center(child: TrText("Search something"));
      },
    );
  }
}
