import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ajout.dart';
import 'profil.dart';


import 'arn_aque_header.dart';

class AcheterPage extends StatefulWidget {
  const AcheterPage({super.key});

  @override
  State<AcheterPage> createState() => _AcheterPageState();
}

class _AcheterPageState extends State<AcheterPage> {
  int _index = 0;
  final _profilKey = GlobalKey<ProfilPageState>();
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
    return Scaffold(
      appBar: ArnAqueHeader(
  pageTitle: titres[_index],
  actions: [
    if (_index == 0)
      IconButton(
        onPressed: _ouvrirAjout,
        icon: const Icon(Icons.add),
        tooltip: 'Ajouter un vêtement',
      ),
    if (_index == 2)
      TextButton.icon(
        onPressed: () => _profilKey.currentState?.seDeconnecter(),
        icon: const Icon(Icons.logout, size: 18),
        label: const Text('Se déconnecter'),
      ),
  ],
),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _vetements,
        builder: (context, catalogue) {
          switch (_index) {
            case 0:
              return _listeVetements(catalogue);
            case 1:
              return _listePanier(catalogue);
            default:
              return ProfilPage(
                key: _profilKey,
                onAjouterVetement: _ouvrirAjout,
              );
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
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

  Widget _listeVetements(
    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
  ) {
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
        padding: const EdgeInsets.all(16),
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final document = documents[index];
          final data = document.data();
          final image = data['Image'];

          return Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
            leading: image is Blob && image.bytes.isNotEmpty
                ? Image.memory(
                    image.bytes,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  )
                : const Icon(Icons.image_outlined),
            title: Text(
              '${data['Titre'] ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('Taille : ${data['Taille'] ?? ''}'),
            trailing: Text(
              '${data['Prix'] ?? ''}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () {
  showDialog<void>(
    context: context,
    builder: (_) => _DetailVetementDialog(document: document),
  );
},
            ),
          );
        },
      );
  }

  Widget _listePanier(
    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> catalogueSnapshot,
  ) {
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
                  padding: const EdgeInsets.all(16),
                  itemCount: entrees.length,
                  itemBuilder: (context, index) {
                    final entree = entrees[index];
                    final data = catalogue[entree.id];
                    final image = data?['Image'];

                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                      leading: image is Blob && image.bytes.isNotEmpty
                          ? Image.memory(
                              image.bytes,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image_outlined),
                      title: Text(
                        '${data?['Titre'] ?? 'Vêtement indisponible'}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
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
                      ),
                    );
                  },
                ),
              ),
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Total : $total',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
    },
  );
}

Future<void> _retirerDuPanier(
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
  late final _entreePanier = _referencePanier();
  late final _fluxEntree = _entreePanier?.snapshots();
  bool _miseAJourEnCours = false;
  String? _message;

  DocumentReference<Map<String, dynamic>>? _referencePanier() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('panier')
        .doc(widget.document.id);
  }

  Future<void> _modifierPanier(bool dansPanier) async {
    final entree = _entreePanier;
    if (entree == null || _miseAJourEnCours) return;

    setState(() {
      _miseAJourEnCours = true;
      _message = null;
    });

    try {
      if (dansPanier) {
        await entree.delete();
      } else {
        await entree.set({'vetementId': widget.document.id});
      }

      if (!mounted) return;
      setState(() {
        _message = dansPanier
            ? 'Vêtement retiré du panier.'
            : 'Vêtement ajouté au panier.';
      });
    } on FirebaseException catch (error) {
      debugPrint('Modification du panier échouée (${error.code})');

      if (!mounted) return;
      setState(() {
        _message = dansPanier
            ? 'Impossible de retirer ce vêtement.'
            : 'Impossible d’ajouter au panier.';
      });
    } finally {
      if (mounted) setState(() => _miseAJourEnCours = false);
    }
  }

  Widget _boutonPanier() {
    final flux = _fluxEntree;
    if (flux == null) {
      return const Text('Connectez-vous pour modifier votre panier.');
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: flux,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Impossible de lire le panier.');
        }

        final entree = snapshot.data;
        if (entree == null) {
          return const ElevatedButton(
            onPressed: null,
            child: Text('Chargement…'),
          );
        }

        final dansPanier = entree.exists;
        return ElevatedButton(
          onPressed: _miseAJourEnCours
              ? null
              : () => _modifierPanier(dansPanier),
          child: Text(
            _miseAJourEnCours
                ? 'Mise à jour…'
                : (dansPanier ? 'Retirer du panier' : 'Ajouter au panier'),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.document.data();
    final image = data['Image'];
    final message = _message;

    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      title: ArnAqueTitle(
        pageTitle: '${data['Titre'] ?? 'Détail du vêtement'}',
      ),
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
        _boutonPanier(),
      ],
    );
  }
}