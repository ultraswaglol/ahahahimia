import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/haptics.dart';
import '../../../../core/ads_service.dart';
import '../../domain/models/element_model.dart';
import '../../domain/models/placed_element.dart';

// Модель для отображения строки в книге рецептов
class RecipeBookItem {
  final ElementModel ingredientA;
  final ElementModel ingredientB;
  final ElementModel? result; // null, если результат еще не открыт (подсказка)

  RecipeBookItem({
    required this.ingredientA,
    required this.ingredientB,
    this.result,
  });
}

// === ПОЛНАЯ БАЗА ДАННЫХ ИГРЫ «АХАХАХИМИЯ» ===
final Map<String, ElementModel> allElements = {
  // --- 1. БАЗОВЫЕ ЭЛЕМЕНТЫ (10 шт.) ---
  'beer': const ElementModel(id: 'beer', name: 'Пивко', emoji: '🍺', description: 'Основа цивилизации и главный источник мудрости.', color: Colors.amber),
  'cat': const ElementModel(id: 'cat', name: 'Кот', emoji: '🐈', description: 'Шерстяной комок эгоизма и ночных тыгыдыков.', color: Colors.pinkAccent),
  'sofa': const ElementModel(id: 'sofa', name: 'Диван', emoji: '🛋️', description: 'Обитель лени, прокрастинации и диванной аналитики.', color: Colors.greenAccent),
  'crypto': const ElementModel(id: 'crypto', name: 'Крипта', emoji: '🪙', description: 'Цифровое золото или воздух. Зависит от Маска.', color: Colors.cyanAccent),
  'work': const ElementModel(id: 'work', name: 'Работа', emoji: '💼', description: 'Источник депрессии и денег на пивко.', color: Colors.deepPurpleAccent),
  'internet': const ElementModel(id: 'internet', name: 'Интернет', emoji: '🌐', description: 'Безлимитная деградация и споры в комментариях.', color: Colors.blueAccent),
  'human': const ElementModel(id: 'human', name: 'Человек', emoji: '🧍', description: 'Венец творения, состоящий из сомнений и долгов.', color: Colors.orangeAccent),
  'food': const ElementModel(id: 'food', name: 'Еда', emoji: '🍔', description: 'Топливо для прокрастинации и источник дофамина.', color: Colors.redAccent),
  'money': const ElementModel(id: 'money', name: 'Деньги', emoji: '💵', description: 'Средство обмена на еду, крипту и душевное спокойствие.', color: Colors.green),
  'toxic': const ElementModel(id: 'toxic', name: 'Токсичность', emoji: '☢️', description: 'Энергия ярости в чатах и главный катализатор мемов.', color: Colors.limeAccent),

  // --- 2. ЖИЗНЬ, БЫТ И ДЕПРЕССИЯ ---
  'burnout': const ElementModel(id: 'burnout', name: 'Выгорание', emoji: '🥵', description: 'Когда диван не радует, а будильник вызывает дрожь.', color: Colors.red),
  'friday': const ElementModel(id: 'friday', name: 'Пятница', emoji: '🥳', description: 'Священный день превращения работы в пивко.', color: Colors.yellow),
  'procrastination': const ElementModel(id: 'procrastination', name: 'Прокрастинация', emoji: '🦥', description: 'Делаешь всё что угодно, лишь бы не работать.', color: Colors.teal),
  'potato': const ElementModel(id: 'potato', name: 'Овощ', emoji: '🥔', description: 'Слияние с диваном прошло успешно. Ты картошка.', color: Colors.orange),
  'hangover': const ElementModel(id: 'hangover', name: 'Похмелье', emoji: '🤕', description: 'Физическая расплата за вчерашнюю философию.', color: Colors.blueGrey),
  'coffee': const ElementModel(id: 'coffee', name: 'Кофе', emoji: '☕', description: 'Горькая жижа, заставляющая сердце биться чаще.', color: Colors.brown),
  'energy_drink': const ElementModel(id: 'energy_drink', name: 'Энергетик', emoji: '⚡', description: 'Химический коктейль для выживания на дедлайнах.', color: Colors.purpleAccent),
  'depression': const ElementModel(id: 'depression', name: 'Депрессия', emoji: '🌧️', description: 'Экзистенциальная грусть на мягкой подушке.', color: Colors.indigo),
  'psychologist': const ElementModel(id: 'psychologist', name: 'Психолог', emoji: '🧠', description: 'Заплатил 5к, чтобы поплакать под профессиональным присмотром.', color: Colors.lightGreenAccent),
  'hypoteka': const ElementModel(id: 'hypoteka', name: 'Ипотека', emoji: '🏠', description: 'Бетонная коробка в кредит на 30 лет. Своя!', color: Colors.deepOrange),
  'credit': const ElementModel(id: 'credit', name: 'Кредит', emoji: '💳', description: 'Деньги из будущего для покупки иллюзии счастья сегодня.', color: Colors.redAccent),
  'sleeping': const ElementModel(id: 'sleeping', name: 'Сон', emoji: '😴', description: 'Бесплатная демо-версия смерти с картинками.', color: Colors.blue),
  'insomnia': const ElementModel(id: 'insomnia', name: 'Бессонница', emoji: '🦉', description: 'Идеальное время для думскроллинга и самобичевания.', color: Colors.blueGrey),
  'banya': const ElementModel(id: 'banya', name: 'Баня', emoji: '🧖', description: 'Священный ритуал очищения пивом и паром.', color: Colors.orange),
  'fastfood': const ElementModel(id: 'fastfood', name: 'Шаверма', emoji: '🌯', description: 'Еда богов и студентов. Лечит любые душевные раны.', color: Colors.amber),
  'diet': const ElementModel(id: 'diet', name: 'Диета', emoji: '🥗', description: 'Попытка обмануть организм зелеными листьями.', color: Colors.greenAccent),
  'saturday': const ElementModel(id: 'saturday', name: 'Суббота', emoji: '🥴', description: 'День, когда похмелье борется с желанием повторить.', color: Colors.yellowAccent),
  'opohmel': const ElementModel(id: 'opohmel', name: 'Опохмел', emoji: '🔄', description: 'Замкнутый круг пивного круговорота в природе.', color: Colors.amberAccent),
  'nightclub': const ElementModel(id: 'nightclub', name: 'Клуб', emoji: '🕺', description: 'Громкая музыка, плохой алкоголь и танцы зумеров.', color: Colors.purple),
  'bed': const ElementModel(id: 'bed', name: 'Кровать', emoji: '🛏️', description: 'Более продвинутая версия дивана для долгого сна.', color: Colors.lightBlue),
  'weight_gain': const ElementModel(id: 'weight_gain', name: 'Лишний вес', emoji: '🍕', description: 'Материальное свидетельство любви к шаверме и дивану.', color: Colors.deepOrangeAccent),
  'pension': const ElementModel(id: 'pension', name: 'Пенсия', emoji: '👵', description: 'Государственная награда за выживание на работе.', color: Colors.grey),
  'gym': const ElementModel(id: 'gym', name: 'Качалка', emoji: '🏋️', description: 'Храм железа, пота и разговоров у зеркала.', color: Colors.blueGrey),
  'poisoning': const ElementModel(id: 'poisoning', name: 'Отравление', emoji: '🤮', description: 'Когда шаверма за 150 рублей оказалась подозрительной.', color: Colors.lightGreen),
  'wealth': const ElementModel(id: 'wealth', name: 'Богатство', emoji: '💎', description: 'Когда можешь не смотреть на цены в супермаркете.', color: Colors.yellowAccent),
  'booze': const ElementModel(id: 'booze', name: 'Алко-пати', emoji: '🍻', description: 'Группа людей пытается забыть рабочую неделю.', color: Colors.amber),
  'kebab': const ElementModel(id: 'kebab', name: 'Закусочка', emoji: '🍟', description: 'Жирные углеводы для идеального баланса пивка.', color: Colors.amber),
  'spend': const ElementModel(id: 'spend', name: 'Траты', emoji: '📉', description: 'Быстрый способ превратить зарплату в пыль.', color: Colors.redAccent),
  'radiation': const ElementModel(id: 'radiation', name: 'Радиация', emoji: '☣️', description: 'Концентрированная токсичность в физическом мире.', color: Colors.greenAccent),

  // --- 3. ИНТЕРНЕТ И МЕМЫ ---
  'shitpost': const ElementModel(id: 'shitpost', name: 'Шитпост', emoji: '💩', description: 'Шедевр постироничного бреда в ленте новостей.', color: Colors.brown),
  'troll': const ElementModel(id: 'troll', name: 'Тролль', emoji: '👹', description: 'Питается чужой яростью в комментариях.', color: Colors.greenAccent),
  'cringe': const ElementModel(id: 'cringe', name: 'Кринж', emoji: '😬', description: 'Испанский стыд за чужие действия в сети.', color: Colors.deepPurpleAccent),
  'popcat': const ElementModel(id: 'popcat', name: 'Попкэт', emoji: '🙀', description: 'Рот открывается, просмотры растут. Легенда.', color: Colors.orangeAccent),
  'sad_cat': const ElementModel(id: 'sad_cat', name: 'Грустный кот', emoji: '😿', description: 'Кот, познавший жестокость будильников.', color: Colors.purple),
  'gigachad': const ElementModel(id: 'gigachad', name: 'Гигачад', emoji: '🗿', description: 'Идеал мужчины. Твое мнение его не волнует.', color: Colors.blueGrey),
  'sigma': const ElementModel(id: 'sigma', name: 'Сигма', emoji: '🤫', description: 'Делает вид, что ему все равно под фонк.', color: Colors.lightBlueAccent),
  'zoomer': const ElementModel(id: 'zoomer', name: 'Зумер', emoji: '🥦', description: 'Прическа-шторы, оверсайз и вечный сленг.', color: Colors.limeAccent),
  'boomer': const ElementModel(id: 'boomer', name: 'Бумер', emoji: '👴', description: '«А вот в наше время крипты не было!»', color: Colors.teal),
  'dofamin': const ElementModel(id: 'dofamin', name: 'Дофамин', emoji: '🧪', description: 'Гормон радости от лайков и фастфуда.', color: Colors.pink),
  'tiktok': const ElementModel(id: 'tiktok', name: 'Тикток', emoji: '📱', description: 'Черная дыра для твоего свободного времени.', color: Colors.pinkAccent),
  'reddit': const ElementModel(id: 'reddit', name: 'Реддит', emoji: '🤖', description: 'Сборник диванных экспертов со всего мира.', color: Colors.orangeAccent),
  'telegram': const ElementModel(id: 'telegram', name: 'Телеграм', emoji: '✈️', description: 'Оплот свободы, каналов о крипте и стикеров.', color: Colors.blueAccent),
  'vk': const ElementModel(id: 'vk', name: 'ВК', emoji: '🔵', description: 'Соцсеть, где сидит твоя мама и бумеры.', color: Colors.blue),
  'pivo_zavr': const ElementModel(id: 'pivo_zavr', name: 'Пивозавр', emoji: '🦖', description: 'Бумер в майке-алкоголичке у телевизора.', color: Colors.amber),
  'cat_box': const ElementModel(id: 'cat_box', name: 'Кот в коробке', emoji: '📦', description: 'Если коробка существует, кот будет в ней.', color: Colors.tealAccent),
  'grumpy_cat': const ElementModel(id: 'grumpy_cat', name: 'Сердитый кот', emoji: '😾', description: 'Вечно недовольный пушистый хейтер.', color: Colors.red),
  'cats_meme': const ElementModel(id: 'cats_meme', name: 'Котомемы', emoji: '🐱', description: 'Главный двигатель интернет-культуры.', color: Colors.pink),
  'blogger': const ElementModel(id: 'blogger', name: 'Блогер', emoji: '🎙️', description: 'Зарабатывает на жизнь говорящей головой в экране.', color: Colors.purpleAccent),
  'hater': const ElementModel(id: 'hater', name: 'Хейтер', emoji: '😡', description: 'Человек, который лучше тебя знает, как тебе жить.', color: Colors.red),
  'subscribers': const ElementModel(id: 'subscribers', name: 'Подписчики', emoji: '👥', description: 'Случайные люди, создающие иллюзию твоей важности.', color: Colors.blueGrey),
  'ban': const ElementModel(id: 'ban', name: 'Бан', emoji: '🔨', description: 'Цифровая смерть в комментариях.', color: Colors.redAccent),
  'viral': const ElementModel(id: 'viral', name: 'Вирусный хит', emoji: '🦠', description: 'Шутка, которую завтра забудут, но сегодня она везде.', color: Colors.green),
  'ai': const ElementModel(id: 'ai', name: 'Нейросеть', emoji: '🤖', description: 'Пишет код и мемы быстрее, чем ты думаешь.', color: Colors.cyanAccent),
  'influencer': const ElementModel(id: 'influencer', name: 'Инфлюенсер', emoji: '📣', description: 'Блогер, который продает тебе курсы успешного успеха.', color: Colors.pinkAccent),
  'scam_promo': const ElementModel(id: 'scam_promo', name: 'Реклама скама', emoji: '🤮', description: '«Ребята, нашел крутой проект, залетайте!»', color: Colors.brown),
  'chad_sigma': const ElementModel(id: 'chad_sigma', name: 'Гигасигма', emoji: '🤫', description: 'Высшая форма эволюции интернет-мема.', color: Colors.cyan),
  'conflict': const ElementModel(id: 'conflict', name: 'Спор поколений', emoji: '💥', description: 'Когда бумер и зумер спорят в комментариях.', color: Colors.red),
  'silence': const ElementModel(id: 'silence', name: 'Тишина', emoji: '🤫', description: 'Редкий момент, когда интернет выключили.', color: Colors.grey),
  'bomer_beer': const ElementModel(id: 'bomer_beer', name: 'Батин гараж', emoji: '🚗', description: 'Место силы бумеров и пивозавров.', color: Colors.brown),
  'vlog': const ElementModel(id: 'vlog', name: 'Влог', emoji: '📹', description: 'Показ своей скучной жизни под веселую музыку.', color: Colors.purpleAccent),
  'streamer': const ElementModel(id: 'streamer', name: 'Стример', emoji: '🎮', description: 'Кричит на донаты и играет в игры 12 часов.', color: Colors.pinkAccent),
  'donate': const ElementModel(id: 'donate', name: 'Донат', emoji: '💸', description: 'Способ поблагодарить стримера за крики.', color: Colors.yellow),
  'subscriber_toxic': const ElementModel(id: 'subscriber_toxic', name: 'Токсичный чат', emoji: '💬', description: 'Место, где стримера ласково зовут клоуном.', color: Colors.limeAccent),
  'unban_appeal': const ElementModel(id: 'unban_appeal', name: 'Апелляция бана', emoji: '📝', description: '«Разбаньте пж, я больше не буду шитпостить».', color: Colors.blueGrey),
  'stiker': const ElementModel(id: 'stiker', name: 'Стикерпак', emoji: '🖼️', description: 'Картинки со Шлёпой для важных переговоров.', color: Colors.purple),
  'repost': const ElementModel(id: 'repost', name: 'Репост', emoji: '🔄', description: 'Сохранил мем себе на стену, чтобы казаться смешным.', color: Colors.cyanAccent),
  'hype': const ElementModel(id: 'hype', name: 'Хайп', emoji: '🔥', description: 'Волна популярности из ничего.', color: Colors.orangeAccent),
  'boycott': const ElementModel(id: 'boycott', name: 'Отмена', emoji: '❌', description: 'Когда интернет-толпа ополчилась против блогера.', color: Colors.red),
  'liquid_cat': const ElementModel(id: 'liquid_cat', name: 'Жидкий кот', emoji: '📦', description: 'Кот принял форму коробки/дивана. Физика плачет.', color: Colors.tealAccent),
  'youtube': const ElementModel(id: 'youtube', name: 'Ютуб', emoji: '📺', description: 'Сборник роликов, туториалов и постироничных обзоров.', color: Colors.redAccent),

  // --- 4. РАБОТА, БИЗНЕС И ОФИС ---
  'office': const ElementModel(id: 'office', name: 'Офис', emoji: '🏢', description: 'Стеклянная коробка со скучными созвонами.', color: Colors.deepPurple),
  'remote_job': const ElementModel(id: 'remote_job', name: 'Удаленка', emoji: '🏠', description: 'Работа в трусах и с выключенной камерой.', color: Colors.blueAccent),
  'freelance': const ElementModel(id: 'freelance', name: 'Фриланс', emoji: '💻', description: 'Свобода работать 24 часа вместо 8 офисных.', color: Colors.blueGrey),
  'vacation': const ElementModel(id: 'vacation', name: 'Отпуск', emoji: '🏖️', description: 'Две недели счастья без рабочих чатов.', color: Colors.teal),
  'salary': const ElementModel(id: 'salary', name: 'Зарплата', emoji: '💰', description: 'Минутного дофамин на банковской карте.', color: Colors.greenAccent),
  'avans': const ElementModel(id: 'avans', name: 'Аванс', emoji: '💸', description: 'Половина зарплаты, которая улетает за день.', color: Colors.lightGreen),
  'taxes': const ElementModel(id: 'taxes', name: 'Налоги', emoji: '🧾', description: 'Плата государству за то, что ты работаешь.', color: Colors.red),
  'worker': const ElementModel(id: 'worker', name: 'Работяга', emoji: '🛠️', description: 'Человек, держащий на плечах весь проект.', color: Colors.orange),
  'lunch_break': const ElementModel(id: 'lunch_break', name: 'Обед', emoji: '🥪', description: 'Самый продуктивный час рабочего дня.', color: Colors.amber),
  'boss': const ElementModel(id: 'boss', name: 'Токсичный босс', emoji: '👹', description: '«Почему проект еще не готов? Жду отчет!»', color: Colors.redAccent),
  'overtime': const ElementModel(id: 'overtime', name: 'Переработки', emoji: '📈', description: 'Ночные бдения над чужими задачами бесплатно.', color: Colors.red),
  'net_salary': const ElementModel(id: 'net_salary', name: 'Чистый убыток', emoji: '📉', description: 'Зарплата после оплаты ипотеки и налогов.', color: Colors.red),
  'credit_pay': const ElementModel(id: 'credit_pay', name: 'Выплата кредита', emoji: '💸', description: 'Процесс отдачи долгов банку.', color: Colors.orangeAccent),
  'office_cat': const ElementModel(id: 'office_cat', name: 'Офисный кот', emoji: '👔', description: 'Главный антистресс в токсичном коллективе.', color: Colors.pink),
  'meeting': const ElementModel(id: 'meeting', name: 'Созвон', emoji: '📞', description: 'Встреча, которая могла быть обычным письмом.', color: Colors.blueGrey),
  'deadline': const ElementModel(id: 'deadline', name: 'Дедлайн', emoji: '🚨', description: 'Время, когда всё горит, а ты только начал.', color: Colors.red),
  'task': const ElementModel(id: 'task', name: 'Задача', emoji: '📋', description: 'Очередной тикет в Джире от менеджера.', color: Colors.teal),
  'resume': const ElementModel(id: 'resume', name: 'Резюме', emoji: '📄', description: 'Документ, где ты преувеличиваешь свои навыки.', color: Colors.blueGrey),
  'interview': const ElementModel(id: 'interview', name: 'Собес', emoji: '🤝', description: 'Парад неловких вопросов про твои сильные стороны.', color: Colors.greenAccent),
  'hr': const ElementModel(id: 'hr', name: 'Эйчар', emoji: '💅', description: 'Человек, обещающий «перезвонить» в конце беседы.', color: Colors.pinkAccent),
  'dismissal': const ElementModel(id: 'dismissal', name: 'Увольнение', emoji: '🚪', description: 'Свобода или шаг в бездну поиска работы.', color: Colors.redAccent),
  'strike': const ElementModel(id: 'strike', name: 'Забастовка', emoji: '✊', description: 'Работяги требуют печеньки в офис.', color: Colors.red),
  'it_specialist': const ElementModel(id: 'it_specialist', name: 'Айтишник', emoji: '🤓', description: 'Пишет код, получает 300к в секунду, страдает.', color: Colors.cyanAccent),
  'bug': const ElementModel(id: 'bug', name: 'Баг', emoji: '🐛', description: 'Ошибка в коде, ставшая фичей.', color: Colors.limeAccent),
  'release': const ElementModel(id: 'release', name: 'Релиз', emoji: '🚀', description: 'Запуск проекта с молитвами, чтобы ничего не упало.', color: Colors.greenAccent),
  'coffee_machine': const ElementModel(id: 'coffee_machine', name: 'Кофемашина', emoji: '☕', description: 'Главный источник жизни в офисе.', color: Colors.brown),
  'outsourcing': const ElementModel(id: 'outsourcing', name: 'Аутсорс', emoji: '🔄', description: 'Когда твои задачи делает индиец за копейки.', color: Colors.blueGrey),
  'startup': const ElementModel(id: 'startup', name: 'Стартап', emoji: '🦄', description: 'Попытка сделать миллионы на идее без бюджета.', color: Colors.purpleAccent),
  'investments': const ElementModel(id: 'investments', name: 'Инвестиции', emoji: '💸', description: 'Поиск дурака с деньгами под твою идею.', color: Colors.yellowAccent),
  'office_kitchen': const ElementModel(id: 'office_kitchen', name: 'Кухня офиса', emoji: '🍕', description: 'Где крадут чужую еду из холодильника.', color: Colors.orange),

  // --- 5. КРИПТА, СКАМ И КАРЬЕРА ХОМЯКА ---
  'blockchain': const ElementModel(id: 'blockchain', name: 'Блокчейн', emoji: '🔗', description: 'Децентрализованная цепочка блоков для хранения скама.', color: Colors.blueAccent),
  'miner': const ElementModel(id: 'miner', name: 'Майнер', emoji: '🚜', description: 'Добытчик виртуального золота за счет счетов за свет.', color: Colors.grey),
  'hamster': const ElementModel(id: 'hamster', name: 'Хомяк', emoji: '🐹', description: 'Тапает экран в надежде получить три цента.', color: Colors.yellowAccent),
  'trader': const ElementModel(id: 'trader', name: 'Трейдер', emoji: '📊', description: 'Смотрит на графики, пьет успокоительное.', color: Colors.cyanAccent),
  'pizza_day': const ElementModel(id: 'pizza_day', name: 'Биткоин-пицца', emoji: '🍕', description: 'Самая дорогая еда в истории человечества.', color: Colors.deepOrangeAccent),
  'bitcoin': const ElementModel(id: 'bitcoin', name: 'Биткоин', emoji: '🪙', description: 'Отец всей крипты. То растет, то падает.', color: Colors.amberAccent),
  'investor': const ElementModel(id: 'investor', name: 'Инвестор', emoji: '🤡', description: 'Купил монету по совету из Тиктока.', color: Colors.redAccent),
  'whale': const ElementModel(id: 'whale', name: 'Кит', emoji: '🐳', description: 'Крупный игрок, манипулирующий курсом крипты.', color: Colors.blueAccent),
  'bankruptcy': const ElementModel(id: 'bankruptcy', name: 'Банкротство', emoji: '💸', description: 'Когда все твои монеты превратились в ноль.', color: Colors.red),
  'factory': const ElementModel(id: 'factory', name: 'Завод', emoji: '🏭', description: 'Конечная станция для прогоревших трейдеров.', color: Colors.blueGrey),
  'scam': const ElementModel(id: 'scam', name: 'Скам', emoji: '🏴‍☠️', description: '«Инвестируй 100 рублей и получи миллион завтра!»', color: Colors.redAccent),
  'altcoin': const ElementModel(id: 'altcoin', name: 'Щиткоин', emoji: '💩', description: 'Мусорная монета без технологии и будущего.', color: Colors.brown),
  'nft': const ElementModel(id: 'nft', name: 'Картинка обезьяны', emoji: '🖼️', description: 'Уникальная ссылка на картинку за 10 тысяч долларов.', color: Colors.purpleAccent),
  'poverty': const ElementModel(id: 'poverty', name: 'Нищета', emoji: '📉', description: 'Когда крипта соскамилась окончательно.', color: Colors.red),
  'smart_contract': const ElementModel(id: 'smart_contract', name: 'Смарт-контракт', emoji: '📜', description: 'Код, который автоматически заберет твои деньги.', color: Colors.tealAccent),
  'wallet': const ElementModel(id: 'wallet', name: 'Криптокошелек', emoji: '🔐', description: 'Где лежат твои надежды на безбедную старость.', color: Colors.cyanAccent),
  'airdrop': const ElementModel(id: 'airdrop', name: 'Аирдроп', emoji: '🪂', description: 'Раздача бесплатных фантиков за репосты.', color: Colors.greenAccent),
  'gas': const ElementModel(id: 'gas', name: 'Комиссия сети', emoji: '⛽', description: 'Плата за перевод, которая больше самого перевода.', color: Colors.redAccent),
  'pump': const ElementModel(id: 'pump', name: 'Памп', emoji: '🚀', description: 'Искусственный взлет цены монеты.', color: Colors.greenAccent),
  'dump': const ElementModel(id: 'dump', name: 'Дамп', emoji: '📉', description: 'Резкое падение цены монеты прямо после твоей покупки.', color: Colors.redAccent),
  'fomo': const ElementModel(id: 'fomo', name: 'Фомо', emoji: '😰', description: 'Страх упущенной выгоды от чужого богатства.', color: Colors.orangeAccent),
  'liquidation': const ElementModel(id: 'liquidation', name: 'Ликвидация', emoji: '💥', description: 'Твой баланс обнулился биржей из-за плеча.', color: Colors.red),
  'shill': const ElementModel(id: 'shill', name: 'Зазывала', emoji: '🗣️', description: 'Человек, рекламирующий скам монеты.', color: Colors.limeAccent),
  'stablecoin': const ElementModel(id: 'stablecoin', name: 'Стейблкоин', emoji: '💵', description: 'Криптовалютный доллар, который якобы стабилен.', color: Colors.green),
  'defi': const ElementModel(id: 'defi', name: 'Дефи', emoji: '🏦', description: 'Децентрализованные финансы без контроля банков.', color: Colors.tealAccent),
  'exchange': const ElementModel(id: 'exchange', name: 'Биржа', emoji: '🏛️', description: 'Где хомяков стригут на профессиональном уровне.', color: Colors.blueAccent),
  'p2p': const ElementModel(id: 'p2p', name: 'P2P перевод', emoji: '🔄', description: 'Обмен крипты на карту банка с риском блокировки.', color: Colors.yellowAccent),
  'sec': const ElementModel(id: 'sec', name: 'Регулятор', emoji: '👮', description: 'Государственные органы, пытающиеся запретить скам.', color: Colors.red),
  'fiat': const ElementModel(id: 'fiat', name: 'Фиат', emoji: '💵', description: 'Обычные бумажные деньги, подвластные инфляции.', color: Colors.greenAccent),
  'telegram_stars': const ElementModel(id: 'telegram_stars', name: 'Звезды ТГ', emoji: '⭐', description: 'Валюта Дурова для покупки стикеров.', color: Colors.blueAccent),

  // --- 6. ИГРЫ И ГИК-КУЛЬТУРА ---
  'dota': const ElementModel(id: 'dota', name: 'Дота', emoji: '🎮', description: 'Главный уничтожитель нервов и отношений с мамой.', color: Colors.red),
  'cs': const ElementModel(id: 'cs', name: 'КС', emoji: '🔫', description: 'Игра про установку бомбы и крики на польском.', color: Colors.yellowAccent),
  'anime': const ElementModel(id: 'anime', name: 'Аниме', emoji: '💮', description: 'Японская анимация для побега от реальности.', color: Colors.pinkAccent),
  'toxic_teammate': const ElementModel(id: 'toxic_teammate', name: 'Токсичный тиммейт', emoji: '🗣️', description: 'Объяснит тебе, почему ты плохо играешь.', color: Colors.limeAccent),
  'low_priority': const ElementModel(id: 'low_priority', name: 'ЛП (Лоботомия)', emoji: '⛓️', description: 'Наказание в Доте для самых токсичных игроков.', color: Colors.redAccent),
  'mmr': const ElementModel(id: 'mmr', name: 'Рейтинг MMR', emoji: '🏆', description: 'Цифры в профиле, определяющие твой статус в обществе.', color: Colors.orangeAccent),
  'cosplay': const ElementModel(id: 'cosplay', name: 'Косплей', emoji: '👗', description: 'Переодевание в персонажей игр за донаты.', color: Colors.purpleAccent),
  'steam': const ElementModel(id: 'steam', name: 'Стим', emoji: '🎮', description: 'Магазин игр, где ты покупаешь их и не играешь.', color: Colors.blueAccent),
  'epic_games': const ElementModel(id: 'epic_games', name: 'Эпик Геймс', emoji: '🏬', description: 'Раздает бесплатные игры, которые тебе не нужны.', color: Colors.grey),
  'esports': const ElementModel(id: 'esports', name: 'Киберспорт', emoji: '🎮', description: 'Игра в компьютеры за миллионы долларов.', color: Colors.cyanAccent),
  'noob': const ElementModel(id: 'noob', name: 'Нуб', emoji: '🤡', description: 'Игрок, у которого руки растут из дивана.', color: Colors.redAccent),
  'cheater': const ElementModel(id: 'cheater', name: 'Читер', emoji: '🛡️', description: 'Видит сквозь стены, портит удовольствие.', color: Colors.red),
  'speedrun': const ElementModel(id: 'speedrun', name: 'Спидран', emoji: '⏱️', description: 'Прохождение игры на максимальной скорости.', color: Colors.yellow),
  'retro_game': const ElementModel(id: 'retro_game', name: 'Ретро-игра', emoji: '👾', description: 'Воспоминания о детстве в 8 битах.', color: Colors.purple),
  'mods': const ElementModel(id: 'mods', name: 'Модификации', emoji: '🔧', description: 'Добавление Шлёпы в Скайрим ради забавы.', color: Colors.greenAccent),
  'game_dev': const ElementModel(id: 'game_dev', name: 'Геймдев', emoji: '💻', description: 'Процесс создания багов под видом игр.', color: Colors.cyanAccent),
  'console': const ElementModel(id: 'console', name: 'Консоль', emoji: '🎮', description: 'Коробка под телик для игры лежа на диване.', color: Colors.blueGrey),
  'gaming_chair': const ElementModel(id: 'gaming_chair', name: 'Игровое кресло', emoji: '💺', description: 'Стул с подсветкой, прибавляющий +10 к скиллу.', color: Colors.redAccent),
  'lootbox': const ElementModel(id: 'lootbox', name: 'Лутбокс', emoji: '📦', description: 'Легальное казино внутри компьютерных игр.', color: Colors.yellowAccent),
  'pay_to_win': const ElementModel(id: 'pay_to_win', name: 'Донатный ад', emoji: '💸', description: 'Когда побеждает тот, у кого толще кошелек.', color: Colors.redAccent),

  // --- 7. ПОСТИРОНИЯ И ФИЛОСОФИЯ ---
  'meta_irony': const ElementModel(id: 'meta_irony', name: 'Метаирония', emoji: '🌀', description: 'Шутка про шутку, завернутая в шитпост.', color: Colors.deepPurpleAccent),
  'post_irony': const ElementModel(id: 'post_irony', name: 'Постирония', emoji: '🌪️', description: 'Сложные щи, за которыми скрывается абсурд.', color: Colors.purple),
  'nihilism': const ElementModel(id: 'nihilism', name: 'Нигилизм', emoji: '💀', description: 'Осознание того, что все мемы бессмысленны.', color: Colors.grey),
  'toxic_friend': const ElementModel(id: 'toxic_friend', name: 'Токсичный друг', emoji: '🐍', description: 'Похвалит твой мем, но скажет, что баян.', color: Colors.limeAccent),
  'society': const ElementModel(id: 'society', name: 'Общество', emoji: '👥', description: 'Группа людей, мешающая тебе лежать на диване.', color: Colors.blueGrey),
  'chef': const ElementModel(id: 'chef', name: 'Повар', emoji: '👨', description: 'Мастер создания идеальной шавермы.', color: Colors.orangeAccent),
  'capitalist': const ElementModel(id: 'capitalist', name: 'Капиталист', emoji: '🎩', description: 'Владелец завода, продающий тебе диваны.', color: Colors.yellowAccent),
  'antidepressants': const ElementModel(id: 'antidepressants', name: 'Антидепрессанты', emoji: '💊', description: 'Таблетки для искусственной генерации дофамина.', color: Colors.lightBlueAccent),
  'story': const ElementModel(id: 'story', name: 'Кринж-сторис', emoji: '🤳', description: 'История в соцсети в 4 утра в пятницу.', color: Colors.purpleAccent),
  'homeless': const ElementModel(id: 'homeless', name: 'Фрилансер без денег', emoji: '💻', description: 'Зато сам себе хозяин на улице.', color: Colors.blueGrey),
  'metaverse': const ElementModel(id: 'metaverse', name: 'Метавселенная', emoji: '🕶️', description: 'Попытка уйти от реальности в пиксельный мир.', color: Colors.cyanAccent),
  'matrix': const ElementModel(id: 'matrix', name: 'Матрица', emoji: '🕶️', description: 'Система, заставляющая тебя ходить на работу.', color: Colors.greenAccent),
  'existential_crisis': const ElementModel(id: 'existential_crisis', name: 'Кризис', emoji: '🧟', description: 'Кто я? Зачем я тапаю хомяка? В чем смысл?', color: Colors.blueGrey),
  'conspiracy': const ElementModel(id: 'conspiracy', name: 'Теория заговора', emoji: '🛸', description: 'Рептилоиды следят за тобой через камеру телефона.', color: Colors.amberAccent),
  'flat_earth': const ElementModel(id: 'flat_earth', name: 'Плоская Земля', emoji: '🗺️', description: 'Идеальная теория для диванных аналитиков.', color: Colors.orange),
  'buddhism': const ElementModel(id: 'buddhism', name: 'Буддизм под пивко', emoji: '🧘', description: 'Полный покой духа во время созерцания кота.', color: Colors.cyanAccent),
  'unemployed': const ElementModel(id: 'unemployed', name: 'Безработный', emoji: '🦖', description: 'Свободный философ без средств к существованию.', color: Colors.teal),
  'absurd': const ElementModel(id: 'absurd', name: 'Абсурд', emoji: '🤡', description: 'Основа существования современного интернета.', color: Colors.pinkAccent),
  'red_pill': const ElementModel(id: 'red_pill', name: 'Красная таблетка', emoji: '🔴', description: 'Выход из матрицы прямо на диван.', color: Colors.redAccent),
  'blue_pill': const ElementModel(id: 'blue_pill', name: 'Синяя таблетка', emoji: '🔵', description: 'Сладкий сон про успешный успех.', color: Colors.blueAccent),
};

