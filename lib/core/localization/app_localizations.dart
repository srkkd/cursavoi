import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // Static map for simple hardcoded strings to avoid loading JSON for this demo size
  // In a larger app, we'd use JSON files.
  static final Map<String, Map<String, String>> _localizedValues = {
    'kk': {
      'title': 'Жазбалар',
      'search': 'Іздеу',
      'newNote': 'Жаңа жазба',
      'editNote': 'Жазбаны өңдеу',
      'settings': 'Баптаулар',
      'language': 'Тіл',
      'theme': 'Тақырып',
      'deleteNote': 'Жазбаны өшіру',
      'confirmDelete': 'Бұл жазба бос. Оны өшіргіңіз келе ме?',
      'delete': 'Өшіру',
      'cancel': 'Болдырмау',
      'done': 'Дайын',
      'typeSomething': 'Бірдеңе жазыңыз...',
      'noteTitle': 'Тақырып',
      'addTag': 'Тег қосу',
      'words': 'сөз',
      'chars': 'әріп',
      'noNotes': 'Жазбалар жоқ',
      'darkMode': 'Қараңғы режим',
      'pinned': 'Бекітілген',
      'pin': 'Бекіту',
      'unpin': 'Босату',
      'archive': 'Архивтеу',
      'archivedNotes': 'Архивтелген жазбалар',
      'noArchivedNotes': 'Архивтелген жазбалар жоқ',
      'noTitle': 'Тақырыпсыз',
	  'share': 'Бөлісу',
	  'yesterday': 'Кеше',
	  'today': 'Бүгін',
	  'favorites': 'Таңдаулы',
	  'trash': 'Себет',
	  'restore': 'Қалпына келтіру',
	  'deletePermanently': 'Мүлдем өшіру',
	  'dashboard': 'Статистика',
	  'totalNotes': 'Барлығы',
	  'wordsWritten': 'Сөз жазылды',
	  'recentlyDeleted': 'Жақында өшірілгендер',
	  'like': 'Ұнату',
	  'unlike': 'Ұнатпау',
      'emptyTrash': 'Себет бос',
      'noPinnedNotes': 'Бекітілген жазбалар жоқ',
      'overview': 'Шолу',
      'textSize': 'Мәтін өлшемі',
      'noFavoriteNotes': 'Таңдаулы жазбалар жоқ',
      'emptyTrashAction': 'Себетті тазалау',
      'enterPassword': 'Құпия сөзді енгізіңіз',
      'unlock': 'Бұғатты ашу',
      'setPassword': 'Құпия сөз орнату',
      'password': 'Құпия сөз',
      'passwordHint': 'Кеңес (міндетті емес)',
      'incorrectPassword': 'Құпия сөз қате',
      'save': 'Сақтау',
    },
    'ru': {
      'title': 'Заметки',
      'search': 'Поиск',
      'newNote': 'Новая заметка',
      'editNote': 'Редактировать',
      'settings': 'Настройки',
      'language': 'Язык',
      'theme': 'Тема',
      'deleteNote': 'Удалить заметку',
      'confirmDelete': 'Эта заметка пуста. Хотите удалить?',
      'delete': 'Удалить',
      'cancel': 'Отмена',
      'done': 'Готово',
      'typeSomething': 'Напишите что-нибудь...',
      'noteTitle': 'Заголовок',
      'addTag': 'Добавить тег',
      'words': 'слов',
      'chars': 'симв',
      'noNotes': 'Нет заметок',
      'darkMode': 'Темная тема',
      'pinned': 'Закреплено',
      'pin': 'Закрепить',
      'unpin': 'Открепить',
      'archive': 'В архив',
      'archivedNotes': 'Архив',
	  'favorites': 'Избранное',
	  'trash': 'Корзина',
	  'restore': 'Восстановить',
	  'deletePermanently': 'Удалить навсегда',
	  'dashboard': 'Статистика',
	  'totalNotes': 'Всего заметок',
	  'wordsWritten': 'Слов написано',
	  'recentlyDeleted': 'Недавно удаленные',
	  'like': 'Нравится',
	  'unlike': 'Не нравится',
      'emptyTrash': 'Корзина пуста',
      'noPinnedNotes': 'Нет закрепленных заметок',
      'noFavoriteNotes': 'Нет избранных заметок',
      'emptyTrashAction': 'Очистить корзину',
      'overview': 'Обзор',
      'textSize': 'Размер текста',
      'enterPassword': 'Введите пароль',
      'unlock': 'Разблокировать',
      'setPassword': 'Установить пароль',
      'password': 'Пароль',
      'passwordHint': 'Подсказка (необязательно)',
      'incorrectPassword': 'Неверный пароль',
      'save': 'Сохранить',
    },
    'en': {
      'title': 'Notes',
      'search': 'Search',
      'newNote': 'New Note',
      'editNote': 'Edit Note',
      'settings': 'Settings',
      'language': 'Language',
      'theme': 'Theme',
      'deleteNote': 'Delete Note',
      'confirmDelete': 'This note is empty. Do you want to delete it?',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'done': 'Done',
      'typeSomething': 'Type something...',
      'noteTitle': 'Title',
      'addTag': 'Add Tag',
      'words': 'words',
      'chars': 'chars',
      'noNotes': 'No Notes',
      'darkMode': 'Dark Mode',
      'pinned': 'Pinned',
      'pin': 'Pin',
      'unpin': 'Unpin',
      'archive': 'Archive',
      'archivedNotes': 'Archived Notes',
      'noArchivedNotes': 'No Archived Notes',
	  'favorites': 'Favorites',
	  'trash': 'Trash',
	  'restore': 'Restore',
	  'deletePermanently': 'Delete Permanently',
	  'dashboard': 'Dashboard',
	  'totalNotes': 'Total Notes',
	  'wordsWritten': 'Words Written',
	  'recentlyDeleted': 'Recently Deleted',
	  'like': 'Like',
	  'unlike': 'Unlike',
      'emptyTrash': 'Trash is Empty',
      'noPinnedNotes': 'No Pinned Notes',
      'noFavoriteNotes': 'No Favorite Notes',
      'emptyTrashAction': 'Empty Trash',
      'overview': 'Overview',
      'textSize': 'Text size',
      'enterPassword': 'Enter password',
      'unlock': 'Unlock',
      'setPassword': 'Set password',
      'password': 'Password',
      'passwordHint': 'Hint (optional)',
      'incorrectPassword': 'Incorrect password',
      'save': 'Save',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? _localizedValues['en']?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['kk', 'ru', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension StringExtension on String {
  String tr(BuildContext context) {
    return AppLocalizations.of(context)?.translate(this) ?? this;
  }
}
