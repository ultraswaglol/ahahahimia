import 'package:flutter/material.dart';
import '../state/game_notifier.dart';
import 'meme_element_widget.dart';

class CanvasArea extends StatefulWidget {
  final GameNotifier notifier;
  const CanvasArea({super.key, required this.notifier});

  @override
  State<CanvasArea> createState() => _CanvasAreaState();
}

class _CanvasAreaState extends State<CanvasArea> {
  final GlobalKey _canvasKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final selectedId = widget.notifier.selectedElement?.id;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Безопасно передаем реальные размеры холста в состояние в конце кадра [2]
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.notifier.updateCanvasSize(Size(constraints.maxWidth, constraints.maxHeight));
        });

        return GestureDetector(
          onTap: () {
            widget.notifier.deselectAll();
          },
          child: DragTarget<DragPayload>(
            key: _canvasKey,
            onWillAcceptWithDetails: (details) => true,
            onAcceptWithDetails: (details) {
              final RenderBox? renderBox = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
              if (renderBox == null) return;

              final Offset localOffset = renderBox.globalToLocal(details.offset);
              final Offset adjustedOffset = localOffset - const Offset(42, 42);

              widget.notifier.dropElement(details.data, adjustedOffset);
            },
            builder: (context, candidateData, rejectedData) {
              return Stack(
                clipBehavior: Clip.hardEdge, // ИСПРАВЛЕНО (Никаких заступов за пределы холста!) [3]
                children: [
                  // Сетка
                  Positioned.fill(
                    child: CustomPaint(painter: GridPainter()),
                  ),

                  // Элементы на холсте
                  ...widget.notifier.canvasElements.map((placed) {
                    final isSelected = selectedId == placed.id;

                    return Positioned(
                      left: placed.position.dx,
                      top: placed.position.dy,
                      child: GestureDetector(
                        onTap: () {
                          widget.notifier.selectElement(placed);
                        },
                        child: Draggable<DragPayload>(
                          data: DragPayload(model: placed.model, origin: placed),
                          feedback: Material(
                            color: Colors.transparent,
                            child: Opacity(
                              opacity: 0.85,
                              child: MemeElementWidget(model: placed.model, isLarge: true),
                            ),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.15,
                            child: MemeElementWidget(model: placed.model, isLarge: true),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeInOut,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: placed.model.color.withValues(alpha: 0.8),
                                        blurRadius: 18,
                                        spreadRadius: 4,
                                      )
                                    ]
                                  : [],
                            ),
                            child: MemeElementWidget(model: placed.model, isLarge: true),
                          ),
                        ),
                      ),
                    );
                  }),

                  if (widget.notifier.canvasElements.isEmpty)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.science_outlined, size: 48, color: Colors.white24),
                          const SizedBox(height: 12),
                          Text(
                            'Тапай по мемам в инвентаре\nили перетаскивай их сюда',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.25),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.015)
      ..strokeWidth = 1;

    const double step = 28;
    for (double i = 0; i < size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}