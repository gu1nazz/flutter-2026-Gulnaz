/// Where a book is on my shelf. Stored on the server by [name].
enum ReadingStatus {
  wantToRead('Want to read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);

  final String label;

  /// Unknown text from the server → wantToRead, so one odd row does not
  /// break the whole list.
  static ReadingStatus fromName(String name) =>
      values.where((s) => s.name == name).firstOrNull ?? wantToRead;
}
