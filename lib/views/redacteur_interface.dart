import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../modele/redacteur.dart';
import '../services/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  // Contrôleurs
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Liste des rédacteurs
  List<Redacteur> _redacteurs = [];

  @override
  void initState() {
    super.initState();
    _chargerRedacteurs();
  }

  // Charger tous les rédacteurs
  Future<void> _chargerRedacteurs() async {
    final liste =
        await DatabaseManager.instance.getAllRedacteurs();

    setState(() {
      _redacteurs = liste;
    });
  }

  // Ajouter un rédacteur
  Future<void> _ajouterRedacteur() async {
    if (_nomController.text.trim().isEmpty ||
        _prenomController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez remplir tous les champs."),
        ),
      );
      return;
    }

    final redacteur = Redacteur.sansId(
      nom: _nomController.text.trim(),
      prenom: _prenomController.text.trim(),
      email: _emailController.text.trim(),
    );

    await DatabaseManager.instance.insertRedacteur(redacteur);

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();

    _chargerRedacteurs();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _ouvrirMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.blue),
                title: const Text('Quitter'),
                onTap: () {
                  Navigator.pop(context);
                  SystemNavigator.pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _rechercher() {
    showSearch(
      context: context,
      delegate: _RedacteurSearchDelegate(_redacteurs),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des rédacteurs"),
        centerTitle: true,
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: _ouvrirMenu,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _rechercher,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: "Nom",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(
                labelText: "Prénom",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _ajouterRedacteur,
                icon: const Icon(Icons.add),
                label: const Text("Ajouter un rédacteur"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: _redacteurs.length,
                itemBuilder: (context, index) {
                  final redacteur = _redacteurs[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text(
                        "${redacteur.nom} ${redacteur.prenom}",
                      ),
                      subtitle: Text(redacteur.email),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                                        IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),
                            onPressed: () {
                              _modifierRedacteur(redacteur);
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.blueAccent,
                            ),
                            onPressed: () {
                              _supprimerRedacteur(redacteur);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================
  // Modifier un rédacteur
  // ==========================
  Future<void> _modifierRedacteur(Redacteur redacteur) async {
    final nomController =
        TextEditingController(text: redacteur.nom);

    final prenomController =
        TextEditingController(text: redacteur.prenom);

    final emailController =
        TextEditingController(text: redacteur.email);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Modifier un rédacteur"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: "Nom",
                  ),
                ),
                TextField(
                  controller: prenomController,
                  decoration: const InputDecoration(
                    labelText: "Prénom",
                  ),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            ElevatedButton(
              child: const Text("Modifier"),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final nouveau = Redacteur(
                  id: redacteur.id,
                  nom: nomController.text.trim(),
                  prenom: prenomController.text.trim(),
                  email: emailController.text.trim(),
                );

                await DatabaseManager.instance
                    .updateRedacteur(nouveau);

                if (!mounted) return;
                navigator.pop();

                _chargerRedacteurs();
              },
            ),
          ],
        );
      },
    );
  }

  // ==========================
  // Supprimer un rédacteur
  // ==========================
  Future<void> _supprimerRedacteur(
      Redacteur redacteur) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmation"),
          content: Text(
            "Voulez-vous supprimer ${redacteur.nom} ${redacteur.prenom} ?",
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
              ),
              child: const Text("Supprimer"),
              onPressed: () async {
                final navigator = Navigator.of(context);

                await DatabaseManager.instance
                    .deleteRedacteur(redacteur.id!);

                if (!mounted) return;
                navigator.pop();

                _chargerRedacteurs();
              },
            ),
          ],
        );
      },
    );
  }
}

class _RedacteurSearchDelegate extends SearchDelegate<Redacteur?> {
  final List<Redacteur> redacteurs;

  _RedacteurSearchDelegate(this.redacteurs);

  @override
  String get searchFieldLabel => 'Rechercher un rédacteur';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = redacteurs.where((redacteur) {
      final lower = query.toLowerCase();
      return redacteur.nom.toLowerCase().contains(lower) ||
          redacteur.prenom.toLowerCase().contains(lower) ||
          redacteur.email.toLowerCase().contains(lower);
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final redacteur = results[index];
        return ListTile(
          title: Text('${redacteur.nom} ${redacteur.prenom}'),
          subtitle: Text(redacteur.email),
          onTap: () {
            close(context, redacteur);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = redacteurs.where((redacteur) {
      final lower = query.toLowerCase();
      return redacteur.nom.toLowerCase().contains(lower) ||
          redacteur.prenom.toLowerCase().contains(lower) ||
          redacteur.email.toLowerCase().contains(lower);
    }).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final redacteur = suggestions[index];
        return ListTile(
          title: Text('${redacteur.nom} ${redacteur.prenom}'),
          subtitle: Text(redacteur.email),
          onTap: () {
            query = '${redacteur.nom} ${redacteur.prenom}';
            showResults(context);
          },
        );
      },
    );
  }
}
