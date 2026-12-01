// The user's own birth and emergency plan, and the phone numbers she wants
// close at hand. The app only RECORDS what she types; it never suggests a
// hospital or a person. Saved on the phone only.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Who a saved number belongs to. Names are saved: never rename them.
// `ambulance`, `bloodDonor` and `anganwadi` were added 13 Nov 2026.
enum ContactRole {
  hospital,
  asha,
  anm,
  doctor,
  family,
  transport,
  ambulance,
  bloodDonor,
  anganwadi,
  other,
}

class SavedContact {
  final String id;
  final ContactRole role;
  final String name;
  final String phone;

  static const int maxNameLength = 40;

  const SavedContact({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
  });

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  /// Keeps digits, a leading +, spaces and dashes. Returns null if the
  /// number has fewer than 3 or more than 15 digits.
  static String? cleanPhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9][0-9 \-]*$').hasMatch(trimmed)) return null;
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 3 || digits.length > 15) return null;
    return trimmed.replaceAll(RegExp(r'\s+'), ' ');
  }

  /// The number in the form the phone's dialler accepts.
  String get dialNumber => phone.replaceAll(RegExp(r'[ \-]'), '');

  bool get isValid =>
      id.trim().isNotEmpty &&
      name.trim().isNotEmpty &&
      cleanPhone(phone) != null;

  /// Hospital, ASHA, ANM and doctor numbers are shown on the Warning Signs
  /// screen for quick calling.
  bool get isCare =>
      role == ContactRole.hospital ||
      role == ContactRole.asha ||
      role == ContactRole.anm ||
      role == ContactRole.doctor;

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.name,
    'name': name,
    'phone': phone,
  };

  factory SavedContact.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String?;
    return SavedContact(
      id: (json['id'] as String?) ?? '',
      role: ContactRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => ContactRole.other,
      ),
      name: (json['name'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
    );
  }
}

/// Free-text answers. Every field is optional.
class BirthPlan {
  final String hospital;
  final String hospitalAddress;
  final String transport;
  final String companion;
  final String homeCare;
  final String otherNotes;

  static const int maxLength = 200;

  const BirthPlan({
    this.hospital = '',
    this.hospitalAddress = '',
    this.transport = '',
    this.companion = '',
    this.homeCare = '',
    this.otherNotes = '',
  });

  bool get isEmpty =>
      hospital.trim().isEmpty &&
      hospitalAddress.trim().isEmpty &&
      transport.trim().isEmpty &&
      companion.trim().isEmpty &&
      homeCare.trim().isEmpty &&
      otherNotes.trim().isEmpty;

  Map<String, dynamic> toJson() => {
    'hospital': hospital,
    'hospitalAddress': hospitalAddress,
    'transport': transport,
    'companion': companion,
    'homeCare': homeCare,
    'otherNotes': otherNotes,
  };

  factory BirthPlan.fromJson(Map<String, dynamic> json) {
    String s(String k) => (json[k] is String) ? json[k] as String : '';
    return BirthPlan(
      hospital: s('hospital'),
      hospitalAddress: s('hospitalAddress'),
      transport: s('transport'),
      companion: s('companion'),
      homeCare: s('homeCare'),
      otherNotes: s('otherNotes'),
    );
  }
}

class BirthPlanLoadResult {
  final BirthPlan plan;
  final List<SavedContact> contacts;

  /// True if some saved data could not be read. The screen must say so and
  /// must not overwrite it silently.
  final bool hadProblem;
  const BirthPlanLoadResult(this.plan, this.contacts, this.hadProblem);
}

class BirthPlanStore {
  static const String _planKey = 'birth_plan_v1';
  static const String _contactsKey = 'saved_contacts_v1';

  static Future<BirthPlanLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    var problem = false;

    var plan = const BirthPlan();
    final rawPlan = prefs.getString(_planKey);
    if (rawPlan != null) {
      try {
        final d = jsonDecode(rawPlan);
        if (d is Map<String, dynamic>) {
          plan = BirthPlan.fromJson(d);
        } else {
          problem = true;
        }
      } catch (_) {
        problem = true;
      }
    }

    final contacts = <SavedContact>[];
    final rawContacts = prefs.getString(_contactsKey);
    if (rawContacts != null) {
      try {
        final d = jsonDecode(rawContacts);
        if (d is List) {
          for (final item in d) {
            if (item is Map<String, dynamic>) {
              final c = SavedContact.fromJson(item);
              if (c.isValid) {
                contacts.add(c);
              } else {
                problem = true;
              }
            } else {
              problem = true;
            }
          }
        } else {
          problem = true;
        }
      } catch (_) {
        problem = true;
      }
    }
    return BirthPlanLoadResult(plan, contacts, problem);
  }

  static Future<void> savePlan(BirthPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_planKey, jsonEncode(plan.toJson()));
  }

  static Future<void> saveContacts(List<SavedContact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _contactsKey,
      jsonEncode(contacts.map((c) => c.toJson()).toList()),
    );
  }
}
