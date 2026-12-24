// FinanceScreen — example screen built with the premium Flutter design skill.
//
// Recipe: calm light editorial; dashboard summary.
// Copy/adapt: Replace the sample balance/transactions with your data source; keep one primary CTA and quiet secondary actions; chart bars are tappable and period switching is wired.
// Self-contained: only package:flutter/material.dart, no assets, no network.
// Sample data is hard-coded; wire your own state/data where marked by usage.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Design tokens — the only colours, spacing, radii and type sizes used below.
// Direction: calm light editorial. Warm ivory base, deep green single accent.
// ---------------------------------------------------------------------------
abstract final class _T {
  // Colour
  static const bg = Color(0xFFF5F1E8); // warm ivory
  static const surface = Color(0xFFFFFCF4);
  static const ink = Color(0xFF18211B);
  static const muted = Color(0xFF5F6B62);
  static const accent = Color(0xFF176B4A); // the one accent
  static const accentSoft = Color(0xFFDCE9DE);
  static const barIdle = Color(0xFFC9D4C6);
  static const hairline = Color(0xFFE2DACB);
  static const onAccent = Color(0xFFF7FBF7);

  // Spacing scale: 4, 8, 12, 16, 24, 32, 48. Screen padding 24.
  static const pad = 24.0;

  // Radius: one small, one large.
  static const rSmall = 12.0;
  static const rLarge = 24.0;

  // Type
  static const display = TextStyle(
    fontSize: 40,
    height: 1.05,
    letterSpacing: -1.2,
    fontWeight: FontWeight.w600,
    color: ink,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.25,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
    color: ink,
  );
  static const body = TextStyle(fontSize: 15, height: 1.5, color: ink);
  static const bodyStrong = TextStyle(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: ink,
  );
  static const caption = TextStyle(fontSize: 12.5, height: 1.4, color: muted);
  static const label = TextStyle(
    fontSize: 11.5,
    height: 1.3,
    letterSpacing: 1.1,
    fontWeight: FontWeight.w600,
    color: muted,
  );
}

class _Tx {
  const _Tx(this.name, this.meta, this.amount, this.icon, this.incoming);
  final String name;
  final String meta;
  final String amount;
  final IconData icon;
  final bool incoming;
}

const _transactions = <_Tx>[
  _Tx(
    'Salary — Northwind Studio',
    'Today · Income',
    '+₹1,85,000',
    Icons.arrow_downward_rounded,
    true,
  ),
  _Tx(
    'Meera Kapoor',
    'Today · Transfer',
    '−₹4,500',
    Icons.arrow_upward_rounded,
    false,
  ),
  _Tx(
    'FreshMart Groceries',
    'Yesterday · Food',
    '−₹2,318',
    Icons.shopping_basket_outlined,
    false,
  ),
  _Tx(
    'Metro Card Recharge',
    'Yesterday · Transport',
    '−₹500',
    Icons.directions_subway_outlined,
    false,
  ),
  _Tx(
    'Interest Credit',
    'Mon · Savings',
    '+₹1,240',
    Icons.savings_outlined,
    true,
  ),
];

class _Period {
  const _Period(
    this.name,
    this.total,
    this.delta,
    this.labels,
    this.values,
    this.amounts,
  );
  final String name;
  final String total;
  final String delta;
  final List<String> labels;
  final List<double> values; // 0..1 bar heights
  final List<String> amounts;
}

