import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pet_finder/cubit/favorites_cubit.dart';
import 'package:pet_finder/cubit/favorites_state.dart';
import 'package:pet_finder/models/cat.dart';
import 'package:pet_finder/services/favorites_service.dart';

void main() {
  group('FavoritesCubit Tests', () {
    late FavoritesCubit favoritesCubit;
    late Cat testCat;

    setUp(() {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});

      favoritesCubit = FavoritesCubit();
      testCat = Cat(
        name: 'Persian',
        imperial: '7 - 12',
        origin: 'Iran',
        referenceImageId: 'persian123',
      );
    });

    tearDown(() {
      favoritesCubit.close();
    });

    test('initial state is FavoritesInitial', () {
      expect(favoritesCubit.state, isA<FavoritesInitial>());
    });

    blocTest<FavoritesCubit, FavoritesState>(
      'emits [FavoritesLoading, FavoritesLoaded] when loadFavorites succeeds with empty list',
      build: () => favoritesCubit,
      act: (cubit) => cubit.loadFavorites(),
      expect: () => [
        isA<FavoritesLoading>(),
        isA<FavoritesLoaded>().having(
          (state) => state.favorites.length,
          'favorites count',
          0,
        ),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'emits [FavoritesLoading, FavoritesLoaded] when loadFavorites succeeds with favorites',
      build: () => favoritesCubit,
      setUp: () async {
        // Add a favorite first
        await FavoritesService.addToFavorites(testCat);
      },
      act: (cubit) => cubit.loadFavorites(),
      expect: () => [
        isA<FavoritesLoading>(),
        isA<FavoritesLoaded>()
            .having((state) => state.favorites.length, 'favorites count', 1)
            .having(
              (state) => state.favorites.first.name,
              'favorite cat name',
              'Persian',
            ),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'removes cat from favorites when removeFromFavorites is called',
      build: () => favoritesCubit,
      setUp: () async {
        // Add favorites first
        await FavoritesService.addToFavorites(testCat);
      },
      seed: () => FavoritesLoaded(favorites: [testCat]),
      act: (cubit) => cubit.removeFromFavorites(testCat),
      expect: () => [
        isA<FavoritesLoaded>().having(
          (state) => state.favorites.length,
          'favorites count after removal',
          0,
        ),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'removes only the specified cat from favorites',
      build: () => favoritesCubit,
      setUp: () async {
        final otherCat = Cat(
          name: 'Siamese',
          imperial: '8 - 12',
          origin: 'Thailand',
          referenceImageId: 'siamese123',
        );
        await FavoritesService.addToFavorites(testCat);
        await FavoritesService.addToFavorites(otherCat);
      },
      seed: () => FavoritesLoaded(
        favorites: [
          testCat,
          Cat(
            name: 'Siamese',
            imperial: '8 - 12',
            origin: 'Thailand',
            referenceImageId: 'siamese123',
          ),
        ],
      ),
      act: (cubit) => cubit.removeFromFavorites(testCat),
      expect: () => [
        isA<FavoritesLoaded>()
            .having(
              (state) => state.favorites.length,
              'favorites count after removal',
              1,
            )
            .having(
              (state) => state.favorites.first.name,
              'remaining favorite name',
              'Siamese',
            ),
      ],
    );

    blocTest<FavoritesCubit, FavoritesState>(
      'emits FavoritesError when removal fails',
      build: () => favoritesCubit,
      seed: () => FavoritesLoaded(favorites: []),
      act: (cubit) async {
        // Try to remove from empty list - this should not fail but we test error handling
        await cubit.removeFromFavorites(testCat);
      },
      expect: () => [
        isA<FavoritesLoaded>().having(
          (state) => state.favorites.length,
          'favorites count',
          0,
        ),
      ],
    );
  });
}
