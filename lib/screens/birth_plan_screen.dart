import 'package:flutter/material.dart';

import '../widgets/medical_review_notice.dart';

import '../data/birth_plan.dart';
import '../l10n/app_localizations.dart';
import '../logic/emergency_card_text.dart';
import '../logic/phone_actions.dart';
import '../logic/read_aloud.dart';
import '../widgets/listen_button.dart';
import '../widgets/notice_box.dart';

/// The user's own birth and emergency plan, and important phone numbers.
class BirthPlanScreen extends StatefulWidget {
  const BirthPlanScreen({super.key});

  /// Translated name of a contact role (also used by Warning Signs and the
  /// family summary).
  static String roleName(AppLocalizations t, ContactRole r) => switch (r) {
    ContactRole.hospital => t.roleHospital,
    ContactRole.asha => t.roleAsha,
    ContactRole.anm => t.roleAnm,
    ContactRole.doctor => t.roleDoctor,
    ContactRole.family => t.roleFamily,
    ContactRole.transport => t.roleTransport,
    ContactRole.ambulance => t.roleAmbulance,
    ContactRole.bloodDonor => t.roleBloodDonor,
    ContactRole.anganwadi => t.roleAnganwadi,
    ContactRole.other => t.roleOther,
  };

  @override
  State<BirthPlanScreen> createState() => _BirthPlanScreenState();
}

class _BirthPlanScreenState extends State<BirthPlanScreen> {
  late AppLocalizations t;
  bool _loaded = false;
  bool _locked = false;
  List<SavedContact> _contacts = [];

