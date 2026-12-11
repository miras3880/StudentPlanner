import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class CloudScreen extends StatefulWidget {
  const CloudScreen({super.key});
  @override
  State<CloudScreen> createState() => _CloudState();
}

class _CloudState extends State<CloudScreen> {
  static Future<FirebaseApp> connect() async {
    if (Firebase.apps.isNotEmpty) return Firebase.app();
    const host = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
    if (host.isEmpty) return Firebase.initializeApp();
    final app = await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: '1:123456789:android:0123456789abcdef',
        messagingSenderId: '123456789',
        projectId: 'demo-studentplanner',
      ),
    );
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    return app;
  }

  late final connection = connect();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Бұлттағы оқу мақсаттары')),
    body: FutureBuilder<FirebaseApp>(
      future: connection,
      builder: (context, s) {
        if (s.hasError)
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Firebase байланысы бапталмаған. Жобаның README файлындағы Firebase бөлімін қараңыз.',
            ),
          );
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, auth) {
            if (auth.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            final user = auth.data;
            return user == null
                ? const _Login()
                : _Goals(key: ValueKey(user.uid), user: user);
          },
        );
      },
    ),
  );
}

class _Login extends StatefulWidget {
  const _Login();
  @override
  State<_Login> createState() => _LoginState();
}

class _LoginState extends State<_Login> {
  final email = TextEditingController(), password = TextEditingController();
  final form = GlobalKey<FormState>();
  bool register = false, busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      if (register) {
        await auth.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = 'Әрекет орындалмады (${e.code}).');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextFormField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Электрондық пошта'),
          validator: (v) =>
              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
              ? null
              : 'Пошта мекенжайын тексеріңіз',
        ),
        TextFormField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Құпиясөз'),
          validator: (v) =>
              (v?.length ?? 0) < 6 ? 'Кемінде 6 таңба енгізіңіз' : null,
        ),
        if (error != null) Text(error!),
        FilledButton(
          onPressed: busy ? null : submit,
          child: Text(register ? 'Тіркелу' : 'Кіру'),
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => setState(() {
                  register = !register;
                  error = null;
                }),
          child: Text(register ? 'Аккаунтым бар' : 'Жаңа аккаунт ашу'),
        ),
      ],
    ),
  );
}

class _Goals extends StatelessWidget {
  const _Goals({super.key, required this.user});
  final User user;
  Future<void> run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Әрекет орындалмады (${e.code})')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('goals');
    Future<void> edit([DocumentSnapshot<Map<String, dynamic>>? doc]) async {
      String value = doc?.data()?['title'] as String? ?? '';
      final result = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(doc == null ? 'Оқу мақсатын қосу' : 'Мақсатты өзгерту'),
          content: TextFormField(
            initialValue: value,
            maxLength: 160,
            autofocus: true,
            onChanged: (s) => value = s,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () {
                if (value.trim().isNotEmpty) Navigator.pop(ctx, value.trim());
              },
              child: const Text('Сақтау'),
            ),
          ],
        ),
      );
      if (result == null || !context.mounted) return;
      await run(context, () async {
        if (doc == null) {
          await goals.add({'title': result, 'done': false});
        } else {
          await doc.reference.update({'title': result});
        }
      });
    }

    return Column(
      children: [
        ListTile(
          title: Text(user.email ?? ''),
          trailing: TextButton(
            onPressed: () => run(context, FirebaseAuth.instance.signOut),
            child: const Text('Шығу'),
          ),
        ),
        FilledButton.icon(
          onPressed: () => edit(),
          icon: const Icon(Icons.add),
          label: const Text('Оқу мақсаты'),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: goals.orderBy('title').snapshots(),
            builder: (ctx, s) {
              if (s.hasError)
                return const Center(
                  child: Text('Мақсаттарды жүктеу мүмкін болмады.'),
                );
              if (!s.hasData)
                return const Center(child: CircularProgressIndicator());
              final docs = s.requireData.docs;
              if (docs.isEmpty)
                return const Center(
                  child: Text('Алғашқы оқу мақсатын қосыңыз'),
                );
              return ListView(
                children: [
                  for (final doc in docs)
                    ListTile(
                      title: Text(doc.data()['title'] as String),
                      onTap: () => edit(doc),
                      leading: Checkbox(
                        value: doc.data()['done'] as bool,
                        onChanged: (v) => run(
                          context,
                          () => doc.reference.update({'done': v}),
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Жою',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => run(context, doc.reference.delete),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
