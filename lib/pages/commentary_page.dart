import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:openbible/providers/commentary_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/app_top_bar.dart';

class CommentaryPage extends StatefulWidget {
  final int bookId;
  final int chapter;
  final int verse;
  final String verseReference;

  const CommentaryPage({
    super.key,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.verseReference,
  });

  @override
  State<CommentaryPage> createState() => _CommentaryPageState();
}

class _CommentaryPageState extends State<CommentaryPage> {
  String? _selectedSource;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommentaryProvider>().loadForVerse(
        widget.bookId,
        widget.chapter,
        widget.verse,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
      backgroundColor: context.appThemeColors.surface,
      appBar: const AppTopBar(
        titleText: 'Commentary',
      ),
      body: SafeArea(
        bottom: false,
        child: Consumer<CommentaryProvider>(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    8,
                  ),
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 12,
                    child: Text(
                      widget.verseReference,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: label,
                      ),
                    ),
                  ),
                ),
                if (provider.availableSources.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: const Text('All'),
                              selected: _selectedSource == null,
                              onSelected: (_) => setState(() => _selectedSource = null),
                            ),
                          ),
                          ...provider.availableSources.map((source) =>
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(source),
                                selected: _selectedSource == source,
                                onSelected: (_) => setState(() => _selectedSource = source),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (provider.entries.isEmpty)
                  const Expanded(
                    child: AppEmptyState(
                      icon: Icons.article_outlined,
                      title: 'No Commentary',
                      subtitle: 'No commentary available for this verse',
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        160,
                      ),
                      itemCount: _filteredEntries(provider).length,
                      itemBuilder: (context, index) {
                        final entry = _filteredEntries(provider)[index];
                        return AppCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          borderRadius: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        entry.fatherCode.isNotEmpty
                                            ? entry.fatherCode[0]
                                            : '?',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.fatherName,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: label,
                                          ),
                                        ),
                                        if (entry.fatherDate != null)
                                          Text(
                                            '~${entry.fatherDate}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: secondaryLabel,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (entry.source != null &&
                                      entry.source!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primary.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        entry.source!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                entry.commentaryText,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: label,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  List _filteredEntries(CommentaryProvider provider) {
    if (_selectedSource == null) return provider.entries;
    return provider.entries
        .where((e) => e.source == _selectedSource)
        .toList();
  }
}
