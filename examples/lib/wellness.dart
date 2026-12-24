// WellnessScreen — example screen built with the premium Flutter design skill.
//
// Recipe: calm light editorial; editorial list + progress hero.
// Copy/adapt: Change the greeting/date, plan items and session list data at the top of the file; swap the accent colour token to rebrand; the sticky CTA and checklist states work as-is.
// Self-contained: only package:flutter/material.dart, no assets, no network.
// Sample data is hard-coded; wire your own state/data where marked by usage.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Tokens — the only values used on this screen.
// ---------------------------------------------------------------------------
abstract final class _T {
  // Colour: warm ivory base, warm ink, ONE deep-green accent.
  static const base = Color(0xFFF7F3EC);
  static const surface = Color(0xFFFFFDF8);
  static const ink = Color(0xFF1E2A24);
  static const accent = Color(0xFF2F5D50);
  static const accentSoft = Color(0xFFE3EEE7);
  static const muted = Color(0xFF5F7065);
  static const hairline = Color(0xFFE2DACB);
  static const success = Color(0xFF2E7D4F);

  // Spacing scale.
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const screenPad = 24.0;

  // Radius: one small, one large.
  static const rSmall = 12.0;
  static const rLarge = 24.0;
}

// ---------------------------------------------------------------------------
// Data (realistic, in-file; a real app would inject this).
// ---------------------------------------------------------------------------
class _PlanItem {
  const _PlanItem(this.title, this.detail, this.minutes);
  final String title;
  final String detail;
  final int minutes;
}

class _Session {
  const _Session(this.title, this.when, this.minutes, this.focus);
  final String title;
  final String when;
  final int minutes;
  final String focus;
}

const _plan = <_PlanItem>[
  _PlanItem('Morning stretch', 'Neck, shoulders and spine', 8),
  _PlanItem('Breathing reset', 'Box breathing, 4 rounds', 5),
  _PlanItem('Guided meditation', 'Body scan with Meera', 15),
  _PlanItem('Evening walk', 'Easy pace, no phone', 20),
];