  final _hospital = TextEditingController();
  final _address = TextEditingController();
  final _transport = TextEditingController();
  final _companion = TextEditingController();
  final _homeCare = TextEditingController();
  final _other = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    t = AppLocalizations.of(context);
  }

  @override
  void initState() {
    super.initState();
    BirthPlanStore.load().then((r) {
      if (!mounted) return;
      setState(() {
        _hospital.text = r.plan.hospital;
        _address.text = r.plan.hospitalAddress;
        _transport.text = r.plan.transport;
        _companion.text = r.plan.companion;
        _homeCare.text = r.plan.homeCare;
        _other.text = r.plan.otherNotes;
        _contacts = r.contacts;
        _locked = r.hadProblem;
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    for (final c in [
      _hospital,
      _address,
      _transport,
      _companion,
      _homeCare,
      _other,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _savePlan() async {
    FocusScope.of(context).unfocus();
    try {
      await BirthPlanStore.savePlan(
        BirthPlan(
          hospital: _hospital.text.trim(),
          hospitalAddress: _address.text.trim(),
          transport: _transport.text.trim(),
          companion: _companion.text.trim(),
          homeCare: _homeCare.text.trim(),
          otherNotes: _other.text.trim(),
        ),
      );
      _toast(t.planSaved);
    } catch (_) {
      _toast(t.planSaveFailed);
    }
  }

  Future<void> _saveContacts(List<SavedContact> updated) async {
    try {
      await BirthPlanStore.saveContacts(updated);
      if (!mounted) return;
      setState(() => _contacts = updated);
    } catch (_) {
      _toast(t.planSaveFailed);
    }
  }

  Future<void> _editContact([SavedContact? existing]) async {
    final result = await showDialog<SavedContact>(
      context: context,
      builder: (_) => ContactDialog(existing: existing),
    );
    if (result == null) return;
    final updated = [
      for (final c in _contacts)
        if (c.id == result.id) result else c,
      if (existing == null) result,
    ];
    await _saveContacts(updated);
  }

  Future<void> _deleteContact(SavedContact c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t.planDeleteContactConfirm(c.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.planDeleteContact),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _saveContacts([
      for (final x in _contacts)
        if (x.id != c.id) x,
    ]);
  }

  Future<void> _call(SavedContact c) async {
    final ok = await PhoneActions.dial(c.dialNumber);
    if (!ok) _toast(t.planCallFailed);
  }

  Widget _field(TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      enabled: !_locked,
      maxLength: BirthPlan.maxLength,
      minLines: 1,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        counterText: '',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(t.planTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(t.planTitle),
        actions: [
          ListenButton(
            parts: (t, lang) => [
              SpokenPart(t.planTitle, lang),
              SpokenPart(t.planIntro, lang),
              for (final (label, value) in EmergencyCardText.details(
                t,
                BirthPlan(
                  hospital: _hospital.text,
                  hospitalAddress: _address.text,
                  transport: _transport.text,
                  companion: _companion.text,
                ),
              ))
                SpokenPart('$label. $value', lang),
              for (final line in EmergencyCardText.contactLines(t, _contacts))
                SpokenPart(line, lang),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MedicalReviewNotice(),
          if (_locked)
            NoticeBox(
              kind: NoticeKind.draft,
              margin: const EdgeInsets.only(bottom: 12),
              child: Text(t.planUnreadable),
            ),
          Text(t.planIntro, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              t.planContactsHeading,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 4),
          Text(t.planContactsHint),
          const SizedBox(height: 8),
          if (_contacts.isEmpty) Text(t.planNoContacts),
          for (final c in _contacts)
            Card(
              child: ListTile(
                title: Text(c.name),
                subtitle: Text(
                  '${BirthPlanScreen.roleName(t, c.role)} · ${c.phone}',
                ),
                onTap: _locked ? null : () => _editContact(c),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.call),
                      tooltip: t.planCall(c.name),
                      onPressed: () => _call(c),
                    ),
                    if (!_locked)
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: t.planDeleteContact,
                        onPressed: () => _deleteContact(c),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _locked ? null : () => _editContact(),
              icon: const Icon(Icons.person_add_alt),
              label: Text(t.planAddContact),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              t.planPlanHeading,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          _field(_hospital, t.planHospital),
          _field(_address, t.planHospitalAddress),
          _field(_transport, t.planTransport),
          _field(_companion, t.planCompanion),
          _field(_homeCare, t.planHomeCare),
          _field(_other, t.planOtherNotes),
          FilledButton.icon(
            onPressed: _locked ? null : _savePlan,
            icon: const Icon(Icons.save),
            label: Text(t.planSave),
          ),
          const SizedBox(height: 12),
          Text(t.planSavedOnPhone, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

/// Add or change one saved number. Owns its text controllers and frees
/// them only after the dialog has closed.
class ContactDialog extends StatefulWidget {
  final SavedContact? existing;

  /// The type shown first when adding a new number.
  final ContactRole initialRole;
  const ContactDialog({
    super.key,
    this.existing,
    this.initialRole = ContactRole.asha,
  });

  @override
  State<ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<ContactDialog> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _phone = TextEditingController(text: widget.existing?.phone ?? '');
  late ContactRole _role = widget.existing?.role ?? widget.initialRole;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save(AppLocalizations t) {
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final phone = SavedContact.cleanPhone(_phone.text);
    if (name.isEmpty) {
      setState(() => _error = t.planNameMissing);
      return;
    }
    if (phone == null) {
      setState(() => _error = t.planPhoneInvalid);
      return;
    }
    Navigator.of(context).pop(
      SavedContact(
        id: widget.existing?.id ?? SavedContact.newId(),
        role: _role,
        name: name.length > SavedContact.maxNameLength
            ? name.substring(0, SavedContact.maxNameLength).trim()
            : name,
        phone: phone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.existing == null ? t.planAddContact : t.planEditContact,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<ContactRole>(
              initialValue: _role,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.planContactRole),
              items: [
                for (final r in ContactRole.values)
                  DropdownMenuItem(
                    value: r,
                    child: Text(BirthPlanScreen.roleName(t, r)),
                  ),
              ],
              onChanged: (r) => setState(() => _role = r ?? _role),
            ),
            TextField(
              controller: _name,
              maxLength: SavedContact.maxNameLength,
              decoration: InputDecoration(labelText: t.planContactName),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 20,
              decoration: InputDecoration(labelText: t.planContactPhone),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.commonCancel),
        ),
        TextButton(onPressed: () => _save(t), child: Text(t.commonSave)),
      ],
    );
  }
}
