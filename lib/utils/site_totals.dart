/// The work done and money paid for one person on one site.
class SiteLine {
  const SiteLine(this.name, this.source, this.work, this.paid);

  final String name;
  final String source;
  final double work;
  final double paid;
}

/// Everyone with records on [projectId], ordered by section and then name.
List<SiteLine> buildSiteLines({
  required Object? projectId,
  required List<Map<String, Object?>> works,
  required List<Map<String, Object?>> payments,
  required List<String> sources,
}) {
  final totals = <(String, String), (double, double)>{};

  void add(Map<String, Object?> row, {num work = 0, num paid = 0}) {
    if (row['project_id'] != projectId) return;
    final key = (row['source'] as String, row['name'] as String);
    final (oldWork, oldPaid) = totals[key] ?? (0.0, 0.0);
    totals[key] = (oldWork + work, oldPaid + paid);
  }

  for (final row in works) {
    add(row, work: row['total'] as num);
  }
  for (final row in payments) {
    add(row, paid: row['amount'] as num);
  }

  return [
    for (final MapEntry(key: key, value: value) in totals.entries)
      if (sources.contains(key.$1))
        SiteLine(key.$2, key.$1, value.$1, value.$2),
  ]..sort((a, b) {
    final bySource = sources
        .indexOf(a.source)
        .compareTo(sources.indexOf(b.source));
    return bySource != 0 ? bySource : a.name.compareTo(b.name);
  });
}