// === 200+ АЛФАВИТНО ОТСОРТИРОВАННЫХ РЕЦЕПТОВ КРАФТА ===
final Map<String, String> recipes = {
  // Базовые комбинации Пивка
  'beer+sofa': 'gigachad',                 // Пивко + Диван = Гигачад
  'beer+crypto': 'altcoin',                // Пивко + Крипта = Щиткоин
  'beer+work': 'friday',                   // Пивко + Работа = Пятница
  'beer+internet': 'shitpost',             // Пивко + Интернет = Шитпост
  'beer+human': 'booze',                   // Пивко + Человек = Алко-пати
  'beer+food': 'kebab',                    // Пивко + Еда = Закусочка
  'beer+money': 'spend',                   // Пивко + Деньги = Траты
  'beer+toxic': 'hangover',                // Пивко + Токсичность = Похмелье
  'beer+boomer': 'pivo_zavr',              // Пивко + Бумер = Пивозавр

  // Базовые комбинации Кота
  'cat+internet': 'popcat',                // Кот + Интернет = Попкэт
  'cat+sofa': 'liquid_cat',                // Кот + Диван = Жидкий кот
  'cat+toxic': 'grumpy_cat',               // Кот + Токсичность = Сердитый кот
  'cat+shitpost': 'cats_meme',             // Кот + Шитпост = Котомемы
  'cat+work': 'office_cat',                // Кот + Работа = Офисный кот
  'bed+cat': 'cat_box',                    // Кровать + Кот = Кот в коробке
  'cat+depression': 'sad_cat',             // Кот + Депрессия = Грустный кот

  // Базовые комбинации Дивана
  'sofa+work': 'burnout',                  // Диван + Работа = Выгорание
  'sofa+internet': 'procrastination',      // Диван + Интернет = Прокрастинация
  'sofa+human': 'sleeping',                // Диван + Человек = Сон
  'sofa+toxic': 'depression',              // Диван + Токсичность = Депрессия
  'sofa+sofa': 'bed',                      // Диван + Диван = Кровать
  'sofa+food': 'weight_gain',              // Диван + Еда = Лишний вес

  // Базовые комбинации Крипты
  'crypto+internet': 'hamster',            // Крипта + Интернет = Хомяк
  'crypto+work': 'miner',                  // Крипта + Работа = Майнер
  'crypto+human': 'trader',                // Крипта + Человек = Трейдер
  'crypto+money': 'bitcoin',               // Крипта + Деньги = Биткоин
  'crypto+toxic': 'scam',                  // Крипта + Токсичность = Скам
  'crypto+crypto': 'blockchain',           // Крипта + Крипта = Блокчейн
  'crypto+food': 'pizza_day',              // Крипта + Еда = Биткоин-пицца
  'crypto+cringe': 'nft',                  // Крипта + Кринж = Картинка обезьяны

  // Базовые комбинации Работы
  'internet+work': 'remote_job',           // Интернет + Работа = Удаленка
  'human+work': 'worker',                  // Человек + Работа = Работяга
  'food+work': 'lunch_break',              // Еда + Работа = Обед
  'money+work': 'salary',                  // Деньги + Работа = Зарплата
  'toxic+work': 'boss',                    // Токсичность + Работа = Токсичный босс
  'work+work': 'overtime',                 // Работа + Работа = Переработки

  // Базовые комбинации Интернета
  'human+internet': 'zoomer',              // Человек + Интернет = Зумер
  'internet+toxic': 'troll',               // Интернет + Токсичность = Тролль
  'food+internet': 'tiktok',               // Еда + Интернет = Тикток
  'internet+money': 'blogger',             // Интернет + Деньги = Блогер
  'internet+internet': 'blockchain',       // Интернет + Интернет = Блокчейн

  // Базовые комбинации Человека
  'human+toxic': 'toxic_friend',           // Человек + Токсичность = Токсичный друг
  'human+human': 'society',                // Человек + Человек = Общество
  'food+human': 'chef',                    // Еда + Человек = Повар
  'human+money': 'capitalist',             // Человек + Деньги = Капиталист

  // Базовые комбинации Еды и Денег
  'food+money': 'fastfood',                // Еда + Деньги = Шаверма
  'food+toxic': 'poisoning',               // Еда + Токсичность = Отравление
  'money+money': 'wealth',                 // Деньги + Деньги = Богатство
  'money+toxic': 'credit',                 // Деньги + Токсичность = Кредит
  'toxic+toxic': 'radiation',              // Токсичность + Токсичность = Радиация

  // Сложные рецепты (Мемы, Жизнь, Офис)
  'friday+hangover': 'saturday',           // Пятница + Похмелье = Суббота
  'beer+saturday': 'opohmel',              // Пивко + Суббота = Опохмел
  'friday+booze': 'nightclub',             // Пятница + Алко-пати = Клуб
  'gigachad+sigma': 'chad_sigma',          // Гигачад + Сигма = Гигасигма
  'boomer+zoomer': 'conflict',             // Бумер + Зумер = Спор поколений
  'ban+troll': 'silence',                  // Бан + Тролль = Тишина
  'remote_job+troll': 'reddit',            // Удаленка + Тролль = Реддит
  'money+scam': 'bankruptcy',              // Деньги + Скам = Банкротство
  'bankruptcy+work': 'factory',            // Банкротство + Работа = Завод
  'credit+factory': 'credit_pay',          // Кредит + Завод = Выплата кредита
  'bankruptcy+hamster': 'factory',         // Банкротство + Хомяк = Вынужденная путевка на Завод
  'hamster+scam': 'poverty',               // Хомяк + Скам = Нищета
  'insomnia+sleeping': 'depression',       // Бессонница + Сон = Депрессия
  'depression+psychologist': 'antidepressants', // Депрессия + Психолог = Антидепрессанты
  'boss+office_cat': 'sad_cat',            // Токсичный босс + Офисный кот = Грустный кот
  'avans+salary': 'spend',                 // Аванс + Зарплата = Траты
  'salary+taxes': 'net_salary',            // Зарплата + Налоги = Чистый убыток
  'blogger+subscribers': 'influencer',     // Блогер + Подписчики = Инфлюенсер
  'crypto+influencer': 'scam_promo',       // Крипта + Инфлюенсер = Реклама скама
  'bitcoin+trader': 'whale',               // Биткоин + Трейдер = Кит
  'remote_job+sofa': 'potato',             // Удаленка + Диван = Овощ
  'potato+shitpost': 'meta_irony',         // Овощ + Шитпост = Метаирония
  'shitpost+zoomer': 'meta_irony',         // Шитпост + Зумер = Метаирония
  'boomer+shitpost': 'post_irony',         // Бумер + Шитпост = Постирония
  'boomer+sofa': 'pivo_zavr',              // Бумер + Диван = Пивозавр
  'banya+boomer': 'bomer_beer',            // Баня + Бумер = Батин гараж

  // Ветки Гейминга и Киберспорта
  'internet+troll': 'reddit',              // Интернет + Тролль = Реддит
  'internet+toxic_friend': 'dota',         // Интернет + Токсичный друг = Дота
  'dota+toxic': 'low_priority',            // Дота + Токсичность = ЛП
  'dota+toxic_teammate': 'low_priority',   // Дота + Токсичный тиммейт = ЛП
  'cs+dota': 'esports',                    // КС + Дота = Киберспорт
  'cs+toxic': 'toxic_teammate',            // КС + Токсичность = Токсичный тиммейт
  'low_priority+worker': 'unemployed',     // ЛП + Работяга = Безработный (Уволили за игры)
  'dota+human': 'noob',                    // Дота + Человек = Нуб
  'cs+human': 'noob',                      // КС + Человек = Нуб
  'cheater+cs': 'ban',                     // Читер + КС = Бан
  'ban+steam': 'unban_appeal',             // Бан + Стим = Апелляция бана
  'blogger+dota': 'streamer',              // Блогер + Дота = Стример
  'blogger+cs': 'streamer',                // Блогер + КС = Стример
  'streamer+toxic': 'subscriber_toxic',    // Стример + Токсичность = Токсичный чат
  'subscribers+wealth': 'donate',          // Подписчики + Богатство = Донат
  'donate+streamer': 'gaming_chair',       // Донат + Стример = Игровое кресло
  'epic_games+steam': 'lootbox',           // Эпик Геймс + Стим = Лутбокс
  'lootbox+money': 'pay_to_win',           // Лутбокс + Деньги = Донатный ад

  // Ветки Философии, Постиронии и Социума
  'blogger+vlog': 'influencer',            // Блогер + Влог = Инфлюенсер
  'influencer+toxic': 'boycott',           // Инфлюенсер + Токсичность = Отмена
  'cringe+zoomer': 'tiktok',               // Кринж + Зумер = Тикток
  'internet+vlog': 'youtube',              // Интернет + Влог = Ютуб
  'cats_meme+cats_meme': 'stiker',         // Котомемы + Котомемы = Стикерпак
  'repost+stiker': 'stiker',               // Репост + Стикерпак = Стикерпак
  'hype+viral': 'hype',                    // Хайп + Вирусный хит = Хайп
  'cringe+repost': 'repost',               // Кринж + Репост = Репост
  'capitalist+factory': 'wealth',          // Капиталист + Завод = Богатство
  'capitalist+worker': 'taxes',            // Капиталист + Работяга = Налоги
  'bed+insomnia': 'existential_crisis',    // Кровать + Бессонница = Кризис
  'existential_crisis+psychologist': 'antidepressants', // Кризис + Психолог = Антидепрессанты
  'conspiracy+internet': 'flat_earth',     // Теория заговора + Интернет = Плоская Земля
  'buddhism+beer': 'potato',               // Буддизм под пивко + Пивко = Овощ
  'unemployed+work': 'worker',             // Безработный + Работа = Работяга
  'unemployed+sofa': 'potato',             // Безработный + Диван = Овощ
  'absurd+meta_irony': 'post_irony',       // Абсурд + Метаирония = Постирония
  'matrix+human': 'worker',                // Матрица + Человек = Работяга
  'matrix+red_pill': 'unemployed',         // Матрица + Красная таблетка = Безработный (Свободный философ)
  'matrix+blue_pill': 'worker',            // Матрица + Синяя таблетка = Работяга

  // ИСПРАВЛЕННЫЕ РЕЦЕПТЫ ДЛЯ ТУПИКОВЫХ ЭЛЕМЕНТОВ
  'cats_meme+zoomer': 'anime',             // Котомемы + Зумер = Аниме
  'society+troll': 'conspiracy',           // Общество + Тролль = Теория заговора
  'existential_crisis+toxic': 'nihilism',  // Кризис + Токсичность = Нигилизм
  'nihilism+sofa': 'buddhism',             // Нигилизм + Диван = Буддизм под пивко
  'blogger+cringe': 'vlog',                // Блогер + Кринж = Влог
};

