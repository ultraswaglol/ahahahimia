import 'package:flutter/material.dart';
import '../../domain/models/element_model.dart';
import '../../../../core/theme.dart';

class DiscoveryDialog extends StatelessWidget {
  final ElementModel model;
  final VoidCallback onClose;

  const DiscoveryDialog({
    super.key,
    required this.model,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: model.color, width: 2),
          boxShadow: [
            BoxShadow(
              color: model.color.withValues(alpha: 0.3), // Исправлено на withValues
              blurRadius: 24,
              spreadRadius: 2,
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🔥 ОТКРЫТИЕ ПОСТИРОНИИ 🔥',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900, // Исправлено
                color: AppTheme.accentNeon,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              model.emoji,
              style: const TextStyle(fontSize: 72),
            ),
            const SizedBox(height: 12),
            Text(
              model.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              model.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onClose,
              style: ElevatedButton.styleFrom(
                backgroundColor: model.color,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
              ),
              child: const Text(
                'АХАХА, ПОНЯЛ',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1), // Исправлено на FontWeight.w900
              ),
            ),
          ],
        ),
      ),
    );
  }
}