const _periods = <_Period>[
  _Period(
    'Week',
    '₹9,640',
    '12% less than last week',
    ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    [0.45, 0.62, 0.38, 0.80, 0.55, 1.0, 0.70],
    ['₹980', '₹1,340', '₹820', '₹1,720', '₹1,190', '₹2,150', '₹1,440'],
  ),
  _Period(
    'Month',
    '₹38,240',
    '8% less than November',
    ['W1', 'W2', 'W3', 'W4'],
    [0.72, 0.55, 1.0, 0.84],
    ['₹9,180', '₹7,040', '₹12,760', '₹9,260'],
  ),
  _Period(
    'Year',
    '₹4,12,900',
    'Steady — no spikes since August',
    ['Q1', 'Q2', 'Q3', 'Q4'],
    [0.88, 0.76, 1.0, 0.92],
    ['₹1,01,400', '₹87,900', '₹1,15,600', '₹1,08,000'],
  ),
];

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  bool _hideBalance = false;
  int _period = 0;
  int _selectedBar = 5;

  bool get _reducedMotion => MediaQuery.of(context).disableAnimations;

  @override
  Widget build(BuildContext context) {
    final period = _periods[_period];
    final barIndex = _selectedBar.clamp(0, period.values.length - 1);

    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(_T.pad, 16, _T.pad, 32),
          children: [
            _header(),
            const SizedBox(height: 32),
            _balance(),
            const SizedBox(height: 24),
            _primaryCta(),
            const SizedBox(height: 16),
            _quietActions(),
            const SizedBox(height: 32),
            _spending(period, barIndex),
            const SizedBox(height: 32),
            _recentHeader(),
            const SizedBox(height: 8),
            for (var i = 0; i < _transactions.length; i++) ...[
              _txRow(_transactions[i]),
              if (i != _transactions.length - 1)
                const Divider(height: 1, thickness: 1, color: _T.hairline),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- header
  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('GOOD EVENING', style: _T.label),
              SizedBox(height: 4),
              Text(
                'Aarav Mehta',
                style: _T.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Notifications, 2 unread',
          child: InkWell(
            onTap: _showNotifications,
            customBorder: const CircleBorder(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _T.surface,
                shape: BoxShape.circle,
                border: Border.all(color: _T.hairline),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 22,
                    color: _T.ink,
                  ),
                  Positioned(
                    top: 12,
                    right: 13,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: _T.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: 'Your profile',
          child: InkWell(
            onTap: _showProfile,
            customBorder: const CircleBorder(),
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: _T.accentSoft,
                shape: BoxShape.circle,
              ),
              child: const Text(
                'A',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _T.accent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- balance
  Widget _balance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('TOTAL BALANCE', style: _T.label),
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: _hideBalance ? 'Show balance' : 'Hide balance',
              child: InkWell(
                onTap: () => setState(() => _hideBalance = !_hideBalance),
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    _hideBalance
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: _T.muted,
                  ),
                ),
              ),
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _hideBalance ? '₹ ••••••' : '₹4,82,350.75',
            style: _T.display,
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _T.accentSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                '▲ ₹12,400 this month',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _T.accent,
                ),
              ),
            ),
            const Text('Savings account ··4821', style: _T.caption),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- actions
  Widget _primaryCta() {
    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: _showSendSheet,
        icon: const Icon(Icons.arrow_upward_rounded, size: 20),
        label: const Text(
          'Send money',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: _T.accent,
          foregroundColor: _T.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _quietActions() {
    return Row(
      children: [
        _quietAction(
          Icons.arrow_downward_rounded,
          'Request',
          () => _infoSheet(
            'Request money',
            'Share your payment link or QR code. Money lands directly in your savings account ··4821 — no fees, usually within seconds.',
          ),
        ),
        _quietAction(
          Icons.add_rounded,
          'Top up',
          () => _infoSheet(
            'Top up',
            'Add money from your linked HDFC account ··9034. Transfers are instant and free up to ₹1,00,000 a day.',
          ),
        ),
        _quietAction(
          Icons.receipt_long_outlined,
          'Bills',
          () => _infoSheet(
            'Bills due',
            'Electricity ₹1,860 due Friday. Broadband ₹999 due next Monday. Nothing is overdue.',
          ),
        ),
        _quietAction(
          Icons.more_horiz_rounded,
          'More',
          () => _infoSheet(
            'More actions',
            'Statements, cards, limits and support live here. Your daily transfer limit is ₹2,00,000.',
          ),
        ),
      ],
    );
  }

  Widget _quietAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_T.rSmall),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _T.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: _T.hairline),
                  ),
                  child: Icon(icon, size: 21, color: _T.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, color: _T.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- spending
  Widget _spending(_Period period, int barIndex) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SPENDING', style: _T.label),
          const SizedBox(height: 4),
          const Text('Overview', style: _T.title),
          const SizedBox(height: 16),
          _periodSelector(),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    period.total,
                    style: const TextStyle(
                      fontSize: 28,
                      height: 1.1,
                      letterSpacing: -0.6,
                      fontWeight: FontWeight.w600,
                      color: _T.ink,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  period.delta,
                  style: _T.caption,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < period.values.length; i++)
                  Expanded(child: _bar(period, i, i == barIndex)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${period.labels[barIndex]} · ${period.amounts[barIndex]} spent',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _T.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _T.bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _T.hairline),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _periods.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == _period,
                label: '${_periods[i].name} spending',
                child: InkWell(
                  onTap: () => setState(() {
                    _period = i;
                    _selectedBar = _periods[i].values.length - 1;
                  }),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: i == _period ? _T.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _periods[i].name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: i == _period ? _T.surface : _T.muted,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bar(_Period period, int i, bool selected) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${period.labels[i]}, ${period.amounts[i]} spent',
      child: InkWell(
        onTap: () => setState(() => _selectedBar = i),
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedContainer(
              duration: _reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              width: 22,
              height: 28 + period.values[i] * 76,
              decoration: BoxDecoration(
                color: selected ? _T.accent : _T.barIdle,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              period.labels[i],
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? _T.ink : _T.muted,
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- recent
  Widget _recentHeader() {
    return Row(
      children: [
        const Expanded(child: Text('Recent activity', style: _T.title)),
        TextButton(
          onPressed: _showAllTransactions,
          style: TextButton.styleFrom(
            foregroundColor: _T.accent,
            minimumSize: const Size(48, 48),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('See all'),
        ),
      ],
    );
  }

  Widget _txRow(_Tx tx) {
    return Semantics(
      button: true,
      label: '${tx.name}, ${tx.meta}, ${tx.amount}',
      child: InkWell(
        onTap: () => _showTxDetail(tx),
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tx.incoming ? _T.accentSoft : _T.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _T.hairline),
                ),
                child: Icon(
                  tx.icon,
                  size: 20,
                  color: tx.incoming ? _T.accent : _T.ink,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.name,
                      style: _T.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tx.meta,
                      style: _T.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                tx.amount,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: tx.incoming ? _T.accent : _T.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- sheets
  Future<void> _sheet(Widget child) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _T.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_T.pad, 12, _T.pad, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _T.hairline,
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
    );
  }

  Widget _sheetTitle(String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _T.title),
        const SizedBox(height: 8),
        Text(body, style: _T.body),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: _T.ink,
              foregroundColor: _T.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  void _infoSheet(String title, String body) =>
      _sheet(_sheetTitle(title, body));

  void _showNotifications() => _sheet(
    _sheetTitle(
      'Notifications',
      'Salary of ₹1,85,000 credited today.\n\nElectricity bill ₹1,860 is due Friday — autopay is on, so nothing to do.',
    ),
  );

  void _showProfile() => _sheet(
    _sheetTitle(
      'Aarav Mehta',
      'Savings account ··4821\nDaily transfer limit ₹2,00,000\nKYC verified · Member since 2021',
    ),
  );

  void _showTxDetail(_Tx tx) => _sheet(
    _sheetTitle(
      tx.name,
      '${tx.amount}\n${tx.meta}\nStatus: Completed\nReference: TXN4821${tx.name.length}904',
    ),
  );

  void _showAllTransactions() {
    _sheet(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('All activity', style: _T.title),
          const SizedBox(height: 8),
          const Text(
            'Showing the latest five. Statements are available '
            'under More actions.',
            style: _T.body,
          ),
          const SizedBox(height: 12),
          for (final tx in _transactions)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tx.name,
                      style: _T.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    tx.amount,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: tx.incoming ? _T.accent : _T.ink,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: _T.ink,
                foregroundColor: _T.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSendSheet() {
    var amount = '₹1,000';
    var sent = false;
    const amounts = ['₹500', '₹1,000', '₹5,000'];

    _sheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          if (sent) {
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
                    decoration: const BoxDecoration(
                      color: _T.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 30,
                      color: _T.onAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('$amount sent to Meera Kapoor', style: _T.title),
                const SizedBox(height: 8),
                const Text(
                  'Completed just now from savings ··4821. '
                  'A receipt has been added to Recent activity.',
                  style: _T.body,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: _T.ink,
                      foregroundColor: _T.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Send money', style: _T.title),
              const SizedBox(height: 8),
              const Text('To Meera Kapoor · UPI verified', style: _T.body),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final a in amounts)
                    Semantics(
                      button: true,
                      selected: a == amount,
                      label: 'Send $a',
                      child: InkWell(
                        onTap: () => setSheetState(() => amount = a),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: a == amount ? _T.accent : _T.bg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: a == amount ? _T.accent : _T.hairline,
                            ),
                          ),
                          child: Text(
                            a,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: a == amount ? _T.onAccent : _T.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () => setSheetState(() => sent = true),
                  style: FilledButton.styleFrom(
                    backgroundColor: _T.accent,
                    foregroundColor: _T.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Send $amount',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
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
}
