import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/ent_content.dart';
import 'screens/auth_page.dart';
import 'screens/ent_registration_page.dart';
import 'screens/mascot_page.dart';

const arnaPurple = Color(0xFF5A4FDD);
const arnaForest = Color(0xFF214534);
const arnaPaper = Color(0xFFF4F5ED);
const arnaPanel = Color(0xFFFCFCF7);

class ArnaMini extends StatelessWidget {
  const ArnaMini({super.key, required this.firebaseReady, this.firebaseError});
  final bool firebaseReady;
  final String? firebaseError;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ARNA Mini — ЕНТ',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: arnaPaper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: arnaForest,
        surface: arnaPaper,
      ),
      cardTheme: CardThemeData(
        color: arnaPanel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFCDD5C9)),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    ),
    home: ArnaShell(firebaseReady: firebaseReady, firebaseError: firebaseError),
  );
}

class ArnaShell extends StatefulWidget {
  const ArnaShell({super.key, required this.firebaseReady, this.firebaseError});
  final bool firebaseReady;
  final String? firebaseError;
  @override
  State<ArnaShell> createState() => _ArnaShellState();
}

class _ArnaShellState extends State<ArnaShell> {
  final preferences = SharedPreferencesAsync();
  final scores = <String, int>{};
  int tab = 0;
  String subjectId = 'math';
  bool catTilt = false;

  @override
  void initState() {
    super.initState();
    loadScores();
  }

  Future<void> loadScores() async {
    final rows = await preferences.getStringList('scores') ?? <String>[];
    if (!mounted) return;
    setState(() {
      for (final row in rows) {
        final pair = row.split(':');
        if (pair.length == 2) scores[pair[0]] = int.tryParse(pair[1]) ?? 0;
      }
    });
  }

  Future<void> saveScore(String id, int score) async {
    setState(
      () => scores[id] = score > (scores[id] ?? 0) ? score : scores[id]!,
    );
    await preferences.setStringList(
      'scores',
      scores.entries.map((e) => '${e.key}:${e.value}').toList(),
    );
  }

  void openPractice(String id) => setState(() {
    subjectId = id;
    tab = 2;
  });

