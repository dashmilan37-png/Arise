import 'dart:convert';

import '../../system/domain/rank.dart';

String dayKey(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';

enum QuestResult { practice, recovery }

class DailyRecord {
  const DailyRecord(this.result, {this.bonus = false});
  final QuestResult result;
  final bool bonus;
  int get xp => 60 + (bonus ? 15 : 0);
}

class Progress {
  Progress({this.goal, Map<String, DailyRecord> days = const {}})
    : days = Map.unmodifiable(days);

  final String? goal;
  final Map<String, DailyRecord> days;
  static const goals = ['Build strength', 'Move more comfortably'];
  static const thresholds = [0, 180, 600, 1500, 3300, 6600, 12000];

  int get xp => days.values.fold(0, (total, day) => total + day.xp);
  int get level => (1 + xp ~/ 100).clamp(1, 100).toInt();
  Rank get rank => Rank.values[thresholds.lastIndexWhere((n) => n <= xp)];
  int get practiceDays => days.values.where((d) => d.result == QuestResult.practice).length;
  int get shards => days.length * 10 + days.values.where((d) => d.bonus).length * 5;

  Progress awaken(String selection) {
    if (!goals.contains(selection)) throw ArgumentError('Unknown goal');
    return goal == null ? Progress(goal: selection, days: days) : this;
  }

  Progress complete(DateTime date, QuestResult result) {
    final key = dayKey(date);
    if (goal == null || days.containsKey(key) || _beforeLatest(key)) return this;
    return Progress(goal: goal, days: {...days, key: DailyRecord(result)});
  }

  Progress bonus(DateTime date) {
    final key = dayKey(date);
    final record = days[key];
    if (record == null || record.bonus || _beforeLatest(key)) return this;
    return Progress(goal: goal, days: {...days, key: DailyRecord(record.result, bonus: true)});
  }

  bool _beforeLatest(String key) => days.keys.any((d) => d.compareTo(key) > 0);
  bool clockBehind(DateTime date) => _beforeLatest(dayKey(date));

  String encode() => jsonEncode({
    'version': 1,
    'goal': goal,
    'days': {for (final e in days.entries) e.key: {'result': e.value.result.name, 'bonus': e.value.bonus}},
  });

  factory Progress.decode(String raw) {
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> || data['version'] != 1) {
      throw const FormatException('Unsupported save');
    }
    final goal = data['goal'];
    final records = data['days'];
    if ((goal != null && !goals.contains(goal)) || records is! Map<String, dynamic> || (goal == null && records.isNotEmpty)) {
      throw const FormatException('Invalid save');
    }
    final days = <String, DailyRecord>{};
    for (final e in records.entries) {
      final parsed = DateTime.tryParse(e.key);
      final record = e.value;
      if (parsed == null || dayKey(parsed) != e.key || record is! Map<String, dynamic> || record['bonus'] is! bool || !QuestResult.values.any((r) => r.name == record['result'])) {
        throw const FormatException('Invalid daily record');
      }
      days[e.key] = DailyRecord(QuestResult.values.byName(record['result'] as String), bonus: record['bonus'] as bool);
    }
    return Progress(goal: goal as String?, days: days);
  }
}
