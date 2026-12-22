/// The three kinds of accounts. [label] is the value stored in the database.
enum Source {
  workers('عمال', 'العمال'),
  suppliers('موردين', 'الموردين'),
  companies('شركات', 'الشركات');

  const Source(this.label, this.title);

  final String label;
  final String title;
}
