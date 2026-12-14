import 'package:material_ui/material_ui.dart';

import 'data/store.dart';

const ink = Color(0xff132f38),
    mint = Color(0xffbbf6cf),
    teal = Color(0xff006c60);
const gap = SizedBox(height: 18);
const icons = [
  Icons.build_outlined,
  Icons.computer,
  Icons.camera_alt_outlined,
  Icons.brush_outlined,
  Icons.school_outlined,
];
const labels = ['Repair', 'Technology', 'Photo', 'Design', 'Tutoring'];
const headline = TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.w800,
  color: ink,
  letterSpacing: -1,
);

class Servio extends StatelessWidget {
  final Store store;
  final bool preview;
  late final Stream<String?> sessions = store.sessions;
  Servio(this.store, {super.key, this.preview = false});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Servio',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
      scaffoldBackgroundColor: const Color(0xfff3f7f5),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 54)),
      ),
    ),
    home: StreamBuilder<String?>(
      stream: sessions,
      builder: (context, s) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text(
            'Servio',
            style: TextStyle(fontWeight: FontWeight.w900, color: ink),
          ),
          leading: const Icon(Icons.layers_rounded, color: teal, size: 34),
          titleSpacing: 0,
          actions: [
            if (s.data != null)
              TextButton.icon(
                onPressed: () async {
                  try {
                    await store.logout();
                  } catch (_) {
                    if (context.mounted) {
                      notice(context, 'Logout failed. Try again.');
                    }
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
          ],
        ),
        bottomNavigationBar: preview
            ? const SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Local preview  •  Use test credentials only',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : null,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: s.data == null ? 480 : 740),
              child: s.hasError
                  ? const Text('Session unavailable. Restart Servio.')
                  : s.connectionState == ConnectionState.waiting
                  ? const CircularProgressIndicator()
                  : s.data == null
                  ? Access(store)
                  : Services(store, s.data!, key: ValueKey(s.data)),
            ),
          ),
        ),
      ),
    ),
  );
}

void notice(BuildContext c, String message) => ScaffoldMessenger.of(c)
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(message)));

