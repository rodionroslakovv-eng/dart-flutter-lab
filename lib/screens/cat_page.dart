import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CatPage extends StatefulWidget {
  const CatPage({super.key});

  @override
  State<CatPage> createState() => _CatPageState();
}

class _CatPageState extends State<CatPage> {
  static const initialLabel = 'Привет, Flutter!';
  bool showCatLabel = false;

  Future<void> openLink(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final catHeight = constraints.maxHeight < 480 ? 150.0 : 260.0;
        return Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 310),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Первое приложение Flutter',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Точное задание курса: метка слева, ссылка по центру, ссылка справа и кот в 42 px от низа.',
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        showCatLabel ? 'Это котик' : initialLabel,
                        key: const Key('cat-label'),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.center,
                      child: FilledButton.icon(
                        onPressed: () => openLink(
                          'https://github.com/rodionroslakovv-eng/dart-flutter-lab',
                        ),
                        icon: const Icon(Icons.code),
                        label: const Text('Git проекта'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => openLink('https://smolgu.ru/'),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('СмолГУ'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 42,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Кот. Нажмите, чтобы изменить текст',
                  child: GestureDetector(
                    key: const Key('cat-image'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => showCatLabel = !showCatLabel),
                    child: SizedBox(
                      width: catHeight,
                      height: catHeight,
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
