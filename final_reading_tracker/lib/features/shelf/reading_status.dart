enum ReadingStatus {
  wantToRead('Want to read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);

  final String label;

  static ReadingStatus fromName(String name) =>
      values.where((s) => s.name == name).firstOrNull ?? wantToRead;
}
