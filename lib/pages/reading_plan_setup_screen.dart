import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/glass_dialog.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:provider/provider.dart';

class ReadingPlanSetupScreen extends StatefulWidget {
  final ReadingPlan? existingPlan;

  const ReadingPlanSetupScreen({super.key, this.existingPlan});

  @override
  State<ReadingPlanSetupScreen> createState() => _ReadingPlanSetupScreenState();
}

class _ReadingPlanSetupScreenState extends State<ReadingPlanSetupScreen> {
  final _nameController = TextEditingController();
  final _bookSearchController = TextEditingController();
  String _bookFilter = '';
  ScheduleType _selectedType = ScheduleType.daily;
  List<String> _allBooks = [];
  final Set<String> _selectedBooks = {};
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  bool _loading = true;
  bool _validating = false;
  bool _reminderEnabled = false;
  int _reminderHour = 6;
  int _reminderMinute = 0;

  List<String> get _filteredBooks {
    if (_bookFilter.isEmpty) return _allBooks;
    final q = _bookFilter.toLowerCase();
    return _allBooks.where((b) => b.toLowerCase().contains(q)).toList();
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPlan;
    if (existing != null) {
      _nameController.text = existing.name;
      _selectedType = existing.type;
      _startDate = existing.startDate;
      _endDate = existing.endDate;
      _selectedBooks.addAll(existing.books);
      _reminderEnabled = existing.reminderEnabled;
      _reminderHour = existing.reminderHour;
      _reminderMinute = existing.reminderMinute;
    }
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final provider = context.read<BibleProvider>();
    final versionFile = provider.currentVersion?.file ?? 'KJV.sqlite';
    final books = await getBooksList(versionFile);
    if (mounted) {
      setState(() {
        _allBooks = books.keys.toList();
        _loading = false;
      });
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (ctx) => _DatePickerSheet(initialDate: initial),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(picked)) {
            _endDate = picked.add(const Duration(days: 30));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _validateAndShowSummary() async {
    if (_nameController.text.trim().isEmpty) {
      _showAlert('Please enter a plan name');
      return;
    }
    if (_selectedBooks.isEmpty) {
      _showAlert('Please select at least one book');
      return;
    }
    if (_endDate.isBefore(_startDate)) {
      _showAlert('End date must be after start date');
      return;
    }

    setState(() => _validating = true);

    final provider = context.read<ReadingPlanProvider>();
    final validation = await provider.validatePlan(
      books: _selectedBooks.toList(),
      startDate: _startDate,
      endDate: _endDate,
    );

    if (!mounted) return;
    setState(() => _validating = false);

    if (validation == null || !validation.isValid) {
      _showAlert(validation?.errorMessage ?? 'Validation failed');
      return;
    }

    _showSummaryDialog(validation);
  }

  void _showSummaryDialog(PlanValidation validation) {
    final primary = CupertinoTheme.of(context).primaryColor;

    GlassDialog.show(
      context,
      title: const Text('Plan Summary'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _summaryRow('Books', '${_selectedBooks.length}'),
          _summaryRow('Total Chapters', '${validation.totalChapters}'),
          _summaryRow('Total Days', '${validation.totalDays}'),
          _summaryRow(
            'Chapters/Day',
            validation.chaptersPerDay.toStringAsFixed(1),
          ),
          _summaryRow('Workload', validation.workloadLabel),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              validation.chaptersPerDay <= 3
                  ? 'This plan looks manageable!'
                  : validation.chaptersPerDay <= 5
                  ? 'This plan requires consistent daily reading.'
                  : 'This is an intense plan. Stay committed!',
              style: TextStyle(
                fontSize: 12,
                color: primary,
                decoration: TextDecoration.none,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      actions: [
        GlassDialogAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
        GlassDialogAction(
          isDefaultAction: true,
          child: const Text('Create Plan'),
          onPressed: () {
            Navigator.pop(context);
            _create(validation);
          },
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final secondaryLabel = colors.textSecondary;
    final labelColor = colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: labelColor,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _create(PlanValidation validation) async {
    final provider = context.read<ReadingPlanProvider>();
    final existing = widget.existingPlan;

    if (existing != null) {
      await provider.updatePlan(
        planId: existing.id,
        name: _nameController.text.trim(),
        type: _selectedType,
        startDate: _startDate,
        endDate: _endDate,
        books: _selectedBooks.toList(),
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
      );
      if (mounted) Navigator.pop(context, true);
    } else {
      await provider.createPlan(
        name: _nameController.text.trim(),
        type: _selectedType,
        startDate: _startDate,
        endDate: _endDate,
        books: _selectedBooks.toList(),
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
      );
      if (mounted) Navigator.pop(context);
    }
  }

  void _showAlert(String msg) {
    GlassDialog.show(
      context,
      content: Text(msg),
      actions: [
        GlassDialogAction(
          child: const Text('OK'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bookSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final cardColor = context.appThemeColors.surface;
    final onPrimary = CupertinoTheme.of(context).primaryContrastingColor;

    return CupertinoPageScaffold(
      backgroundColor: context.appThemeColors.background,
      navigationBar: GlassNavigationBar(
        middle: Text(
          widget.existingPlan != null
              ? 'Edit Reading Plan'
              : 'Create Reading Plan',
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _validating ? null : _validateAndShowSummary,
          child: _validating
              ? const CupertinoActivityIndicator()
              : const Text('Create'),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _loading
              ? const Center(child: CupertinoActivityIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _section('Plan Name'),
                        const SizedBox(height: 8),
                        CupertinoTextField(
                          controller: _nameController,
                          placeholder: 'e.g. 30-Day New Testament',
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _section('Plan Type'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ...ScheduleType.values.map((t) {
                              final isSelected = _selectedType == t;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedType = t),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primary.withValues(alpha: 0.1)
                                        : cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? primary
                                          : context.appThemeColors.divider,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected
                                            ? CupertinoIcons
                                                  .check_mark_circled_solid
                                            : CupertinoIcons.circle,
                                        color: isSelected
                                            ? primary
                                            : secondaryLabel,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${t.name[0].toUpperCase()}${t.name.substring(1)}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: label,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 24),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _section('Date Range'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _pickDate(true),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Start',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondaryLabel,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_startDate.month}/${_startDate.day}/${_startDate.year}',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: label,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _pickDate(false),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'End',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondaryLabel,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_endDate.month}/${_endDate.day}/${_endDate.year}',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: label,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _section('Reminder'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.bell_fill,
                                    size: 20,
                                    color: primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Enable Daily Reminder',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: label,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                  const Spacer(),
                                  CupertinoSwitch(
                                    value: _reminderEnabled,
                                    onChanged: (v) =>
                                        setState(() => _reminderEnabled = v),
                                    activeTrackColor: primary,
                                  ),
                                ],
                              ),
                              if (_reminderEnabled) ...[
                                const SizedBox(height: 12),
                                Container(
                                  height: 0.5,
                                  color: context.appThemeColors.divider,
                                ),
                                const SizedBox(height: 12),
                                GestureDetector(
                                  onTap: () => _pickReminderTime(),
                                  child: Row(
                                    children: [
                                      Icon(
                                        CupertinoIcons.clock,
                                        size: 18,
                                        color: secondaryLabel,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Reminder Time',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: secondaryLabel,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: label,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        CupertinoIcons.chevron_right,
                                        size: 14,
                                        color: secondaryLabel,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        Row(
                          children: [
                            _section('Books to Read'),
                            const Spacer(),
                            if (_selectedBooks.isNotEmpty)
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedBooks.clear()),
                                child: Text(
                                  'Clear',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: CupertinoColors.systemRed,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            if (_selectedBooks.length < _allBooks.length)
                              GestureDetector(
                                onTap: () => setState(
                                  () => _selectedBooks.addAll(_allBooks),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Text(
                                    'Select All',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: primary,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (_selectedBooks.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${_selectedBooks.length} selected',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryLabel,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        CupertinoTextField(
                          controller: _bookSearchController,
                          placeholder: 'Search books...',
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          onChanged: (v) => setState(() => _bookFilter = v),
                        ),
                        const SizedBox(height: 8),
                        if (_filteredBooks.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'No books match "$_bookFilter"',
                              style: TextStyle(
                                color: secondaryLabel,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _filteredBooks.map((book) {
                              final selected = _selectedBooks.contains(book);
                              return GestureDetector(
                                onTap: () => setState(() {
                                  if (selected) {
                                    _selectedBooks.remove(book);
                                  } else {
                                    _selectedBooks.add(book);
                                  }
                                }),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected ? primary : cardColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    book,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: selected ? onPrimary : label,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _pickReminderTime() async {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final primary = CupertinoTheme.of(context).primaryColor;

    final picked = await showCupertinoModalPopup<({int hour, int minute})>(
      context: context,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(GlassRadius.xl),
          topRight: Radius.circular(GlassRadius.xl),
        ),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: GlassTokens.blurSigma,
            sigmaY: GlassTokens.blurSigma,
          ),
          child: Container(
            height: 280,
            decoration: BoxDecoration(
              color: surface.withValues(alpha: GlassTokens.opacity),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(GlassRadius.xl),
                topRight: Radius.circular(GlassRadius.xl),
              ),
            ),
            child: Column(
              children: [
                Container(
                  height: 44,
                  alignment: Alignment.centerRight,
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: () => Navigator.pop(ctx, (
                      hour: _reminderHour,
                      minute: _reminderMinute,
                    )),
                    child: Text('Done', style: TextStyle(color: primary)),
                  ),
                ),
                Expanded(
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    initialDateTime: DateTime(
                      2026,
                      1,
                      1,
                      _reminderHour,
                      _reminderMinute,
                    ),
                    onDateTimeChanged: (dt) {
                      _reminderHour = dt.hour;
                      _reminderMinute = dt.minute;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        _reminderHour = picked.hour;
        _reminderMinute = picked.minute;
      });
    }
  }

  Widget _section(String title) {
    final label = context.appThemeColors.textPrimary;
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: label,
        decoration: TextDecoration.none,
      ),
    );
  }
}

class _DatePickerSheet extends StatefulWidget {
  final DateTime initialDate;
  const _DatePickerSheet({required this.initialDate});

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(GlassRadius.xl),
        topRight: Radius.circular(GlassRadius.xl),
      ),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: GlassTokens.blurSigma,
          sigmaY: GlassTokens.blurSigma,
        ),
        child: Container(
          height: 300 + bottomInset,
          decoration: BoxDecoration(
            color: surface.withValues(alpha: GlassTokens.opacity),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(GlassRadius.xl),
              topRight: Radius.circular(GlassRadius.xl),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      child: const Text('Cancel'),
                      onPressed: () => Navigator.pop(context),
                    ),
                    CupertinoButton(
                      child: const Text('Done'),
                      onPressed: () => Navigator.pop(context, _selected),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  initialDateTime: widget.initialDate,
                  mode: CupertinoDatePickerMode.date,
                  minimumDate: DateTime(2020),
                  onDateTimeChanged: (dt) => _selected = dt,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
