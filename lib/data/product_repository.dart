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
  Future<Product?> fetchByBarcode(String barcode, {CancelToken? cancelToken}) async{
    final response = await _dio.get<dynamic>(
      '/api/v2/product/${Uri.encodeComponent(barcode)}.json',
      cancelToken: cancelToken,
    );
    if(response.statusCode == 404 ){
      return null;
    }
    _requiredSuccess(response);
    final body = _jsonObject(response.data, 'fiche produit');
    final status = body['status'];

    if(status is! int){
      throw FormatException('Expected a status code, got $status');
    }

    if(status !=1){
      return null;
    }
    return _ProductDto.fromJson(body['product']).toProduct();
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
          .map((json) => _ProductDto.fromJson(json).toProduct())
          .toList(),
      count: _requiredInt(body, 'count'),
      page: _requiredInt(body, 'page'),
      pageSize: _requiredInt(body, 'page_size'),
    );
  }
}


class _ProductDto{
  const _ProductDto({
    required this.barcode,
    this.name,
    this.brand,
    this.quantity,
    this.nutriScore,
    this.imageUrl,
    this.largeImageUrl,
    this.categories = const [],
  });

  final String barcode;
  final String? name;
  final String? brand;
  final String? quantity;
  final String? nutriScore;
  final String? imageUrl;
  final String? largeImageUrl;
  final List<String> categories;
  
  
  factory _ProductDto.fromJson(Object? json) {
    final data = _jsonObject(json, 'produit');
    final barcode = data['code'];
    if(barcode is! String || barcode.trim().isEmpty) {
      throw ArgumentError('Expected a non-empty string for barcode, got $barcode');
    }
    final frenchName = _optionalString(data, 'product_name_fr');
    final name = frenchName ??
        _optionalString(data, 'product_name') ??
        _optionalString(data, 'generic_name_fr') ??
        _optionalString(data, 'generic_name');

    final rawScore = _optionalString(data, 'nutriscore_grade');
    final score = rawScore?.toLowerCase();

    return _ProductDto(
      barcode: barcode.trim(),
      name: name,
      brand: _optionalString(data, 'brands'),
      // quantity est déjà le texte destiné à l'affichage, contrairement à
      // product_quantity qui peut être numérique.
      quantity: _optionalString(data, 'quantity', trim: false),
      nutriScore: const {'a', 'b', 'c', 'd', 'e'}.contains(score)
          ? score
          : null,
      imageUrl: _optionalString(data, 'image_front_small_url'),
      largeImageUrl: _optionalString(data, 'image_front_url'),
      categories: _stringList(data, 'categories_tags_fr'),
    );
  }

  Product toProduct() => Product(
    barcode: barcode,
    name: name,
    brand: brand,
    quantity: quantity,
    nutriScore: nutriScore,
    imageUrl: imageUrl,
    largeImageUrl: largeImageUrl,
    categories: categories,
  );
}

Map<String, dynamic> _jsonObject(Object? value, String description) {
  if (value is Map<String, dynamic>) {
    return value;
  } else {
    throw ArgumentError('Expected a JSON object, got $description');
  }
}

String? _optionalString(
  Map<String, dynamic> data,
  String key,{
    bool trim = true,
  }){
    final value = data[key];
    if(value == null){
      return null;
    }
    if(value is! String){
      throw ArgumentError('Expected a string, got $value');
    }
    if (value.trim().isEmpty) {
    return null;
  }
  return trim ? value.trim() : value;
  }

List<String> _stringList(Map<String, dynamic> data, String key) {
    final value = data[key];
    if(value == null){
      return const [];
    }
    if(value is! List){
      throw ArgumentError('Expected a list, got $value');
    }
    return value.map((item){
      if(item is! String){
        throw ArgumentError('Expected a string, got $item');
      }
      return item;
    }).toList();
  }

int _requiredInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if(value == null){
      throw ArgumentError('Expected an integer, got null');
    }
    if(value is! int){
      throw ArgumentError('Expected an integer, got $value');
    }
    return value;
  }

void _requiredSuccess(Response<dynamic> response) {
  final status = response.statusCode;
  if(status == null || status < 200 || status >= 300) {
    throw DioException.badResponse(
      statusCode: status ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }
}