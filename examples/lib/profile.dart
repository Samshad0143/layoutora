// ProfileScreen — example screen built with the premium Flutter design skill.
//
// Recipe: calm light editorial; profile / settings (layout-recipes.md §6).
// Copy/adapt: Replace the sample identity, plan and rows with your data
// source; keep one primary CTA (the upgrade), quiet rows, and the
// destructive group separated at the bottom. Appearance switching rethemes
// this screen for real — lift _Palette into your app theme to go app-wide.
// Self-contained: only package:flutter/material.dart, no assets, no network.
// Sample data is hard-coded; wire your own state/data where marked by usage.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Design tokens — spacing, radii and type. Colour lives in _Palette below
// because appearance (light / system / dark) is a working setting here.
// Direction: calm light editorial. Warm ivory base, deep green single accent.
// ---------------------------------------------------------------------------
abstract final class _T {
  // Spacing scale: 4, 8, 12, 16, 24, 32, 48. Screen padding 24.
  static const pad = 24.0;

  // Radius: small, button, large, sheet. No other radii.
  static const rSmall = 12.0;
  static const rButton = 16.0;
  static const rLarge = 24.0;
  static const rSheet = 28.0;

  // Type (colour applied from the palette at use site).
  static const name = TextStyle(
    fontSize: 24,
    height: 1.2,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.25,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
  );
  static const rowTitle = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(fontSize: 15, height: 1.5);
  static const bodyStrong = TextStyle(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );
  static const caption = TextStyle(fontSize: 12.5, height: 1.4);
  static const label = TextStyle(
    fontSize: 11.5,
    height: 1.3,
    letterSpacing: 1.1,
    fontWeight: FontWeight.w600,
  );
  static const cta = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
}

class _Palette {
  const _Palette({
    required this.bg,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.hairline,
    required this.danger,
    required this.dangerSolid,
    required this.onDanger,
  });

  final Color bg;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color hairline;
  final Color danger;
  final Color dangerSolid;
  final Color onDanger;

  static const light = _Palette(
    bg: Color(0xFFF5F1E8), // warm ivory
    surface: Color(0xFFFFFCF4),
    surfaceMuted: Color(0xFFE9E2D2),
    ink: Color(0xFF18211B),
    muted: Color(0xFF5F6B62),
    accent: Color(0xFF176B4A), // the one accent
    accentSoft: Color(0xFFDCE9DE),
    onAccent: Color(0xFFF7FBF7),
    hairline: Color(0xFFE2DACB),
    danger: Color(0xFFA63A2E),
    dangerSolid: Color(0xFFB3261E),
    onDanger: Color(0xFFFFF7F2),
  );

  // Same direction after dark: warm charcoal, accent lifted for contrast.
  static const dark = _Palette(
    bg: Color(0xFF171512),
    surface: Color(0xFF211E1A),
    surfaceMuted: Color(0xFF2E2A24),
    ink: Color(0xFFF2EEE6),
    muted: Color(0xFFB9B1A3),
    accent: Color(0xFF8FD0AC),
    accentSoft: Color(0xFF24382C),
    onAccent: Color(0xFF10231A),
    hairline: Color(0xFF38332C),
    danger: Color(0xFFEFA79D),
    dangerSolid: Color(0xFFB3261E),
    onDanger: Color(0xFFFFF7F2),
  );
}

enum _Appearance { light, system, dark }

extension on _Appearance {
  String get label => switch (this) {
    _Appearance.light => 'Light',
    _Appearance.system => 'System',
    _Appearance.dark => 'Dark',
  };
}