class DragPayload {
  final ElementModel model;
  final PlacedElement? origin;
  DragPayload({required this.model, this.origin});
}

class GameNotifier extends ChangeNotifier {
  // На старте по умолчанию открыты 10 базовых элементов
  final List<String> _unlockedElementIds = [
    'beer', 'cat', 'sofa', 'crypto', 'work', 'internet', 'human', 'food', 'money', 'toxic'
  ];
  final List<PlacedElement> _canvasElements = [];
  ElementModel? _justDiscovered;
  PlacedElement? _selectedElement;

  // Динамический размер холста
  Size _canvasSize = const Size(320, 360);

  // Конструктор: запускаем асинхронную загрузку сохраненного прогресса
  GameNotifier() {
    _loadProgress();
  }

  List<ElementModel> get unlockedElements =>
      _unlockedElementIds.map((id) => allElements[id]!).toList();

  List<PlacedElement> get canvasElements => _canvasElements;
  ElementModel? get justDiscovered => _justDiscovered;
  PlacedElement? get selectedElement => _selectedElement;

  // Рассчитываем список открытых рецептов и подсказок динамически
  List<RecipeBookItem> get recipeBook {
    final List<RecipeBookItem> items = [];
    
    recipes.forEach((key, resultId) {
      final parts = key.split('+');
      final ingA = allElements[parts[0]]!;
      final ingB = allElements[parts[1]]!;
      final res = allElements[resultId]!;
      
      final hasUnlockedResult = _unlockedElementIds.contains(resultId);
      final hasUnlockedIngA = _unlockedElementIds.contains(parts[0]);
      final hasUnlockedIngB = _unlockedElementIds.contains(parts[1]);
      
      if (hasUnlockedResult) {
        items.add(RecipeBookItem(ingredientA: ingA, ingredientB: ingB, result: res));
      } else if (hasUnlockedIngA && hasUnlockedIngB) {
        items.add(RecipeBookItem(ingredientA: ingA, ingredientB: ingB, result: null));
      }
    });
    
    return items;
  }

