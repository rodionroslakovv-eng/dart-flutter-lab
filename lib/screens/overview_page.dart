import 'package:flutter/material.dart';

import '../data/lesson.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key, required this.onOpenSection});

  final ValueChanged<int> onOpenSection;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF473CA4), Color(0xFF242C62)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'УЧЕБНЫЙ ПРОЕКТ',
                style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              const Text(
                'От Dart к первому приложению',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Девять тем курса, интерактивные примеры и три практических экрана.',
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => onOpenSection(1),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Открыть курс'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _metric('9', 'тем'),
            _metric('602 / 602', 'баллов Stepik'),
            _metric('3', 'практических экрана'),
          ],
        ),
        const SizedBox(height: 28),
        Text('Попробовать', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        _link(
          context,
          Icons.pets,
          'Экран с котом',
          'Ссылки, выравнивание и смена текста',
          2,
        ),
        _link(
          context,
          Icons.edit_note,
          'Регистрация',
          'Восемь вопросов и показ ответов',
          3,
        ),
        _link(
          context,
          Icons.lock_outline,
          'Firebase вход',
          'Регистрация и авторизация по email',
          4,
        ),
        const SizedBox(height: 24),
        Text('Темы курса', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        ...lessons
            .take(6)
            .map(
              (lesson) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(lesson.icon),
                  ),
                  title: Text('${lesson.number}  ${lesson.title}'),
                  subtitle: Text(
                    lesson.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onOpenSection(1),
                ),
              ),
            ),
      ],
    );
  }

  Widget _metric(String number, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFF181E32),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        Text(label),
      ],
    ),
  );

  Widget _link(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    int index,
  ) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => onOpenSection(index),
    ),
  );
}
