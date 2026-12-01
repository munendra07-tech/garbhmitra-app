import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'contraction_screen.dart';

import 'doctor_summary_screen.dart';

import 'readings_screen.dart';
import '../logic/showcase.dart';

import '../data/learn_content.dart';
import '../data/warning_content.dart';
import '../l10n/app_localizations.dart';
import '../logic/date_text.dart';
import '../logic/home_summary.dart';
import '../logic/journey_stage.dart';
import '../logic/pregnancy_dates.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';
import 'appointment_screen.dart';
import 'birth_plan_screen.dart';
import 'anganwadi_screen.dart';
import 'emergency_card_screen.dart';
import 'work_mode_screen.dart';
import 'family_share_screen.dart';
import 'hospital_bag_screen.dart';
import 'language_screen.dart';
import 'mcp_card_screen.dart';
import 'food_screen.dart';
import 'learn_screen.dart';
import 'medication_screen.dart';
import 'my_data_screen.dart';
import 'personal_reminders_screen.dart';
import 'questions_screen.dart';
import 'timeline_screen.dart';
import 'warning_screen.dart';

/// Home screen: greeting, pregnancy week, today's next items, and the
/// sections grouped as cards. Each section opens through its own builder
/// (never by matching translated text), so translations cannot break it.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  HomeSummary? _summary;
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _introStarted = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introStarted) return;
    _introStarted = true;
    // Respect the phone's "remove animations" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final s = await HomeSummary.load();
    if (!mounted) return;
    setState(() => _summary = s);
  }

  /// Opens a section, then refreshes the summary (the user may have
  /// changed a date, appointment or reminder there).
  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) _load();
  }

  String _greeting(AppLocalizations t) {
    final h = DateTime.now().hour;
    if (h < 12) return t.homeGreetingMorning;
    if (h < 17) return t.homeGreetingAfternoon;
    return t.homeGreetingEvening;
  }

  /// Fades and slides each block in, one after another.
  Widget _reveal(int index, Widget child) {
    final start = math.min(index * 0.07, 0.6);
    final curve = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, math.min(start + 0.4, 1), curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    final blocks = <Widget>[
      // Greeting
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greeting(t),
              style: text.titleSmall?.copyWith(color: AppColors.sageDeep),
            ),
            const SizedBox(height: 2),
            Text(
              t.appTitle,
              style: text.headlineMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t.homeMotto,
              style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
      _PregnancyCard(
        summary: _summary,
        onTap: () => _open(const TimelineScreen()),
      ),
      if (kShowcase) _NoticeBanner(text: t.showcaseBanner),
      _NoticeBanner(text: t.homeDemoNotice),
      _SectionTitle(t.homeTodayHeading),
      _Pair(
        left: _TodayCard(
          icon: Icons.event_outlined,
          color: AppColors.lavenderDeep,
          background: AppColors.lavenderSoft,
          title: t.homeNextCheckup,
          value: _appointmentText(context, t),
          onTap: () => _open(const AppointmentScreen()),
        ),
        right: _TodayCard(
          icon: Icons.notifications_none,
          color: AppColors.peachDeep,
          background: AppColors.peachSoft,
          title: t.homeNextReminder,
          value: _reminderText(context, t),
          onTap: () => _open(const PersonalRemindersScreen()),
        ),
      ),
      _SectionTitle(t.homeJourneyHeading),
      _JourneyCard(
        summary: _summary,
        onTap: () => _open(const TimelineScreen()),
      ),
      _SectionTitle(t.homeCareHeading),
      _CareRow(
        tiles: [
          _PictureTile(
            image: 'assets/images/garbhmitra/care_appointments.webp',
            imageLabel: t.careAppointmentsImageLabel,
            icon: Icons.event,
            title: t.homeTileAppointments,
            tint: AppColors.lavenderSoft,
            onTap: () => _open(const AppointmentScreen()),
          ),
          // No picture yet: the supplied one showed medicines, which the
          // image rules do not allow (docs/image_assets.md section 1).
          _PictureTile(
            image: null,
            imageLabel: null,
            icon: Icons.medication_outlined,
            title: t.homeTileMedication,
            tint: AppColors.peachSoft,
            onTap: () => _open(const MedicationScreen()),
          ),
          _PictureTile(
            image: 'assets/images/garbhmitra/care_questions.webp',
            imageLabel: t.careQuestionsImageLabel,
            icon: Icons.question_answer_outlined,
            title: t.homeTileQuestions,
            tint: AppColors.sageSoft,
            onTap: () => _open(const QuestionsScreen()),
          ),
        ],
      ),
      _ListCard(
        icon: Icons.alarm,
        title: t.homeTilePersonal,
        onTap: () => _open(const PersonalRemindersScreen()),
      ),
      _ListCard(
        icon: Icons.work_outline,
        title: t.homeWorkMode,
        onTap: () => _open(const WorkModeScreen()),
      ),
      _ListCard(
        icon: Icons.rice_bowl_outlined,
        title: t.homeTileAnganwadi,
        onTap: () => _open(const AnganwadiScreen()),
      ),
      _ListCard(
        icon: Icons.monitor_heart_outlined,
        title: t.homeTileReadings,
        onTap: () => _open(const ReadingsScreen()),
      ),
      _ListCard(
        icon: Icons.assignment_outlined,
        title: t.homeTileDoctorSummary,
        onTap: () => _open(const DoctorSummaryScreen()),
      ),
      _SectionTitle(t.homeReadyHeading),
      _ListCard(
        icon: Icons.contact_phone_outlined,
        title: t.homeReadyEmergency,
        onTap: () => _open(const EmergencyCardScreen()),
      ),
      _ListCard(
        icon: Icons.local_hospital_outlined,
        title: t.homeReadyPlan,
        onTap: () => _open(const BirthPlanScreen()),
      ),
      _ListCard(
        icon: Icons.timer_outlined,
        title: t.homeReadyContractions,
        onTap: () => _open(const ContractionScreen()),
      ),
      _ListCard(
        icon: Icons.luggage_outlined,
        title: t.homeReadyBag,
        onTap: () => _open(const HospitalBagScreen()),
      ),
      _ListCard(
        icon: Icons.photo_camera_outlined,
        title: t.homeReadyMcp,
        onTap: () => _open(const McpCardScreen()),
      ),
      _ListCard(
        icon: Icons.family_restroom,
        title: t.homeReadyFamily,
        onTap: () => _open(const FamilyShareScreen()),
      ),
      _SectionTitle(t.homeKitchenHeading),
      Text(
        t.homeKitchenHint,
        style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
      ),
      _KitchenStrip(
        cards: [
          for (final k in [
            (
              'food_dal_chawal',
              t.kitchenDalChawal,
              t.kitchenDalChawalImageLabel,
            ),
            (
              'food_roti_sabzi',
              t.kitchenRotiSabzi,
              t.kitchenRotiSabziImageLabel,
            ),
            ('food_millets', t.kitchenMillets, t.kitchenMilletsImageLabel),
            (
              'food_fruit_curd',
              t.kitchenFruitCurd,
              t.kitchenFruitCurdImageLabel,
            ),
          ])
            _KitchenCard(
              image: 'assets/images/garbhmitra/${k.$1}.webp',
              title: k.$2,
              imageLabel: k.$3,
              onTap: () => _open(const FoodScreen()),
            ),
        ],
      ),
      _SectionTitle(t.homeWellbeingHeading),
      _WellbeingCard(
        image: 'assets/images/wellbeing_water.webp',
        imageLabel: t.wellWaterImageLabel,
        title: t.wellWaterTitle,
        body: t.wellWaterBody,
        tint: AppColors.sageSoft,
        onTap: () => _open(const PersonalRemindersScreen()),
      ),
      _WellbeingCard(
        image: 'assets/images/wellbeing_rest.webp',
        imageLabel: t.wellRestImageLabel,
        title: t.wellRestTitle,
        body: t.wellRestBody,
        tint: AppColors.peachSoft,
        onTap: () => _open(const PersonalRemindersScreen()),
      ),
      _WellbeingCard(
        image: 'assets/images/wellbeing_walk.webp',
        imageLabel: t.wellWalkImageLabel,
        title: t.wellWalkTitle,
        body: t.wellWalkBody,
        tint: AppColors.lavenderSoft,
        onTap: () =>
            _open(LearnTopicScreen(topic: LearnLibrary.byId('movement')!)),
      ),
      _WarningCard(
        title: t.homeTileWarnings,
        hint: t.homeWarningsHint(WarningContent.emergencyNumber),
        onTap: () => _open(const WarningScreen()),
      ),
      _SectionTitle(t.homeMoreHeading),
      _ListCard(
        icon: Icons.menu_book_outlined,
        image: 'assets/images/garbhmitra/more_learn_reading.webp',
        imageLabel: t.moreLearnImageLabel,
        title: t.homeTileLearn,
        onTap: () => _open(const LearnScreen()),
      ),
      _ListCard(
        icon: Icons.folder_shared_outlined,
        image: 'assets/images/garbhmitra/more_my_data.webp',
        imageLabel: t.moreMyDataImageLabel,
        title: t.homeTileMyData,
        onTap: () => _open(const MyDataScreen()),
      ),
      _ListCard(
        icon: Icons.info_outline,
        image: 'assets/images/garbhmitra/more_family_tea.webp',
        imageLabel: t.moreAboutImageLabel,
        title: t.homeTileAbout,
        onTap: () => _open(const AboutScreen()),
      ),
      _ListCard(
        icon: Icons.translate,
        title: t.homeTileLanguage,
        onTap: () => _open(const LanguageScreen()),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          itemCount: blocks.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _reveal(i, blocks[i]),
        ),
      ),
    );
  }

  String _appointmentText(BuildContext context, AppLocalizations t) {
    final a = _summary?.nextAppointment;
    if (a == null) return t.homeNoCheckup;
    return '${a.title}\n${DateText.dateTime(context, a.when)}';
  }

  String _reminderText(BuildContext context, AppLocalizations t) {
    final r = _summary?.nextReminder;
    if (r == null) return t.homeNoReminder;
    final String what;
    switch (r.kind) {
      case NextReminderKind.water:
        what = t.personalKindWater;
      case NextReminderKind.restBreak:
        what = t.personalKindBreak;
      case NextReminderKind.walk:
        what = t.personalKindWalk;
      case NextReminderKind.custom:
        what = r.text ?? t.homeNextReminder;
      case NextReminderKind.medicine:
        what = (r.text == null || r.text!.trim().isEmpty)
            ? t.medReminderTitle
            : r.text!;
    }
    final now = DateTime.now();
    final time = DateText.time(context, r.at.hour, r.at.minute);
    final isToday =
        r.at.year == now.year && r.at.month == now.month && r.at.day == now.day;
    return '$what\n${isToday ? t.homeWhenToday(time) : t.homeWhenTomorrow(time)}';
  }
}

