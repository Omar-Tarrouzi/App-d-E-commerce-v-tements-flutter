import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'ajout.dart';
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isLoading = false;
  String? _error;

Future<void> _signIn() async {
  final login = _email.text.trim();
  final password = _password.text;

  if (login.isEmpty || password.isEmpty) {
    setState(() => _error = 'Renseignez le login et le mot de passe.');
    return;
  }

  setState(() {
    _isLoading = true;
    _error = null;
  });

  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: login,
      password: password,
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const NextPage(),
      ),
    );
  } on FirebaseAuthException catch (error) {
    debugPrint('Échec de connexion Firebase (${error.code})');

    if (!mounted) return;
    setState(() => _error = 'Connexion impossible. Vérifiez vos identifiants.');
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}
@override
Widget build(BuildContext context) {
  final error = _error;

  return Scaffold(
    appBar: AppBar(title: const Text('TP2 Clothes')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Login'),
        ),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        if (error != null) Text(error),
        ElevatedButton(
          onPressed: _isLoading ? null : _signIn,
          child: const Text('Se connecter'),
        ),
      ],
    ),
  );
}

@override
void dispose() {
  _email.dispose();
  _password.dispose();
  super.dispose();
}}
class NextPage extends StatelessWidget {
  const NextPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TP2 Clothes')),
      body: Center(child: ElevatedButton(
        onPressed: (){
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder:(_)=> const AjoutPage(),
            ),
          );
        },
        child: const Text ('Ajoiter un vetement'),
      ))
    );
  }
}