enum _Session { active, signedOut, deleted }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Aarav Mehta';
  bool _isPremium = false;
  bool _notifications = true;
  bool _productUpdates = false;
  _Appearance _appearance = _Appearance.light;
  _Session _session = _Session.active;

  bool get _dark =>
      _appearance == _Appearance.dark ||
      (_appearance == _Appearance.system &&
          MediaQuery.platformBrightnessOf(context) == Brightness.dark);

  _Palette get _p => _dark ? _Palette.dark : _Palette.light;

  bool get _reducedMotion => MediaQuery.disableAnimationsOf(context);

  // Type styles with palette colour applied.
  TextStyle get _nameStyle => _T.name.copyWith(color: _p.ink);
  TextStyle get _titleStyle => _T.title.copyWith(color: _p.ink);
  TextStyle get _rowTitleStyle => _T.rowTitle.copyWith(color: _p.ink);
  TextStyle get _bodyStyle => _T.body.copyWith(color: _p.ink);
  TextStyle get _bodyStrongStyle => _T.bodyStrong.copyWith(color: _p.ink);
  TextStyle get _captionStyle => _T.caption.copyWith(color: _p.muted);
  TextStyle get _labelStyle => _T.label.copyWith(color: _p.muted);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _p.bg,
      body: SafeArea(
        child: _session == _Session.active ? _profileView() : _signedOutView(),
      ),
    );
  }

  // ------------------------------------------------------------------ views
  Widget _profileView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(_T.pad, 16, _T.pad, 32),
      children: [
        Text('PROFILE', style: _labelStyle),
        const SizedBox(height: 16),
        _identityHeader(),
        const SizedBox(height: 24),
        _planCard(),
        const SizedBox(height: 32),
        _group('ACCOUNT', [
          _row(
            icon: Icons.person_outline_rounded,
            title: 'Personal details',
            value: _name,
            semanticsLabel: 'Personal details, $_name. Edit profile',
            onTap: _editProfile,
          ),
          _row(
            icon: Icons.verified_user_outlined,
            title: 'Email & phone',
            caption: 'aarav.mehta@northwind.in',
            value: 'Verified',
            onTap: () => _infoSheet(
              'Email & phone',
              'Email aarav.mehta@northwind.in — verified.\n\n'
                  'Phone +91 98200 12345 — verified. '
                  'Security codes are sent to this number.',
            ),
          ),
          _row(
            icon: Icons.lock_outline_rounded,
            title: 'Password & security',
            caption: 'Last changed August 2026',
            onTap: () => _infoSheet(
              'Password & security',
              'Signed in on 3 devices. The most recent was a Pixel 9 '
                  'in Bengaluru, today.\n\n'
                  'Changing your password signs out every other device.',
              actionLabel: 'Email me a reset link',
              onAction: () =>
                  _snack('Reset link sent to aarav.mehta@northwind.in'),
            ),
          ),
          _row(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy & data',
            caption: 'Download or erase your data',
            onTap: () => _infoSheet(
              'Privacy & data',
              'Your data is never sold. You can download everything '
                  'we hold about you, or erase it, from the privacy '
                  'centre — requests complete within 7 days.',
            ),
          ),
        ]),
        const SizedBox(height: 32),
        _group('PREFERENCES', [
          _toggleRow(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            caption: 'Bills, renewals and security alerts',
            value: _notifications,
            onChanged: (v) => _setToggle(
              label: 'Notifications',
              value: v,
              apply: (next) => _notifications = next,
            ),
          ),
          _toggleRow(
            icon: Icons.campaign_outlined,
            title: 'Product updates',
            caption: 'New features, at most once a month',
            value: _productUpdates,
            onChanged: (v) => _setToggle(
              label: 'Product updates',
              value: v,
              apply: (next) => _productUpdates = next,
            ),
          ),
          _appearanceBlock(),
        ]),
        const SizedBox(height: 32),
        _group('PAYMENTS', [
          _row(
            icon: Icons.credit_card_outlined,
            title: 'Payment method',
            value: 'Visa ··4242',
            onTap: () => _infoSheet(
              'Payment method',
              'Visa ending 4242, expires 08/2028.\n\n'
                  'This card is charged on renewal. '
                  'We email you 3 days before any charge.',
              actionLabel: 'Update card',
              onAction: () => _snack(
                'Secure card update link sent to aarav.mehta@northwind.in',
              ),
            ),
          ),
          _row(
            icon: Icons.receipt_long_outlined,
            title: 'Billing history',
            caption: 'Last invoice 12 Dec 2026 · ₹499',
            onTap: () => _infoSheet(
              'Billing history',
              '12 Dec 2026 — ₹499 · Paid\n'
                  '12 Nov 2026 — ₹499 · Paid\n'
                  '12 Oct 2026 — ₹499 · Paid\n\n'
                  'GST invoices are emailed after every payment.',
            ),
          ),
        ]),
        const SizedBox(height: 32),
        _group('SUPPORT', [
          _row(
            icon: Icons.help_outline_rounded,
            title: 'Help centre',
            caption: 'Guides, billing and account help',
            onTap: () => _infoSheet(
              'Help centre',
              'Most answers live here: renewals, invoices, '
                  'changing your card, and recovering your account.',
            ),
          ),
          _row(
            icon: Icons.support_agent_outlined,
            title: 'Contact support',
            caption: 'Replies within one business day',
            onTap: () => _infoSheet(
              'Contact support',
              'Write to support from your verified email so we can '
                  'see your account straight away. '
                  'Replies land within one business day.',
            ),
          ),
          _row(
            icon: Icons.description_outlined,
            title: 'Terms & privacy policy',
            onTap: () => _infoSheet(
              'Terms & privacy policy',
              'Terms last updated 1 November 2026. '
                  'The short version: cancel anytime, '
                  'your data stays yours.',
            ),
          ),
        ]),
        // Destructive group: separated, quiet, never filled at rest.
        const SizedBox(height: 32),
        _groupRows([
          _row(
            icon: Icons.logout_rounded,
            title: 'Log out',
            chevron: false,
            onTap: _confirmLogOut,
          ),
          _row(
            icon: Icons.delete_outline_rounded,
            title: 'Delete account',
            chevron: false,
            danger: true,
            onTap: _confirmDelete,
          ),
        ]),
        const SizedBox(height: 24),
        Text(
          'Version 4.2.1 (482)',
          style: _captionStyle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _signedOutView() {
    final deleted = _session == _Session.deleted;
    return ListView(
      padding: const EdgeInsets.fromLTRB(_T.pad, 48, _T.pad, 32),
      children: [
        // Align, or the ListView stretches the disc to full width.
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _p.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              deleted ? Icons.delete_outline_rounded : Icons.logout_rounded,
              size: 28,
              color: _p.muted,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          deleted ? 'Account deleted' : 'You are signed out',
          style: _nameStyle,
        ),
        const SizedBox(height: 8),
        Text(
          deleted
              ? 'Your account and data are scheduled for permanent '
                    'deletion. This example keeps a copy so you can '
                    'look at the profile again.'
              : 'Your plan, settings and billing stay exactly as you '
                    'left them. Sign back in whenever you are ready.',
          style: _bodyStyle,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => setState(() => _session = _Session.active),
            style: FilledButton.styleFrom(
              backgroundColor: _p.accent,
              foregroundColor: _p.onAccent,
              minimumSize: const Size(0, 56),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_T.rButton),
              ),
            ),
            child: Text(
              deleted ? 'Back to example profile' : 'Sign back in',
              style: _T.cta.copyWith(color: _p.onAccent),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Version 4.2.1 (482)',
          style: _captionStyle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // --------------------------------------------------------------- identity
  Widget _identityHeader() {
    final initial = _name.trim().isEmpty
        ? 'A'
        : _name.trim()[0].toUpperCase();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          image: true,
          label: 'Profile photo placeholder for $_name',
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _p.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: _p.accent,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wraps rather than clips at 360dp / 1.3x text.
              Text(_name, style: _nameStyle),
              const SizedBox(height: 4),
              Semantics(
                label: 'Email aarav.mehta@northwind.in',
                child: ExcludeSemantics(
                  child: Text(
                    'aarav.mehta@northwind.in',
                    style: _captionStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _p.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _isPremium ? 'PREMIUM' : 'PLUS',
                      style: _T.label.copyWith(color: _p.accent),
                    ),
                  ),
                  Text('Member since March 2021', style: _captionStyle),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: _editProfile,
          style: TextButton.styleFrom(
            foregroundColor: _p.accent,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Text(
            'Edit',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _p.accent,
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------- plan
  Widget _planCard() {
    final storageTotal = _isPremium ? '50 GB' : '15 GB';
    final storageFraction = _isPremium ? 0.16 : 0.55;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _p.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _p.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CURRENT PLAN', style: _labelStyle),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  _isPremium ? 'Premium' : 'Plus',
                  style: _titleStyle,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _isPremium ? '₹999/mo' : '₹499/mo',
                style: _bodyStrongStyle,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Renews 12 January 2027 · cancel anytime',
            style: _captionStyle,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text('Storage', style: _captionStyle)),
              const SizedBox(width: 12),
              Text('8.2 of $storageTotal used', style: _captionStyle),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: 'Storage 8.2 gigabytes of $storageTotal used',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Stack(
                children: [
                  Container(height: 6, color: _p.accentSoft),
                  FractionallySizedBox(
                    widthFactor: storageFraction,
                    child: Container(height: 6, color: _p.accent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_isPremium)
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: _p.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Premium active — renews 12 January 2027',
                    style: _bodyStrongStyle,
                  ),
                ),
              ],
            )
          else
            // The screen's one primary CTA. Label styled on the Text
            // directly — never via styleFrom(textStyle: ...).
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _showUpgradeSheet,
                style: FilledButton.styleFrom(
                  backgroundColor: _p.accent,
                  foregroundColor: _p.onAccent,
                  minimumSize: const Size(0, 56),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_T.rButton),
                  ),
                ),
                child: Text(
                  'Upgrade to Premium · ₹999/mo',
                  style: _T.cta.copyWith(color: _p.onAccent),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ groups
  Widget _group(String label, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _labelStyle),
        const SizedBox(height: 12),
        _groupRows(rows),
      ],
    );
  }

  Widget _groupRows(List<Widget> rows) {
    return Material(
      color: _p.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_T.rLarge),
        side: BorderSide(color: _p.hairline),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                // Inset to the title edge: 16 padding + 22 icon + 16 gap.
                indent: 54,
                endIndent: 16,
                color: _p.hairline,
              ),
          ],
        ],
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    String? caption,
    String? value,
    String? semanticsLabel,
    bool chevron = true,
    bool danger = false,
    required VoidCallback onTap,
  }) {
    final titleColor = danger ? _p.danger : _p.ink;
    final iconColor = danger ? _p.danger : _p.muted;
    final label = semanticsLabel ??
        [
          title,
          ?caption,
          ?value,
        ].join(', ');
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _rowTitleStyle.copyWith(color: titleColor),
                      ),
                      if (caption != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          caption,
                          style: _captionStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: Text(
                      value,
                      style: _captionStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
                if (chevron) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: _p.muted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggleRow({
    required IconData icon,
    required String title,
    required String caption,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Semantics(
      button: true,
      toggled: value,
      label: '$title. $caption',
      onTap: () => onChanged(!value),
      child: ExcludeSemantics(
        child: InkWell(
          // The whole row toggles, not just the switch.
          onTap: () => onChanged(!value),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 22, color: _p.muted),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _rowTitleStyle),
                      const SizedBox(height: 2),
                      Text(caption, style: _captionStyle),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: _p.onAccent,
                  activeTrackColor: _p.accent,
                  inactiveThumbColor: _p.muted,
                  inactiveTrackColor: _p.surfaceMuted,
                  trackOutlineColor: WidgetStatePropertyAll(_p.hairline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appearanceBlock() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contrast_rounded, size: 22, color: _p.muted),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Appearance', style: _rowTitleStyle),
                    const SizedBox(height: 2),
                    Text(
                      'Applies immediately on this device',
                      style: _captionStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _p.bg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _p.hairline),
            ),
            child: Row(
              children: [
                for (final option in _Appearance.values)
                  Expanded(child: _appearanceSegment(option)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _appearanceSegment(_Appearance option) {
    final selected = option == _appearance;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} appearance',
      onTap: () => _setAppearance(option),
      child: ExcludeSemantics(
        child: InkWell(
          onTap: () => _setAppearance(option),
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: _reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? _p.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Selected differs by check + fill + weight, not colour alone.
                if (selected) ...[
                  Icon(Icons.check_rounded, size: 14, color: _p.surface),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: selected ? _p.surface : _p.muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- actions
  void _setToggle({
    required String label,
    required bool value,
    required void Function(bool) apply,
  }) {
    setState(() => apply(value));
    _snack(
      '$label ${value ? 'on' : 'off'} — saved',
      onUndo: () => setState(() => apply(!value)),
    );
  }

  void _setAppearance(_Appearance option) {
    if (option == _appearance) return;
    setState(() => _appearance = option);
    _snack('Appearance set to ${option.label}');
  }

  void _snack(String message, {VoidCallback? onUndo}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(fontSize: 14, color: _p.surface),
        ),
        backgroundColor: _p.ink,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_T.rSmall),
        ),
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: 'Undo',
                textColor: _p.accentSoft,
                onPressed: onUndo,
              ),
      ),
    );
  }

  // ------------------------------------------------------------------ sheets
  Future<void> _sheet(Widget child) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(_T.rSheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            _T.pad,
            12,
            _T.pad,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _p.hairline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetButton(
    String label,
    VoidCallback onPressed, {
    bool danger = false,
  }) {
    final bg = danger ? _p.dangerSolid : _p.ink;
    final fg = danger ? _p.onDanger : _p.surface;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_T.rButton),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void _infoSheet(
    String title,
    String body, {
    String actionLabel = 'Done',
    VoidCallback? onAction,
  }) {
    _sheet(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _titleStyle),
          const SizedBox(height: 8),
          Text(body, style: _bodyStyle),
          const SizedBox(height: 24),
          _sheetButton(actionLabel, () {
            Navigator.of(context).pop();
            onAction?.call();
          }),
        ],
      ),
    );
  }

  Future<void> _editProfile() async {
    final controller = TextEditingController(text: _name);
    String? error;
    await _sheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit profile', style: _titleStyle),
              const SizedBox(height: 8),
              Text(
                'This name appears on invoices and support replies.',
                style: _bodyStyle,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                style: _bodyStyle,
                cursorColor: _p.accent,
                decoration: InputDecoration(
                  labelText: 'Full name',
                  labelStyle: _captionStyle,
                  floatingLabelStyle: _captionStyle.copyWith(
                    color: _p.accent,
                  ),
                  errorText: error,
                  filled: true,
                  fillColor: _p.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_T.rSmall),
                    borderSide: BorderSide(color: _p.hairline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_T.rSmall),
                    borderSide: BorderSide(color: _p.hairline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_T.rSmall),
                    borderSide: BorderSide(color: _p.accent, width: 1.5),
                  ),
                ),
                onChanged: (_) {
                  if (error != null) setSheetState(() => error = null);
                },
              ),
              const SizedBox(height: 24),
              _sheetButton('Save changes', () {
                final next = controller.text.trim();
                if (next.isEmpty) {
                  setSheetState(
                    () => error = 'Enter a name — it cannot be blank.',
                  );
                  return;
                }
                setState(() => _name = next);
                Navigator.of(context).pop();
                _snack('Profile saved');
              }),
            ],
          );
        },
      ),
    );
    controller.dispose();
  }

  void _showUpgradeSheet() {
    var upgraded = false;
    const benefits = [
      '50 GB storage (from 15 GB)',
      'Family sharing for 4 members',
      'Priority support, same-day replies',
    ];
    _sheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          if (upgraded) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: _reducedMotion ? 1 : 0.6, end: 1),
                  duration: _reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _p.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 30,
                      color: _p.onAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Premium is active', style: _titleStyle),
                const SizedBox(height: 8),
                Text(
                  'Storage is now 50 GB and family sharing is on. '
                  'Next charge ₹999 on 12 January 2027.',
                  style: _bodyStyle,
                ),
                const SizedBox(height: 24),
                _sheetButton(
                  'Done',
                  () => Navigator.of(context).pop(),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Upgrade to Premium', style: _titleStyle),
              const SizedBox(height: 8),
              Text(
                '₹999/month from today, charged to Visa ··4242. '
                'Cancel anytime — Premium runs to the end of the '
                'paid period.',
                style: _bodyStyle,
              ),
              const SizedBox(height: 16),
              for (final benefit in benefits)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: _p.accent,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(benefit, style: _bodyStyle)),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    setState(() => _isPremium = true);
                    setSheetState(() => upgraded = true);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _p.accent,
                    foregroundColor: _p.onAccent,
                    minimumSize: const Size(0, 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_T.rButton),
                    ),
                  ),
                  child: Text(
                    'Upgrade · ₹999/mo',
                    style: _T.cta.copyWith(color: _p.onAccent),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: _p.muted,
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(
                    'Not now',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _p.muted,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmSheet({
    required String title,
    required String body,
    required String confirmLabel,
    bool danger = false,
    required VoidCallback onConfirm,
  }) {
    _sheet(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _titleStyle),
          const SizedBox(height: 8),
          Text(body, style: _bodyStyle),
          const SizedBox(height: 24),
          _sheetButton(
            confirmLabel,
            () {
              Navigator.of(context).pop();
              onConfirm();
            },
            danger: danger,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: _p.muted,
                minimumSize: const Size(0, 48),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _p.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogOut() {
    _confirmSheet(
      title: 'Log out?',
      body:
          'You will need your password to sign back in on this '
          'device. Your plan and settings are not affected.',
      confirmLabel: 'Log out',
      onConfirm: () => setState(() => _session = _Session.signedOut),
    );
  }

  void _confirmDelete() {
    _confirmSheet(
      title: 'Delete your account?',
      body:
          'This permanently deletes your account, files and billing '
          'history after 30 days, and cancels your plan. '
          'It cannot be undone after that.',
      confirmLabel: 'Delete account',
      danger: true,
      onConfirm: () => setState(() => _session = _Session.deleted),
    );
  }
}