const _sessions = <_Session>[
  _Session('Sunrise yoga flow', 'Tomorrow · 6:30 AM', 30, 'Mobility'),
  _Session('Deep sleep wind-down', 'Tomorrow · 9:45 PM', 18, 'Sleep'),
  _Session('Focus before work', 'Friday · 8:00 AM', 12, 'Focus'),
];

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------
class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  final Set<int> _done = {0, 1};
  final Set<int> _reminders = {0};
  bool _started = false;
  bool _bellSeen = false;

  double get _progress => _done.length / _plan.length;
  int get _minutesLeft => _plan
      .asMap()
      .entries
      .where((e) => !_done.contains(e.key))
      .fold(0, (sum, e) => sum + e.value.minutes);

  void _togglePlan(int i) {
    setState(() => _done.contains(i) ? _done.remove(i) : _done.add(i));
  }

  void _toggleReminder(int i) {
    setState(
      () => _reminders.contains(i) ? _reminders.remove(i) : _reminders.add(i),
    );
  }

  void _onBell() {
    setState(() => _bellSeen = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('You are all caught up. Next session: tomorrow 6:30 AM.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _startSession() async {
    if (!_started) {
      setState(() => _started = true);
      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: _T.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
        ),
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              _T.screenPad,
              _T.s32,
              _T.screenPad,
              _T.s24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: _T.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: _T.success,
                    size: 30,
                  ),
                ),
                const SizedBox(height: _T.s16),
                const Text(
                  'Session started',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: _T.ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: _T.s8),
                const Text(
                  'Guided meditation · 15 min with Meera. '
                  'Find a comfortable seat — we will keep your place here.',
                  style: TextStyle(fontSize: 15, height: 1.5, color: _T.muted),
                ),
                const SizedBox(height: _T.s24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: _T.accent,
                      foregroundColor: _T.surface,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_T.rSmall),
                      ),
                    ),
                    child: const Text('Back to today'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resuming your guided meditation where you left off.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: _T.base,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            _T.screenPad,
            _T.s16,
            _T.screenPad,
            _T.s32,
          ),
          children: [
            _Header(bellSeen: _bellSeen, onBell: _onBell),
            const SizedBox(height: _T.s24),
            const Text(
              'THURSDAY, 24 DECEMBER',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.6,
                color: _T.muted,
              ),
            ),
            const SizedBox(height: _T.s8),
            const Text(
              'Good evening,\nAarav.',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w600,
                height: 1.12,
                letterSpacing: -0.5,
                color: _T.ink,
              ),
            ),
            const SizedBox(height: _T.s24),
            _ProgressHero(
              progress: _progress,
              doneCount: _done.length,
              totalCount: _plan.length,
              minutesLeft: _minutesLeft,
              reduceMotion: reduceMotion,
            ),
            const SizedBox(height: _T.s32),
            const _SectionTitle('Today\u2019s plan'),
            const SizedBox(height: _T.s8),
            for (var i = 0; i < _plan.length; i++) ...[
              _PlanRow(
                item: _plan[i],
                done: _done.contains(i),
                onTap: () => _togglePlan(i),
              ),
              if (i < _plan.length - 1)
                const Divider(height: 1, thickness: 1, color: _T.hairline),
            ],
            const SizedBox(height: _T.s32),
            const _SectionTitle('Upcoming sessions'),
            const SizedBox(height: _T.s12),
            for (var i = 0; i < _sessions.length; i++) ...[
              _SessionRow(
                session: _sessions[i],
                reminderOn: _reminders.contains(i),
                onTap: () => _toggleReminder(i),
              ),
              if (i < _sessions.length - 1) const SizedBox(height: _T.s12),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _StickyCta(started: _started, onTap: _startSession),
    );
  }
}

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  const _Header({required this.bellSeen, required this.onBell});
  final bool bellSeen;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _T.accent,
            shape: BoxShape.circle,
          ),
          child: const Text(
            'A',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _T.surface,
            ),
          ),
        ),
        const SizedBox(width: _T.s12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aarav Sharma',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _T.ink,
                ),
              ),
              Text(
                'Day 12 of your routine',
                style: TextStyle(fontSize: 13, color: _T.muted),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: bellSeen
              ? 'Notifications, all caught up'
              : 'Notifications, 1 new',
          child: IconButton(
            onPressed: onBell,
            iconSize: 24,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Badge(
              isLabelVisible: !bellSeen,
              smallSize: 8,
              backgroundColor: _T.accent,
              child: const Icon(
                Icons.notifications_none_rounded,
                color: _T.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({
    required this.progress,
    required this.doneCount,
    required this.totalCount,
    required this.minutesLeft,
    required this.reduceMotion,
  });

  final double progress;
  final int doneCount;
  final int totalCount;
  final int minutesLeft;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(_T.s24),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Row(
        children: [
          Semantics(
            label:
                'Today\u2019s progress: $percent percent, '
                '$doneCount of $totalCount done',
            child: SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                    builder: (context, value, _) => CustomPaint(
                      size: const Size(104, 104),
                      painter: _RingPainter(value),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: _T.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: _T.s24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TODAY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.6,
                    color: _T.muted,
                  ),
                ),
                const SizedBox(height: _T.s4),
                Text(
                  minutesLeft == 0
                      ? 'All done. Well rested.'
                      : '$minutesLeft min to go',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                    color: _T.ink,
                  ),
                ),
                const SizedBox(height: _T.s4),
                Text(
                  '$doneCount of $totalCount practices complete',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: _T.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Offset.zero & size;
    final track = Paint()
      ..color = _T.accentSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final arc = Paint()
      ..color = _T.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    const pi = 3.141592653589793;
    canvas.drawArc(rect.deflate(stroke / 2), 0, pi * 2, false, track);
    canvas.drawArc(
      rect.deflate(stroke / 2),
      -pi / 2,
      pi * 2 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: _T.ink,
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.item, required this.done, required this.onTap});
  final _PlanItem item;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: done,
      label:
          '${item.title}, ${item.minutes} minutes, ${done ? 'done' : 'not done'}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: _T.s12),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: done ? _T.accent : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? _T.accent : _T.muted,
                      width: 1.5,
                    ),
                  ),
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: _T.surface,
                        )
                      : null,
                ),
                const SizedBox(width: _T.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                          color: done ? _T.muted : _T.ink,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: _T.muted,
                        ),
                      ),
                      const SizedBox(height: _T.s4),
                      Text(
                        item.detail,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: _T.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: _T.s12),
                Text(
                  '${item.minutes} min',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _T.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.reminderOn,
    required this.onTap,
  });
  final _Session session;
  final bool reminderOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          '${session.title}, ${session.when}, ${session.minutes} minutes. '
          'Reminder ${reminderOn ? 'on' : 'off'}. Tap to '
          '${reminderOn ? 'turn off' : 'turn on'}.',
      child: Material(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_T.rLarge),
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(
              horizontal: _T.s16,
              vertical: _T.s12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_T.rLarge),
              border: Border.all(
                color: reminderOn ? _T.accent : _T.hairline,
                width: reminderOn ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: _T.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.self_improvement_rounded,
                    size: 22,
                    color: _T.accent,
                  ),
                ),
                const SizedBox(width: _T.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: _T.ink,
                        ),
                      ),
                      const SizedBox(height: _T.s4),
                      Text(
                        '${session.when} · ${session.minutes} min · '
                        '${session.focus}',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: _T.muted,
                        ),
                      ),
                      const SizedBox(height: _T.s4),
                      Text(
                        reminderOn ? 'Reminder on' : 'Tap for reminder',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: reminderOn ? _T.accent : _T.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: _T.s8),
                Icon(
                  reminderOn
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  size: 22,
                  color: reminderOn ? _T.accent : _T.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StickyCta extends StatelessWidget {
  const _StickyCta({required this.started, required this.onTap});
  final bool started;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _T.base,
        border: Border(top: BorderSide(color: _T.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            _T.screenPad,
            _T.s12,
            _T.screenPad,
            _T.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.schedule_rounded, size: 16, color: _T.muted),
                  const SizedBox(width: _T.s8),
                  Flexible(
                    child: Text(
                      started
                          ? 'Guided meditation · in progress'
                          : 'Next up: Guided meditation · 15 min',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: _T.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: _T.s12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                  label: Text(
                    started
                        ? 'Resume today\u2019s session'
                        : 'Start today\u2019s session',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _T.accent,
                    foregroundColor: _T.surface,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_T.rSmall),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
