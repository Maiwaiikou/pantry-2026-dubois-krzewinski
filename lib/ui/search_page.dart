import 'package:flutter/material.dart';

/// Écran de recherche sur le service.
///
/// **À construire.** Quatre éléments, dans cet ordre :
///
///  1. un champ de saisie, dont la validation lance la recherche. Pas de
///     recherche à chaque frappe : une requête par caractère saturerait le
///     service, et le debounce qui rend cela possible est le sujet de la
///     séance 5 ;
///  2. l'interprétation de la saisie. Une saisie faite uniquement de chiffres
///     est un code-barres, et part en lecture directe ; tout le reste part en
///     recherche plein texte. La longueur n'est pas vérifiée ici : c'est le
///     service qui juge un code valide ;
///  3. l'affichage des résultats, et l'ouverture du formulaire d'ajout au
///     toucher d'un résultat, par `context.push('/add', extra: product)` ;
///  4. les états de l'écran. Un `FutureBuilder` suffit pour l'exercice 1 ;
///     l'exercice 2 le remplace par une hiérarchie `sealed` à quatre cas.
///
/// Le repository se lit dans le contexte : `RepositoryScope.of(context)`.
/// `ProductImage` affiche la photo d'un résultat, et accepte une URL nulle.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher un produit')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Écran à construire, exercice 1 du TP.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
