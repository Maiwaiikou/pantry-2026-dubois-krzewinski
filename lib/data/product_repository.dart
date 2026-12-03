import 'package:dio/dio.dart';
import 'package:pantry/data/api_failure.dart';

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
    try {
      final response = await _dio.get<dynamic>(
        '/api/v2/product/$barcode.json',
        cancelToken: cancelToken,
      );

      final status = response.statusCode ?? 0;

      // Le 404 dit « ce produit n'existe pas », ce qui est une réponse. Les
      // autres statuts d'erreur disent « la requête n'a pas abouti », ce qui
      // n'est pas la même chose : les confondre afficherait « produit
      // introuvable » alors que la session a expiré ou que le débit est
      // dépassé.
      if (status == 404) {
        return null;
      }
      if (status >= 400) {
        throw ApiFailure.fromStatus(status, retryAfter: _retryAfter(response));
      }

      final body = _asMap(response.data);
      if (body['status'] != 1) {
        return null;
      }

      final product = body['product'];
      if (product is! Map<String, dynamic>) {
        return null;
      }

      return ProductDto.fromJson(product).toDomain();
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        rethrow;
      }
      throw ApiFailure.from(error);
    } on FormatException {
      throw const MalformedResponse();
    }
  }

  /// Recherche plein texte sur le nom et la marque.
  Future<ProductPage> search(
    String terms, {
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/v2/search',
        queryParameters: {
          'search_terms': terms,
          'page': page,
          'page_size': pageSize,
        },
        cancelToken: cancelToken,
      );

      final status = response.statusCode ?? 0;
      if (status >= 400) {
        throw ApiFailure.fromStatus(
          status,
          retryAfter: _retryAfter(response),
        );
      }

      final body = _asMap(response.data);
      final rows = body['products'];
      if (rows is! List) {
        throw const MalformedResponse();
      }

      return ProductPage(
        products: [
          for (final row in rows)
            if (row is Map<String, dynamic>)
              ProductDto.fromJson(row).toDomain(),
        ],
        count: _asInt(body['count']) ?? rows.length,
        page: _asInt(body['page']) ?? page,
        pageSize: _asInt(body['page_size']) ?? pageSize,
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        rethrow;
      }
      throw ApiFailure.from(error);
    } on FormatException {
      throw const MalformedResponse();
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw const MalformedResponse();
  }

  int? _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  Duration? _retryAfter(Response<dynamic> response) {
    final seconds = int.tryParse(response.headers.value('retry-after') ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }
}
