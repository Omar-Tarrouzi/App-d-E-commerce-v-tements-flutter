import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'ajout.dart';
import 'acheter.dart';
import 'arn_aque_header.dart';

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
    builder: (_) => const AcheterPage(),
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
    const background = Color(0xFFF8F6F2);
    const ink = Color(0xFF22201F);
    const accent = Color(0xFF782D46);
    const outline = Color(0xFFB3AAA6);
    final error = _error;

    const fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: outline),
    );
    const fieldDecoration = InputDecoration(
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: accent, width: 2),
      ),
      floatingLabelStyle: TextStyle(color: accent),
      filled: true,
      fillColor: Colors.white,
    );

    return Scaffold(
      backgroundColor: background,
      appBar: const ArnAqueHeader(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Connexion',
                        style: TextStyle(
                          color: ink,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        decoration: fieldDecoration.copyWith(
                          labelText: 'Login',
                          hintText: 'Adresse e-mail',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: fieldDecoration.copyWith(
                          labelText: 'Password',
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 16),
                        Semantics(
                          liveRegion: true,
                          child: Text(error, style: const TextStyle(color: accent)),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _isLoading ? null : _signIn,
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _isLoading ? 'Connexion en cours…' : 'Se connecter',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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
      appBar: const ArnAqueHeader(),
      body: Center(child: ElevatedButton(
        onPressed: (){
          Navigator.of(context).pushReplacement(
  MaterialPageRoute<void>(
    builder: (_) => const AcheterPage(),
  ),
);
        },
        child: const Text ('Ajoiter un vetement'),
      ))
    );
  }
}