// ---------------------------------------------------------------------------
// Building blocks

/// Card that shrinks slightly while pressed, then opens.
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color color;
  final BorderRadius radius;
  final BoxBorder? border;

  const _Pressable({
    required this.child,
    required this.onTap,
    required this.color,
    this.radius = const BorderRadius.all(Radius.circular(AppTheme.radius)),
    this.border,
  });

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedScale(
      scale: _down && !still ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      child: Material(
        color: widget.color,
        shape: RoundedRectangleBorder(borderRadius: widget.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _down = v),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: widget.radius,
              border: widget.border,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600),
    ),
  );
}

/// Two cards side by side with equal height (they grow with large text).
class _Pair extends StatelessWidget {
  final Widget left;
  final Widget right;
  const _Pair({required this.left, required this.right});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    ),
  );
}

class _PregnancyCard extends StatelessWidget {
  final HomeSummary? summary;
  final VoidCallback onTap;
  const _PregnancyCard({required this.summary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = summary?.progress;

    final List<Widget> lines;
    if (summary == null) {
      lines = const [SizedBox(height: 64)]; // still loading
    } else if (p == null) {
      lines = [
        Text(
          t.homeAddDateTitle,
          style: text.titleLarge?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          t.homeAddDateBody,
          style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
        ),
      ];
    } else if (p.status != DatingStatus.ok) {
      lines = [
        Text(
          t.homeDateCheck,
          style: text.titleMedium?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ];
    } else {
      lines = [
        Text(
          t.homeWeekTitle(p.weeks!),
          style: text.headlineSmall?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          t.homeWeekDetail(p.weeks!, p.days!),
          style: text.bodyMedium?.copyWith(color: AppColors.sageDeep),
        ),
        const SizedBox(height: 8),
        Text(
          t.homeDueAround(DateText.date(context, p.dueDate!)),
          style: text.bodyMedium?.copyWith(color: AppColors.ink),
        ),
        Text(
          t.homeEstimateOnly,
          style: text.bodySmall?.copyWith(color: AppColors.inkSoft),
        ),
      ];
    }

    return _Pressable(
      onTap: onTap,
      color: AppColors.sageSoft,
      radius: const BorderRadius.all(Radius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HeroImage(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: lines,
            ),
          ),
        ],
      ),
    );
  }
}

