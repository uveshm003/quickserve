import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';
import 'panel.dart';

/// The soonest a visit can be booked for.
const Duration minimumNotice = Duration(hours: 1);

/// How far ahead a visit can be booked.
const int daysAhead = 30;

/// The hours on offer without opening a clock.
const _slots = <(String, List<int>)>[
  ('Morning', [8, 9, 10, 11]),
  ('Afternoon', [12, 13, 14, 15]),
  ('Evening', [16, 17, 18, 19]),
];

bool isTooSoon(DateTime time) => time.isBefore(DateTime.now().add(minimumNotice));

/// The first listed hour on [day] that is at least [notice] away, or null when there is none left.
DateTime? firstFreeHour(DateTime day, {Duration notice = minimumNotice}) {
  final earliest = DateTime.now().add(notice);
  for (final (_, hours) in _slots) {
    for (final hour in hours) {
      final time = DateTime(day.year, day.month, day.day, hour);
      if (!time.isBefore(earliest)) return time;
    }
  }
  return null;
}

/// Two hours from now at the soonest, today if there is still time and tomorrow if not.
DateTime suggestedTime() {
  final now = DateTime.now();
  const notice = Duration(hours: 2);
  return firstFreeHour(now, notice: notice) ?? firstFreeHour(DateTime(now.year, now.month, now.day + 1), notice: notice)!;
}

/// The day and the hour of a visit, chosen straight on the page. "Another time" opens the calendar
/// and the clock for anything in between.
class TimePickerPanel extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onAnotherTime;

  const TimePickerPanel({super.key, required this.value, required this.onChanged, required this.onAnotherTime});

  void _pickDay(DateTime day) {
    // Keeps the hour where it can.
    final same = DateTime(day.year, day.month, day.day, value.hour, value.minute);
    final time = isTooSoon(same) ? firstFreeHour(day) : same;
    // Null when the last hour of today went by while the page was open.
    if (time != null) onChanged(time);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final large = AppLayout.isLargeText(context);
    final listed = value.minute == 0 && _slots.any((s) => s.$2.contains(value.hour));

    return Panel.rows(
      child: LayoutBuilder(
        builder: (context, room) {
          // Four hours and their label do not share a line on a narrow phone.
          final tight = AppLayout.isTight(context, room.maxWidth - AppSpacing.lg * 2);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PanelTitle(
                'Day and time',
                trailing: large ? null : Text(formatDay(value), textAlign: TextAlign.end, style: AppText.caption),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(children: [for (var i = 0; i <= daysAhead; i++) _day(DateTime(now.year, now.month, now.day + i))]),
              ),
              const SizedBox(height: AppSpacing.sm),
              LinedRows(
                children: [
                  for (final (label, hours) in _slots)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                      child: tight
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label, style: AppText.caption),
                                const SizedBox(height: AppSpacing.xs),
                                Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [for (final hour in hours) _hour(hour)]),
                              ],
                            )
                          : Row(
                              children: [
                                SizedBox(
                                  width: MediaQuery.textScalerOf(context).scale(76),
                                  child: Text(label, style: AppText.caption),
                                ),
                                for (final (i, hour) in hours.indexed) ...[
                                  if (i > 0) const SizedBox(width: AppSpacing.sm - 2),
                                  Expanded(child: _hour(hour)),
                                ],
                              ],
                            ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.lg, AppSpacing.xs),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    TextButton(onPressed: onAnotherTime, child: const Text('Another time')),
                    if (!listed)
                      _Choice(
                        semanticLabel: formatTime(value),
                        selected: true,
                        onTap: onAnotherTime,
                        child: Text(formatTime(value), style: AppText.figures(17, color: AppColors.surface)),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _day(DateTime day) {
    final selected = DateUtils.isSameDay(day, value);
    final color = selected ? AppColors.surface : AppColors.ink;
    final open = firstFreeHour(day) != null;
    return _Choice(
      semanticLabel: formatDay(day),
      selected: selected,
      quiet: true,
      onTap: open ? () => _pickDay(day) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 34),
        child: Column(
          children: [
            Text(
              // The month shows where a new one starts.
              day.day == 1 ? formatShortMonth(day) : formatWeekday(day),
              style: AppText.caption.copyWith(color: open ? color : AppColors.inkSoft),
            ),
            Text('${day.day}', style: AppText.figures(20, color: open ? color : AppColors.inkSoft)),
          ],
        ),
      ),
    );
  }

  Widget _hour(int hour) {
    final time = DateTime(value.year, value.month, value.day, hour);
    final selected = time == value;
    final free = !isTooSoon(time);
    final short = '${hour % 12 == 0 ? 12 : hour % 12}:00';
    return _Choice(
      semanticLabel: formatTime(time),
      selected: selected,
      onTap: free ? () => onChanged(time) : null,
      child: Text(
        short,
        style: AppText.figures(
          17,
          color: selected
              ? AppColors.surface
              : free
              ? AppColors.ink
              : AppColors.inkSoft,
        ).copyWith(decoration: free || selected ? null : TextDecoration.lineThrough),
      ),
    );
  }
}

/// One of several: washed to be pressed, petrol once chosen.
class _Choice extends StatelessWidget {
  final String semanticLabel;
  final bool selected;

  /// Without the wash, for a strip where every item can be pressed.
  final bool quiet;
  final VoidCallback? onTap;
  final Widget child;

  const _Choice({required this.semanticLabel, required this.selected, required this.onTap, required this.child, this.quiet = false});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: onTap != null,
    label: semanticLabel,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: selected
          ? AppColors.petrol
          : quiet || onTap == null
          ? AppColors.surface
          : AppColors.wash,
      borderRadius: AppRadius.controls,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          ),
        ),
      ),
    ),
  );
}
