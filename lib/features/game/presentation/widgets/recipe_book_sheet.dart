import 'package:flutter/material.dart';
import '../state/game_notifier.dart';
import '../../../../core/theme.dart';

class RecipeBookSheet extends StatelessWidget {
  final GameNotifier notifier;
  const RecipeBookSheet({super.key, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final bookItems = notifier.recipeBook;
    
    final unlockedRecipes = bookItems.where((item) => item.result != null).toList();
    final hintRecipes = bookItems.where((item) => item.result == null).toList();

    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          border: Border(
            top: BorderSide(color: AppTheme.borderNeon, width: 1.5),
          ),
        ),
        child: Column(
          children: [
            // Заголовок и кнопка закрытия
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '📔 КНИГА РЕЦЕПТОВ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white60),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.white10),

            // Вкладки
            TabBar(
              labelColor: AppTheme.accentNeon,
              unselectedLabelColor: Colors.white38,
              indicatorColor: AppTheme.accentNeon,
              dividerColor: Colors.white10,
              labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
              tabs: [
                Tab(text: 'ОТКРЫТЫЕ (${unlockedRecipes.length})'),
                Tab(text: 'ПОДСКАЗКИ (${hintRecipes.length})'),
              ],
            ),

            // Списки
            Expanded(
              child: TabBarView(
                children: [
                  unlockedRecipes.isEmpty
                      ? _buildEmptyState(
                          icon: Icons.science_outlined,
                          text: 'Вы еще не скрафтили\nни одного нового мема.\nТапай по карточкам!',
                        )
                      : _buildRecipeList(unlockedRecipes, isHint: false),

                  hintRecipes.isEmpty
                      ? _buildEmptyState(
                          icon: Icons.emoji_objects_outlined,
                          text: 'Новых подсказок нет.\nВы скрестили всё,\nчто было открыто в инвентаре!',
                        )
                      : _buildRecipeList(hintRecipes, isHint: true),
                ],
              ),
            ),

            const Divider(height: 1, color: Colors.white10),
            
            // Кнопка глобального сброса сейва (постироничный вайб) [3]
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppTheme.surface,
                      title: const Text(
                        '⚠️ СТЕРЕТЬ ВСЁ?', 
                        style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                      ),
                      content: const Text(
                        'Вся твоя постироничная эволюция и открытые мемы будут стерты из памяти устройства! Ты точно уверен?',
                        style: TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('ОТМЕНА', style: TextStyle(color: Colors.white54)),
                        ),
                        TextButton(
                          onPressed: () async {
                            Navigator.pop(context); // Закрываем предупреждение
                            Navigator.pop(context); // Закрываем Книгу рецептов
                            await notifier.resetEntireGame(); // Полный сброс
                          },
                          child: const Text('СТЕРЕТЬ', style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 18),
                label: const Text(
                  'СБРОСИТЬ ВЕСЬ ПРОГРЕСС ИГРЫ',
                  style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String text}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Colors.white24),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white30, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeList(List<RecipeBookItem> items, {required bool isHint}) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHint 
                  ? Colors.white12 
                  : item.result!.color.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              _buildElementBadge(item.ingredientA),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('+', style: TextStyle(color: Colors.white38, fontSize: 16)),
              ),
              _buildElementBadge(item.ingredientB),
              
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('=', style: TextStyle(color: Colors.white38, fontSize: 16)),
              ),

              Expanded(
                child: isHint
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: const Center(
                          child: Text(
                            '❓ ???',
                            style: TextStyle(
                              color: Colors.white24,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: item.result!.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: item.result!.color.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(item.result!.emoji, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.result!.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildElementBadge(dynamic element) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: element.color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(element.emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(
            element.name,
            style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}