import 'package:flutter/material.dart';
import '../state/game_notifier.dart';
import '../widgets/canvas_area.dart';
import '../widgets/inventory_area.dart';
import '../widgets/discovery_dialog.dart';
import '../widgets/recipe_book_sheet.dart'; // ИСПРАВЛЕНО (Добавлен импорт шторки рецептов)
import '../../../../core/theme.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameNotifier _gameNotifier = GameNotifier();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _gameNotifier,
          builder: (context, child) {
            return Stack(
              children: [
                Column(
                  children: [
                    // Заголовок игры
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'АХАХАХИМИЯ 🧪',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              // Новая кнопка Книги Рецептов
                              IconButton(
                                onPressed: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => RecipeBookSheet(notifier: _gameNotifier),
                                  );
                                },
                                icon: const Icon(Icons.menu_book_rounded, color: AppTheme.accentNeon),
                                tooltip: 'Книга рецептов',
                              ),
                              IconButton(
                                onPressed: _gameNotifier.clearCanvas,
                                icon: const Icon(Icons.refresh_rounded, color: AppTheme.accentNeon),
                                tooltip: 'Очистить рабочий стол',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Colors.white10),

                    // Рабочий стол (55% свободного пространства экрана)
                    Expanded(
                      flex: 55,
                      child: CanvasArea(notifier: _gameNotifier),
                    ),

                    // Инвентарь (45% пространства экрана)
                    Expanded(
                      flex: 45,
                      child: InventoryArea(notifier: _gameNotifier),
                    ),
                  ],
                ),

                // Оверлей для отображения разблокированных мемов
                if (_gameNotifier.justDiscovered != null)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black87,
                      child: Center(
                        child: DiscoveryDialog(
                          model: _gameNotifier.justDiscovered!,
                          onClose: _gameNotifier.clearJustDiscovered,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}