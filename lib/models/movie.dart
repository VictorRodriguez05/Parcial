class Movie {
  final String id;
  final String title;
  final String description;
  final String image;
  final String category;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.category,
  });

  factory Movie.fromFirestore(String id, Map<String, dynamic> data) {
    return Movie(
      id: id,
      title: data["title"] ?? "Sin título",
      description: data["description"] ?? "",
      image: data["image"] ?? "placeholder.png", // solo el nombre
      category: data["category"] ?? "",
    );
  }
}
