import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/rank.dart';

const ice = Color(0xff65ddff),
    violet = Color(0xffbd91ff),
    night = Color(0xff050916);

// Register only cleared artwork, keyed by rank. Empty slots use the vector portrait.
const characterAssets = <Rank, String>{};

class Warrior extends StatelessWidget {
  const Warrior(this.rank, {super.key, this.cinematic = false});
  final bool cinematic;
  final Rank rank;
  @override
  Widget build(BuildContext context) {
    final asset = characterAssets[rank];
    return Semantics(
      label: 'Rank ${rank.code} • ${rank.title}',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: cinematic
              ? (MediaQuery.sizeOf(context).height * .46).clamp(218.0, 440.0)
              : 218,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(rank),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 1650),
            tween: Tween(begin: 0, end: 1),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => CustomPaint(
              painter: _Portrait(rank.index, t, asset == null),
              child: child,
            ),
            child: asset == null
                ? null
                : Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
          ),
        ),
      ),
    );
  }
}

class _Portrait extends CustomPainter {
  _Portrait(this.r, this.t, this.drawHero);
  final int r;
  final double t;
  final bool drawHero;
  @override
  void paint(Canvas c, Size size) {
    final ink = r >= 5 ? violet : ice;
    final box = Offset.zero & size;
    c.drawRect(
      box,
      Paint()
        ..shader = RadialGradient(
          radius: .74,
          colors: [
            r == 0
                ? const Color(0xff31446d)
                : ink.withValues(alpha: .28 + .06 * r),
            const Color(0xff080e23),
          ],
        ).createShader(box),
    );
    c.translate(size.width / 2, 0);
    c.scale(size.height / 218);
    final p = Paint();
    void poly(Color color, List<double> xy) {
      final path = Path()..moveTo(xy[0], xy[1]);
      for (int i = 2; i < xy.length; i += 2) {
        path.lineTo(xy[i], xy[i + 1]);
      }
      c.drawPath(path..close(), p..color = color);
    }

    const steel = Color(0xff263658),
        black = Color(0xff090d21),
        edge = Color(0xff697eb4);
    for (int side in [-1, 1]) {
      c.save();
      c.scale(side.toDouble(), 1);
      for (int i = 0; i < 12; i++) {
        final x = 70.0 + i * 22;
        final y = 107.0 + (i * 47) % 80;
        poly(const Color(0x99131d3c), [
          x,
          220,
          x,
          y,
          x + 12,
          y - 19,
          x + 19,
          220,
        ]);
      }
      if (r >= 4) {
        for (int i = r == 6 ? 9 : 0; i >= 0; i--) {
          c.save();
          c.translate(91 + i * 29.0, 105 + sin(i) * 22);
          c.scale(i == 0 ? 1 : .75);
          poly(black, [
            -34,
            140,
            -24,
            49,
            -9,
            35,
            -12,
            0,
            0,
            16,
            13,
            -8,
            10,
            36,
            31,
            48,
            45,
            150,
          ]);
          poly(violet, [-9, 22, -2, 26, -3, 28, -8, 26]);
          poly(violet, [9, 22, 2, 26, 3, 28, 8, 26]);
          c.restore();
        }
      }
      c.restore();
    }
    c.save();
    c.translate(0, 102);
    c.rotate((1 - t) * 1.5);
    for (int i = 0; i < 60; i++) {
      c.drawLine(
        const Offset(0, -87),
        Offset(0, i % 5 == 0 ? -96 : -90),
        Paint()
          ..color = ink.withValues(alpha: .63)
          ..strokeWidth = 1.4,
      );
      c.rotate(pi / 30);
    }
    c.drawCircle(
      Offset.zero,
      83,
      Paint()
        ..color = ink.withValues(alpha: .4)
        ..style = PaintingStyle.stroke,
    );
    c.restore();
    for (int i = 0; i < r * 13; i++) {
      final x = (i * 89 % 420) - 210.0;
      final y = (i * 41 % 220) - t * 47 + 35;
      poly(ink.withValues(alpha: .6), [
        x,
        y,
        x + 2,
        y + 5,
        x - 7,
        y + 12 + r * 2,
      ]);
    }
    if (!drawHero) return;
    c.translate(0, (1 - t) * 12);
    final w = 78.0 + min(r, 3) * 10;
    poly(black, [
      -w,
      230,
      12 - w,
      168,
      -27,
      144,
      -21,
      110,
      22,
      110,
      28,
      144,
      w - 12,
      168,
      w,
      230,
    ]);
    poly(const Color(0xffa85954), [
      -18,
      112,
      19,
      112,
      17,
      158,
      -6,
      177,
      -19,
      146,
    ]);
    poly(const Color(0xffffbb91), [
      -33,
      72,
      29,
      60,
      34,
      102,
      24,
      127,
      6,
      141,
      -19,
      128,
      -32,
      106,
    ]);
    poly(const Color(0xffd87a64), [
      -33,
      72,
      -9,
      81,
      -13,
      110,
      6,
      141,
      -19,
      128,
      -32,
      106,
    ]);
    for (int side in [-1, 1]) {
      c.save();
      c.scale(side.toDouble(), 1);
      poly(black, [5, 102, 27, 94, 18, 104, 9, 105]);
      poly(r == 0 ? Colors.white : ink, [8, 103, 22, 99, 16, 104]);
      poly(steel, [0, 206, 26, 140, w - 12, 168, w, 220, 0, 220]);
      poly(black, [0, 206, 39, 157, 28, 195, 64, 220, 0, 220]);
      if (r >= 3) {
        poly(edge, [32, 173, w + 8, 141, w - 5, 194, 69, 213]);
        poly(black, [32, 175, w + 3, 147, w - 9, 187, 69, 213]);
        poly(ink, [52, 177, w - 7, 158, 78, 176]);
      }
      if (r >= 4) poly(ink, [24, 68, 49, 12, 43, 55, 29, 80]);
      c.restore();
    }
    poly(black, [
      -29,
      117,
      -47,
      91,
      -39,
      91,
      -57,
      52,
      -29,
      62,
      -35,
      31,
      -10,
      42,
      17,
      15,
      14,
      38,
      51,
      28,
      39,
      52,
      56,
      60,
      38,
      111,
      24,
      77,
      4,
      98,
      6,
      76,
      -23,
      96,
      -20,
      81,
    ]);
    poly(edge, [-42, 62, -22, 66, 8, 43, -15, 70]);
    poly(steel, [-16, 81, 20, 46, 41, 40, 20, 58]);
    poly(black, [-5, 119, 9, 120, 2, 122]);
    poly(r >= 5 ? violet : const Color(0xff376fea), [
      -39,
      126,
      4,
      153,
      42,
      132,
      30,
      165,
      -4,
      185,
      -35,
      161,
    ]);
    poly(steel, [-37, 141, 6, 166, 35, 147, 2, 175]);
    poly(ice, [-6, 183, 0, 175, 6, 183, 0, 195]);
  }

  @override
  bool shouldRepaint(_Portrait old) =>
      r != old.r || t != old.t || drawHero != old.drawHero;
}
