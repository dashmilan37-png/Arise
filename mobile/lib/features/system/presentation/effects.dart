import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'warrior.dart';

enum Effect {
  quest('Quest complete', ice, Icons.done_all),
  promotion('Rank promotion', violet, Icons.double_arrow),
  reward('Reward claimed', Color(0xffffd475), Icons.redeem),
  penalty('Cosmetic penalty', Color(0xffff8aa9), Icons.timer_outlined),
  recovery('Recovery logged', Color(0xff60f3ce), Icons.favorite_outline);

  const Effect(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

void burst(BuildContext context, Effect effect) {
  final still = MediaQuery.disableAnimationsOf(context);
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    transitionDuration: still
        ? Duration.zero
        : const Duration(milliseconds: 180),
    pageBuilder: (context, _, _) => Center(
      child: SingleChildScrollView(
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 950),
                tween: Tween(begin: 0, end: 1),
                builder: (context, t, child) =>
                    CustomPaint(painter: _Wave(t, effect.color), child: child),
                child: SizedBox.square(
                  dimension: 200,
                  child: Icon(effect.icon, size: 60, color: effect.color),
                ),
              ),
              Text(
                effect.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: effect.color,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close preview'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Wave extends CustomPainter {
  _Wave(this.t, this.color);
  final double t;
  final Color color;
  @override
  void paint(Canvas c, Size size) {
    c.translate(100, 100);
    for (int i = 0; i < 3; i++) {
      final radius = 32 + t * (30 + i * 13);
      c.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: .9 - i * .23),
      );
    }
    c.rotate(t * pi / 2);
    for (int i = 0; i < 30; i++) {
      c.drawLine(
        Offset(0, 46 + t * 26),
        Offset(0, 50 + t * (i.isEven ? 48 : 30)),
        Paint()
          ..color = color
          ..strokeWidth = 2,
      );
      c.rotate(pi / 15);
    }
  }

  @override
  bool shouldRepaint(_Wave old) => old.t != t;
}
