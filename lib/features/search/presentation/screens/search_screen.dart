import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_routes.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';
import '../../../../core/constants/food_api_endpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../food/presentation/providers/food_providers.dart';
import '../../../../shared/widgets/food_card.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl  = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() { _ctrl.dispose(); _focus.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l     = AppLocalizations.of(context);
    final query = ref.watch(searchQueryProvider);
    final res   = ref.watch(searchResultsProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl, focusNode: _focus,
          style: const TextStyle(fontFamily: 'Poppins'),
          onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
          decoration: InputDecoration(
            hintText: l.searchHint,
            filled: true, fillColor: AppColors.surfaceVariant,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textHint),
            suffixIcon: query.isNotEmpty ? IconButton(
              icon: const Icon(Icons.clear, size: 18),
              onPressed: () { _ctrl.clear(); ref.read(searchQueryProvider.notifier).state = ''; },
            ) : null,
          ),
        ),
      ),
      body: query.isEmpty ? _buildEmpty(context, l) : _buildResults(context, res, l),
    );
  }

  Widget _buildEmpty(BuildContext context, AppLocalizations l) {
    final cats = FoodApiEndpoints.categories.keys.toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.trendingNow, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8,
          children: ['🍕 Pizza', '🍔 Burger', '🍗 Chicken', '🍰 Desserts', '🥤 Drinks']
              .map((t) => GestureDetector(
                onTap: () { _ctrl.text = t.split(' ').last;
                  ref.read(searchQueryProvider.notifier).state = t.split(' ').last; },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.divider)),
                  child: Text(t, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                ),
              )).toList(),
        ),
        const SizedBox(height: 28),
        Text(l.categories, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, childAspectRatio: 3,
          crossAxisSpacing: 10, mainAxisSpacing: 10,
          children: cats.map((cat) {
            final icon = FoodApiEndpoints.categoryIcons[cat]!;
            final bg   = FoodApiEndpoints.categoryColors[cat] ?? AppColors.surfaceVariant;
            final fg   = FoodApiEndpoints.categoryIconColors[cat] ?? AppColors.primary;
            return GestureDetector(
              onTap: () => context.push('${AppRoutes.category}/$cat'),
              child: Container(
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(children: [
                  Icon(icon, color: fg, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(cat, style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, fontWeight: FontWeight.w500),
                      maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              ),
            );
          }).toList(),
        ),
      ]),
    );
  }

  Widget _buildResults(
      BuildContext context,
      AsyncValue<List<FoodItem>> res,
      AppLocalizations l,
      ) {
    return res.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (e, _) => Center(
        child: Text(e.toString()),
      ),
      data: (foods) {
        if (foods.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '🔍',
                  style: TextStyle(fontSize: 52),
                ),
                const SizedBox(height: 12),
                Text(
                  l.noResults,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  l.noResultsSub,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                '${foods.length} results found',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: foods.length,
                itemBuilder: (context, index) {
                  return FoodCard(
                    item: foods[index],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