  void catTap() {
    setState(() => catTilt = !catTilt);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Кот ARNA')),
          body: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: MascotPage(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (tab) {
      0 => _Home(
        onPractice: openPractice,
        onSubjects: () => setState(() => tab = 1),
        scores: scores,
      ),
      1 => _Subjects(onPractice: openPractice, scores: scores),
      2 => _Practice(
        key: ValueKey(subjectId),
        subjectId: subjectId,
        onScore: saveScore,
      ),
      _ => _Profile(
        scores: scores,
        firebaseReady: widget.firebaseReady,
        firebaseError: widget.firebaseError,
      ),
    };
    const destinations = <NavigationDestination>[
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Главная'),
      NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        label: 'Предметы',
      ),
      NavigationDestination(icon: Icon(Icons.quiz_outlined), label: 'Практика'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профиль'),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: arnaPaper,
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_stories_rounded, color: arnaForest),
                SizedBox(width: 8),
                Text(
                  'ARNA',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                  ),
                ),
                SizedBox(width: 8),
                Text('Mini', style: TextStyle(fontSize: 14, color: arnaForest)),
              ],
            ),
            actions: [
              InkWell(
                key: const Key('cat-logo'),
                onTap: catTap,
                child: AnimatedRotation(
                  turns: catTilt ? .06 : -.06,
                  duration: const Duration(milliseconds: 180),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Image.asset(
                      'assets/images/cat.png',
                      width: 44,
                      height: 44,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                NavigationRail(
                  backgroundColor: arnaPaper,
                  selectedIndex: tab,
                  extended: constraints.maxWidth > 1100,
                  onDestinationSelected: (value) => setState(() => tab = value),
                  destinations: destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: d.icon,
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: page,
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  backgroundColor: arnaPaper,
                  selectedIndex: tab,
                  onDestinationSelected: (value) => setState(() => tab = value),
                  destinations: destinations,
                ),
        );
      },
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({
    required this.onPractice,
    required this.onSubjects,
    required this.scores,
  });
  final ValueChanged<String> onPractice;
  final VoidCallback onSubjects;
  final Map<String, int> scores;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 650;
      return ListView(
        children: [
          SizedBox(
            height: compact ? 610 : 620,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: compact ? 330 : 620,
                  child: Image.asset(
                    'assets/images/arna/astana.webp',
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: compact
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0, .38, .68, 1],
                              colors: [
                                Color(0x11F4F5ED),
                                Color(0x77F4F5ED),
                                arnaPaper,
                                arnaPaper,
                              ],
                            )
                          : const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: [0, .43, .82, 1],
                              colors: [
                                arnaPaper,
                                Color(0xF2F4F5ED),
                                Color(0x77F4F5ED),
                                Color(0x22F4F5ED),
                              ],
                            ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, .65, 1],
                        colors: const [
                          Colors.transparent,
                          Color(0x00F4F5ED),
                          arnaPaper,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: compact ? 228 : 100,
                  left: compact ? 20 : 38,
                  right: compact ? 20 : null,
                  width: compact ? null : 610,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ПОДГОТОВКА К ЕНТ',
                        style: TextStyle(
                          color: arnaForest.withValues(alpha: .72),
                          fontSize: 12,
                          letterSpacing: 2.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Узнай, сколько\nнаберёшь на ЕНТ',
                        style: TextStyle(
                          color: const Color(0xFF1B3024),
                          fontSize: compact ? 41 : 68,
                          height: 1.0,
                          letterSpacing: -2.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Короткие уроки и задания помогают увидеть пробелы и двигаться к цели.',
                        style: TextStyle(
                          color: const Color(0xFF34483A),
                          fontSize: compact ? 16 : 19,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => onPractice('math'),
                        style: FilledButton.styleFrom(
                          backgroundColor: arnaForest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 15,
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Решить задания'),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: compact ? 12 : 38,
                  right: compact ? 12 : 38,
                  bottom: compact ? 12 : 24,
                  child: Row(
                    children: [
                      Expanded(
                        child: _ExamPickerCard(
                          'ЕНТ',
                          'Готовиться',
                          true,
                          onSubjects,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: _ExamPickerCard('SAT', 'Скоро', false, null),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: _ExamPickerCard('ЕГЭ', 'Скоро', false, null),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 18 : 38,
              22,
              compact ? 18 : 38,
              32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Heading('Продолжить подготовку'),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      SizedBox(
                        height: compact ? 300 : 285,
                        width: double.infinity,
                        child: Image.asset(
                          'assets/images/arna/study-desk-hero-1280.webp',
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: const [
                                Color(0xEE1B3024),
                                Color(0xBB1B3024),
                                Color(0x221B3024),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ТВОЙ ПЛАН НА СЕГОДНЯ',
                              style: TextStyle(
                                color: Color(0xFFBDDDC1),
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Начни с одной темы',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Пять предметов, короткая теория и разбор каждого ответа.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: onSubjects,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFFCFCF7),
                                foregroundColor: arnaForest,
                              ),
                              child: const Text('Выбрать предмет'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const _Heading('Твой прогресс'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _ActionCard(
                      Icons.menu_book_outlined,
                      '5 предметов',
                      'Короткие уроки',
                      onSubjects,
                    ),
                    _ActionCard(
                      Icons.quiz_outlined,
                      'Практика',
                      'Ответы с разбором',
                      () => onPractice('math'),
                    ),
                    _ActionCard(
                      Icons.insights_outlined,
                      'Лучший результат',
                      '${scores.values.fold<int>(0, (a, b) => a + b)} верных ответов',
                      onSubjects,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const _Heading('Другие направления ARNA'),
                const SizedBox(height: 12),
                _ExamCard(
                  'assets/images/arna/campus.webp',
                  'SAT',
                  'Скоро в мобильном приложении',
                  null,
                ),
                _ExamCard(
                  'assets/images/arna/moscow.webp',
                  'ЕГЭ',
                  'Скоро в мобильном приложении',
                  null,
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _ExamPickerCard extends StatelessWidget {
  const _ExamPickerCard(this.title, this.subtitle, this.selected, this.onTap);
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? arnaForest : arnaPanel,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        constraints: const BoxConstraints(minHeight: 98),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? arnaForest : const Color(0xFFCDD5C9),
          ),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : arnaForest,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: selected
                    ? const Color(0xFFD9E8DB)
                    : const Color(0xFF526558),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontWeight: FontWeight.bold),
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(this.icon, this.title, this.detail, this.onTap);
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: arnaForest, size: 30),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(detail),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ExamCard extends StatelessWidget {
  const _ExamCard(this.image, this.title, this.detail, this.onTap);
  final String image;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 120,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(image, fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xDD1B3024), Color(0x331B3024)],
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(detail, style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionBanner extends StatelessWidget {
  const _SectionBanner({
    required this.image,
    required this.title,
    required this.caption,
  });
  final String image;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: SizedBox(
      height: 190,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(image, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xEE1B3024),
                  Color(0xAA1B3024),
                  Color(0x221B3024),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  caption,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Subjects extends StatelessWidget {
  const _Subjects({required this.onPractice, required this.scores});
  final ValueChanged<String> onPractice;
  final Map<String, int> scores;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const _SectionBanner(
        image: 'assets/images/arna/study-desk-hero-1280.webp',
        title: 'Предметы ЕНТ',
        caption: 'Короткая теория и практика по каждому предмету',
      ),
      const SizedBox(height: 18),
      for (final subject in subjects)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ExpansionTile(
              tilePadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: subject.color.withValues(alpha: .14),
                child: Icon(subject.icon, color: subject.color),
              ),
              title: Text(
                subject.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${subject.subtitle}\nЛучший результат: ${scores[subject.id] ?? 0}',
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Builder(
                    builder: (context) {
                      final lesson = topicLessons.firstWhere(
                        (item) => item.subject == subject.id,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(lesson.summary),
                          const SizedBox(height: 12),
                          for (final point in lesson.points)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline,
                                    size: 20,
                                    color: arnaPurple,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(point)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: () => onPractice(subject.id),
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('К заданиям'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Practice extends StatefulWidget {
  const _Practice({super.key, required this.subjectId, required this.onScore});
  final String subjectId;
  final Future<void> Function(String, int) onScore;
  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  int index = 0;
  int? chosen;
  int correct = 0;
  bool finished = false;
  @override
  Widget build(BuildContext context) {
    final questions = practiceQuestions
        .where((q) => q.subject == widget.subjectId)
        .toList();
    final subject = subjects.firstWhere((s) => s.id == widget.subjectId);
    if (finished) {
      return Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 56,
                  color: arnaPurple,
                ),
                const SizedBox(height: 12),
                Text(
                  '$correct из ${questions.length}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text('Результат по предмету «${subject.title}»'),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => setState(() {
                    index = 0;
                    chosen = null;
                    correct = 0;
                    finished = false;
                  }),
                  child: const Text('Ещё раз'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final question = questions[index];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SectionBanner(
          image: 'assets/images/arna/astana.webp',
          title: subject.title,
          caption: 'Отвечай и сразу смотри разбор',
        ),
        const SizedBox(height: 18),
        Text('Вопрос ${index + 1} из ${questions.length} · ${question.topic}'),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (index + 1) / questions.length,
          minHeight: 7,
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  question.prompt,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < question.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      key: Key('answer-$i'),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.all(16),
                        backgroundColor: chosen == i
                            ? (i == question.correctIndex
                                  ? const Color(0xFFE1F5E5)
                                  : const Color(0xFFFFE7E7))
                            : null,
                      ),
                      onPressed: chosen == null
                          ? () => setState(() {
                              chosen = i;
                              if (i == question.correctIndex) correct++;
                            })
                          : null,
                      child: Text(question.options[i]),
                    ),
                  ),
                if (chosen != null) ...[
                  Text(
                    chosen == question.correctIndex
                        ? 'Верно! Мяу!'
                        : 'Разберём ответ.',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: arnaPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(question.explanation),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      if (index + 1 < questions.length) {
                        setState(() {
                          index++;
                          chosen = null;
                        });
                      } else {
                        await widget.onScore(widget.subjectId, correct);
                        if (mounted) setState(() => finished = true);
                      }
                    },
                    child: Text(
                      index + 1 == questions.length
                          ? 'Показать результат'
                          : 'Следующий вопрос',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({
    required this.scores,
    required this.firebaseReady,
    this.firebaseError,
  });
  final Map<String, int> scores;
  final bool firebaseReady;
  final String? firebaseError;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const _SectionBanner(
        image: 'assets/images/arna/study-desk-hero-1280.webp',
        title: 'Мой профиль',
        caption: 'Путь к цели начинается с маленьких шагов',
      ),
      const SizedBox(height: 18),
      const Text(
        'Результаты короткой практики сохраняются на этом устройстве.',
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Мои результаты',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              for (final s in subjects)
                ListTile(
                  dense: true,
                  leading: Icon(s.icon, color: s.color),
                  title: Text(s.title),
                  trailing: Text('${scores[s.id] ?? 0}'),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      if (!firebaseReady)
        AuthPage(firebaseReady: firebaseReady, firebaseError: firebaseError),
      if (firebaseReady)
        StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
            if (user == null) {
              return Column(
                children: [
                  AuthPage(
                    firebaseReady: firebaseReady,
                    firebaseError: firebaseError,
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Войдите или зарегистрируйтесь, чтобы сохранить учебный план и открыть ссылки проекта.',
                    ),
                  ),
                ],
              );
            }
            final document = FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthPage(
                  firebaseReady: firebaseReady,
                  firebaseError: firebaseError,
                ),
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: document.snapshots(),
                  builder: (context, planSnapshot) {
                    if (planSnapshot.hasError) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Не удалось загрузить сохранённый план. Проверьте подключение.',
                          ),
                        ),
                      );
                    }
                    final plan = planSnapshot.data?.data()?['entPlan'];
                    if (plan is! Map) return const SizedBox.shrink();
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'План сохранён для ${plan['name'] ?? user.email}. Предмет: ${plan['profileSubject'] ?? 'не выбран'}.',
                        ),
                      ),
                    );
                  },
                ),
                EntRegistrationPage(
                  key: ValueKey(user.uid),
                  user: user,
                  onSave: (answers) async {
                    if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
                      throw StateError('Сеанс изменился. Войдите заново.');
                    }
                    await document.set({
                      'entPlan': answers,
                      'updatedAt': FieldValue.serverTimestamp(),
                    }, SetOptions(merge: true));
                  },
                ),
                const SizedBox(height: 12),
                CourseLinks(
                  onGit: () => _openProfileLink(
                    context,
                    'https://github.com/rodionroslakovv-eng/dart-flutter-lab',
                  ),
                  onSmolgu: () =>
                      _openProfileLink(context, 'https://smolgu.ru/'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Аккаунт и учебный план хранятся в Firebase. Результаты практики остаются на этом устройстве; с основным ARNA Tutor синхронизации нет.',
                ),
              ],
            );
          },
        ),
    ],
  );
}

Future<void> _openProfileLink(BuildContext context, String url) async {
  final opened = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Не удалось открыть ссылку')));
  }
}