/// The main 3D illustration at the top of the pregnancy card.
/// Loaded at screen size (not full size) to save memory on small phones.
/// If it ever fails to load, the card shows a plain sage area instead.
class _HeroImage extends StatelessWidget {
  const _HeroImage();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final cacheWidth = (mq.size.width * mq.devicePixelRatio).round();
    return AspectRatio(
      aspectRatio: 3 / 2,
      child: Semantics(
        image: true,
        label: t.homeHeroImageLabel,
        child: Image.asset(
          'assets/images/hero_mother_garden.webp',
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.sage),
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  final String text;
  const _NoticeBanner({required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.noticeBg,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, color: AppColors.peachDeep, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.ink)),
        ),
      ],
    ),
  );
}

class _TodayCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String value;
  final VoidCallback onTap;

  const _TodayCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Pressable(
      onTap: onTap,
      color: AppColors.white,
      border: Border.all(color: AppColors.border),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: text.labelLarge?.copyWith(color: AppColors.inkSoft),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: text.bodyMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A rounded 3D picture that loads at the size it is shown (to save memory
/// on small phones), has a spoken description, and falls back to a plain
/// coloured panel with [icon] if the file is missing or cannot be read.
class _CardImage extends StatelessWidget {
  final String? image;
  final String? label;
  final double aspectRatio;
  final IconData icon;
  final Color fallback;
  final BorderRadius radius;
  final Alignment alignment;

  /// About how wide the picture is on screen, so it loads at that size.
  final double shownWidth;

  const _CardImage({
    required this.shownWidth,
    required this.image,
    required this.label,
    required this.aspectRatio,
    required this.icon,
    required this.fallback,
    this.radius = const BorderRadius.all(Radius.circular(14)),
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    Widget panel() => ColoredBox(
      color: fallback,
      child: Center(child: Icon(icon, color: AppColors.ink, size: 32)),
    );
    return ClipRRect(
      borderRadius: radius,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: image == null
            ? panel()
            : Semantics(
                image: true,
                label: label,
                child: Image.asset(
                  image!,
                  fit: BoxFit.cover,
                  alignment: alignment,
                  cacheWidth: (shownWidth * dpr).round().clamp(1, 1200),
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => panel(),
                ),
              ),
      ),
    );
  }
}

/// "Your journey": one plant picture chosen from the saved pregnancy date
/// (seed, sprout, bloom). Opens the Pregnancy timeline.
class _JourneyCard extends StatelessWidget {
  final HomeSummary? summary;
  final VoidCallback onTap;
  const _JourneyCard({required this.summary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = summary?.progress;
    final stage = JourneyStages.fromProgress(p);
    final label = switch (stage) {
      JourneyStage.seed => t.journeySeedImageLabel,
      JourneyStage.sprout => t.journeySproutImageLabel,
      JourneyStage.bloom => t.journeyBloomImageLabel,
    };
    final imgWidth = (MediaQuery.sizeOf(context).width * 0.3).clamp(
      96.0,
      150.0,
    );
    return _Pressable(
      onTap: onTap,
      color: AppColors.sageSoft,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: imgWidth,
              child: _CardImage(
                shownWidth: imgWidth,
                image: JourneyStages.imageFor(stage),
                label: label,
                aspectRatio: 3 / 4,
                icon: Icons.spa_outlined,
                fallback: AppColors.sage,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.homeTileTimeline,
                    style: text.titleMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (p != null &&
                      p.status == DatingStatus.ok &&
                      p.weeks != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      t.homeWeekTitle(p.weeks!),
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.sageDeep,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    t.journeyBody,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}

/// The three "Your care" picture tiles. Side by side on a normal phone;
/// stacked as full-width rows when the screen is narrow or the phone uses
/// large text, so titles never get squeezed.
class _CareRow extends StatelessWidget {
  final List<_PictureTile> tiles;
  const _CareRow({required this.tiles});

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, c) {
        final sideBySide = scale <= 1.15 && c.maxWidth >= 340;
        if (!sideBySide) {
          return Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                tiles[i].copyWith(stacked: true),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: tiles[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PictureTile extends StatelessWidget {
  final String? image;
  final String? imageLabel;
  final IconData icon;
  final String title;
  final Color tint;
  final VoidCallback onTap;
  final bool stacked;

  const _PictureTile({
    required this.image,
    required this.imageLabel,
    required this.icon,
    required this.title,
    required this.tint,
    required this.onTap,
    this.stacked = false,
  });

  _PictureTile copyWith({required bool stacked}) => _PictureTile(
    image: image,
    imageLabel: imageLabel,
    icon: icon,
    title: title,
    tint: tint,
    onTap: onTap,
    stacked: stacked,
  );

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600);
    final picture = _CardImage(
      shownWidth: stacked ? 88 : MediaQuery.sizeOf(context).width / 3,
      image: image,
      label: imageLabel,
      aspectRatio: 1,
      icon: icon,
      fallback: AppColors.white,
      radius: const BorderRadius.all(Radius.circular(12)),
      alignment: Alignment.topCenter,
    );
    return _Pressable(
      onTap: onTap,
      color: tint,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: stacked
            ? Row(
                children: [
                  SizedBox(width: 88, child: picture),
                  const SizedBox(width: 14),
                  Expanded(child: Text(title, style: style)),
                  const Icon(Icons.chevron_right, color: AppColors.inkSoft),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  picture,
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(title, style: style),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
      ),
    );
  }
}

/// "Indian kitchen": food pictures the user swipes sideways. All open the
/// Food screen, where the user ticks what is at home and sees meal ideas.
class _KitchenStrip extends StatelessWidget {
  final List<Widget> cards;
  const _KitchenStrip({required this.cards});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          cards[i],
        ],
      ],
    ),
  );
}

class _KitchenCard extends StatelessWidget {
  final String image;
  final String imageLabel;
  final String title;
  final VoidCallback onTap;

  const _KitchenCard({
    required this.image,
    required this.imageLabel,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // About two and a half cards fit on screen, so it is clear there is more.
    final width = (MediaQuery.sizeOf(context).width * 0.42).clamp(140.0, 220.0);
    return SizedBox(
      width: width,
      child: _Pressable(
        onTap: onTap,
        color: AppColors.peachSoft,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardImage(
                shownWidth: width - 16,
                image: image,
                label: imageLabel,
                aspectRatio: 4 / 3,
                icon: Icons.restaurant,
                fallback: AppColors.white,
                radius: const BorderRadius.all(Radius.circular(12)),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  final String title;
  final String hint;
  final VoidCallback onTap;

  const _WarningCard({
    required this.title,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => _Pressable(
    onTap: onTap,
    color: AppColors.dangerBg,
    border: Border.all(color: AppColors.dangerBorder),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.danger),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(hint, style: const TextStyle(color: AppColors.danger)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.danger),
        ],
      ),
    ),
  );
}

/// Daily wellbeing card: a rounded 3D illustration on the left, a short
/// title and line on the right. Grows with large text; the picture keeps
/// its 3:4 shape. Words come from translations, never from the image.
class _WellbeingCard extends StatelessWidget {
  final String image;
  final String imageLabel;
  final String title;
  final String body;
  final Color tint;
  final VoidCallback onTap;

  const _WellbeingCard({
    required this.image,
    required this.imageLabel,
    required this.title,
    required this.body,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mq = MediaQuery.of(context);
    // Picture width scales with the screen (about a third), within limits.
    final imgWidth = (mq.size.width * 0.3).clamp(96.0, 150.0);
    return _Pressable(
      onTap: onTap,
      color: tint,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: imgWidth,
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Semantics(
                    image: true,
                    label: imageLabel,
                    child: Image.asset(
                      image,
                      fit: BoxFit.cover,
                      cacheWidth: (imgWidth * mq.devicePixelRatio).round(),
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: AppColors.sage),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}

/// A white row card. With [image] it shows a small picture on the left
/// (falling back to [icon] if the picture cannot load); without, the icon.
class _ListCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? image;
  final String? imageLabel;

  const _ListCard({
    required this.icon,
    required this.title,
    required this.onTap,
    this.image,
    this.imageLabel,
  });

  @override
  Widget build(BuildContext context) => _Pressable(
    onTap: onTap,
    color: AppColors.white,
    border: Border.all(color: AppColors.border),
    child: Padding(
      padding: image == null
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
          : const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          if (image == null)
            Icon(icon, color: AppColors.sageDeep)
          else
            SizedBox(
              width: 96,
              child: _CardImage(
                shownWidth: 96,
                image: image,
                label: imageLabel,
                aspectRatio: 3 / 2,
                icon: icon,
                fallback: AppColors.sageSoft,
                radius: const BorderRadius.all(Radius.circular(12)),
              ),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppColors.ink),
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.inkSoft),
        ],
      ),
    ),
  );
}
