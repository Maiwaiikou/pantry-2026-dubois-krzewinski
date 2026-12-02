import 'package:flutter/material.dart';
import 'package:pantry/data/product_repository.dart';
import 'package:pantry/data/repository_scope.dart';
import 'package:pantry/models/product.dart';
import 'package:go_router/go_router.dart';
import 'package:pantry/ui/widgets/product_image.dart';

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
  Future<List<Product>>? _futureProducts;
  
  void _search(String query){
    if(query.trim().isEmpty){
      return;
    }
    var repository = RepositoryScope.of(context);
    setState(() {
      var isBarcode = RegExp(r'^\d+$').hasMatch(query);
      if(isBarcode){
        _futureProducts = repository.fetchByBarcode(query).then((product) => product != null ? [product] : []);
      } else{
        _futureProducts = repository.search(query).then((page) => page.products);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher un produit')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Nom du produit ou code-barres',
              ),
              onSubmitted: _search,
            ),
          ),
          Expanded(
            child: _futureProducts == null
            ? const Center(child: Text('Aucune recherche effectuée'))
            : FutureBuilder<List<Product>>(
              future: _futureProducts,
              builder: (context, snapshot) {
                if(snapshot.connectionState == ConnectionState.waiting){
                  return const Center(child: CircularProgressIndicator());
                } else if(snapshot.hasError){
                  return Center(child: Text('Erreur : ${snapshot.error}'));
                } else if(snapshot.hasData){
                  var products = snapshot.data!;
                  if(products.isEmpty){
                    return const Center(child: Text('Aucun produit trouvé'));
                  }
                  return ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      var product = products[index];
                      return ListTile(
                        leading: ProductImage(imageUrl: product.imageUrl, initial: '', size: 40),
                        title: Text(product.name ?? 'Nom inconnu'),
                        subtitle: Text(product.barcode),
                        onTap: () {
                          context.push('/add', extra: product);
                        }
                      );
                    },
                  );
                } else{
                  return const Center(child: Text('Aucune donnée'));
                }
              }
            )
          )
        ],
      ),
    );
  }
}