class Access extends StatefulWidget {
  final Store store;
  const Access(this.store, {super.key});
  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  int page = 0;
  bool busy = false;
  String? error;
  String email = '', password = '';
  final form = GlobalKey<FormState>();
  void switchTo(int p) {
    form.currentState?.reset();
    setState(() {
      page = p;
      error = null;
      password = '';
    });
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.store.enter(email, password, page == 1);
      if (mounted) {
        notice(context, page == 1 ? 'Account created.' : 'Welcome back.');
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is StateError
              ? e.message
              : e.toString().contains('email-already-in-use')
              ? 'This email is registered. Try Login.'
              : page == 1
              ? 'Could not register. Check your password and connection.'
              : 'Check your email, password and connection.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final create = page == 1;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page == 0) ...[
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: ink,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    children: [
                      for (int i in [1, 3, 2])
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: i == 3
                              ? const Color(0xffffc6a3)
                              : mint,
                          child: Icon(icons[i], color: ink),
                        ),
                    ],
                  ),
                  const SizedBox(height: 46),
                  const Text(
                    'Your services,\nin one place.',
                    style: TextStyle(
                      fontSize: 36,
                      height: 1.1,
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                  gap,
                  const Text(
                    'Build a personal catalog and keep every offering up to date.',
                    style: TextStyle(color: mint, fontSize: 16),
                  ),
                ],
              ),
            ),
            gap,
            FilledButton.icon(
              onPressed: () => switchTo(1),
              icon: const Icon(Icons.person_add_alt),
              label: const Text('New User Account'),
            ),
            gap,
            OutlinedButton(
              onPressed: () => switchTo(2),
              child: const Padding(
                padding: EdgeInsets.all(15),
                child: Text('Login'),
              ),
            ),
          ] else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Home',
                onPressed: busy ? null : () => switchTo(0),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            gap,
            Text(create ? 'New account' : 'Welcome back', style: headline),
            gap,
            Form(
              key: form,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  TextFormField(
                    key: ValueKey(page),
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    onChanged: (v) => email = v.trim(),
                    validator: (v) =>
                        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(v!.trim())
                        ? null
                        : 'Enter a valid email.',
                  ),
                  gap,
                  TextFormField(
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    onChanged: (v) => password = v,
                    validator: (v) =>
                        v!.length < 6 ? 'Use at least six characters.' : null,
                  ),
                  if (create) ...[
                    gap,
                    TextFormField(
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) => v != password || v!.isEmpty
                          ? 'Passwords must match.'
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            gap,
            FilledButton(
              onPressed: busy ? null : submit,
              child: Text(
                busy
                    ? 'Please wait…'
                    : create
                    ? 'Create account'
                    : 'Login',
              ),
            ),
            TextButton(
              onPressed: busy ? null : () => switchTo(create ? 2 : 1),
              child: Text(
                create ? 'Already registered? Login' : 'New User Account',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class Services extends StatefulWidget {
  final Store store;
  final String uid;
  const Services(this.store, this.uid, {super.key});
  @override
  State<Services> createState() => _ServicesState();
}

class _ServicesState extends State<Services> {
  late final records = widget.store.watch(widget.uid);
  Future<void> edit([Item? old]) async {
    final item = await showDialog<Item>(
      context: context,
      builder: (_) => Editor(old),
    );
    if (item == null || !mounted) return;
    try {
      await widget.store.save(widget.uid, item);
      if (mounted) {
        notice(context, old == null ? 'Service added.' : 'Service updated.');
      }
    } catch (_) {
      if (mounted) {
        notice(context, 'Unable to save. Check access and try again.');
      }
    }
  }

  Future<void> remove(Item item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Delete service?'),
        content: Text(
          'Remove “${item.title}” from your catalog? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade800),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await widget.store.remove(widget.uid, item.id);
      if (mounted) notice(context, 'Service deleted.');
    } catch (_) {
      if (mounted) notice(context, 'Could not delete this service.');
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Item>>(
    stream: records,
    builder: (c, s) {
      final list = s.data ?? [];
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('My services', style: headline),
          gap,
          FilledButton.icon(
            onPressed: () => edit(),
            icon: const Icon(Icons.add),
            label: const Text('Add service'),
          ),
          gap,
          if (s.hasError)
            const Text(
              'Unable to load services. Check your connection and permissions.',
            )
          else if (!s.hasData)
            const Center(child: CircularProgressIndicator())
          else if (list.isEmpty)
            const Column(
              children: [
                SizedBox(height: 80),
                CircleAvatar(
                  radius: 44,
                  backgroundColor: mint,
                  child: Icon(Icons.layers_outlined, size: 44, color: ink),
                ),
                gap,
                Text(
                  'Your catalog is empty',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
                ),
                Text('Add your first service to get started.'),
              ],
            )
          else
            for (final item in list)
              Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: mint,
                            child: Icon(icons[item.icon], color: ink),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                          ),
                        ],
                      ),
                      gap,
                      Text(item.description),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => edit(item),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                          ),
                          IconButton(
                            tooltip: 'Delete service',
                            onPressed: () => remove(item),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      );
    },
  );
}

class Editor extends StatefulWidget {
  final Item? old;
  const Editor(this.old, {super.key});
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final form = GlobalKey<FormState>();
  late String title = widget.old?.title ?? '',
      description = widget.old?.description ?? '';
  late int icon = widget.old?.icon ?? 0;
  String? requiredText(String? v) => v!.trim().isEmpty ? 'Required' : null;
  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.old == null ? 'New service' : 'Edit service'),
    content: SizedBox(
      width: 400,
      child: Form(
        key: form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: title,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Service title'),
              validator: requiredText,
              onChanged: (v) => title = v.trim(),
            ),
            TextFormField(
              initialValue: description,
              maxLength: 400,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: requiredText,
              onChanged: (v) => description = v.trim(),
            ),
            const Text('Service icon'),
            Wrap(
              children: [
                for (int i = 0; i < icons.length; i++)
                  IconButton.filledTonal(
                    tooltip: labels[i],
                    isSelected: i == icon,
                    onPressed: () => setState(() => icon = i),
                    icon: Icon(icons[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (form.currentState!.validate()) {
            Navigator.pop<Item>(context, (
              id: widget.old?.id ?? '',
              title: title,
              description: description,
              icon: icon,
            ));
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
