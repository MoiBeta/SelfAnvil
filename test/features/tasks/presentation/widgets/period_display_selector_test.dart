import 'package:auto_admin_app/features/tasks/data/enums/task_frequency.dart';
import 'package:auto_admin_app/features/tasks/presentation/widgets/period_display_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  PeriodDisplaySelector selector(TaskFrequency frequency, DateTime startDate) =>
      PeriodDisplaySelector(
        frequency: frequency,
        startDate: startDate,
        showUntilCompleted: false,
        onChanged: (_) {},
      );

  test('names the weekday the task repeats on', () {
    // Monday Dec 7 and Saturday Dec 12, 2026.
    expect(
        selector(TaskFrequency.weekly, DateTime(2026, 12, 7)).onlyItsDayLabel,
        'Solo los lunes');
    expect(
        selector(TaskFrequency.weekly, DateTime(2026, 12, 12)).onlyItsDayLabel,
        'Solo los sábados');
  });

  test('names the day of the month and of the year', () {
    expect(
        selector(TaskFrequency.monthly, DateTime(2026, 12, 20)).onlyItsDayLabel,
        'Solo el día 20');
    expect(selector(TaskFrequency.yearly, DateTime(2026, 3, 1)).onlyItsDayLabel,
        startsWith('Solo el 1 de mar'));
  });

  test('names the whole period', () {
    final day = DateTime(2026, 12, 7);
    expect(
        selector(TaskFrequency.weekly, day).wholePeriodLabel, 'Toda la semana');
    expect(
        selector(TaskFrequency.monthly, day).wholePeriodLabel, 'Todo el mes');
    expect(selector(TaskFrequency.yearly, day).wholePeriodLabel, 'Todo el año');
  });
}
