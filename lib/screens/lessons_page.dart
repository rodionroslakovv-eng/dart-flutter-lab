import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/lesson.dart';

class LessonsPage extends StatelessWidget {
  const LessonsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Программа курса',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 6),
      const Text('Теория, примеры Dart и практические задания Stepik.'),
      const SizedBox(height: 18),
      ...lessons.map(
        (lesson) => Card(
          child: ExpansionTile(
            leading: Icon(lesson.icon),
            title: Text('${lesson.number}  ${lesson.title}'),
            subtitle: Text('${lesson.points} баллов · ${lesson.summary}'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: lesson.concepts
                      .map((concept) => Chip(label: Text(concept)))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1020),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SelectableText(
                  lesson.example,
                  style: const TextStyle(fontFamily: 'monospace', height: 1.5),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(lesson.url),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Открыть урок Stepik'),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 22),
      Text('Живые примеры', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 12),
      const DartPlayground(),
    ],
  );
}

class DartPlayground extends StatefulWidget {
  const DartPlayground({super.key});

  @override
  State<DartPlayground> createState() => _DartPlaygroundState();
}

class _DartPlaygroundState extends State<DartPlayground> {
  final number = TextEditingController(text: '7');
  final values = <int>[3, 1, 4];
  String asyncMessage = 'Нажмите, чтобы запустить Future';
  bool loading = false;

  @override
  void dispose() {
    number.dispose();
    super.dispose();
  }

  Future<void> runFuture() async {
    setState(() {
      loading = true;
      asyncMessage = 'Ожидаем результат…';
    });
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      loading = false;
      asyncMessage = 'Future завершился, интерфейс не блокировался';
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Функция и условие',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: number,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Введите целое число',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final n = int.tryParse(number.text);
                  return Text(
                    n == null
                        ? 'Нужно целое число'
                        : 'Квадрат: ${n * n} · ${n.isEven ? 'чётное' : 'нечётное'}',
                  );
                },
              ),
            ],
          ),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'List и Set',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Список: ${values.join(', ')}'),
              Text('Уникальные: ${values.toSet().join(', ')}'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => values.add(values.length % 5)),
                    child: const Text('Добавить число'),
                  ),
                  OutlinedButton(
                    onPressed: values.isEmpty
                        ? null
                        : () => setState(() => values.removeAt(0)),
                    child: const Text('Убрать первое (FIFO)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Future + async / await',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(asyncMessage),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: loading ? null : runFuture,
                child: const Text('Запустить Future'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
