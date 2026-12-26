/// Choices for the project drop-down; an empty key means no project.
Map<String, String> projectChoices(List<Map<String, Object?>> projects) => {
  '': 'بدون موقع',
  for (final project in projects) '${project['id']}': project['name'] as String,
};

/// The site a form starts with: the record's own one, or the only site there
/// is when adding.
String initialProject(
  List<Map<String, Object?>> projects,
  Map<String, Object?>? existing,
) {
  if (existing != null) return '${existing['project_id'] ?? ''}';
  return projects.length == 1 ? '${projects.single['id']}' : '';
}

/// Adds a readable `project` column to each row.
List<Map<String, Object?>> withProjectNames(
  List<Map<String, Object?>> rows,
  List<Map<String, Object?>> projects,
) {
  final names = projectChoices(projects);
  return [
    for (final row in rows)
      {
        ...row,
        'project': row['project_id'] == null
            ? ''
            : names['${row['project_id']}'],
      },
  ];
}