  // --- ЛОГИКА СОХРАНЕНИЯ ПРОГРЕССА ---

  // Асинхронно читаем сохраненные данные при старте игры
  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Загружаем инвентарь (открытые элементы)
      final List<String>? savedUnlocked = prefs.getStringList('unlocked_elements');
      if (savedUnlocked != null && savedUnlocked.isNotEmpty) {
        _unlockedElementIds.clear();
        _unlockedElementIds.addAll(savedUnlocked);
      }
      
      // 2. Загружаем точное состояние стола (карточки и их координаты)
      final String? savedCanvasJson = prefs.getString('canvas_elements');
      if (savedCanvasJson != null) {
        final List<dynamic> decodedList = jsonDecode(savedCanvasJson);
        _canvasElements.clear();
        for (var item in decodedList) {
          final map = item as Map<String, dynamic>;
          final elementId = map['elementId'] as String;
          if (allElements.containsKey(elementId)) {
            _canvasElements.add(PlacedElement(
              id: map['id'] as String,
              model: allElements[elementId]!,
              position: Offset(map['dx'] as double, map['dy'] as double),
            ));
          }
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Ошибка загрузки прогресса: $e');
    }
  }

  // Тихое фоновое автосохранение
  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Записываем список открытых ID элементов
      await prefs.setStringList('unlocked_elements', _unlockedElementIds);
      
