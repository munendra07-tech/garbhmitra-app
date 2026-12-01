// Hospital bag checklist. The suggested items are DRAFT: everyday items
// written by Claude (10 Nov 2026), not medical advice, to be checked by the
// clinical reviewer (review sheet rows HB1 onwards). The user can tick them
// and add her own items. Saved on the phone only.
//
// Item ids are saved: never change an id (the words may change).

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum BagGroup { mother, baby }

class BagSuggestion {
  final String id;
  final BagGroup group;
  final String text;
  const BagSuggestion(this.id, this.group, this.text);
}

class CustomBagItem {
  final String id;
  final String text;
  final bool ticked;
  const CustomBagItem({
    required this.id,
    required this.text,
    this.ticked = false,
  });

  static const int maxLength = 60;

  CustomBagItem copyWith({bool? ticked}) =>
      CustomBagItem(id: id, text: text, ticked: ticked ?? this.ticked);

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'ticked': ticked};
}

class HospitalBag {
  final Set<String> ticked;
  final List<CustomBagItem> custom;
  const HospitalBag({this.ticked = const {}, this.custom = const []});

  int get tickedCount => ticked.length + custom.where((c) => c.ticked).length;
  int get totalCount => HospitalBagContent.suggestions.length + custom.length;
}

class HospitalBagContent {
  static const List<BagSuggestion> suggestions = [
    BagSuggestion(
      'mcp_card',
      BagGroup.mother,
      'Mother and Child Protection (MCP) card, and any reports or papers '
          'from your check-ups',
    ),
    BagSuggestion(
      'id_card',
      BagGroup.mother,
      'An identity card, and any scheme or insurance card you have',
    ),
    BagSuggestion(
      'prescriptions',
      BagGroup.mother,
      'Medicines your doctor gave you, in their packets, with the '
          'prescription',
    ),
    BagSuggestion('money', BagGroup.mother, 'Some money for travel and food'),
    BagSuggestion('phone', BagGroup.mother, 'Mobile phone and charger'),
    BagSuggestion(
      'numbers',
      BagGroup.mother,
      'Important phone numbers written on paper',
    ),
    BagSuggestion(
      'clothes',
      BagGroup.mother,
      'Loose, comfortable clothes that open at the front',
    ),
    BagSuggestion('pads', BagGroup.mother, 'Sanitary pads'),
    BagSuggestion(
      'wash',
      BagGroup.mother,
      'Soap, towel, toothbrush, comb and slippers',
    ),
    BagSuggestion('water', BagGroup.mother, 'A water bottle'),
    BagSuggestion(
      'baby_clothes',
      BagGroup.baby,
      'Soft, clean cotton clothes for the baby',
    ),
    BagSuggestion(
      'baby_wrap',
      BagGroup.baby,
      'Soft clean cloths or a blanket to wrap the baby',
    ),
    BagSuggestion('baby_cap', BagGroup.baby, 'A cap and socks for the baby'),
    BagSuggestion(
      'baby_nappies',
      BagGroup.baby,
      'Clean cloth nappies or diapers',
    ),
  ];
}

class HospitalBagLoadResult {
  final HospitalBag bag;
  final bool hadProblem;
  const HospitalBagLoadResult(this.bag, this.hadProblem);
}

class HospitalBagStore {
  static const String _key = 'hospital_bag_v1';

  static Future<HospitalBagLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      return const HospitalBagLoadResult(HospitalBag(), false);
    }
    try {
      final d = jsonDecode(raw);
      if (d is! Map) return const HospitalBagLoadResult(HospitalBag(), true);
      var problem = false;
      final known = {for (final s in HospitalBagContent.suggestions) s.id};
      final ticked = <String>{};
      final t = d['ticked'];
      if (t is List) {
        for (final id in t) {
          // Ticks for removed suggestions are dropped quietly.
          if (id is String && known.contains(id)) ticked.add(id);
        }
      } else if (t != null) {
        problem = true;
      }
      final custom = <CustomBagItem>[];
      final c = d['custom'];
      if (c is List) {
        for (final item in c) {
          if (item is Map &&
              item['id'] is String &&
              item['text'] is String &&
              (item['text'] as String).trim().isNotEmpty) {
            custom.add(
              CustomBagItem(
                id: item['id'] as String,
                text: item['text'] as String,
                ticked: item['ticked'] == true,
              ),
            );
          } else {
            problem = true;
          }
        }
      } else if (c != null) {
        problem = true;
      }
      return HospitalBagLoadResult(
        HospitalBag(ticked: ticked, custom: custom),
        problem,
      );
    } catch (_) {
      return const HospitalBagLoadResult(HospitalBag(), true);
    }
  }

  static Future<void> save(HospitalBag bag) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'ticked': bag.ticked.toList()..sort(),
        'custom': bag.custom.map((c) => c.toJson()).toList(),
      }),
    );
  }
}
