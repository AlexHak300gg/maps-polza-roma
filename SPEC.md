# Спецификация проекта "ЭкоТочка" - Приложение для сбора вторсырья

## 1. Обзор проекта

**Название:** ЭкоТочка (EcoPoint)  
**Тип:** Мобильное приложение (Flutter)  
**Функционал:** Приложение для жителей Удмуртской Республики с картой пунктов приема вторсырья, системой заметок с будильниками и настройкой профиля.

## 2. Технические требования

- **Flutter SDK:** 3.x
- **State Management:** flutter_bloc (BLoC pattern)
- **Local Database:** sqflite + drift (SQLite ORM)
- **Architecture:** Clean Architecture (Presentation / Domain / Data layers)
- **Navigation:** GoRouter
- **UI Components:** Material Design 3

### Зависимости (pubspec.yaml)
```yaml
dependencies:
  flutter_bloc: ^8.1.3
  go_router: ^13.2.0
  sqflite: ^2.3.2
  drift: ^2.15.0
  sqlite3_flutter_libs: ^0.5.18
  path_provider: ^2.1.2
  path: ^1.8.3
  flutter_local_notifications: ^16.3.2
  image_picker: ^1.0.7
  flutter_map: ^6.1.0
  latlong2: ^0.9.0
  geolocator: ^11.0.0
  shared_preferences: ^2.2.2
  equatable: ^2.0.5
  get_it: ^7.6.7
  intl: ^0.19.0
  table_calendar: ^3.0.9

dev_dependencies:
  drift_dev: ^2.15.0
  build_runner: ^2.4.8
```

## 3. Экраны и функциональность

### Блок 1: Регистрация и Авторизация

**Экран входа (LoginScreen)**
- Логотип приложения
- Поле ввода email
- Поле ввода пароля
- Кнопка "Войти"
- Кнопка "Регистрация"
- Валидация полей

**Экран регистрации (RegisterScreen)**
- Поле ввода ФИО
- Поле ввода email
- Поле ввода телефона
- Поле ввода пароля
- Поле подтверждения пароля
- Кнопка "Зарегистрироваться"
- Валидация полей

### Блок 2: Карта пунктов приема вторсырья

**Экран карты (MapScreen)**
- Карта Удмуртской Республики (flutter_map с OpenStreetMap)
- Маркеры пунктов приема
- Центр карты: Ижевск (56.8528, 53.2065)
- Кнопка "+" для добавления нового пункта

**Экран добавления/редактирования пункта (PointFormScreen)**
- Название пункта
- Тип вторсырья (пластик, стекло, металл, бумага, текстиль)
- Адрес
- Координаты (выбор на карте)
- Время работы (с - до)
- Ссылка на ресурс
- Краткое описание

**Экран детальной информации (PointDetailScreen)**
- Название
- Тип вторсырья (иконка)
- Адрес
- Время работы
- Ссылка на ресурс
- Описание
- Кнопки "Редактировать" / "Удалить"

### Блок 3: Настройки и профиль

**Экран настроек (SettingsScreen)**
- Профиль пользователя
- Календарь с заметками
- Настройки уведомлений

**Экран профиля (ProfileScreen)**
- Аватарка (выбор из галереи/камеры)
- ФИО (редактируемое)
- Email (редактируемый)
- Телефон (редактируемый)
- Кнопка "Сохранить"

**Экран календаря (CalendarScreen)**
- Виджет календаря (table_calendar)
- Список заметок на выбранный день
- Кнопка "+" для добавления заметки
- При нажатии на заметку - показывается будильник

**Экран добавления/редактирования заметки (NoteFormScreen)**
- Заголовок заметки
- Описание
- Дата
- Время будильника
- Переключатель "Будильник включен"

## 4. UI/UX Дизайн

### Цветовая палитра
- **Primary:** #2E7D32 (Зеленый - экология)
- **Secondary:** #81C784 (Светло-зеленый)
- **Accent:** #FF8F00 (Оранжевый - энергия)
- **Background:** #FAFAFA
- **Surface:** #FFFFFF
- **Error:** #D32F2F
- **On Primary:** #FFFFFF
- **Text Primary:** #212121
- **Text Secondary:** #757575

### Стиль
- Material Design 3
- Скругленные углы (16dp для карточек)
- Тени для глубины
- Иконки Material Icons
- Плавные анимации

### Навигация
- Bottom Navigation Bar с 3 вкладками:
  1. Карта (map icon)
  2. Календарь (calendar icon)
  3. Настройки (settings icon)

## 5. Структура проекта (Clean Architecture)

```
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── di.dart
├── core/
│   ├── theme/
│   │   └── app_theme.dart
│   ├── constants/
│   │   └── app_constants.dart
│   └── utils/
│       └── validators.dart
├── data/
│   ├── database/
│   │   ├── app_database.dart
│   │   └── tables/
│   │       ├── users_table.dart
│   │       ├── recycle_points_table.dart
│   │       └── notes_table.dart
│   ├── repositories/
│   │   ├── auth_repository_impl.dart
│   │   ├── recycle_points_repository_impl.dart
│   │   └── notes_repository_impl.dart
│   └── models/
│       ├── user_model.dart
│       ├── recycle_point_model.dart
│       └── note_model.dart
├── domain/
│   ├── entities/
│   │   ├── user.dart
│   │   ├── recycle_point.dart
│   │   └── note.dart
│   └── repositories/
│       ├── auth_repository.dart
│       ├── recycle_points_repository.dart
│       └── notes_repository.dart
└── presentation/
    ├── blocs/
    │   ├── auth/
    │   ├── recycle_points/
    │   └── notes/
    ├── screens/
    │   ├── auth/
    │   │   ├── login_screen.dart
    │   │   └── register_screen.dart
    │   ├── map/
    │   │   ├── map_screen.dart
    │   │   ├── point_detail_screen.dart
    │   │   └── point_form_screen.dart
    │   └── settings/
    │       ├── settings_screen.dart
    │       ├── profile_screen.dart
    │       ├── calendar_screen.dart
    │       └── note_form_screen.dart
    └── widgets/
        ├── custom_button.dart
        ├── custom_text_field.dart
        └── loading_indicator.dart
```

## 6. База данных (SQLite)

### Таблица users
- id (INTEGER PRIMARY KEY)
- full_name (TEXT)
- email (TEXT UNIQUE)
- phone (TEXT)
- password_hash (TEXT)
- avatar_path (TEXT)
- created_at (INTEGER)

### Таблица recycle_points
- id (INTEGER PRIMARY KEY)
- name (TEXT)
- type (TEXT) - plastic, glass, metal, paper, textile
- address (TEXT)
- latitude (REAL)
- longitude (REAL)
- opening_time (TEXT)
- closing_time (TEXT)
- website_url (TEXT)
- description (TEXT)
- created_at (INTEGER)

### Таблица notes
- id (INTEGER PRIMARY KEY)
- user_id (INTEGER FOREIGN KEY)
- title (TEXT)
- description (TEXT)
- date (INTEGER)
- alarm_time (TEXT)
- alarm_enabled (INTEGER - boolean)
- created_at (INTEGER)

## 7. Главный экран (MainScreen)

Bottom Navigation Bar:
- Индекс 0: Карта (MapScreen)
- Индекс 1: Календарь (CalendarScreen)  
- Индекс 2: Настройки (SettingsScreen)
