import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../system/presentation/warrior.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';

class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key});
  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> with WidgetsBindingObserver {
  Progress? progress;
  bool busy = true;
  String? error;
  String selection = Progress.goals.first;
  final checked = <int>{};
  String? checklistDay;
  DateTime get now => ref.read(clockProvider)();
  ProgressStore get store => ref.read(progressStoreProvider);
  static const moves = [
    ('Warm up', 'Easy movement for a minute; stop if uncomfortable.'),
    ('Supported chair rises', 'Try up to 5 comfortable repetitions with a stable chair.'),
    ('Wall push-ups', 'Try up to 5 gentle repetitions; rest as needed.'),
    ('Cool down', 'Relax, breathe normally and rest.'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  Future<void> load() async {
    setState(() { busy = true; error = null; });
    try {
      final value = await store.load();
      if (mounted) setState(() => progress = value);
    } catch (_) {
      if (mounted) setState(() => error = 'Cannot read saved progress. Retry; your save has not been overwritten.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> change(Progress next) async {
    if (busy || identical(next, progress)) return;
    setState(() { busy = true; error = null; });
    try {
      await store.save(next);
      if (mounted) setState(() => progress = next);
    } catch (_) {
      if (mounted) setState(() => error = 'Save could not be confirmed. Retry loading before claiming another reward.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> reset() async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Erase local progress?'),
      content: const Text('This deletes your quest history, rank and rewards on this device.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Erase'))],
    ));
    if (confirm != true || !mounted || busy) return;
    setState(() { busy = true; error = null; });
    try {
      await store.clear();
      if (mounted) setState(() { progress = Progress(); checked.clear(); checklistDay = null; });
    } catch (_) {
      if (mounted) setState(() => error = 'Erase could not be confirmed. Retry loading.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget action(String text, VoidCallback? callback) => FilledButton(onPressed: busy || error != null ? null : callback, child: Text(text, textAlign: TextAlign.center));

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final date = now;
    final key = dayKey(date);
    final done = p?.days[key];
    final count = checklistDay == key ? checked.length : 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Monarch Protocol'), actions: [IconButton(tooltip: 'Refresh day', onPressed: busy ? null : () => setState(() {}), icon: const Icon(Icons.refresh))]),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('ARISE  /  OFFLINE PLAYTEST', style: TextStyle(color: ice, letterSpacing: 2)),
        OutlinedButton(onPressed: () => context.push('/live'), child: const Text('Live camera & sensors (preview)')),
        if (busy) const LinearProgressIndicator(),
        if (error != null) ...[Text(error!), OutlinedButton(onPressed: busy ? null : load, child: const Text('Reload save'))],
        if (p != null) ...[
          Warrior(p.rank),
          Text('Rank ${p.rank.code} • Level ${p.level}', style: Theme.of(context).textTheme.headlineSmall),
          Text('${p.xp} XP  •  ${p.shards} shards'),
          if (p.goal == null) ...[
            const Text('Awakening', style: TextStyle(fontSize: 24)),
            const Text('Adults-only prototype. Begin gently; choose recovery or skip whenever you need. Stop if you feel pain, dizziness or unwell. No camera, account or wearable required.'),
            for (final goal in Progress.goals) ChoiceChip(label: Text(goal), selected: selection == goal, onSelected: busy ? null : (_) => setState(() => selection = goal)),
            action('Awaken as Rank E', () => change(p.awaken(selection))),
          ] else ...[
            Text('Daily gate • $key', style: Theme.of(context).textTheme.titleLarge),
            Text('${p.days.length} ${p.days.length == 1 ? 'day' : 'days'} completed • ${p.practiceDays} practice ${p.practiceDays == 1 ? 'day' : 'days'}'),
            const Text('Missed gates simply expire. Your earned XP stays yours. Recovery earns the same XP as practice.'),
            if (p.clockBehind(date)) const Text('Device date is behind your latest quest. Correct the clock before earning another reward.')
            else if (done == null) ...[
              const Text('Beginner quest • 60 XP', style: TextStyle(fontSize: 20)),
              const Text('Self-reported, not sensor verified. Check a step only after completing a comfortable version. Choose recovery if any step is unsuitable.'),
              OutlinedButton(onPressed: busy || error != null ? null : () { if (dayKey(now) != key) { setState(() {}); return; } change(p.complete(now, QuestResult.recovery)); }, child: const Text('Choose recovery • +60 XP')),
              for (final (index, move) in moves.indexed) CheckboxListTile(
                title: Text(move.$1), subtitle: Text(move.$2),
                value: checklistDay == key && checked.contains(index),
                onChanged: busy ? null : (value) => setState(() { if (checklistDay != key) { checked.clear(); checklistDay = key; } if (value == true) { checked.add(index); } else { checked.remove(index); } }),
              ),
              action('Complete practice • +60 XP', count == moves.length ? () { if (dayKey(now) != key) { setState(() {}); return; } change(p.complete(now, QuestResult.practice)); } : null),
            ] else ...[
              Text(done.result == QuestResult.practice ? 'Practice complete' : 'Recovery logged', style: const TextStyle(fontSize: 23, color: ice)),
              const Text('Reward saved. A new daily gate opens tomorrow.'),
              if (!done.bonus) action('Bonus: reflect on your session • +15 XP', () { if (dayKey(now) != key) { setState(() {}); return; } change(p.bonus(now)); }) else const Text('Bonus collected • +15 XP'),
            ],
            const SizedBox(height: 16),
            const Text('Skill path (preview)', style: TextStyle(fontSize: 20)),
            const Text('Supported movements → incline push-ups and squats → controlled push-ups and rows → pull-ups and advanced calisthenics. Higher ranks are cosmetic, not clearance to attempt harder exercises. Advance only after appropriate coaching and comfortable mastery.'),
            OutlinedButton(onPressed: busy ? null : reset, child: const Text('Erase local progress')),
          ],
        ],
        const SizedBox(height: 12),
        const Text('Live device tools are optional and experimental. The original interface below remains a separate, clearly labelled simulation.'),
        OutlinedButton(onPressed: busy ? null : () => context.push('/'), child: const Text('Explore original interface (simulation)')),
      ]))),
    );
  }
}
