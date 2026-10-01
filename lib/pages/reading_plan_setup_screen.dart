import 'package:flutter/material.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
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
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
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
    final primary = Theme.of(context).colorScheme.primary;

    AppDialog.show(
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
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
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
                fontWeight: FontWeight.w500,
                color: primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      actions: [
        AppDialogAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
        AppDialogAction(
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: secondaryLabel),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: labelColor,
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
    AppDialog.show(
      context,
      content: Text(msg),
      actions: [
        AppDialogAction(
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
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final cardColor = context.appThemeColors.surface;

    return Scaffold(
      backgroundColor: context.appThemeColors.background,
      appBar: AppTopBar(
        titleText: widget.existingPlan != null
            ? 'Edit Reading Plan'
            : 'Create Reading Plan',
        actions: [
          _validating
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _validateAndShowSummary,
                  child: const Text('Create', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _section('Plan Name'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'e.g. 30-Day New Testament',
                            filled: true,
                            fillColor: cardColor,
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: context.appThemeColors.divider.withValues(alpha: 0.3)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: context.appThemeColors.divider.withValues(alpha: 0.3)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _section('Plan Type'),
                        const SizedBox(height: 8),
                        Row(
                          children: ScheduleType.values.map((t) {
                            final isSelected = _selectedType == t;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: AppCard(
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  borderRadius: 12,
                                  onTap: () => setState(() => _selectedType = t),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        isSelected
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked_rounded,
                                        color: isSelected
                                            ? primary
                                            : secondaryLabel,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${t.name[0].toUpperCase()}${t.name.substring(1)}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected ? primary : label,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        _section('Date Range'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: AppCard(
                                padding: const EdgeInsets.all(14),
                                borderRadius: 12,
                                onTap: () => _pickDate(true),
                                child: Column(
                                  children: [
                                    Text(
                                      'Start',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: secondaryLabel,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_startDate.month}/${_startDate.day}/${_startDate.year}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: label,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppCard(
                                padding: const EdgeInsets.all(14),
                                borderRadius: 12,
                                onTap: () => _pickDate(false),
                                child: Column(
                                  children: [
                                    Text(
                                      'End',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: secondaryLabel,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_endDate.month}/${_endDate.day}/${_endDate.year}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: label,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _section('Reminder'),
                        const SizedBox(height: 8),
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 12,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.notifications_active_outlined,
                                    size: 22,
                                    color: primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Enable Daily Reminder',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: label,
                                    ),
                                  ),
                                  const Spacer(),
                                  Switch(
                                    value: _reminderEnabled,
                                    onChanged: (v) =>
                                        setState(() => _reminderEnabled = v),
                                  ),
                                ],
                              ),
                              if (_reminderEnabled) ...[
                                const Divider(height: 24),
                                InkWell(
                                  onTap: () => _pickReminderTime(),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 20,
                                        color: secondaryLabel,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Reminder Time',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: secondaryLabel,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: label,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: secondaryLabel,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            _section('Books to Read'),
                            const Spacer(),
                            if (_selectedBooks.isNotEmpty)
                              TextButton(
                                onPressed: () => setState(() => _selectedBooks.clear()),
                                child: const Text(
                                  'Clear',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            if (_selectedBooks.length < _allBooks.length)
                              TextButton(
                                onPressed: () => setState(
                                  () => _selectedBooks.addAll(_allBooks),
                                ),
                                child: Text(
                                  'Select All',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (_selectedBooks.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${_selectedBooks.length} selected',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryLabel,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        TextField(
                          controller: _bookSearchController,
                          decoration: InputDecoration(
                            hintText: 'Search books...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            filled: true,
                            fillColor: cardColor,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: context.appThemeColors.divider.withValues(alpha: 0.3)),
                            ),
                          ),
                          onChanged: (v) => setState(() => _bookFilter = v),
                        ),
                        const SizedBox(height: 12),
                        if (_filteredBooks.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'No books match "$_bookFilter"',
                              style: TextStyle(color: secondaryLabel),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _filteredBooks.map((book) {
                              final selected = _selectedBooks.contains(book);
                              return FilterChip(
                                label: Text(book),
                                selected: selected,
                                onSelected: (val) {
                                  setState(() {
                                    if (val) {
                                      _selectedBooks.add(book);
                                    } else {
                                      _selectedBooks.remove(book);
                                    }
                                  });
                                },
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
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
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
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: label,
      ),
    );
  }
}
