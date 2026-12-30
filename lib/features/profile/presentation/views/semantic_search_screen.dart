import 'package:smartcare/features/profile/presentation/Cubits/voice_cubit/voice_cubit.dart';
import 'package:smartcare/features/profile/presentation/Cubits/voice_cubit/voice_state.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/core/widget/product_card.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/features/profile/data/repo/semantic_search_repositoy.dart';
import 'package:smartcare/features/profile/presentation/Cubits/semanticsearch/semanticsearch_cubit.dart';

class SemanticSearchScreen extends StatelessWidget {
  const SemanticSearchScreen({super.key, required this.initialQuery});
  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = SemanticsearchCubit(
          searchRepositoy: SemanticSearchRepositoy(api: DioConsumer(Dio())),
        );

        if (initialQuery.trim().isNotEmpty) {
          cubit.getitems(initialQuery);
        }

        return cubit;
      },
      child: Scaffold(
        appBar: AppThemes.customAppBar(
          title: 'Find Your Medicine',
          showBackButton: true,
        ),
        
        body: SafeArea(child: _SearchBody(initialQuery)),
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody(this.initialQuery);
  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    final search = context.read<SemanticsearchCubit>();
    return BlocProvider(
      create: (_) => VoiceCubit(),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: BlocConsumer<VoiceCubit, VoiceState>(
            listener: (context, state) {
              if (state is VoiceSuccess) search.getitemsbyvoice(state.path);
            },
            builder: (context, state) {
              final voice = context.read<VoiceCubit>();
              return Row(children: [
                Expanded(
                  child: TextFormField(
                    initialValue: initialQuery,
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (q) {
                      if (q.trim().isNotEmpty) search.getitems(q.trim());
                    },
                    decoration: InputDecoration(hintText: 'Search for medicine'.tr, prefixIcon: const Icon(Icons.search)),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onLongPressStart: (_) => voice.startRecording(),
                  onLongPressEnd: (_) => voice.stopRecording(),
                  child: Tooltip(
                    message: 'Hold to record'.tr,
                    triggerMode: TooltipTriggerMode.tap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: '${state.runtimeType}'.contains('Recording') ? Colors.red : Theme.of(context).colorScheme.primary,
                      ),
                      child: Icon(Icons.mic, color: Theme.of(context).colorScheme.onPrimary),
                    ),
                  ),
                ),
              ]);
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<SemanticsearchCubit, SemanticsearchState>(builder: (context, state) {
            if (state is Semanticsearchloading) return const Center(child: CircularProgressIndicator());
            if (state is SemanticsearchFailure) return ErrorView(state.errMessage);
            if (state is VoiceSemanticsearchFailure) return ErrorView(state.errMessage);
            final List items = state is SemanticsearchSuccess
                ? state.semanticModel.data ?? []
                : state is VoiceSemanticsearchSuccess ? state.voiceSemanticSearch : [];
            if (items.isEmpty) return const Center(child: TrText('Search something'));
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, childAspectRatio: .65),
              itemCount: items.length,
              itemBuilder: (context, i) => ProductTile(items[i]),
            );
          }),
        ),
      ]),
    );
  }
}
