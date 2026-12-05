import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color; // fondo de color con texto blanco

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = color == null ? null : Colors.white;
    return Card(
      color: color,
      child: Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: fg ?? theme.colorScheme.primary),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()])),
              ),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuadrícula que se adapta al ancho disponible.
class MetricGrid extends StatelessWidget {
  const MetricGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // La altura crece si el usuario usa letra grande.
    final height = MediaQuery.textScalerOf(context).scale(116);
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisExtent: height,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      children: children,
    );
  }
}
