class Book {
  String id;
  String title;
  String author;
  String category;
  String? imageUrl;
  String year;
  String summary;
  bool favorite;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    this.imageUrl,
    this.year = '',
    this.summary = '',
    this.favorite = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'category': category,
        'imageUrl': imageUrl,
        'year': year,
        'summary': summary,
        'favorite': favorite,
      };

  factory Book.fromMap(Map<String, dynamic> m) => Book(
        id: m['id'] ?? '',
        title: m['title'] ?? '',
        author: m['author'] ?? '',
        category: m['category'] ?? '',
        imageUrl: m['imageUrl'],
        year: m['year'] ?? '',
        summary: m['summary'] ?? '',
        favorite: m['favorite'] == true,
      );

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? category,
    String? imageUrl,
    String? year,
    String? summary,
    bool? favorite,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      year: year ?? this.year,
      summary: summary ?? this.summary,
      favorite: favorite ?? this.favorite,
    );
  }
}
