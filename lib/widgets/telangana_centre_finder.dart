import 'package:flutter/material.dart';

import '../data/telangana_centres.dart';
import '../l10n/app_localizations.dart';

/// Lists the Anganwadi centres of one Telangana sector. She chooses her
/// district, ICDS project and sector from the list that ships inside the app
/// (no internet, no location permission, nothing leaves the phone).
class TelanganaCentreFinder extends StatefulWidget {
  /// Replaced in tests; null loads the list bundled with the app.
  final Future<TelanganaCentres> Function()? loader;
  const TelanganaCentreFinder({super.key, this.loader});

  @override
  State<TelanganaCentreFinder> createState() => _TelanganaCentreFinderState();
}

class _TelanganaCentreFinderState extends State<TelanganaCentreFinder> {
  TelanganaCentres? _data;
  bool _failed = false;
  String? _district;
  String? _project;
  String? _sector;

  @override
  void initState() {
    super.initState();
    (widget.loader ?? TelanganaCentres.load)().then(
      (d) {
        if (mounted) setState(() => _data = d);
      },
      onError: (_) {
        if (mounted) setState(() => _failed = true);
      },
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      key: ValueKey('$label-$value-${items.length}'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final i in items)
          DropdownMenuItem(
            value: i,
            child: Text(i, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (_failed) return Text(t.finderLoadFailed);
    final data = _data;
    if (data == null) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final d = _district;
    final p = _project;
    final s = _sector;
    final centres = (d != null && p != null && s != null)
        ? data.centres(d, p, s)
        : const <AwcCentre>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _dropdown(
          label: t.finderDistrict,
          value: d,
          items: data.districts,
          onChanged: (v) => setState(() {
            _district = v;
            _project = null;
            _sector = null;
          }),
        ),
        if (d == null)
          Text(t.finderPickDistrict)
        else ...[
          _dropdown(
            label: t.finderProject,
            value: p,
            items: data.projects(d),
            onChanged: (v) => setState(() {
              _project = v;
              _sector = null;
            }),
          ),
          if (p == null)
            Text(t.finderPickProject)
          else ...[
            _dropdown(
              label: t.finderSector,
              value: s,
              items: data.sectors(d, p),
              onChanged: (v) => setState(() => _sector = v),
            ),
            if (s == null) Text(t.finderPickSector),
          ],
        ],
        if (s != null) ...[
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              t.finderCount(centres.length),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 4),
          for (final c in centres)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.home_work_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.finderCentre(c.name, c.id))),
                ],
              ),
            ),
        ],
        const SizedBox(height: 12),
        Text(t.finderSource(data.month), style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
