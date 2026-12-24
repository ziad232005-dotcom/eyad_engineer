/// The three kinds of accounts. [label] is the value stored in the database.
enum Source {
  workers('عمال', 'العمال'),
  suppliers('موردين', 'الموردين'),
  companies('شركات', 'الشركات');

  const Source(this.label, this.title);

  static Source fromLabel(String label) =>
      values.firstWhere((source) => source.label == label);

  final String label;
  final String title;
}
