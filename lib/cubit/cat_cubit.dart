import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_calls.dart';
import '../models/cat.dart';
import '../services/favorites_service.dart';
import 'cat_state.dart';

class CatCubit extends Cubit<CatState> {
  CatCubit() : super(CatInitial());

  Future<void> fetchCats() async {
    emit(CatLoading());

    try {
      final cats = await ApiCalls.getCatBreeds();
      final favoriteIds = await FavoritesService.getFavoriteIds();

      // Update cats with favorite status
      final catsWithFavorites = cats.map((cat) {
        return cat.copyWith(isFavorite: favoriteIds.contains(cat.name));
      }).toList();

      emit(CatLoaded(cats: catsWithFavorites, filteredCats: catsWithFavorites));
    } catch (e) {
      emit(CatError(e.toString()));
    }
  }

  Future<void> toggleFavorite(Cat cat) async {
    final currentState = state;
    if (currentState is CatLoaded) {
      try {
        if (cat.isFavorite) {
          await FavoritesService.removeFromFavorites(cat);
        } else {
          await FavoritesService.addToFavorites(cat);
        }

        // Update the cat in the lists
        final updatedCat = cat.copyWith(isFavorite: !cat.isFavorite);

        final updatedCats = currentState.cats.map((c) {
          return c.name == cat.name ? updatedCat : c;
        }).toList();

        final updatedFilteredCats = currentState.filteredCats.map((c) {
          return c.name == cat.name ? updatedCat : c;
        }).toList();

        emit(
          currentState.copyWith(
            cats: updatedCats,
            filteredCats: updatedFilteredCats,
          ),
        );
      } catch (e) {
        // Handle error silently or show a message
        // You could emit an error state or show a snackbar here
      }
    }
  }

  void searchCats(String query) {
    final currentState = state;
    if (currentState is CatLoaded) {
      List<Cat> filteredCats;

      if (query.isEmpty) {
        filteredCats = _applyCategoryFilter(
          currentState.cats,
          currentState.selectedCategory,
        );
      } else {
        final searchFiltered = currentState.cats
            .where(
              (cat) => cat.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();

        filteredCats = _applyCategoryFilter(
          searchFiltered,
          currentState.selectedCategory,
        );
      }

      emit(currentState.copyWith(filteredCats: filteredCats));
    }
  }

  void filterByCategory(String category) {
    final currentState = state;
    if (currentState is CatLoaded) {
      final filteredCats = _applyCategoryFilter(currentState.cats, category);
      emit(
        currentState.copyWith(
          filteredCats: filteredCats,
          selectedCategory: category,
        ),
      );
    }
  }

  List<Cat> _applyCategoryFilter(List<Cat> cats, String category) {
    switch (category) {
      case 'All':
        return cats;
      case 'egypt country':
        return cats
            .where(
              (cat) =>
                  cat.origin.toLowerCase().contains('egypt') ||
                  cat.origin.toLowerCase().contains('egyptian'),
            )
            .toList();
      default:
        return cats;
    }
  }
}
