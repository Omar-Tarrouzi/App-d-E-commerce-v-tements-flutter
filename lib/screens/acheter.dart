import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ajout.dart';



class AcheterPage extends StatefulWidget {
  const AcheterPage({super.key});

  @override
  State<AcheterPage> createState() => _AcheterPageState();
}

class _AcheterPageState extends State<AcheterPage> {
  int _index = 0;
  final _vetements = FirebaseFirestore.instance
    .collection('clothes')
    .snapshots();
   void _ouvrirAjout() {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const AjoutPage()),
  );
 
}
 late final _panier = FirebaseFirestore.instance
    .collection('users')
    .doc(FirebaseAuth.instance.currentUser!.uid)
    .collection('panier')
    .snapshots();
  @override
  Widget build(BuildContext context) {
    const titres = ['Acheter', 'Panier', 'Profil'];

    final pages = <Widget>[
      _listeVetements(),
      _listePanier(),
      Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AjoutPage()),
            );
          },
          child: const Text('Ajouter un vêtement'),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
  title: Text(titres[_index]),
  actions: [
    if (_index == 0)
      IconButton(
        onPressed: _ouvrirAjout,
        icon: const Icon(Icons.add),
        tooltip: 'Ajouter un vêtement',
      ),
  ],
),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _index = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Panier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

 Widget _listeVetements() {
  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: _vetements,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        debugPrint('Erreur de lecture : ${snapshot.error}');
        return const Center(
          child: Text('Impossible de charger les vêtements.'),
        );
      }

      final documents = snapshot.data?.docs;

      if (documents == null) {
        return const Center(child: CircularProgressIndicator());
      }

      if (documents.isEmpty) {
        return const Center(child: Text('Aucun vêtement disponible.'));
      }

      return ListView.builder(
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final document = documents[index];
          final data = document.data();
          final image = data['Image'];

          return ListTile(
            leading: image is Blob && image.bytes.isNotEmpty
                ? Image.memory(
                    image.bytes,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  )
                : const Icon(Icons.image_outlined),
            title: Text('${data['Titre'] ?? ''}'),
            subtitle: Text('Taille : ${data['Taille'] ?? ''}'),
            trailing: Text('${data['Prix'] ?? ''}'),
            onTap: () {
  showDialog<void>(
    context: context,
    builder: (_) => _DetailVetementDialog(document: document),
  );
},
          );
        },
      );
    },
  );
}
Widget _listePanier() {
  if (FirebaseAuth.instance.currentUser == null) {
    return const Center(child: Text('Connectez-vous pour voir votre panier.'));
  }

  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: _panier,
    builder: (context, panierSnapshot) {
      if (panierSnapshot.hasError) {
        debugPrint('Lecture du panier : ${panierSnapshot.error}');
        return const Center(child: Text('Impossible de charger le panier.'));
      }

      final entrees = panierSnapshot.data?.docs;
      if (entrees == null) {
        return const Center(child: CircularProgressIndicator());
      }

      if (entrees.isEmpty) {
        return const Center(child: Text('Votre panier est vide.'));
      }

      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _vetements,
        builder: (context, catalogueSnapshot) {
          if (catalogueSnapshot.hasError) {
            debugPrint('Lecture des vêtements : ${catalogueSnapshot.error}');
            return const Center(
              child: Text('Impossible de charger les vêtements du panier.'),
            );
          }

          final vetements = catalogueSnapshot.data?.docs;
          if (vetements == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final catalogue = {
            for (final vetement in vetements) vetement.id: vetement.data(),
          };

          num total = 0;
          for (final entree in entrees) {
            final prix = catalogue[entree.id]?['Prix'];
            if (prix is num) total += prix;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: entrees.length,
                  itemBuilder: (context, index) {
                    final entree = entrees[index];
                    final data = catalogue[entree.id];
                    final image = data?['Image'];

                    return ListTile(
                      leading: image is Blob && image.bytes.isNotEmpty
                          ? Image.memory(
                              image.bytes,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image_outlined),
                      title: Text('${data?['Titre'] ?? 'Vêtement indisponible'}'),
                      subtitle: data == null
                          ? null
                          : Text(
                              'Taille : ${data['Taille'] ?? '—'}\n'
                              'Prix : ${data['Prix'] ?? '—'}',
                            ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Retirer du panier',
                        onPressed: () => _retirerDuPanier(entree.reference),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Total : $total'),
              ),
            ],
          );
        },
      );
    },
  );
}Future<void> _retirerDuPanier(
  DocumentReference<Map<String, dynamic>> reference,
) async {
  try {
    await reference.delete();
  } on FirebaseException catch (error) {
    debugPrint('Retrait du panier échoué (${error.code})');
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Impossible de retirer ce vêtement.')),
    );
  }
}

}
class _DetailVetementDialog extends StatefulWidget {
  const _DetailVetementDialog({required this.document});

  final QueryDocumentSnapshot<Map<String, dynamic>> document;

  @override
  State<_DetailVetementDialog> createState() => _DetailVetementDialogState();
}

class _DetailVetementDialogState extends State<_DetailVetementDialog> {
  bool _isAdding = false;
  String? _message;

  Future<void> _ajouterAuPanier() async {
    if (_isAdding) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => _message = 'Connectez-vous pour ajouter au panier.');
      return;
    }

    final vetementId = widget.document.id;

    setState(() {
      _isAdding = true;
      _message = null;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('panier')
          .doc(vetementId)
          .set({'vetementId': vetementId});

      if (!mounted) return;
      setState(() => _message = 'Vêtement ajouté au panier.');
    } on FirebaseException catch (error) {
      debugPrint('Ajout au panier échoué (${error.code})');

      if (!mounted) return;
      setState(() => _message = 'Impossible d’ajouter au panier.');
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.document.data();
    final image = data['Image'];
    final message = _message;

    return AlertDialog(
      title: Text('${data['Titre'] ?? 'Détail du vêtement'}'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image is Blob && image.bytes.isNotEmpty)
            Center(
              child: Image.memory(
                image.bytes,
                width: 240,
                height: 180,
                fit: BoxFit.contain,
              ),
            )
          else
            const Center(child: Icon(Icons.image_outlined, size: 64)),
          Text('Catégorie : ${data['Catégorie'] ?? '—'}'),
          Text('Taille : ${data['Taille'] ?? '—'}'),
          Text('Marque : ${data['Marque'] ?? '—'}'),
          Text('Prix : ${data['Prix'] ?? '—'}'),
          if (message != null) Text(message),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Retour'),
        ),
        ElevatedButton(
          onPressed: _isAdding ? null : _ajouterAuPanier,
          child: Text(_isAdding ? 'Ajout en cours…' : 'Ajouter au panier'),
        ),
      ],
    );
  }
}