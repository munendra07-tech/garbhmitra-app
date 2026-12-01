// The list of Anganwadi centres in Telangana, grouped by district, ICDS
// project and sector. Names and codes only (no coordinates, no counts of
// women). Source: Telangana Women Development and Child Welfare Department
// through Open Data Telangana, "Government Open Data License - India",
// August 2026 report. Built by tool/make_telangana_centres.py. It may be out
// of date or incomplete and it gives no distances.

import 'dart:convert';

import 'package:flutter/services.dart';

class AwcCentre {
  final String id;
  final String name;
  const AwcCentre(this.id, this.name);
}

class TelanganaCentres {
  static const String asset = 'assets/data/telangana_anganwadi_centres.json';

  /// district -> project -> sector -> centres
  final Map<String, Map<String, Map<String, List<AwcCentre>>>> _tree;

  /// "2026-08": the month of the report the list was made from.
  final String month;

  const TelanganaCentres._(this._tree, this.month);

  static TelanganaCentres? _cached;

  static Future<TelanganaCentres> load({AssetBundle? bundle}) async {
    final cached = _cached;
    if (cached != null && bundle == null) return cached;
    final text = await (bundle ?? rootBundle).loadString(asset);
    final loaded = parse(text);
    if (bundle == null) _cached = loaded;
    return loaded;
  }

  static TelanganaCentres parse(String text) {
    final doc = jsonDecode(text) as Map<String, dynamic>;
    final tree = <String, Map<String, Map<String, List<AwcCentre>>>>{};
    final districts = doc['districts'] as Map<String, dynamic>;
    for (final d in districts.entries) {
      final projects = <String, Map<String, List<AwcCentre>>>{};
      for (final p in (d.value as Map<String, dynamic>).entries) {
        final sectors = <String, List<AwcCentre>>{};
        for (final s in (p.value as Map<String, dynamic>).entries) {
          sectors[s.key] = [
            for (final c in s.value as List)
              AwcCentre((c as List)[0] as String, c[1] as String),
          ];
        }
        projects[p.key] = sectors;
      }
      tree[d.key] = projects;
    }
    return TelanganaCentres._(tree, (doc['month'] as String?) ?? '');
  }

  List<String> get districts => _tree.keys.toList();

  List<String> projects(String district) =>
      (_tree[district]?.keys.toList() ?? []);

  List<String> sectors(String district, String project) =>
      (_tree[district]?[project]?.keys.toList() ?? []);

  List<AwcCentre> centres(String district, String project, String sector) =>
      _tree[district]?[project]?[sector] ?? const [];

  int get total => _tree.values.fold(
    0,
    (a, d) =>
        a +
        d.values.fold(
          0,
          (b, p) => b + p.values.fold(0, (c, s) => c + s.length),
        ),
  );
}
