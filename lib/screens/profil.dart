import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key, required this.onAjouterVetement});

  final VoidCallback onAjouterVetement;

  @override
  State<ProfilPage> createState() => ProfilPageState();
}

class ProfilPageState extends State<ProfilPage> {
  final _utilisateur = FirebaseAuth.instance.currentUser;

  final _password = TextEditingController();
  final _anniversaire = TextEditingController();
  final _adresse = TextEditingController();
  final _codePostal = TextEditingController();
  final _ville = TextEditingController();

  bool _chargement = true;
  bool _occupe = false;
  String? _erreurLecture;

  DocumentReference<Map<String, dynamic>> _profil(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    final utilisateur = _utilisateur;

    if (utilisateur == null) {
      setState(() {
        _erreurLecture = 'Connectez-vous pour voir votre profil.';
        _chargement = false;
      });
      return;
    }

    try {
      final document = await _profil(utilisateur.uid).get();

      if (!mounted) return;
      final data = document.data();

      _anniversaire.text = data?['anniversaire']?.toString() ?? '';
      _adresse.text = data?['adresse']?.toString() ?? '';
      _codePostal.text = data?['codePostal']?.toString() ?? '';
      _ville.text = data?['ville']?.toString() ?? '';
    } on FirebaseException catch (error) {
      debugPrint('Lecture du profil : ${error.code}');
      if (mounted) {
        setState(() => _erreurLecture = 'Impossible de charger le profil.');
      }
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  Future<void> _valider() async {
    final utilisateur = _utilisateur;
    if (utilisateur == null || _occupe) return;
    final anniversaire = _anniversaire.text.trim();

if (anniversaire.isNotEmpty) {
  final format = RegExp(r'^([0-9]{2})/([0-9]{2})/([0-9]{4})$');
  final resultat = format.firstMatch(anniversaire);

  if (resultat == null) {
    _message('Saisissez la date au format JJ/MM/AAAA.');
    return;
  }

  final jour = int.parse(resultat.group(1)!);
  final mois = int.parse(resultat.group(2)!);
  final annee = int.parse(resultat.group(3)!);
  final date = DateTime(annee, mois, jour);

  final dateValide = annee > 0 &&
      date.year == annee &&
      date.month == mois &&
      date.day == jour;

  if (!dateValide || date.isAfter(DateTime.now())) {
    _message('Saisissez une date de naissance valide, au plus tard aujourd’hui.');
    return;
  }
}

    final nouveauPassword = _password.text;
    var profilSauvegarde = false;
    setState(() => _occupe = true);

    try {
      await _profil(utilisateur.uid).set({
        'anniversaire': _anniversaire.text.trim(),
        'adresse': _adresse.text.trim(),
        'codePostal': _codePostal.text,
        'ville': _ville.text.trim(),
      }, SetOptions(merge: true));
      profilSauvegarde = true;

      if (nouveauPassword.isNotEmpty) {
        await utilisateur.updatePassword(nouveauPassword);
      }

      if (!mounted) return;
      _password.clear();
      _message('Profil sauvegardé.');
    } on FirebaseException catch (error) {
      debugPrint('Sauvegarde du profil : ${error.plugin}/${error.code}');
      if (!mounted) return;

      if (!profilSauvegarde) {
        _message('Impossible de sauvegarder le profil.');
      } else if (error.code == 'requires-recent-login') {
        _message('Profil sauvegardé. Reconnectez-vous pour changer le mot de passe.');
      } else {
        _message('Profil sauvegardé. Mot de passe non modifié.');
      }
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> seDeconnecter() async {
    if (_occupe) return;
    setState(() => _occupe = true);

    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    } on FirebaseAuthException catch (error) {
      debugPrint('Déconnexion : ${error.code}');
      if (mounted) _message('Impossible de se déconnecter.');
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texte)),
    );
  }

  @override
  void dispose() {
    _password.dispose();
    _anniversaire.dispose();
    _adresse.dispose();
    _codePostal.dispose();
    _ville.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    final erreur = _erreurLecture;
  return Material(
    color: Theme.of(context).scaffoldBackgroundColor,
  child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (erreur != null)
          Text(erreur)
        else ...[
          Text('Compte', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          TextFormField(
            initialValue: _utilisateur?.email ?? '',
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Login'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              hintText: 'Laisser vide pour conserver le mot de passe',
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _anniversaire,
            decoration: const InputDecoration(
              labelText: 'Anniversaire',
              hintText: 'JJ/MM/AAAA',
            ),
          ),
          const SizedBox(height: 28),
          Text('Adresse', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          TextField(
            controller: _adresse,
            decoration: const InputDecoration(labelText: 'Adresse'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _codePostal,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Code postal'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _ville,
            decoration: const InputDecoration(labelText: 'Ville'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _occupe ? null : _valider,
            child: const Text('Valider'),
          ),
        ],
        if (erreur == null) const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _occupe ? null : widget.onAjouterVetement,
          child: const Text('Ajouter un vêtement'),
        ),
      ],),
    );
  }
}