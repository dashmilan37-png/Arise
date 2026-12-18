part of 'system_screen.dart';

extension _Panels on _SystemState {
  List<Widget> content() {
    final login = page == Screen.login;
    final daily = page == Screen.daily;
    final body = page == Screen.body;
    final flag = daily ? Flag.daily : Flag.weekly;
    final done = has(flag);
    final goal = has(Flag.strength) ? 'Strength' : 'Mobility';
    switch (page) {
      case Screen.splash:
        return [
          const Warrior(Rank.ss, cinematic: true),
          label('01    /    THE FIRST GATE'),
          const Text(
            'Every legend starts at rank E.',
            style: TextStyle(fontSize: 22),
          ),
          button('Return to offline play', () => context.go('/play')),
          button('Enter System', () => open(Screen.login)),
          TextButton(
            onPressed: () => open(Screen.home),
            child: const Text('Explore as guest'),
          ),
        ];
      case Screen.login:
      case Screen.register:
        return [
          label('IDENTITY    /    SIMULATION'),
          const Text('Sample credentials only. No account will be created.'),
          if (!login)
            const TextField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Player alias',
                hintText: 'Kael',
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
          info('EMAIL', 'kael@example.invalid'),
          info('PASSWORD', '••••••••'),
          button(
            login ? 'Log in with sample' : 'Register sample player',
            () => open(Screen.awakening),
          ),
          TextButton(
            onPressed: () => open(login ? Screen.register : Screen.login),
            child: Text(login ? 'Create account' : 'Back to login'),
          ),
        ];
      case Screen.awakening:
        return [
          const Warrior(Rank.e),
          info(
            'RANK E    /    BEGINNER',
            'Choose a focus for your demo dashboard.',
          ),
          Wrap(
            spacing: 10,
            children: [
              for (final name in ['Mobility', 'Strength'])
                ChoiceChip(
                  label: Text(name),
                  selected: goal == name,
                  onSelected: (_) =>
                      actions.mark(Flag.strength, name == 'Strength'),
                ),
            ],
          ),
          button('Awaken', () => open(Screen.home)),
        ];
      case Screen.home:
        return [
          portrait(),
          button('View attributes', () => open(Screen.status)),
          label('TODAY    /    ${goal.toUpperCase()}'),
          link(
            Screen.daily,
            has(Flag.daily) ? 'Complete' : 'One quest available',
          ),
          link(Screen.workout, 'Foundation circuit'),
          link(
            Screen.rewards,
            has(Flag.claimed) ? 'Collected' : 'One cache ready',
          ),
          label('EXPLORE'),
          for (final s in [
            Screen.weekly,
            Screen.health,
            Screen.nutrition,
            Screen.body,
            Screen.food,
            Screen.chat,
            Screen.skills,
            Screen.inventory,
            Screen.penalties,
            Screen.dungeon,
            Screen.guilds,
            Screen.leaders,
            Screen.settings,
          ])
            link(s),
        ];
      case Screen.status:
        return [
          portrait(),
          label('PREVIEW RANK'),
          Wrap(
            spacing: 8,
            children: [
              for (final r in Rank.values)
                ChoiceChip(
                  label: Text(r.code),
                  selected: rank == r,
                  onSelected: (_) {
                    final up = r.index > rank.index;
                    actions.select(r);
                    if (up) burst(context, Effect.promotion);
                  },
                ),
            ],
          ),
          panel(
            stack([
              for (final stat in ['Strength', 'Agility', 'Endurance'])
                meter(
                  '$stat   •   ${12 + rank.index * 10}',
                  .12 + rank.index * .1,
                ),
            ]),
          ),
          link(Screen.skills),
        ];
      case Screen.daily:
      case Screen.weekly:
        return [
          panel(
            stack([
              label(daily ? 'FIRST LIGHT' : 'SEVEN SUNS'),
              meter(
                done
                    ? 'Complete'
                    : daily
                    ? 'Movement or recovery  •  0 / 1'
                    : 'Check-ins  •  2 / 3',
                done
                    ? 1
                    : daily
                    ? 0
                    : .67,
              ),
              Text(daily ? '50 XP' : '200 XP'),
            ]),
          ),
          if (!done)
            button(daily ? 'Simulate completion' : 'Add sample check-in', () {
              actions.mark(flag);
              burst(context, Effect.quest);
            }),
          if (daily && !done)
            button('Choose recovery', () {
              actions.mark(Flag.rest);
              actions.mark(flag);
              burst(context, Effect.recovery);
            }),
          if (daily && has(Flag.rest))
            const Text('Recovery counted toward today’s quest.'),
          link(daily ? Screen.weekly : Screen.daily),
          link(Screen.workout),
        ];
      case Screen.workout:
        const phases = ['Warmup', 'Supported movement', 'Rest', 'Cooldown'];
        return [
          button('Open live movement tracking', () => context.push('/live/workout')),
          panel(
            stack([
              label('FOUNDATION CIRCUIT'),
              meter(step == 4 ? 'Preview complete' : phases[step], step / 4),
              const Text(
                'Illustration only. No form verification. Stop if you feel pain.',
              ),
            ]),
          ),
          for (final (i, name) in phases.indexed)
            ListTile(
              leading: Icon(
                i < step ? Icons.check_circle : Icons.radio_button_unchecked,
                color: ice,
              ),
              title: Text(name),
            ),
          button(
            step == 4 ? 'Restart preview' : 'Next phase',
            () => refresh(() => step = (step + 1) % 5),
          ),
          link(Screen.daily),
        ];
      case Screen.health:
        return [
          button('Read real Health Connect records', () => context.push('/live/health')),
          info(
            'SIMULATED READINGS',
            'No wearable connected. These examples do not indicate your health.',
          ),
          panel(
            stack([
              label('HEART RATE   /   72 BPM'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final h in [
                    20,
                    30,
                    18,
                    48,
                    62,
                    33,
                    26,
                    41,
                    37,
                    20,
                    26,
                    42,
                    22,
                    38,
                    32,
                    29,
                  ])
                    Expanded(
                      child: Container(
                        height: h.toDouble(),
                        margin: const EdgeInsets.all(2),
                        color: ice,
                      ),
                    ),
                ],
              ),
            ]),
          ),
          info('PRESSURE    /    OXYGEN', '118/76 mmHg   •   SpO2 98%'),
          info(
            'SLEEP    /    RECOVERY',
            '7 h 40 min   •   Rest available',
            tone: violet,
          ),
          link(Screen.daily),
        ];
      case Screen.nutrition:
        return [
          button('Open live food photo log', () => context.push('/live/food')),
          panel(
            stack([
              label('SAMPLE DAY'),
              meter('Intake   •   1,240 of 2,000 kcal', .62),
              meter('Water   •   ${1 + step * .25} L', minWater(step)),
              const Text(
                'Estimated expenditure   •   360 kcal\nExample values only, no personal targets.',
              ),
            ]),
          ),
          button('Add sample glass · 250 ml', () => refresh(() => step++)),
          info('LUNCH', 'Dal, rice & cucumber   •   480 kcal'),
          link(Screen.food),
        ];
      case Screen.food:
      case Screen.body:
        return [
          button(body ? 'Open body framing & BMI' : 'Open live food photo log', () => context.push(body ? '/live/body' : '/live/food')),
          panel(
            stack([
              label('NO CAMERA    /    SAMPLE ONLY'),
              Icon(
                body ? Icons.accessibility_new : Icons.ramen_dining,
                size: 115,
                color: ice,
              ),
              Text(
                body
                    ? 'Sample posture illustration'
                    : 'Sample meal illustration',
              ),
            ]),
          ),
          button(
            result ? 'Reset scanner' : 'Run sample scan',
            () => refresh(() => result = !result),
          ),
          if (result)
            info(
              'SIMULATED RESULT',
              body
                  ? 'Shoulder alignment uncertain. No medical assessment.'
                  : 'Possible dal and rice. Portion unknown.',
            ),
          link(body ? Screen.status : Screen.nutrition),
        ];
      case Screen.chat:
        return [
          info(
            'SYSTEM AI    /    SCRIPTED',
            'Ask about quests or ranks. No messages leave this device. Avoid private information.',
          ),
          for (final m in messages) info('YOU', m),
          if (messages.isNotEmpty)
            info(
              'SYSTEM',
              messages.last.toLowerCase().contains('rank')
                  ? 'Open Player status to preview all seven ranks.'
                  : 'Daily quests include a recovery option.',
              tone: violet,
            ),
          TextField(
            controller: input,
            decoration: const InputDecoration(
              labelText: 'Message',
              border: OutlineInputBorder(),
            ),
            maxLength: 200,
          ),
          button('Send sample message', () {
            if (input.text.trim().isNotEmpty) {
              refresh(() {
                messages.add(input.text.trim());
                input.clear();
              });
            }
          }),
        ];
      case Screen.skills:
        return [
          label('SELECT A BRANCH'),
          Wrap(
            spacing: 8,
            children: [
              for (final (i, name) in ['Push', 'Pull', 'Core', 'Legs'].indexed)
                ChoiceChip(
                  label: Text(name),
                  selected: step == i,
                  onSelected: (_) => refresh(() => step = i),
                ),
            ],
          ),
          for (final (i, name) in const [
            ['Wall push', 'Incline push', 'Push-up'],
            ['Supported row', 'Row', 'Pull-up'],
            ['Brace', 'Dead bug', 'Plank'],
            ['Chair rise', 'Squat', 'Split squat'],
          ][step].indexed) ...[
            if (i > 0) const Icon(Icons.south, color: violet),
            info(
              i == 0 ? 'AVAILABLE' : 'LOCKED    /    MASTER PREVIOUS NODE',
              name,
            ),
          ],
        ];
      case Screen.inventory:
        return [
          info(
            'EQUIPMENT    /    RARE',
            'Azure cloak   •   ${has(Flag.equipped) ? "Equipped" : "In storage"}',
          ),
          button(
            has(Flag.equipped) ? 'Unequip' : 'Equip',
            () => actions.mark(Flag.equipped, !has(Flag.equipped)),
          ),
          if (has(Flag.claimed)) info('CURRENCY', '100 shards'),
          link(Screen.rewards),
        ];
      case Screen.rewards:
        return [
          info(
            'DAWN CACHE',
            has(Flag.claimed) ? 'Collected' : '100 shards pending',
            tone: violet,
          ),
          if (!has(Flag.claimed))
            button('Claim cache', () {
              actions.mark(Flag.claimed);
              burst(context, Effect.reward);
            }),
          link(Screen.inventory),
        ];
      case Screen.penalties:
        return [
          info(
            'COSMETIC ONLY',
            has(Flag.penalty) ? 'Title hidden' : 'Preview hiding your profile title. No physical penalties or lost progress.',
            tone: violet,
          ),
          button(has(Flag.penalty) ? 'Restore title' : 'Preview penalty', () {
            final apply = !has(Flag.penalty);
            actions.mark(Flag.penalty, apply);
            if (apply) burst(context, Effect.penalty);
          }),
          link(Screen.settings),
        ];
      case Screen.dungeon:
        return [
          const Warrior(Rank.a),
          info(
            'GATE 01    /    ECLIPSE KEEP',
            has(Flag.dungeon)
                ? 'Boss revealed   •   The Hollow Sentinel'
                : 'Rank E   •   Solo encounter',
            tone: violet,
          ),
          button(
            has(Flag.dungeon) ? 'Leave gate' : 'Enter preview',
            () => actions.mark(Flag.dungeon, !has(Flag.dungeon)),
          ),
          link(Screen.guilds),
        ];
      case Screen.guilds:
        return [
          info(
            'NIGHT WATCH',
            '${has(Flag.guild) ? 19 : 18} / 30 members   •   Weekly expeditions',
          ),
          button(
            has(Flag.guild) ? 'Leave demo guild' : 'Join demo guild',
            () => actions.mark(Flag.guild, !has(Flag.guild)),
          ),
          link(Screen.leaders),
        ];
      case Screen.leaders:
        return [
          label('WEEKLY    /    GUILD XP'),
          for (final (i, name) in ['Vesper', 'Nox', 'Kael'].indexed)
            info('0${i + 1}    /    $name', '${920 - i * 140} XP'),
          link(Screen.guilds),
        ];
      case Screen.settings:
        return [
          info('KAEL', has(Flag.penalty) ? 'Title hidden' : rank.title),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reduce motion'),
            subtitle: const Text('Device motion preferences also apply.'),
            value: has(Flag.reduced),
            onChanged: (v) => actions.mark(Flag.reduced, v),
          ),
          link(Screen.status),
          link(Screen.privacy),
          button('Return to splash', () => open(Screen.splash)),
        ];
      case Screen.privacy:
        return [
          const Text(
            'No data is sent to a server. No camera, microphone or wearable is accessed. Demo changes reset on app restart.',
          ),
          for (final s in services) info(s.name, 'Simulated'),
        ];
    }
  }

  double minWater(int count) => (.5 + count * .125).clamp(0, 1);
}
