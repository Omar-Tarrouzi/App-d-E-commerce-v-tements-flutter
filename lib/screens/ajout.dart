import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'arn_aque_header.dart';

class AjoutPage extends StatefulWidget {
  const AjoutPage({super.key});

  @override
  State<AjoutPage> createState() => _AjoutPageState();
}

class _AjoutPageState extends State<AjoutPage> {
  final _titre = TextEditingController();
  final _taille = TextEditingController();
  final _marque = TextEditingController();
  final _prix = TextEditingController();
  bool _isClassifying = false;
  String? _imageError;
  Uint8List? _imageBytes;
  String? _categorie;

 Future<void> _choisirImage() async {
  if (_isClassifying) return;

  setState(() {
    _isClassifying = true;
    _imageError = null;
  });

  try {
    final fichier = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (fichier == null || !mounted) return;

    setState(() {
      _imageBytes = null;
      _categorie = null;
    });

    final bytes = await fichier.readAsBytes();
    if (!mounted) return;
    setState(() => _imageBytes = bytes);

    final categorie = await _classerImage(bytes, fichier.name);
    if (!mounted) return;
    setState(() => _categorie = categorie);
  } catch (error) {
    debugPrint('Erreur image ou classification : $error');
    if (!mounted) return;
    setState(() {
      _imageError = 'Impossible de classer cette image. Réessayez.';
    });
  } finally {
    if (mounted) {
      setState(() => _isClassifying = false);
    }
  }
}
bool _isSaving = false;

late final _document =
    FirebaseFirestore.instance.collection('clothes').doc();

Future<void> _ajouter() async {
  if (_isSaving || _isClassifying) return;

  final image = _imageBytes;
  final categorie = _categorie;
  final titre = _titre.text.trim();
  final taille = _taille.text.trim();
  final marque = _marque.text.trim();
  final prix = int.tryParse(_prix.text);
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Connectez-vous avant de sauvegarder.')),
    );
    return;
  }

  if (image == null || categorie == null || titre.isEmpty ||
      taille.isEmpty || marque.isEmpty || prix == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Complétez tous les champs.')),
    );
    return;
  }

  setState(() => _isSaving = true);
  if (image.lengthInBytes > 700 * 1024) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Choisissez une image de 700 Ko maximum.')),
  );
  return;
}

  try {
    

    await _document.set({
      'Titre': titre,
      'Catégorie': categorie,
      'Taille': taille,
      'Marque': marque,
      'Prix': prix,
      'Image': Blob(image),
    });

    if (!mounted) return;
    Navigator.of(context).pop();
  } on FirebaseException catch (error) {
    debugPrint('Sauvegarde échouée (${error.plugin}/${error.code})');
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Impossible de sauvegarder le vêtement.')),
    );
  } finally {
    if (mounted) setState(() => _isSaving = false);
  }
}
  @override
  void dispose() {
    _titre.dispose();
    _taille.dispose();
    _marque.dispose();
    _prix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _imageBytes;
    
    return Scaffold(

      appBar: const ArnAqueHeader(pageTitle: 'Ajouter un vêtement'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titre,
            decoration: const InputDecoration(labelText: 'Titre'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
  onPressed: _isClassifying || _isSaving ? null : _choisirImage,
  child: const Text('Choisir une image'),
),
if (image != null)
  ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.memory(image, height: 180, fit: BoxFit.contain),
  ),
const SizedBox(height: 12),
Text(
  _isClassifying
      ? 'Classification en cours…'
      : 'Catégorie : ${_categorie ?? "En attente"}',
),
if (_imageError case final message?) Text(message),
const SizedBox(height: 16),
          TextField(
            controller: _taille,
            decoration: const InputDecoration(labelText: 'Taille'),
          ),
          TextField(
            controller: _marque,
            decoration: const InputDecoration(labelText: 'Marque'),
          ),
          TextField(
            controller: _prix,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Prix'),
          ),
          ElevatedButton(
  onPressed: _categorie == null || _isClassifying || _isSaving
      ? null
      : _ajouter,
  child: const Text('Valider'),
),
        ],
      ),
    );
  }
  Future<String> _classerImage(Uint8List bytes, String filename) async {
  final uri = Uri.parse('http://127.0.0.1:8000/classify');
  final request = http.MultipartRequest('POST', uri);

  request.files.add(
    http.MultipartFile.fromBytes('image', bytes, filename: filename),
  );

  final response = await http.Response.fromStream(await request.send())
      .timeout(const Duration(seconds: 60));

  if (response.statusCode != 200) {
    throw StateError('Classification échouée (${response.statusCode}).');
  }

  final data = jsonDecode(response.body) as Map<String, dynamic>;
  return data['categorie'] as String;
}
}