import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.firebaseReady, this.firebaseError});

  final bool firebaseReady;
  final String? firebaseError;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false;
  bool busy = false;
  String? message;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> authenticate() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      if (register) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => message = _authMessage(error));
    } catch (error) {
      if (mounted) setState(() => message = 'Ошибка подключения: $error');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resetPassword() async {
    if (!email.text.contains('@')) {
      setState(() => message = 'Сначала введите email');
      return;
    }
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.text.trim(),
      );
      if (mounted) {
        setState(
          () => message = 'Если адрес зарегистрирован, письмо для восстановления отправлено.',
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => message = _authMessage(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _authMessage(FirebaseAuthException error) => switch (error.code) {
    'invalid-email' => 'Проверьте адрес email.',
    'email-already-in-use' => 'Этот email уже зарегистрирован.',
    'weak-password' => 'Пароль слишком короткий.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Неверный email или пароль.',
    'network-request-failed' => 'Нет подключения к сети.',
    _ => error.message ?? 'Не удалось выполнить вход.',
  };

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(20),
    children: [
      Text('Аккаунт', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text('Вход, регистрация и восстановление доступа по email.'),
      const SizedBox(height: 18),
      if (!widget.firebaseReady)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.settings_suggest, size: 38),
                const SizedBox(height: 12),
                const Text(
                  'Нужно подключить Firebase проект',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Создайте Firebase проект, включите Email/Password в Authentication и укажите параметры приложения при запуске. Инструкция есть в README репозитория.',
                ),
                if (widget.firebaseError != null) ...[
                  const SizedBox(height: 12),
                  SelectableText(widget.firebaseError!),
                ],
              ],
            ),
          ),
        )
      else
        StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final user = snapshot.data;
            if (user != null) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_user, size: 42),
                      const SizedBox(height: 12),
                      const Text(
                        'Вы вошли',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(user.email ?? user.uid),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        icon: const Icon(Icons.logout),
                        label: const Text('Выйти'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        register ? 'Создать аккаунт' : 'Войти',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (value) =>
                            value != null && value.contains('@')
                            ? null
                            : 'Введите email',
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: password,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Пароль'),
                        validator: (value) => value != null && value.length >= 6
                            ? null
                            : 'Минимум 6 символов',
                      ),
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          message!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: busy ? null : authenticate,
                        child: Text(register ? 'Зарегистрироваться' : 'Войти'),
                      ),
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => setState(() {
                                register = !register;
                                message = null;
                              }),
                        child: Text(
                          register
                              ? 'Уже есть аккаунт? Войти'
                              : 'Создать аккаунт',
                        ),
                      ),
                      if (!register)
                        TextButton(
                          onPressed: busy ? null : resetPassword,
                          child: const Text('Забыли пароль?'),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );
}
