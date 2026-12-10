import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// An ENT study-plan questionnaire owned by the signed-in Firebase user.
class EntRegistrationPage extends StatefulWidget {
  const EntRegistrationPage({
    super.key,
    required this.user,
    required this.onSave,
  });

  final User? user;
  final Future<void> Function(Map<String, dynamic>) onSave;

  @override
  State<EntRegistrationPage> createState() => _EntRegistrationPageState();
}

class _EntRegistrationPageState extends State<EntRegistrationPage> {
  static const forest = Color(0xFF214534);
  static const panel = Color(0xFFFCFCF7);

  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final age = TextEditingController();
  DateTime? examDate;
  TimeOfDay? studyTime;
  String format = 'Самостоятельно';
  String? profileSubject;
  double level = 2;
  bool reminders = true;
  bool consent = false;
  bool saving = false;
  String? errorMessage;

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final chosen = await showDatePicker(
      context: context,
      initialDate: examDate ?? today.add(const Duration(days: 30)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
    );
    if (chosen != null && mounted) setState(() => examDate = chosen);
  }

  Future<void> pickTime() async {
    final chosen = await showTimePicker(
      context: context,
      initialTime: studyTime ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (chosen != null && mounted) setState(() => studyTime = chosen);
  }

  String formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  Future<void> submit() async {
    if (widget.user == null || saving) return;
    final textValid = formKey.currentState?.validate() ?? false;
    if (!textValid ||
        examDate == null ||
        studyTime == null ||
        profileSubject == null ||
        !consent) {
      setState(
        () => errorMessage = 'Заполните имя и возраст, выберите дату, время и предмет, подтвердите согласие.',
      );
      return;
    }

    final answers = <String, dynamic>{
      'name': name.text.trim(),
      'age': int.parse(age.text.trim()),
      'examDate': DateUtils.dateOnly(examDate!).toIso8601String(),
      'studyTime':
          '${studyTime!.hour.toString().padLeft(2, '0')}:${studyTime!.minute.toString().padLeft(2, '0')}',
      'format': format,
      'profileSubject': profileSubject!,
      'level': level.round(),
      'reminders': reminders,
      'consent': consent,
    };

    setState(() {
      saving = true;
      errorMessage = null;
    });
    try {
      await widget.onSave(answers);
      if (!mounted) return;
      final summary = [
        'Аккаунт: ${widget.user!.email ?? widget.user!.uid}',
        'Имя: ${answers['name']}',
        'Возраст: ${answers['age']}',
        'Дата ЕНТ: ${formatDate(examDate!)}',
        'Удобное время: ${studyTime!.format(context)}',
        'Формат: ${answers['format']}',
        'Профильный предмет: ${answers['profileSubject']}',
        'Уровень: ${answers['level']} из 5',
        'Напоминания: ${reminders ? 'Да' : 'Нет'}',
        'Согласие: ${consent ? 'Да' : 'Нет'}',
      ].join('\n');
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Учебный план сохранён'),
          content: SingleChildScrollView(child: SelectableText(summary)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Готово'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => errorMessage = 'Не удалось сохранить учебный план. Проверьте подключение и повторите попытку.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Мой учебный план',
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(fontWeight: FontWeight.w800, color: forest),
      ),
      const SizedBox(height: 8),
      const Text(
        'Расскажи, как готовишься к ЕНТ. План будет сохранён в твоём аккаунте.',
      ),
      const SizedBox(height: 16),
      if (widget.user == null)
        Card(
          color: const Color(0xFFE8EDE3),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: forest),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Войди или зарегистрируйся в профиле, чтобы сохранить план.',
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 12),
      Card(
        color: panel,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('plan-name'),
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: '1. Как тебя зовут?',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Укажи имя'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('plan-age'),
                  controller: age,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '2. Сколько тебе лет?',
                    prefixIcon: Icon(Icons.numbers),
                  ),
                  validator: (value) {
                    final number = int.tryParse(value?.trim() ?? '');
                    return number == null || number < 10 || number > 99
                        ? 'Укажи возраст от 10 до 99'
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  key: const Key('plan-date'),
                  onPressed: pickDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    examDate == null
                        ? '3. Выбрать дату ЕНТ'
                        : '3. Дата ЕНТ: ${formatDate(examDate!)}',
                  ),
                ),
                OutlinedButton.icon(
                  key: const Key('plan-time'),
                  onPressed: pickTime,
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text(
                    studyTime == null
                        ? '4. Удобное время занятий'
                        : '4. Время: ${studyTime!.format(context)}',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '5. Формат подготовки',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                RadioGroup<String>(
                  groupValue: format,
                  onChanged: (value) => setState(() => format = value!),
                  child: const Column(
                    children: [
                      RadioListTile<String>(
                        title: Text('Самостоятельно'),
                        value: 'Самостоятельно',
                      ),
                      RadioListTile<String>(
                        title: Text('С преподавателем'),
                        value: 'С преподавателем',
                      ),
                      RadioListTile<String>(
                        title: Text('Смешанно'),
                        value: 'Смешанно',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: const Key('plan-subject'),
                  initialValue: profileSubject,
                  decoration: const InputDecoration(
                    labelText: '6. Профильный предмет',
                  ),
                  items:
                      const [
                            'Математика',
                            'Физика',
                            'Биология',
                            'История Казахстана',
                          ]
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => setState(() => profileSubject = value),
                ),
                const SizedBox(height: 18),
                Text('7. Твой уровень подготовки: ${level.round()} из 5'),
                Slider(
                  key: const Key('plan-level'),
                  value: level,
                  min: 0,
                  max: 5,
                  divisions: 5,
                  label: '${level.round()}',
                  onChanged: (value) => setState(() => level = value),
                ),
                SwitchListTile(
                  key: const Key('plan-reminders'),
                  title: const Text('8. Напоминать о занятиях'),
                  value: reminders,
                  onChanged: (value) => setState(() => reminders = value),
                ),
                CheckboxListTile(
                  key: const Key('plan-consent'),
                  title: const Text(
                    'Согласен сохранить эти ответы в своём аккаунте',
                  ),
                  value: consent,
                  onChanged: (value) =>
                      setState(() => consent = value ?? false),
                ),
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('plan-submit'),
                  onPressed: widget.user == null || saving ? null : submit,
                  icon: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    saving ? 'Сохраняем...' : 'Сохранить учебный план',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
