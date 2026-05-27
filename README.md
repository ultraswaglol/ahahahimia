Техническая спецификация проекта: «Ахахахимия» (Ahahahimia)

1. Общие сведения о проекте
Платформа: Android (минимальный SDK 21), iOS.

Технологический стек: Flutter (Dart 3.x), SharedPreferences, Yandex Mobile Ads SDK v8.x.

Жанр: Казуальная головоломка, симулятор алхимии.

Архитектурный паттерн: Feature-First (разделение на domain, presentation и state-менеджмент внутри фичи).

Управление состоянием: Native ChangeNotifier в связке с ListenableBuilder (без использования сторонних тяжелых стейт-менеджеров).

2. Структура директорий проекта (Directory Tree)
```code
lib/
│
├── core/
│   ├── theme.dart          # Спецификация OLED-темы и цветовой палитры
│   ├── haptics.dart        # Мост для управления тактильным виброоткликом (HapticFeedback)
│   └── ads_service.dart    # Интеграционный слой для Yandex Mobile Ads SDK v8.x
│
├── features/game/
│   ├── domain/
│   │   └── models/
│   │       ├── element_model.dart  # Сущность игрового элемента (мема)
│   │       └── placed_element.dart # Сущность активного элемента на рабочем столе
│   │
│   └── presentation/
│       ├── state/
│       │   └── game_notifier.dart  # Слой бизнес-логики, сериализации и координации
│       │
│       ├── widgets/
│       │   ├── canvas_area.dart         # Интерактивный рабочий стол (координатная сетка)
│       │   ├── inventory_area.dart      # Инвентарь с поисковым баром и фильтрацией
│       │   ├── meme_element_widget.dart # Карточка отображения элемента (неоновый шейдинг)
│       │   ├── discovery_dialog.dart    # Модальное окно разблокировки нового элемента
│       │   └── recipe_book_sheet.dart   # Шторка книги рецептов и подсказок
│       │
│       └── screens/
│           └── game_screen.dart         # Главный экран сборки интерфейса
│
└── main.dart # Инициализация сервисов и запуск приложения
```
3. Спецификация моделей данных (Domain Layer)

3.1. ElementModel (Базовая сущность)
Хранит неизменяемые метаданные конкретного открываемого элемента.

```code
class ElementModel {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final Color color; // Используется для динамической генерации неонового свечения в UI

  const ElementModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.color,
  });
}
```
3.2. PlacedElement (Динамическая сущность холста)
Хранит информацию об элементе, размещенном на рабочей плоскости. Содержит уникальный UUID для разграничения одинаковых элементов на холсте.

```code
class PlacedElement {
  final String id; // Генерируется на основе временной метки (timestamp_id)
  final ElementModel model;
  Offset position; // Текущие координаты левого верхнего угла на холсте

  PlacedElement({
    required this.id,
    required this.model,
    required this.position,
  });
}
```
4. Логика ядра и алгоритмы (Business Logic & State)
Класс GameNotifier наследует ChangeNotifier и выполняет функции центрального контроллера.

4.1. Алгоритм слияния по расстоянию (Distance-based Merging)
Вместо вложенных DragTarget вычисление слияния происходит математически при отпускании элемента. Алгоритм рассчитывает евклидово расстояние между геометрическими центрами объектов. Если расстояниеменьше константы mergeRadius (85.0 логических пикселей), инициируется процесс проверки рецепта.

```code
void dropElement(DragPayload payload, Offset dropPosition) {
  const double mergeRadius = 85.0;
  PlacedElement? targetToMerge;
  double closestDistance = double.infinity;

  final Offset centerDropped = dropPosition + const Offset(42, 42);

  for (var element in _canvasElements) {
    if (payload.origin?.id == element.id) continue;

    final Offset centerTarget = element.position + const Offset(42, 42);
    final double distance = (centerDropped - centerTarget).distance;

    if (distance < mergeRadius && distance < closestDistance) {
      closestDistance = distance;
      targetToMerge = element;
    }
  }

  if (targetToMerge != null) {
    craftElements(active: payload, target: targetToMerge);
  } else {
    if (payload.origin != null) {
      moveElement(payload.origin!, dropPosition);
    } else {
      spawnElement(payload.model, dropPosition);
    }
  }
}
```
4.2. Алгоритм координатного ограничителя (Coordinate Clamping)
Предотвращает выход элементов за видимые границы холста. Границы вычисляются динамически на основе текущего размера _canvasSize, передаваемого из слоя представления.

