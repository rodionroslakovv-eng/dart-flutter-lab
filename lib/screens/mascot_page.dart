import 'dart:math' as math;

import 'package:flutter/material.dart';

const _forest = Color(0xFF214534);
const _paper = Color(0xFFF4F5ED);
const _panel = Color(0xFFFCFCF7);

/// The cat exercise from lesson 1.7, presented as ARNA Mini's study mascot.
/// The 42 px offset is measured from the bottom edge of this page's content.
class MascotPage extends StatefulWidget {
  const MascotPage({super.key});

  @override
  State<MascotPage> createState() => _MascotPageState();
}

class _MascotPageState extends State<MascotPage> {
  static const _originalLabel = 'Твой помощник в подготовке';
  bool showCatLabel = false;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final catSize = math.min(
          260.0,
          math.max(130.0, constraints.maxHeight * .42),
        );
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_paper, Color(0xFFE4EBD9)],
                  ),
                ),
                child: const Align(
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.pets_outlined,
                    size: 330,
                    color: Color(0x11214534),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 22,
              left: 0,
              right: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    showCatLabel ? 'Это котик' : _originalLabel,
                    key: const Key('mascot-label'),
                    style: const TextStyle(
                      color: _forest,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Нажми на кота — он напомнит, что к цели ведёт каждое занятие.',
                    style: TextStyle(fontSize: 16, color: Color(0xFF46584B)),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 42,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Кот. Нажмите, чтобы изменить подпись',
                  child: GestureDetector(
                    key: const Key('mascot-image'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => showCatLabel = !showCatLabel),
                    child: SizedBox(
                      width: catSize,
                      height: catSize,
                      child: Image.asset(
                        'assets/images/cat.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Display this only after registration, inside the profile screen.
class CourseLinks extends StatelessWidget {
  const CourseLinks({super.key, required this.onGit, required this.onSmolgu});

  final VoidCallback onGit;
  final VoidCallback onSmolgu;

  @override
  Widget build(BuildContext context) => Card(
    color: _panel,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final git = FilledButton.icon(
            key: const Key('course-git-link'),
            onPressed: onGit,
            icon: const Icon(Icons.code),
            label: const Text('Git проекта'),
          );
          final smolgu = OutlinedButton.icon(
            key: const Key('course-smolgu-link'),
            onPressed: onSmolgu,
            icon: const Icon(Icons.open_in_new),
            label: const Text('СмолГУ'),
          );
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ссылки проекта',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                git,
                const SizedBox(height: 8),
                smolgu,
              ],
            );
          }
          return SizedBox(
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Ссылки проекта',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Align(alignment: Alignment.center, child: git),
                Align(alignment: Alignment.centerRight, child: smolgu),
              ],
            ),
          );
        },
      ),
    ),
  );
}
