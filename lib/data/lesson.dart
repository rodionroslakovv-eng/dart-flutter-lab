import 'package:flutter/material.dart';

class Lesson {
  const Lesson(
    this.number,
    this.title,
    this.points,
    this.icon,
    this.summary,
    this.concepts,
    this.example,
    this.url,
  );

  final String number;
  final String title;
  final int points;
  final IconData icon;
  final String summary;
  final List<String> concepts;
  final String example;
  final String url;
}

const lessons = <Lesson>[
  Lesson(
    '1.1',
    'Кроссплатформенная разработка',
    50,
    Icons.devices,
    'Нативный код и единая кодовая база для нескольких платформ.',
    [
      'Android: Kotlin, Java',
      'iOS: Swift, Objective-C',
      'Flutter и Xamarin',
      'MVP и стоимость разработки',
    ],
    'Flutter позволяет использовать одну кодовую базу для Android и iOS.',
    'https://stepik.org/lesson/815561?unit=818883',
  ),
  Lesson(
    '1.2',
    'Основы Dart',
    100,
    Icons.code,
    'Переменные, типы, условия и циклы — основа любой программы.',
    [
      'main и print',
      'var, final, const',
      'if и switch',
      'for, while, do while',
      'Ввод и арифметика',
    ],
    'final numbers = [1, 2, 3];\nfor (final n in numbers) { print(n * n); }',
    'https://stepik.org/lesson/815562?unit=818884',
  ),
  Lesson(
    '1.3',
    'Функции',
    100,
    Icons.functions,
    'Функции можно передавать, возвращать и записывать коротко.',
    [
      'Параметры и возвращаемое значение',
      'Function как объект',
      'Лямбда =>',
      'Именованные параметры',
    ],
    'int square(int n) => n * n;\nint sum(int a, {int b = 0}) => a + b;',
    'https://stepik.org/lesson/815563?unit=818885',
  ),
  Lesson(
    '1.4',
    'Объектно-ориентированное программирование',
    100,
    Icons.account_tree,
    'Классы объединяют состояние и поведение; наследники расширяют родителя.',
    [
      'Класс и конструктор',
      'Свойства и методы',
      'Наследование',
      'Переопределение',
    ],
    'class Animal {\n  Animal(this.name);\n  String name;\n  void speak() => print(name);\n}',
    'https://stepik.org/lesson/815564?unit=818886',
  ),
  Lesson(
    '1.5',
    'Структуры данных',
    100,
    Icons.hub,
    'Коллекции помогают хранить, искать и группировать данные.',
    [
      'List и двумерные массивы',
      'Очередь FIFO',
      'Map',
      'Set и операции над множествами',
    ],
    "final cities = {'Moscow': 'Russia'};\nprint(cities['Moscow']);",
    'https://stepik.org/lesson/815565?unit=818887',
  ),
  Lesson(
    '1.6',
    'Асинхронность',
    50,
    Icons.sync,
    'Future позволяет дождаться результата, не блокируя интерфейс.',
    [
      'Future',
      'async и await',
      'Event и MicroTask',
      'then, catchError, whenComplete',
    ],
    "Future<String> load() async {\n  await Future.delayed(Duration(seconds: 1));\n  return 'Готово';\n}",
    'https://stepik.org/lesson/815566?unit=818888',
  ),
  Lesson(
    '1.7',
    'Первое приложение Flutter',
    100,
    Icons.pets,
    'Экран с меткой, ссылками и котом с переключаемым текстом.',
    ['Выравнивание', 'Кнопки и ссылки', 'Состояние экрана', 'Отступ 42 px'],
    'setState(() => isCat = !isCat);',
    'https://stepik.org/lesson/1090357?unit=1100967',
  ),
  Lesson(
    '1.8',
    'Форма регистрации',
    1,
    Icons.edit_note,
    'Не менее семи вопросов и семи виджетов, затем показ всех ответов.',
    [
      'TextField',
      'DatePicker и TimePicker',
      'Dropdown и Radio',
      'Slider и Checkbox',
    ],
    'if (formKey.currentState!.validate()) showDialog(...);',
    'https://stepik.org/lesson/1457070?unit=1476336',
  ),
  Lesson(
    '1.9',
    'Авторизация Firebase',
    1,
    Icons.verified_user,
    'Регистрация, вход и выход через Firebase Authentication.',
    [
      'Firebase Core',
      'Email и пароль',
      'Сессия пользователя',
      'Обработка ошибок',
    ],
    'await FirebaseAuth.instance.signInWithEmailAndPassword(\n  email: email, password: password);',
    'https://stepik.org/lesson/1457071?unit=1476337',
  ),
];
