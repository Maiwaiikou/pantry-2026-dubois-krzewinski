import 'package:dio/dio.dart';

import 'package:pantry/data/product_dto.dart';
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

  final Dio _dio;

  /// Fiche d'un code-barres, ou `null` si le service n'en a pas.
  ///
  /// L'absence est une **valeur**, pas une erreur.
  Future<Product?> fetchByBarcode(
    String barcode, {
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<dynamic>(
      '/api/v2/product/${Uri.encodeComponent(barcode)}.json',
      cancelToken: cancelToken,
    );

    if (response.statusCode == 404) {
      return null;
    }
    _requiredSuccess(response);

    final body = _jsonObject(response.data, 'fiche produit');
    final status = body['status'];

    if (status is! int) {
      throw FormatException('Statut produit absent ou invalide : $status');
    }
    if (status != 1) {
      return null;
    }

    final productJson = _jsonObject(body['product'], 'produit');
    return ProductDto.fromJson(productJson).toProduct();
  }

  /// Recherche plein texte sur le nom et la marque.
  Future<ProductPage> search(
    String terms, {
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<dynamic>(
      '/api/v2/search',
      queryParameters: {
        'search_terms': terms,
        'page': page,
        'page_size': pageSize,
      },
      cancelToken: cancelToken,
    );
    _requiredSuccess(response);

    final body = _jsonObject(response.data, 'résultats de recherche');
    final rawProducts = body['products'];
    if (rawProducts is! List<dynamic>) {
      throw const FormatException('Liste de produits absente ou invalide');
    }

    return ProductPage(
      products: rawProducts
          .map(
            (json) => ProductDto.fromJson(
              _jsonObject(json, 'produit de recherche'),
            ).toProduct(),
          )
          .toList(),
      count: _requiredInt(body, 'count'),
      page: _requiredInt(body, 'page'),
      pageSize: _requiredInt(body, 'page_size'),
    );
  }
}

Map<String, dynamic> _jsonObject(Object? value, String description) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  throw FormatException('Objet JSON invalide : $description');
}

int _requiredInt(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is int) {
    return value;
  }
  throw FormatException('Champ "$key" absent ou invalide : $value');
}

void _requiredSuccess(Response<dynamic> response) {
  final status = response.statusCode;
  if (status == null || status < 200 || status >= 300) {
    throw DioException.badResponse(
      statusCode: status ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }
}