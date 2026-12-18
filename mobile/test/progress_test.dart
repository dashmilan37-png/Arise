import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/play/domain/progress.dart';
import 'package:monarch_protocol/features/system/domain/rank.dart';

void main() {
  final first = DateTime(2026, 12, 17);
  final next = DateTime(2026, 12, 18);
  Progress awake() => Progress().awaken(Progress.goals.first);

  test('cannot earn XP before awakening', () {
    expect(Progress().complete(first, QuestResult.practice).xp, 0);
    expect(awake().bonus(first).xp, 0);
  });

  test('daily and bonus rewards are idempotent after reload', () {
    final played = awake().complete(first, QuestResult.practice).bonus(first);
    final restored = Progress.decode(played.encode());
    expect(restored.complete(first, QuestResult.recovery).bonus(first).xp, 75);
    expect(restored.shards, 15);
    expect(restored.days.values.single.result, QuestResult.practice);
  });

  test('next day opens and recovery earns equal XP', () {
    final p = awake().complete(first, QuestResult.practice).complete(next, QuestResult.recovery);
    expect(p.xp, 120);
    expect(p.practiceDays, 1);
    expect(p.days.length, 2);
    expect(p.complete(DateTime(2026, 12, 16), QuestResult.practice).xp, 120);
    expect(p.clockBehind(first), isTrue);
  });

  test('rank evolves without awarding XP for missed days', () {
    final p = awake().complete(first, QuestResult.recovery).complete(next, QuestResult.practice).complete(DateTime(2026, 12, 22), QuestResult.practice);
    expect(p.xp, 180);
    expect(p.rank, Rank.d);
    expect(p.shards, 30);
  });

  test('corrupted or unsupported save is rejected', () {
    expect(() => Progress.decode('broken'), throwsFormatException);
    expect(() => Progress.decode('{"version":2}'), throwsFormatException);
    expect(() => Progress.decode('{"version":1,"goal":null,"days":{"2026-12-17":{}}}'), throwsFormatException);
  });
}
