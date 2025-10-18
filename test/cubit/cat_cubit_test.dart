import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pet_finder/cubit/cat_cubit.dart';
import 'package:pet_finder/cubit/cat_state.dart';
import 'package:pet_finder/models/cat.dart';

void main() {
  group('CatCubit Tests', () {
    late CatCubit catCubit;
    late List<Cat> mockCats;

    setUp(() {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});

      catCubit = CatCubit();
      mockCats = [
        Cat(
          name: 'Abyssinian',
          imperial: '7 - 10',
          origin: 'Egypt',
          referenceImageId: 'abys123',
        ),
        Cat(
          name: 'Persian',
          imperial: '7 - 12',
          origin: 'Iran',
          referenceImageId: 'persian123',
        ),
        Cat(
          name: 'Aegean',
          imperial: '7 - 10',
          origin: 'Greece',
          referenceImageId: 'aegean123',
        ),
      ];
    });

    tearDown(() {
      catCubit.close();
    });

    test('initial state is CatInitial', () {
      expect(catCubit.state, isA<CatInitial>());
    });

    blocTest<CatCubit, CatState>(
      'emits [CatLoading, CatLoaded] when fetchCats succeeds',
      build: () => catCubit,
      act: (cubit) => cubit.fetchCats(),
      expect: () => [isA<CatLoading>(), isA<CatLoaded>()],
    );

    group('searchCats', () {
      blocTest<CatCubit, CatState>(
        'filters cats by name when search query is provided',
        build: () => catCubit,
        seed: () => CatLoaded(cats: mockCats, filteredCats: mockCats),
        act: (cubit) => cubit.searchCats('Persian'),
        expect: () => [
          isA<CatLoaded>()
              .having(
                (state) => state.filteredCats.length,
                'filtered cats count',
                1,
              )
              .having(
                (state) => state.filteredCats.first.name,
                'filtered cat name',
                'Persian',
              ),
        ],
      );

      blocTest<CatCubit, CatState>(
        'shows all cats when search query is empty',
        build: () => catCubit,
        seed: () => CatLoaded(
          cats: mockCats,
          filteredCats: [mockCats.first],
        ),
        act: (cubit) => cubit.searchCats(''),
        expect: () => [
          isA<CatLoaded>().having(
            (state) => state.filteredCats.length,
            'filtered cats count',
            mockCats.length,
          ),
        ],
      );

      blocTest<CatCubit, CatState>(
        'returns empty list when no cats match search query',
        build: () => catCubit,
        seed: () => CatLoaded(cats: mockCats, filteredCats: mockCats),
        act: (cubit) => cubit.searchCats('Nonexistent'),
        expect: () => [
          isA<CatLoaded>().having(
            (state) => state.filteredCats.length,
            'filtered cats count',
            0,
          ),
        ],
      );

      blocTest<CatCubit, CatState>(
        'search is case insensitive',
        build: () => catCubit,
        seed: () => CatLoaded(cats: mockCats, filteredCats: mockCats),
        act: (cubit) => cubit.searchCats('persian'),
        expect: () => [
          isA<CatLoaded>()
              .having(
                (state) => state.filteredCats.length,
                'filtered cats count',
                1,
              )
              .having(
                (state) => state.filteredCats.first.name,
                'filtered cat name',
                'Persian',
              ),
        ],
      );
    });

    group('filterByCategory', () {
      blocTest<CatCubit, CatState>(
        'shows all cats when "All" category is selected',
        build: () => catCubit,
        seed: () => CatLoaded(cats: mockCats, filteredCats: mockCats),
        act: (cubit) => cubit.filterByCategory('All'),
        expect: () => [
          isA<CatLoaded>()
              .having(
                (state) => state.filteredCats.length,
                'filtered cats count',
                mockCats.length,
              )
              .having(
                (state) => state.selectedCategory,
                'selected category',
                'All',
              ),
        ],
      );

      blocTest<CatCubit, CatState>(
        'filters cats by Egypt origin when "egypt country" is selected',
        build: () => catCubit,
        seed: () => CatLoaded(cats: mockCats, filteredCats: mockCats),
        act: (cubit) => cubit.filterByCategory('egypt country'),
        expect: () => [
          isA<CatLoaded>()
              .having(
                (state) => state.filteredCats.length,
                'filtered cats count',
                1,
              )
              .having(
                (state) => state.filteredCats.first.name,
                'filtered cat name',
                'Abyssinian',
              )
              .having(
                (state) => state.selectedCategory,
                'selected category',
                'egypt country',
              ),
        ],
      );
    });

    group('toggleFavorite', () {
      blocTest<CatCubit, CatState>(
        'adds cat to favorites when not already favorite',
        build: () => catCubit,
        seed: () => CatLoaded(
          cats: [mockCats.first.copyWith(isFavorite: false)],
          filteredCats: [mockCats.first.copyWith(isFavorite: false)],
        ),
        act: (cubit) => cubit.toggleFavorite(mockCats.first),
        expect: () => [
          isA<CatLoaded>().having(
            (state) => state.cats.first.isFavorite,
            'cat is favorite',
            true,
          ),
        ],
      );

      blocTest<CatCubit, CatState>(
        'removes cat from favorites when already favorite',
        build: () => catCubit,
        seed: () => CatLoaded(
          cats: [mockCats.first.copyWith(isFavorite: true)],
          filteredCats: [mockCats.first.copyWith(isFavorite: true)],
        ),
        act: (cubit) =>
            cubit.toggleFavorite(mockCats.first.copyWith(isFavorite: true)),
        expect: () => [
          isA<CatLoaded>().having(
            (state) => state.cats.first.isFavorite,
            'cat is not favorite',
            false,
          ),
        ],
      );
    });
  });
}
