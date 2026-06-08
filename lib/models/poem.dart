class Poem {
  const Poem({
    required this.title,
    required this.author,
    required this.lines,
  });

  final String title;
  final String author;
  final List<String> lines;

  String get displayTitle => '$title - $author';
}
