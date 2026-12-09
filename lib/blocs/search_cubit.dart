import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pantry/blocs/search_state.dart';
import 'package:pantry/data/api_failure.dart';
import 'package:pantry/data/product_repository.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit({required this._repository}) : super(const SearchEmpty());

  final ProductRepository _repository;
  CancelToken? _inFlight;

  static final _barcodeRegExp = RegExp(r'^\d{8,13}$');

  Future<void> search(String rawTerms, {int page = 1}) async {
    // Implementation for searching

    final terms = rawTerms.trim();
    _inFlight?.cancel('New search initiated');
    _inFlight = null;

    if (terms.isEmpty) {
      emit(const SearchEmpty());
      return;
    }

    final token = CancelToken();
    _inFlight = token;
    emit(SearchLoading());

    try{
      final SearchState result;
      if (_barcodeRegExp.hasMatch(terms)) {
        final product = await _repository.fetchByBarcode(
          terms,
          cancelToken: token,
        );
        result = product == null
            ? SearchEmpty(terms: terms)
            : SearchData(page: ProductPage(
              products: [product], 
              page: 1, 
              count: 1,
              pageSize: 1,
              ));
      }else{
        final pageResult = await _repository.search(
          terms,
          page: page,
          cancelToken: token,
        );
        result = pageResult.products.isEmpty
            ? SearchEmpty(terms: terms)
            : SearchData(page: pageResult);
      }

      if(token == _inFlight) {
        _inFlight = null;
        emit(result);
      }
    } on ApiFailure catch (failure){
      if(token == _inFlight) {
        _inFlight = null;
        emit(SearchError(failure: failure));
      }
    } 
  }

  @override
  Future<void> close() {
    _inFlight?.cancel('Cubit closed');
    return super.close();
  }
}