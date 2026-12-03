import 'package:pantry/data/api_failure.dart';
import 'package:pantry/data/product_repository.dart';

sealed class SearchState{
  const SearchState();
}

final class SearchEmpty extends SearchState {
  const SearchEmpty({this.terms = ''});

  final String terms;

  bool get isInitial => terms.isEmpty;
}

/// Une requête est en cours.
final class SearchLoading extends SearchState {
  const SearchLoading();
}

/// Des résultats sont disponibles.
final class SearchData extends SearchState {
  const SearchData({required this.page});

  final ProductPage page;
}

/// La requête n'a pas abouti.
final class SearchError extends SearchState {
  const SearchError({required this.failure});

  final ApiFailure failure;
}
