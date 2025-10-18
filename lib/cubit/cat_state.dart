import '../models/cat.dart';

abstract class CatState {}

class CatInitial extends CatState {}

class CatLoading extends CatState {}

class CatLoaded extends CatState {
  final List<Cat> cats;
  final List<Cat> filteredCats;
  final String selectedCategory;

  CatLoaded({
    required this.cats,
    List<Cat>? filteredCats,
    this.selectedCategory = 'All',
  }) : filteredCats = filteredCats ?? cats;

  CatLoaded copyWith({
    List<Cat>? cats,
    List<Cat>? filteredCats,
    String? selectedCategory,
  }) {
    return CatLoaded(
      cats: cats ?? this.cats,
      filteredCats: filteredCats ?? this.filteredCats,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class CatError extends CatState {
  final String message;

  CatError(this.message);
}