```code
Offset _clampPosition(Offset position) {
  final double maxX = _canvasSize.width - 94; // Ширина карточки (84) + отступ (10)
  final double maxY = _canvasSize.height - 94; // Высота карточки (84) + отступ (10)

  final double clampedX = position.dx.clamp(10.0, maxX > 10 ? maxX : 10.0);
  final double clampedY = position.dy.clamp(10.0, maxY > 10 ? maxY : 10.0);
  
  return Offset(clampedX, clampedY);
}
```
4.3. Алгоритм автослияния при тапе (Tap-to-Merge & Chaining)
Позволяет игроку совершать цепочки крафтов без перетаскивания.

Если на столе выделен элемент A, тап по элементу B в инвентаре автоматически вызывает их слияние. При успешном крафте полученный элемент C автоматически становится выделенным, позволяя мгновенно продолжить цепочку.

5. Персистентность (Persistence & Serialization)
Сохранение прогресса реализовано локально без использования внешних баз данных с помощью JSON-сериализации в SharedPreferences [1, 2].

Спецификаторы сохранения и загрузки:
Инвентарь: Записывается как плоский строковый массив уникальных ID открытых элементов (setStringList) [2].

Холст: Записывается как сериализованная JSON-строка (jsonEncode), хранящая массив объектов со свойствами id, elementId, dx и dy [2].

6. Компоненты интерфейса (Presentation Layer)

6.1. CanvasArea (Рабочий стол)
Контейнер, оборачивающий интерактивную область в LayoutBuilder. Передает фактические ограничения ширины и высоты в GameNotifier с помощью WidgetsBinding.instance.addPostFrameCallback для избежания конфликтов фазы отрисовки кадра [2].

clipBehavior для Stack выставлен в Clip.hardEdge для предотвращения утечки отрисовки элементов поверх шторки инвентаря [3].

6.2. InventoryArea (Инвентарь с поиском и фильтрацией)
Выполнен в виде StatefulWidget. Фильтрация списка происходит во время вызова метода build на основе локального состояния поиска (_searchQuery) и выбранного тега категории (_selectedCategory).

Для предотвращения переполнения по горизонтали (Overflow) в узких вьюпортах, левая часть заголовка обернута в Expanded со свойством TextOverflow.ellipsis [3].

6.3. RecipeBookSheet (Книга рецептов и подсказок)
Динамический список, разделенный на две вкладки с помощью TabBarView:

Открытые: Отображает формулы рецептов, результат которых уже присутствует в _unlockedElementIds.

Подсказки: Сканирует базу рецептов. Если оба ингредиента открыты в инвентаре, но результат еще заблокирован, отображает формулу с маскированным результатом (❓ ???), стимулируя игрока к экспериментам.

7. Монетизация (Yandex Mobile Ads v8.x Integration)
Интеграция рекламных блоков адаптирована под актуальные требования спецификации SDK v8.x [1].

Особенности интеграции:
Класс AdsService использует асинхронный метод YandexAds.initialize() на старте приложения [2].

Вызовы loadAd возвращают Future<Ad> напрямую без использования устаревших листенеров загрузки [1].

Временной лимит показов (Ad Show Cooldown): Для предотвращения избыточных показов на ранней стадии игры внедрен кулдаун _lastAdShownTime. Показ межстраничного баннера блокируется, если с момента последнего успешного отображения прошло менее 1 минуты 40 секунд [2].
