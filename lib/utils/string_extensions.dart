// Helper extension method for string capitalization
extension StringExtension on String {
  String capitalize() {
    if (this.isEmpty) return this;
    return this.split(' ').map((word) =>
      word.isNotEmpty
        ? '${word[0].toUpperCase()}${word.substring(1)}'
        : ''
    ).join(' ');
  }
}

