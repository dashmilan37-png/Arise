import 'package:material_ui/material_ui.dart';

enum Screen {
  splash('Monarch Protocol', Icons.hexagon_outlined),
  login('Login', Icons.login),
  register('Registration', Icons.person_add_alt),
  awakening('Player awakening', Icons.bolt),
  home('System', Icons.dashboard_outlined),
  status('Player status', Icons.shield_outlined),
  daily('Daily quests', Icons.today),
  weekly('Weekly quests', Icons.date_range),
  workout('Workout', Icons.fitness_center),
  health('Health monitor', Icons.monitor_heart_outlined),
  nutrition('Nutrition', Icons.restaurant_outlined),
  body('AI body scanner', Icons.accessibility_new),
  food('AI food scanner', Icons.document_scanner_outlined),
  chat('System AI', Icons.auto_awesome),
  skills('Skill tree', Icons.account_tree_outlined),
  inventory('Inventory', Icons.backpack_outlined),
  rewards('Pending rewards', Icons.redeem),
  penalties('Pending punishments', Icons.timer_outlined),
  dungeon('Dungeon entrance', Icons.castle_outlined),
  guilds('Guilds', Icons.groups_outlined),
  leaders('Leaderboards', Icons.leaderboard_outlined),
  settings('Profile & settings', Icons.settings_outlined),
  privacy('Demo privacy', Icons.lock_outline);

  const Screen(this.title, this.icon);
  final String title;
  final IconData icon;
  String get path => this == splash ? '/' : '/$name';
}
