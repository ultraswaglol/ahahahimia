import 'package:flutter/material.dart';
import '../../domain/models/element_model.dart';
import '../../../../core/theme.dart';

class MemeElementWidget extends StatelessWidget {
  final ElementModel model;
  final bool isLarge;

  const MemeElementWidget({
    super.key,
    required this.model,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final double size = isLarge ? 84 : 72;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: model.color.withValues(alpha: 0.8), // Исправлено
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: model.color.withValues(alpha: 0.25), // Исправлено
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            model.emoji,
            style: TextStyle(fontSize: isLarge ? 28 : 24),
          ),
          const SizedBox(height: 4),
          Text(
            model.name,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}