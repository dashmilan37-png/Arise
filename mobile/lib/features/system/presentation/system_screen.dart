import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/rank.dart';
import '../domain/system_repository.dart';
import '../data/demo_repository.dart';
import 'session.dart';
import 'routes.dart';
import 'warrior.dart';
import 'effects.dart';
part 'panels.dart';

final systemProvider = Provider<SystemRepository>(
  (ref) => const DemoRepository(),
);

class SystemScreen extends ConsumerStatefulWidget {
  const SystemScreen(this.screen, {super.key});
  final Screen screen;
  @override
  ConsumerState<SystemScreen> createState() => _SystemState();
}

class _SystemState extends ConsumerState<SystemScreen> {
  Screen get page => widget.screen;
  void refresh(VoidCallback fn) => setState(fn);
  List<Service> get services => ref.read(systemProvider).services;
  Session get actions => ref.read(session.notifier);
  Rank get rank => ref.read(session).rank;
  bool has(Flag f) => ref.read(session).flags.contains(f);
  bool result = false;
  int step = 0;
  final input = TextEditingController();
  final messages = <String>[];
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void open(Screen s) {
    if (s == page) return;
    if (s == Screen.home || s.index < 4) {
      context.go(s.path);
    } else {
      context.push(s.path);
    }
  }

  Widget label(String text) => Text(
    text,
    style: const TextStyle(
      color: ice,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.8,
    ),
  );
  Widget panel(Widget child, {Color tone = ice}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.alphaBlend(
            tone.withValues(alpha: .09),
            const Color(0xff101931),
          ),
          const Color(0xff0b1124),
        ],
      ),
      border: Border.all(color: tone.withValues(alpha: .38)),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(color: tone.withValues(alpha: .06), blurRadius: 16),
      ],
    ),
    child: child,
  );
  Widget stack(List<Widget> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: items,
  );
  Widget info(String title, String detail, {Color tone = ice}) => panel(
    stack([
      label(title),
      Text(detail, style: const TextStyle(fontSize: 17, height: 1.45)),
    ]),
    tone: tone,
  );
  Widget button(String title, VoidCallback onTap) => FilledButton(
    onPressed: onTap,
    child: Text(title, textAlign: TextAlign.center),
  );
  Widget link(Screen s, [String? sub]) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => open(s),
      child: panel(
        Row(
          children: [
            Icon(s.icon, color: ice),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (sub != null)
                    Text(sub, style: const TextStyle(color: Color(0xffbcc9e3))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: violet),
          ],
        ),
      ),
    ),
  );
  Widget meter(String title, double value) => stack([
    Text(title),
    LinearProgressIndicator(
      value: value,
      minHeight: 6,
      borderRadius: BorderRadius.circular(5),
      backgroundColor: const Color(0xff303c5c),
    ),
  ]);
  Widget portrait() => panel(
    stack([
      Warrior(rank),
      label('RANK ${rank.code}   /   ${rank.title.toUpperCase()}'),
      meter(
        'Kael   •   Lv. ${1 + rank.index * 15}     /     640 XP of 1000',
        .64,
      ),
    ]),
    tone: rank.index >= 5 ? violet : ice,
  );
  @override
  Widget build(BuildContext context) {
    ref.watch(session);
    final inside = page.index >= 4;
    final still = MediaQuery.disableAnimationsOf(context);
    final pages = Screen.values.skip(4);
    return Scaffold(
      drawer: inside
          ? Drawer(
              child: SafeArea(
                child: ListView(
                  children: [
                    const ListTile(title: Text('MONARCH   /   DEMO')),
                    ListTile(title: const Text('Return to offline play'), onTap: () => context.go('/play')),
                    for (final s in pages)
                      ListTile(
                        selected: s == page,
                        leading: Icon(s.icon),
                        title: Text(s.title),
                        onTap: () {
                          Navigator.pop(context);
                          open(s);
                        },
                      ),
                  ],
                ),
              ),
            )
          : null,
      bottomNavigationBar: inside
          ? SafeArea(
              child: Row(
                children: [
                  for (final s in [
                    Screen.home,
                    Screen.daily,
                    Screen.workout,
                    Screen.health,
                    Screen.settings,
                  ])
                    Expanded(
                      child: IconButton(
                        tooltip: s.title,
                        onPressed: () => open(s),
                        icon: Icon(
                          s.icon,
                          color: s == page ? ice : const Color(0xffa1adcc),
                        ),
                      ),
                    ),
                ],
              ),
            )
          : null,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xff18143c), night, Color(0xff081932)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        if (inside)
                          Builder(
                            builder: (ctx) => IconButton(
                              tooltip: 'All screens',
                              onPressed: () => Scaffold.of(ctx).openDrawer(),
                              icon: const Icon(Icons.menu, color: ice),
                            ),
                          ),
                        if (context.canPop())
                          BackButton(onPressed: () => context.pop()),
                        Expanded(child: Center(child: label('OFFLINE DEMO'))),
                        if (inside)
                          IconButton(
                            tooltip: 'System AI',
                            onPressed: () => open(Screen.chat),
                            icon: const Icon(Icons.auto_awesome, color: violet),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                      child: TweenAnimationBuilder<double>(
                        duration: still
                            ? Duration.zero
                            : Duration(
                                milliseconds: page == Screen.splash ? 900 : 270,
                              ),
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, t, child) => Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, 14 * (1 - t)),
                            child: child,
                          ),
                        ),
                        child: stack([
                          Semantics(
                            header: true,
                            child: Text(
                              page.title,
                              style: const TextStyle(
                                fontSize: 31,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.8,
                              ),
                            ),
                          ),
                          if (inside)
                            const Text(
                              'Simulated data  •  Session only',
                              style: TextStyle(color: Color(0xffbecbe3)),
                            ),
                          ...content(),
                        ]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
