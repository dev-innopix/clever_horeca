enum LibraryCategory {
  all('All'),
  grape('Grape'),
  region('Region'),
  tool('Tool');

  final String label;
  const LibraryCategory(this.label);
}

class LibraryArticle {
  final String id;
  final String title;
  final String excerpt;
  final LibraryCategory category;
  final String imageUrl;
  final String readTime;
  final List<String> body;

  const LibraryArticle({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.category,
    required this.imageUrl,
    required this.readTime,
    required this.body,
  });
}
