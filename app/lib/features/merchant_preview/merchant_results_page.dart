import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_bottom_navigation.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

const _ink = Color(0xFF142638);
const _muted = Color(0xFF657181);
const _green = Color(0xFF0D5D38);
const _border = Color(0xFFD8DDE1);
const _cream = Color(0xFFFAF6F0);
const _cardRadius = BorderRadius.all(Radius.circular(16));
const _selectedBorderWidth = 3.0;
const _unselectedBorderWidth = 1.0;

AppLocalizations _strings(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

/// Shows the empty merchant results state without claiming measured outcomes.
class MerchantResultsPage extends StatefulWidget {
  /// Creates the local merchant results preview.
  const new({super.key});

  @override
  State<MerchantResultsPage> createState() => _MerchantResultsPageState();
}

class _MerchantResultsPageState extends State<MerchantResultsPage> {
  int _period = 0;

  Future<void> _choosePeriod() async {
    final strings = _strings(context);
    final labels = [
      strings.merchantResultsDay,
      strings.merchantResultsWeek,
      strings.merchantResultsMonth,
      strings.merchantResultsCustom,
    ];
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < labels.length; index++)
                ListTile(
                  title: Text(labels[index]),
                  selected: _period == index,
                  onTap: () => Navigator.pop(sheetContext, index),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _period = selected);
  }

  @override
  Widget build(BuildContext context) {
    final strings = _strings(context);
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          children: [
            const _ResultsHeader(),
            const SizedBox(height: 24),
            _PeriodTabs(
              selected: _period,
              onSelected: (index) => setState(() => _period = index),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => _choosePeriod().ignore(),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(strings.merchantResultsPeriodExample),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                foregroundColor: _ink,
                side: const BorderSide(color: _border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _ResultsMetrics(),
            const SizedBox(height: 48),
            _EmptyResults(onChoosePeriod: () => _choosePeriod().ignore()),
          ],
        ),
      ),
      bottomNavigationBar: const MerchantBottomNavigation(selectedIndex: 2),
    );
  }
}

class _ResultsHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _strings(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.merchantResultsTitle,
                style: const TextStyle(
                  color: _ink,
                  fontFamily: PanganKitaTheme.emphasisFontFamily,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                strings.merchantResultsStore,
                style: const TextStyle(color: _muted, fontSize: 15),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: strings.merchantResultsStoreButton,
          onPressed: () =>
              DemoNotice.show(context, strings.merchantResultsStoreUnavailable),
          icon: const Icon(Icons.storefront_outlined),
        ),
      ],
    );
  }
}

class _ResultsMetrics extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _strings(context);
    return Row(
      children: [
        Expanded(
          child: _ResultMetric(
            label: strings.merchantResultsRevenue,
            value: strings.merchantResultsUnavailable,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ResultMetric(
            label: strings.merchantResultsPackages,
            value: strings.merchantResultsUnavailable,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ResultMetric(
            label: strings.merchantResultsSaved,
            value: strings.merchantResultsUnavailable,
          ),
        ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const new({required this.onChoosePeriod});

  final VoidCallback onChoosePeriod;

  @override
  Widget build(BuildContext context) {
    final strings = _strings(context);
    return Column(
      children: [
        const Icon(Icons.bar_chart_rounded, size: 82, color: _green),
        const SizedBox(height: 20),
        Text(
          strings.merchantResultsEmptyTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _ink,
            fontFamily: PanganKitaTheme.emphasisFontFamily,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          strings.merchantResultsEmptyDescription,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted, fontSize: 15),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.merchantOrdersPreview,
            ),
            child: Text(strings.merchantResultsViewOrders),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onChoosePeriod,
            child: Text(strings.merchantResultsChangePeriod),
          ),
        ),
        const SizedBox(height: 20),
        const _ResultsNotice(),
      ],
    );
  }
}

class _ResultsNotice extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: const BoxDecoration(
      color: Color(0xFFE8F4ED),
      borderRadius: _cardRadius,
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, color: _green),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _strings(context).merchantResultsDemoNotice,
            style: const TextStyle(color: _green),
          ),
        ),
      ],
    ),
  );
}

class _PeriodTabs extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = _strings(context);
    final labels = [
      strings.merchantResultsDay,
      strings.merchantResultsWeek,
      strings.merchantResultsMonth,
      strings.merchantResultsCustom,
    ];
    return Row(
      children: [
        for (var index = 0; index < labels.length; index++)
          Expanded(
            child: Semantics(
              selected: selected == index,
              child: InkWell(
                onTap: () => onSelected(index),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: selected == index ? _green : _border,
                        width: selected == index
                            ? _selectedBorderWidth
                            : _unselectedBorderWidth,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected == index ? _green : _muted,
                      fontWeight: selected == index
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 106),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: _cardRadius,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
        Text(
          value,
          style: const TextStyle(
            color: _ink,
            fontFamily: PanganKitaTheme.emphasisFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
