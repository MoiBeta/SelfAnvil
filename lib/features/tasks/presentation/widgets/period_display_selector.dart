import 'package:auto_admin_app/features/tasks/data/enums/task_frequency.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Chooses how a weekly, monthly or yearly task is shown: only on its day
/// (routines), or every day of its period until it is completed.
class PeriodDisplaySelector extends StatelessWidget {
  const PeriodDisplaySelector({
    required this.frequency,
    required this.startDate,
    required this.showUntilCompleted,
    required this.onChanged,
    super.key,
  });

  /// One of the frequencies with a period (see [TaskFrequency.hasPeriod]).
  final TaskFrequency frequency;

  /// Its day within each period comes from it.
  final DateTime startDate;
  final bool showUntilCompleted;
  final ValueChanged<bool> onChanged;

  /// "Solo los lunes", "Solo el día 20", "Solo el 20 de dic."
  String get onlyItsDayLabel => switch (frequency) {
        TaskFrequency.weekly => 'Solo los ${_weekdayPlural(startDate)}',
        TaskFrequency.monthly => 'Solo el día ${startDate.day}',
        _ => 'Solo el ${DateFormat("d 'de' MMM", 'es').format(startDate)}',
      };

  String get wholePeriodLabel => switch (frequency) {
        TaskFrequency.weekly => 'Toda la semana',
        TaskFrequency.monthly => 'Todo el mes',
        _ => 'Todo el año',
      };

  static String _weekdayPlural(DateTime date) {
    final name = DateFormat('EEEE', 'es').format(date);
    // lunes...viernes are the same in plural; sábado and domingo take an s.
    return name.endsWith('s') ? name : '${name}s';
  }

  String get _periodName => switch (frequency) {
        TaskFrequency.weekly => 'semana',
        TaskFrequency.monthly => 'mes',
        _ => 'año',
      };

  String get _periodDays => switch (frequency) {
        TaskFrequency.weekly =>
          'todos los días de la semana, de domingo a sábado',
        TaskFrequency.monthly => 'todos los días del mes',
        _ => 'todos los días del año',
      };

  void _showInfo(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final shortMonths = frequency == TaskFrequency.monthly && startDate.day > 28
        ? ' En los meses que no tienen ese día, le toca el último día del mes.'
        : '';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cuándo se muestra?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(onlyItsDayLabel, style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Aparece y te recuerda únicamente ese día, cada $_periodName. '
              'Ideal para rutinas.$shortMonths',
            ),
            const SizedBox(height: 16),
            Text(wholePeriodLabel, style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Aparece y te recuerda $_periodDays, hasta que la completes. '
              'Si el $_periodName termina sin completarla, queda marcada en '
              'rojo como no disponible.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Mostrar', style: Theme.of(context).textTheme.labelLarge),
            IconButton(
              tooltip: '¿Cuándo se muestra?',
              icon: const Icon(Icons.info_outline, size: 20),
              onPressed: () => _showInfo(context),
            ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(onlyItsDayLabel)),
              ButtonSegment(value: true, label: Text(wholePeriodLabel)),
            ],
            selected: {showUntilCompleted},
            onSelectionChanged: (selection) => onChanged(selection.first),
          ),
        ),
      ],
    );
  }
}
