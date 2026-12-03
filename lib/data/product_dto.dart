import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:pantry/models/product.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
abstract class ProductDto with _$ProductDto {

  const factory ProductDto({
    @JsonKey(name: 'code', fromJson: textOrEmpty) required String code,
    @JsonKey(name: 'product_name', fromJson: textOrNull) String? productName,
    @JsonKey(name: 'product_name_fr', fromJson: textOrNull)
    String? productNameFr,
    @JsonKey(name: 'brands', fromJson: textOrNull) String? brands,
    @JsonKey(name: 'quantity', fromJson: textOrNull) String? quantity,
    // Tantôt un nombre, tantôt une chaîne, souvent absent.
    @JsonKey(name: 'product_quantity', fromJson: numberOrNull)
    double? productQuantity,
    @JsonKey(name: 'nutriscore_grade', fromJson: textOrNull)
    String? nutriScoreGrade,
    @JsonKey(name: 'image_front_small_url', fromJson: textOrNull)
    String? imageFrontSmallUrl,
    @JsonKey(name: 'image_front_url', fromJson: textOrNull)
    String? imageFrontUrl,
    @JsonKey(name: 'categories_tags_fr', fromJson: textListOrNull)
    List<String>? categoriesTagsFr,
  }) = _ProductDto;

  const ProductDto._();

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);



  Product toDomain({DateTime? expiresOn}){
    return Product(
      barcode: code,
      name: _firstNonEmpty([productNameFr, productName]),
      brand: _firstNonEmpty([brands]),
      quantity: _firstNonEmpty([quantity]),
      nutriScore: _nutriScore(nutriScoreGrade),
      imageUrl: _firstNonEmpty([imageFrontSmallUrl]),
      largeImageUrl: _firstNonEmpty([imageFrontUrl, imageFrontSmallUrl]),
      categories: categoriesTagsFr ?? const [],
      expiresOn: expiresOn,

    );
  }
  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final text = value?.trim() ?? '';
      if (text.isNotEmpty) {
        return text;
      }
    }
    return null;
  }

   static String? _nutriScore(String? value) {
    final grade = value?.trim().toLowerCase() ?? '';
    return RegExp(r'^[a-e]$').hasMatch(grade) ? grade : null;
  }
}

double? numberOrNull(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value.replaceAll(',', '.'));
  }
  return null;
}

String? textOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String textOrEmpty(Object? value) => textOrNull(value) ?? '';

List<String>? textListOrNull(Object? value) {
  if (value is! List) {
    return null;
  }
  return [
    for (final item in value) ?textOrNull(item),
  ];
}
