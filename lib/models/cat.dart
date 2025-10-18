class Cat {
  final String name;
  final String imperial;
  final String origin;
  final String referenceImageId;
  final bool isFavorite;

  Cat({
    required this.name,
    required this.imperial,
    required this.origin,
    required this.referenceImageId,
    this.isFavorite = false,
  });

  factory Cat.fromJson(Map<String, dynamic> json) {
    return Cat(
      name: json['name'] ?? '',
      imperial: json['weight']?['imperial'] ?? '',
      origin: json['origin'] ?? '',
      referenceImageId: json['reference_image_id'] ?? '',
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'imperial': imperial,
      'origin': origin,
      'reference_image_id': referenceImageId,
      'isFavorite': isFavorite,
    };
  }

  Cat copyWith({
    String? name,
    String? imperial,
    String? origin,
    String? referenceImageId,
    bool? isFavorite,
  }) {
    return Cat(
      name: name ?? this.name,
      imperial: imperial ?? this.imperial,
      origin: origin ?? this.origin,
      referenceImageId: referenceImageId ?? this.referenceImageId,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
