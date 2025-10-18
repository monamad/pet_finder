import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cat.dart';
import '../services/favorites_service.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(FavoritesInitial());

  Future<void> loadFavorites() async {
    emit(FavoritesLoading());

    try {
      final favorites = await FavoritesService.getFavorites();
      emit(FavoritesLoaded(favorites: favorites));
    } catch (e) {
      emit(FavoritesError(e.toString()));
    }
  }

  Future<void> removeFromFavorites(Cat cat) async {
    final currentState = state;
    if (currentState is FavoritesLoaded) {
      try {
        await FavoritesService.removeFromFavorites(cat);

        // Remove from the current list
        final updatedFavorites = currentState.favorites
            .where((favCat) => favCat.name != cat.name)
            .toList();

        emit(FavoritesLoaded(favorites: updatedFavorites));
      } catch (e) {
        emit(FavoritesError(e.toString()));
      }
    }
  }
}
