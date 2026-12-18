import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/play/data/progress_store.dart';
import 'package:monarch_protocol/features/play/domain/progress.dart';
import 'package:monarch_protocol/features/play/presentation/play_screen.dart';

class MemoryStore implements ProgressStore {
  String? data;
  bool fail = false;
  @override
  Future<Progress> load() async => data == null ? Progress() : Progress.decode(data!);
  @override
  Future<void> save(Progress p) async {
    if (fail) throw StateError('disk error');
    data = p.encode();
  }
  @override
  Future<void> clear() async { data = null; }
}

void main() {
  Future<void> press(WidgetTester t, String label) async {
    final target = find.text(label).last;
    await t.ensureVisible(target);
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets('awaken, complete, bonus, rebuild from save, next day', (t) async {
    final store = MemoryStore();
    var date = DateTime(2026, 12, 17);
    Future<void> start() async {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(ProviderScope(overrides: [progressStoreProvider.overrideWithValue(store), clockProvider.overrideWithValue(() => date)], child: const MaterialApp(home: PlayScreen())));
      await t.pumpAndSettle();
    }
    await start();
    await press(t, 'Awaken as Rank E');
    await press(t, 'Choose recovery • +60 XP');
    await press(t, 'Bonus: reflect on your session • +15 XP');
    expect(find.text('75 XP  •  15 shards'), findsOneWidget);
    await start();
    expect(find.text('Recovery logged'), findsOneWidget);
    expect(find.text('75 XP  •  15 shards'), findsOneWidget);
    date = DateTime(2026, 12, 18);
    await t.tap(find.byTooltip('Refresh day'));
    await t.pumpAndSettle();
    await press(t, 'Choose recovery • +60 XP');
    expect(find.text('135 XP  •  25 shards'), findsOneWidget);
  });

  testWidgets('failed save never reports a completed quest', (t) async {
    final store = MemoryStore();
    await store.save(Progress().awaken(Progress.goals.first));
    store.fail = true;
    await t.pumpWidget(ProviderScope(overrides: [progressStoreProvider.overrideWithValue(store)], child: const MaterialApp(home: PlayScreen())));
    await t.pumpAndSettle();
    await press(t, 'Choose recovery • +60 XP');
    expect(find.text('Recovery logged'), findsNothing);
    expect(find.textContaining('Save could not be confirmed'), findsOneWidget);
    expect((await store.load()).xp, 0);
  });
}
