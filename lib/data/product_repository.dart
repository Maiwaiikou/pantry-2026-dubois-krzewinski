import 'package:dio/dio.dart';

import 'package:pantry/models/product.dart';

/// Une page de résultats, telle que l'écran la consomme.
///
/// Fournie : sa forme est imposée pour que le débrief compare les mêmes
/// rendus.
class ProductPage {
  const ProductPage({
    required this.products,
    required this.count,
    required this.page,
    required this.pageSize,
  });

  final List<Product> products;

  /// Nombre total de produits correspondant à la recherche, toutes pages
  /// confondues. À ne pas confondre avec `page_count`, qui est le nombre
  /// d'éléments de la page courante.
  final int count;

  final int page;
  final int pageSize;

  /// Vrai tant qu'une page suivante existe.
  bool get hasMore => page * pageSize < count;
}

/// Accès aux fiches produit du service.
///
/// Seule classe de l'application qui connaisse `dio`, des chemins d'API et des
/// enveloppes JSON. Les écrans manipulent des [Product] et des erreurs nommées,
/// jamais une `Response`. La séance 6 fournit ce repository par injection, et
/// un test peut le remplacer par un double sans toucher aux écrans.
///
/// Les signatures sont fournies, les corps sont à écrire.
class ProductRepository {
  ProductRepository(this._dio);

  // Le champ n'est utilisé qu'une fois les deux méthodes écrites.
  // ignore: unused_field
  final Dio _dio;

  /// Fiche d'un code-barres, ou `null` si le service n'en a pas.
  ///
  /// L'absence est une **valeur**, pas une erreur.
  Future<Product?> fetchByBarcode(String barcode, {CancelToken? cancelToken}) {
    throw UnimplementedError('TP 1 : lire une fiche produit');
  }

  /// Recherche plein texte sur le nom et la marque.
  Future<ProductPage> search(
    String terms, {
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError('TP 1 : rechercher des produits');
  }
}
