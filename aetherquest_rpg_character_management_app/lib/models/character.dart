class Character {
  final String id;
  final String name;
  final int level;
  final String? imageUrl; // New image URL

  Character({
    required this.id,
    required this.name,
    required this.level,
    this.imageUrl,
  });

  factory Character.fromMap(Map<String, dynamic> map) {
    return Character(
      id: map['id'] as String,
      name: map['name'] as String,
      level: map['level'] as int,
      imageUrl: map['image_url'] as String?, // Handle null safely
    );
  }
}
