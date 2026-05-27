import 'package:flutter/material.dart';
import '../state/game_notifier.dart';
import 'meme_element_widget.dart';
import '../../../../core/theme.dart';
import '../../../../core/haptics.dart';

// Синьорский хелпер-маппер категорий (группирует 200+ элементов на лету без изменения модели)
String getElementCategory(String id) {
  if (const ['beer', 'cat', 'sofa', 'crypto', 'work', 'internet', 'human', 'food', 'money', 'toxic'].contains(id)) {
    return 'Базовые';
  }
  if (const ['popcat', 'gigachad', 'sigma', 'zoomer', 'boomer', 'cats_meme', 'grumpy_cat', 'pivo_zavr', 'chad_sigma', 'sad_cat', 'troll', 'cringe', 'shitpost', 'stiker', 'repost', 'hype', 'boycott', 'tiktok', 'youtube', 'vlog', 'streamer'].contains(id)) {
    return 'Мемы';
  }
  if (const ['office', 'remote_job', 'freelance', 'salary', 'avans', 'taxes', 'worker', 'lunch_break', 'boss', 'overtime', 'net_salary', 'credit_pay', 'office_cat', 'meeting', 'deadline', 'task', 'resume', 'interview', 'hr', 'dismissal', 'strike', 'it_specialist', 'bug', 'release', 'coffee_machine', 'outsourcing', 'startup', 'investments', 'office_kitchen'].contains(id)) {
    return 'Работа';
  }
  if (const ['blockchain', 'miner', 'hamster', 'trader', 'pizza_day', 'bitcoin', 'investor', 'whale', 'bankruptcy', 'factory', 'scam', 'altcoin', 'nft', 'poverty', 'smart_contract', 'wallet', 'airdrop', 'gas', 'pump', 'dump', 'fomo', 'liquidation', 'shill', 'stablecoin', 'defi', 'exchange', 'p2p', 'sec', 'fiat', 'telegram_stars'].contains(id)) {
    return 'Крипта';
  }
  if (const ['dota', 'cs', 'anime', 'toxic_teammate', 'low_priority', 'mmr', 'cosplay', 'steam', 'epic_games', 'esports', 'noob', 'cheater', 'speedrun', 'retro_game', 'mods', 'game_dev', 'console', 'gaming_chair', 'lootbox', 'pay_to_win'].contains(id)) {
    return 'Игры';
  }
  return 'Постирония';
}

class InventoryArea extends StatefulWidget {
  final GameNotifier notifier;
  const InventoryArea({super.key, required this.notifier});

  @override
  State<InventoryArea> createState() => _InventoryAreaState();
}

class _InventoryAreaState extends State<InventoryArea> {
  String _selectedCategory = 'Все';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Все',
    'Базовые',
    'Мемы',
    'Работа',
    'Крипта',
    'Игры',
    'Постирония',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = widget.notifier.unlockedElements;

    // Фильтруем открытые элементы на основе поиска и выбранной категории
    final filteredElements = unlocked.where((model) {
      final matchesCategory = _selectedCategory == 'Все' || getElementCategory(model.id) == _selectedCategory;
      final matchesSearch = model.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          model.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (details) => details.data.origin != null,
      onAcceptWithDetails: (details) {
        if (details.data.origin != null) {
          widget.notifier.removeElement(details.data.origin!);
          HapticsHelper.triggerLight();
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isTrashHovered = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isTrashHovered ? Colors.red.withValues(alpha: 0.05) : AppTheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border.all(
              color: isTrashHovered ? Colors.redAccent.withValues(alpha: 0.5) : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 12,
                offset: Offset(0, -3),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Шапка
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.accentNeon,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isTrashHovered ? 'УДАЛИТЬ ЭЛЕМЕНТ 🗑️' : 'ИНВЕНТАРЬ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                color: isTrashHovered ? Colors.redAccent : Colors.white.withValues(alpha: 0.8),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Открыто: ${unlocked.length} / ${allElements.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.white10),

              // Поисковая строка в OLED-стиле с неоновым фокусом
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: 'Поиск открытых мемов...',
                    hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
                    prefixIcon: const Icon(Icons.search_rounded, color: Colors.white38, size: 18),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.black26,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.accentNeon, width: 1.5),
                    ),
                  ),
                ),
              ),

              // Горизонтальный скролл фильтров по Категориям
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = cat;
                        });
                        HapticsHelper.triggerLight();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? AppTheme.accentNeon.withValues(alpha: 0.15) 
                              : Colors.black12,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppTheme.accentNeon : Colors.white10,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            cat.toUpperCase(),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white54,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Сетка отфильтрованных элементов
              Expanded(
                child: filteredElements.isEmpty
                    ? Center(
                        child: Text(
                          _searchQuery.isNotEmpty
                              ? 'Ничего не найдено 😢'
                              : 'В этой категории пусто 📭',
                          style: const TextStyle(color: Colors.white24, fontSize: 13),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        physics: const BouncingScrollPhysics(),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.start,
                          children: filteredElements.map((model) {
                            return GestureDetector(
                              onTap: () {
                                widget.notifier.spawnAtCenter(model);
                              },
                              child: Draggable<DragPayload>(
                                data: DragPayload(model: model),
                                onDragStarted: () {
                                  HapticsHelper.triggerLight();
                                },
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: Opacity(
                                    opacity: 0.85,
                                    child: MemeElementWidget(model: model, isLarge: true),
                                  ),
                                ),
                                child: MemeElementWidget(model: model),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}