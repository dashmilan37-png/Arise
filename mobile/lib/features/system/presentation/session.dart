import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/rank.dart';

enum Flag {
  reduced,
  daily,
  weekly,
  rest,
  claimed,
  penalty,
  equipped,
  guild,
  dungeon,
  strength,
}

typedef Snapshot = ({Rank rank, Set<Flag> flags});

class Session extends Notifier<Snapshot> {
  @override
  Snapshot build() => (rank: Rank.e, flags: <Flag>{});
  void select(Rank rank) => state = (rank: rank, flags: state.flags);
  void mark(Flag flag, [bool active = true]) {
    final flags = {...state.flags};
    if (active) {
      flags.add(flag);
    } else {
      flags.remove(flag);
    }
    state = (rank: state.rank, flags: flags);
  }
}

final session = NotifierProvider<Session, Snapshot>(Session.new);
