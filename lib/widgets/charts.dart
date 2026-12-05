import 'dart:math';

import 'package:flutter/material.dart';

/// Línea en vivo de la intensidad del movimiento.
class LiveChart extends StatelessWidget {
  const LiveChart({super.key, required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Gráfica de intensidad en tiempo real',
      child: SizedBox(
        height: 90,
        width: double.infinity,
        child: CustomPaint(
          painter: _LinePainter(
              List.of(values), Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(0, size.height - 1), Offset(size.width, size.height - 1), base);
    if (values.length < 2) return;
    final top = max(6.0, values.reduce(max));
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / 59;
      final y = size.height - 2 - (values[i] / top) * (size.height - 4);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}

/// Barras de pasos de los últimos 7 días.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.stepsByDay});

  /// 7 valores; el último es hoy.
  final List<int> stepsByDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const names = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final today = DateTime.now();
    final top = max(1, stepsByDay.reduce(max));
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(stepsByDay[i] == 0 ? '' : '${stepsByDay[i]}',
                        style: theme.textTheme.labelSmall),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 4 + 90 * stepsByDay[i] / top,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: i == 6
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(names[
                      DateTime(today.year, today.month, today.day - 6 + i)
                              .weekday -
                          1]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
