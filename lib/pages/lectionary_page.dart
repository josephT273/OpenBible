import 'package:flutter/material.dart';
import 'package:openbible/providers/lectionary_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/book_names.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class LectionaryPage extends StatefulWidget {
  const LectionaryPage({super.key});

  @override
  State<LectionaryPage> createState() => _LectionaryPageState();
}

class _LectionaryPageState extends State<LectionaryPage> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadToday();
    });
  }

  void _loadToday() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    final provider = context.read<LectionaryProvider>();
    provider.loadEotcReadings(now.month, now.day);
    provider.loadMekaneToday(dayOfYear);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
      backgroundColor: context.appThemeColors.surface,
      appBar: const AppTopBar(
        titleText: 'Lectionary',
      ),
      body: SafeArea(
        bottom: false,
        child: Consumer<LectionaryProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 48,
                        color: secondaryLabel,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: secondaryLabel,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton(
                        child: const Text('Open Study Resources'),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.studyResources,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text('EOTC')),
                        ButtonSegment(value: 1, label: Text('EECMY')),
                      ],
                      selected: {_selectedTab},
                      onSelectionChanged: (val) {
                        if (val.isNotEmpty) {
                          setState(() => _selectedTab = val.first);
                        }
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedTab,
                    children: [
                      _buildEotcTab(provider, primary, label),
                      _buildMekaneTab(provider, primary, label),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEotcTab(
    LectionaryProvider provider,
    Color primary,
    Color label,
  ) {
    final readings = provider.eotcReadings;
    return readings.isEmpty
        ? const AppEmptyState(
            icon: Icons.calendar_today_rounded,
            title: 'No Readings Today',
            subtitle: 'Ethiopian Orthodox readings',
          )
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              160,
            ),
            itemCount: readings.length,
            itemBuilder: (context, index) {
              final r = readings[index];
              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                borderRadius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (r.slot.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              r.slot,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                            ),
                          ),
                        if (r.category?.isNotEmpty == true) ...[
                          const SizedBox(width: 8),
                          Text(
                            r.category!,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.appThemeColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${getEotcBookName(r.bookId, category: r.category ?? '')} · Chapter ${r.chapter} · Verse ${r.verseStart}${r.verseEnd != null ? '-${r.verseEnd}' : ''}',
                      style: TextStyle(
                        fontSize: 15,
                        color: label,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
  }

  Widget _buildMekaneTab(
    LectionaryProvider provider,
    Color primary,
    Color label,
  ) {
    final day = provider.mekaneDay;
    final readings = provider.mekaneReadings;

    if (day == null) {
      return const AppEmptyState(
        icon: Icons.calendar_today_rounded,
        title: 'No Readings Today',
        subtitle: 'EECMY Mekane Yesus readings',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 160),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (day.nameEng != null && day.nameEng!.isNotEmpty)
                Text(
                  day.nameEng!,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: label,
                  ),
                ),
              if (day.themeEng != null && day.themeEng!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  day.themeEng!,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.appThemeColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              if (day.color != null && day.color!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Liturgical Color: ${day.color}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: primary,
                    ),
                  ),
                ),
              ],
              if (day.prayerEng != null && day.prayerEng!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Prayer',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.appThemeColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  day.prayerEng!,
                  style: TextStyle(
                    fontSize: 14,
                    color: label,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...readings.map(
          (r) => AppCard(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            borderRadius: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        r.section?.toUpperCase() ?? 'READING',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '#${r.position}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.appThemeColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  r.reference,
                  style: TextStyle(
                    fontSize: 15,
                    color: label,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
