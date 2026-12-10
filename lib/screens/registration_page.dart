import 'package:flutter/material.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  DateTime? date;
  TimeOfDay? time;
  String format = 'Очно';
  String? topic;
  double experience = 2;
  bool reminders = true;
  bool consent = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null && mounted) setState(() => date = selected);
  }

  Future<void> chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (selected != null && mounted) setState(() => time = selected);
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (date == null || time == null || topic == null || !consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Выберите дату, время и тему, затем подтвердите согласие',
          ),
        ),
      );
      return;
    }
    final answer = <String, String>{
      'Имя': name.text.trim(),
      'Email': email.text.trim(),
      'Дата':
          '${date!.day.toString().padLeft(2, '0')}.${date!.month.toString().padLeft(2, '0')}.${date!.year}',
      'Время': time!.format(context),
      'Формат': format,
      'Тема': topic!,
      'Уровень': '${experience.round()} из 5',
      'Напоминания': reminders ? 'Да' : 'Нет',
      'Согласие': 'Да',
    };
    final summary = answer.entries
        .map((item) => '${item.key}: ${item.value}')
        .join('\n');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Данные регистрации'),
        content: SingleChildScrollView(child: SelectableText(summary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Регистрация на мероприятие',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text(
        'Восемь вопросов и разные виджеты. После отправки все ответы появятся в окне.',
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('registration-name'),
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: '1. Имя',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Введите имя'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: '2. Email',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (value) => value != null && value.contains('@')
                      ? null
                      : 'Введите email',
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: chooseDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    date == null
                        ? '3. Выбрать дату'
                        : '3. Дата: ${date!.day}.${date!.month}.${date!.year}',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: chooseTime,
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    time == null
                        ? '4. Выбрать время'
                        : '4. Время: ${time!.format(context)}',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '5. Формат участия',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                RadioGroup<String>(
                  groupValue: format,
                  onChanged: (value) => setState(() => format = value!),
                  child: const Column(
                    children: [
                      RadioListTile<String>(title: Text('Очно'), value: 'Очно'),
                      RadioListTile<String>(
                        title: Text('Онлайн'),
                        value: 'Онлайн',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: topic,
                  decoration: const InputDecoration(
                    labelText: '6. Интересующая тема',
                  ),
                  items:
                      const [
                            'Dart',
                            'Flutter',
                            'Firebase',
                            'Разработка приложений',
                          ]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => setState(() => topic = value),
                ),
                const SizedBox(height: 16),
                Text('7. Уровень подготовки: ${experience.round()} из 5'),
                Slider(
                  value: experience,
                  min: 0,
                  max: 5,
                  divisions: 5,
                  label: '${experience.round()}',
                  onChanged: (value) => setState(() => experience = value),
                ),
                SwitchListTile(
                  title: const Text('8. Напоминания о событии'),
                  value: reminders,
                  onChanged: (value) => setState(() => reminders = value),
                ),
                CheckboxListTile(
                  title: const Text(
                    'Согласен на обработку ответов в этом демонстрационном приложении',
                  ),
                  value: consent,
                  onChanged: (value) =>
                      setState(() => consent = value ?? false),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('submit-registration'),
                  onPressed: submit,
                  icon: const Icon(Icons.send),
                  label: const Text('Отправить'),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
