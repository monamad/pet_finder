import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pet_finder/view/widgets/bottom_nav_bar.dart';
import '../cubit/cat_cubit.dart';
import '../cubit/cat_state.dart';
import 'widgets/custom_app_bar.dart';
import 'widgets/custom_search_bar.dart';
import 'widgets/category_tabs.dart';
import 'widgets/cat_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CatCubit()..fetchCats(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: const CustomAppBar(),
        body: BlocBuilder<CatCubit, CatState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomSearchBar(
                  onSearchChanged: (query) {
                    context.read<CatCubit>().searchCats(query);
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                if (state is CatLoaded)
                  CategoryTabs(
                    selectedCategory: state.selectedCategory,
                    onCategorySelected: (category) {
                      context.read<CatCubit>().filterByCategory(category);
                    },
                  ),

                const SizedBox(height: 16),

                Expanded(child: _buildBody(state)),
              ],
            );
          },
        ),
        bottomNavigationBar: const CustomBottomNavBar(),
      ),
    );
  }

  Widget _buildBody(CatState state) {
    if (state is CatLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.teal));
    }

    if (state is CatError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Error loading cats',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (state is CatLoaded) {
      if (state.filteredCats.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'No cats found',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        itemCount: state.filteredCats.length,
        itemBuilder: (context, index) {
          final cat = state.filteredCats[index];
          return CatCard(
            cat: cat,
            onFavoritePressed: () {
              context.read<CatCubit>().toggleFavorite(cat);
            },
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}
