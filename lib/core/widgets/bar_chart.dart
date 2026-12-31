import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Satu batang pada [BarChart]: label sumbu (mis. inisial hari), nilai, dan
/// flag `highlight` untuk batang "hari ini" (warna honey).
class BarDatum {
  const BarDatum({
    required this.label,
    required this.value,
    this.semanticLabel,
    this.highlight = false,
  });

  final String label;
  final int value;
  final String? semanticLabel;
  final bool highlight;
}

/// Bar chart untuk XP net per hari. Batangnya tumbuh dari alas, dan nilai yang
/// berubah tumbuh atau menyusut dari tinggi sebelumnya.
///
/// Batang positif digambar dari alas ke atas; nilai 0 dan negatif diwakili
/// "stub" setinggi 6px berwarna `surfaceAlt` (batang negatif akan menyesatkan
/// tinggi, tidak dibalik arah). Label sumbu adaptif untuk banyak batang.
class BarChart extends StatefulWidget {
  const BarChart({
    super.key,
    required this.data,
    this.plotHeight = 88,
    this.barGap = 10,
  });

  final List<BarDatum> data;
  final double plotHeight;
  final double barGap;

  /// Gap tetap [preferredGap] untuk chart renggang (≤ 10 batang, board 7 =
  /// 10 dp). Chart padat (Bulan 30) menyusutkan gap supaya batang tidak jadi
  /// garis rambut; gap tidak turun di bawah 2 dp agar batang & celah terpisah.
  static double resolveBarGap(double width, int count, double preferredGap) {
    if (count <= 10) return preferredGap;
    final scaled = width / (count * 3.2);
    return math.max(2.0, math.min(preferredGap, scaled));
  }

  /// Geometri batang untuk lebar tertentu. Dipakai painter DAN test.
  @visibleForTesting
  static List<Rect> barRects(
    double width,
    List<BarDatum> data, {
    double barGap = 10,
    double plotHeight = 88,
  }) {
    final n = data.length;
    if (n == 0) return const [];
    final gap = resolveBarGap(width, n, barGap);
    final slotWidth = (width - gap * (n - 1)) / n;
    var maxValue = 1;
    for (final d in data) {
      maxValue = math.max(maxValue, d.value.abs());
    }
    return List<Rect>.generate(n, (i) {
      final d = data[i];
      final left = i * (slotWidth + gap);
      final height = d.value > 0
          ? math.max(6.0, plotHeight * d.value / maxValue)
          : 6.0;
      final top = plotHeight - height;
      return Rect.fromLTWH(left, top, slotWidth, height);
    });
  }

  // Label adaptif (keputusan PM): tampilkan semua bila tiap slot ≥ 12dp (1–2
  // karakter muat); bila lebih sempit, tampilkan setiap ((n + 6) ~/ 7)-th supaya
  // 30 batang (bulan) tidak menumpuk. Slot yang disembunyikan dirender tanpa `Text`.
  static List<String> _labels(int n, List<BarDatum> data, double slotWidth) {
    if (slotWidth >= 12) {
      return [for (final d in data) d.label];
    }
    final step = (n + 6) ~/ 7;
    return [for (var i = 0; i < n; i++) (i % step == 0) ? data[i].label : ''];
  }

  @override
  State<BarChart> createState() => _BarChartState();
}

class _BarChartState extends State<BarChart>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.fill,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.easeStandard,
  );

  /// Heights to grow from, and to. The bars are drawn somewhere in between.
  List<double> _from = const [];
  List<double> _to = const [];

  List<double> _heights() => [
    for (final rect in BarChart.barRects(
      100,
      widget.data,
      plotHeight: widget.plotHeight,
    ))
      rect.height,
  ];

  void _grow(List<double> from) {
    _from = from;
    _to = _heights();
    if (context.reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_to.isEmpty) _grow(List.filled(widget.data.length, 0));
  }

  @override
  void didUpdateWidget(BarChart old) {
    super.didUpdateWidget(old);
    final next = _heights();
    if (listEquals(next, _to)) return;
    _grow(
      next.length == _to.length
          ? [
              for (var i = 0; i < next.length; i++)
                _from[i] + (_to[i] - _from[i]) * _curve.value,
            ]
          : List.filled(next.length, 0),
    );
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BarChart(:data, :barGap, :plotHeight) = widget;
    if (data.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final theme = Theme.of(context);
    final n = data.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gap = BarChart.resolveBarGap(width, n, barGap);
        final rects = BarChart.barRects(
          width,
          data,
          barGap: barGap,
          plotHeight: plotHeight,
        );
        final slotWidth = (width - gap * (n - 1)) / n;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final labels = BarChart._labels(n, data, slotWidth / scale);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: plotHeight,
              child: CustomPaint(
                painter: _BarPainter(
                  _curve,
                  from: _from,
                  rects: rects,
                  data: data,
                  colors: colors,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final datum in data)
                      Expanded(
                        child: Semantics(
                          container: true,
                          label:
                              datum.semanticLabel ??
                              '${datum.label}: ${datum.value} XP',
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    SizedBox(
                      width: slotWidth,
                      child: labels[i].isEmpty
                          ? const SizedBox.shrink()
                          : OverflowBox(
                              minWidth: 0,
                              maxWidth: 64,
                              fit: OverflowBoxFit.deferToChild,
                              child: Text(
                                labels[i],
                                maxLines: 1,
                                softWrap: false,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.inkMuted,
                                ),
                              ),
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(
    this.growth, {
    required this.from,
    required this.rects,
    required this.data,
    required this.colors,
  }) : super(repaint: growth);

  final Animation<double> growth;
  final List<double> from;
  final List<Rect> rects;
  final List<BarDatum> data;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    for (var i = 0; i < rects.length; i++) {
      final full = rects[i];
      final height = from[i] + (full.height - from[i]) * growth.value;
      final rect = Rect.fromLTRB(
        full.left,
        full.bottom - height,
        full.right,
        full.bottom,
      );
      final d = data[i];
      final isStub = d.value <= 0;
      paint.color = isStub
          ? colors.surfaceAlt
          : (d.highlight ? colors.honey : colors.primaryContainer);
      final radius = math.min(7.0, math.min(rect.width / 2, rect.height / 2));
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      oldDelegate.data != data ||
      oldDelegate.from != from ||
      oldDelegate.colors != colors ||
      !listEquals(oldDelegate.rects, rects);
}
