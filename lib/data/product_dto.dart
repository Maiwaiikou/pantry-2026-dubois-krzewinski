import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:pantry/models/product.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
abstract class ProductDto with _$ProductDto {
  const ProductDto._();

  const factory ProductDto({
    @JsonKey(name: 'code') required String barcode,
    @JsonKey(name: 'product_name_fr') String? frenchName,
    @JsonKey(name: 'product_name') String? productName,
    @JsonKey(name: 'generic_name_fr') String? genericNameFr,
    @JsonKey(name: 'generic_name') String? genericName,
    @JsonKey(name: 'brands') String? brand,
    String? quantity,
    @JsonKey(name: 'nutriscore_grade') String? nutriScore,
    @JsonKey(name: 'image_front_small_url') String? imageUrl,
    @JsonKey(name: 'image_front_url') String? largeImageUrl,
    @JsonKey(name: 'categories_tags_fr')
    @Default(<String>[])
    List<String> categories,
  }) = _ProductDto;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  Product toProduct() {
    final normalizedBarcode = barcode.trim();
    if (normalizedBarcode.isEmpty) {
      throw const FormatException('Code-barres absent ou vide');
    }

    final score = _nonEmpty(nutriScore)?.toLowerCase();

    return Product(
      barcode: normalizedBarcode,
      name: _nonEmpty(frenchName) ??
          _nonEmpty(productName) ??
          _nonEmpty(genericNameFr) ??
          _nonEmpty(genericName),
      brand: _nonEmpty(brand),
      // Garder le texte fourni, par exemple « 400 g e ».
      quantity: quantity?.trim().isNotEmpty == true ? quantity : null,
      nutriScore: const {'a', 'b', 'c', 'd', 'e'}.contains(score)
          ? score
          : null,
      imageUrl: _nonEmpty(imageUrl),
      largeImageUrl: _nonEmpty(largeImageUrl),
      categories: categories,
    );
  }
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}