      // 2. Сериализуем и записываем элементы на холсте
      final List<Map<String, dynamic>> canvasList = _canvasElements.map((e) => {
        'id': e.id,
        'elementId': e.model.id,
        'dx': e.position.dx,
        'dy': e.position.dy,
      }).toList();
      
      await prefs.setString('canvas_elements', jsonEncode(canvasList));
    } catch (e) {
      debugPrint('Ошибка автосохранения прогресса: $e');
    }
  }

  // Глобальный сброс всей эволюции в ноль (вызывается из Книги Рецептов)
  Future<void> resetEntireGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // Стираем кэш SharedPreferences
      
      _unlockedElementIds.clear();
      _unlockedElementIds.addAll([
        'beer', 'cat', 'sofa', 'crypto', 'work', 'internet', 'human', 'food', 'money', 'toxic'
      ]);
      _canvasElements.clear();
      _selectedElement = null;
      
      HapticsHelper.triggerSuccess();
      notifyListeners();
    } catch (e) {
      debugPrint('Ошибка полного сброса данных: $e');
    }
  }

  // --- КОНЕЦ ЛОГИКИ СОХРАНЕНИЯ ПРОГРЕССА ---

  Offset _clampPosition(Offset position) {
    final double maxX = _canvasSize.width - 94;
    final double maxY = _canvasSize.height - 94;

    final double clampedX = position.dx.clamp(10.0, maxX > 10 ? maxX : 10.0);
    final double clampedY = position.dy.clamp(10.0, maxY > 10 ? maxY : 10.0);
    
    return Offset(clampedX, clampedY);
  }

  void updateCanvasSize(Size size) {
    if (_canvasSize != size) {
      _canvasSize = size;
    }
  }

  void selectElement(PlacedElement element) {
    if (_selectedElement?.id == element.id) {
      _selectedElement = null;
      HapticsHelper.triggerLight();
    } else if (_selectedElement != null) {
      final activePayload = DragPayload(model: _selectedElement!.model, origin: _selectedElement);
      craftElements(active: activePayload, target: element);
    } else {
      _selectedElement = element;
      HapticsHelper.triggerLight();
    }
    notifyListeners();
  }

  void deselectAll() {
    if (_selectedElement != null) {
      _selectedElement = null;
      notifyListeners();
    }
  }

  void spawnAtCenter(ElementModel model) {
    if (_selectedElement != null) {
      final activePayload = DragPayload(model: model);
      craftElements(active: activePayload, target: _selectedElement!);
    } else if (_canvasElements.isNotEmpty) {
      final lastElement = _canvasElements.last;
      final activePayload = DragPayload(model: model);
      craftElements(active: activePayload, target: lastElement);
    } else {
      final newId = '${DateTime.now().microsecondsSinceEpoch}_${model.id}';
      final random = math.Random();
      final double offsetX = random.nextDouble() * 60 - 30;
      final double offsetY = random.nextDouble() * 60 - 30;
      
      final double centerX = (_canvasSize.width / 2) - 42 + offsetX;
      final double centerY = (_canvasSize.height / 2) - 42 + offsetY;
      
      final Offset centerPosition = _clampPosition(Offset(centerX, centerY)); 
      final newPlaced = PlacedElement(id: newId, model: model, position: centerPosition);
      
      _canvasElements.add(newPlaced);
      _selectedElement = newPlaced; 
      
      HapticsHelper.triggerLight();
      _saveProgress(); // Автосохранение
      notifyListeners();
    }
  }

  void spawnElement(ElementModel model, Offset position) {
    final clampedPos = _clampPosition(position); 
    final newId = '${DateTime.now().microsecondsSinceEpoch}_${model.id}';
    _canvasElements.add(PlacedElement(id: newId, model: model, position: clampedPos));
    HapticsHelper.triggerLight();
    _saveProgress(); // Автосохранение
    notifyListeners();
  }

  void moveElement(PlacedElement element, Offset newPosition) {
    element.position = _clampPosition(newPosition); 
    _saveProgress(); // Автосохранение
    notifyListeners();
  }

  void removeElement(PlacedElement element) {
    if (_selectedElement?.id == element.id) {
      _selectedElement = null;
    }
    _canvasElements.removeWhere((e) => e.id == element.id);
    _saveProgress(); // Автосохранение
    notifyListeners();
  }

  void clearCanvas() {
    _canvasElements.clear();
    _selectedElement = null; 
    HapticsHelper.triggerLight();
    _saveProgress(); // Автосохранение
    notifyListeners();
  }

  void clearJustDiscovered() {
    _justDiscovered = null;
    notifyListeners();
  }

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

  void craftElements({required DragPayload active, required PlacedElement target}) {
    final activeId = active.model.id;
    final targetId = target.model.id;

    final sortedKeys = [activeId, targetId]..sort();
    final recipeKey = sortedKeys.join('+');

    if (recipes.containsKey(recipeKey)) {
      final resultId = recipes[recipeKey]!;
      final resultModel = allElements[resultId]!;

      if (active.origin != null) {
        _canvasElements.removeWhere((e) => e.id == active.origin!.id);
      }
      _canvasElements.removeWhere((e) => e.id == target.id);

      final newId = '${DateTime.now().microsecondsSinceEpoch}_$resultId';
      final newPlaced = PlacedElement(
        id: newId,
        model: resultModel,
        position: _clampPosition(target.position), 
      );
      _canvasElements.add(newPlaced);
      _selectedElement = newPlaced;

      if (!_unlockedElementIds.contains(resultId)) {
        _unlockedElementIds.add(resultId);
        _justDiscovered = resultModel;
      }

      HapticsHelper.triggerSuccess();
      _saveProgress(); // Автосохранение
      AdsService.maybeShowInterstitial();
    } else {
      if (active.origin == null) {
        final newId = '${DateTime.now().microsecondsSinceEpoch}_${active.model.id}';
        final random = math.Random();
        final double offsetX = random.nextDouble() * 40 - 20;
        final double offsetY = random.nextDouble() * 40 - 20;
        
        final Offset spawnPos = _clampPosition(target.position + Offset(76 + offsetX, 12 + offsetY)); 
        final newPlaced = PlacedElement(id: newId, model: active.model, position: spawnPos);
        _canvasElements.add(newPlaced);
        
        _selectedElement = newPlaced;
        HapticsHelper.triggerFailure();
        _saveProgress(); // Автосохранение
      } else {
        moveElement(active.origin!, target.position + const Offset(60, 60));
        _selectedElement = null; 
        HapticsHelper.triggerFailure();
        _saveProgress(); // Автосохранение
      }
    }
    notifyListeners();
  }
}