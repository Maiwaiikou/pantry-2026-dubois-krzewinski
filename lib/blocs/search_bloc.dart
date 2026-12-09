import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pantry/blocs/search_event.dart';
import 'package:pantry/blocs/search_state.dart';
import 'package:pantry/core/debounce.dart';
import 'package:pantry/data/api_failure.dart';
import 'package:pantry/data/product_repository.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState>{

  String _terms = '';
  CancelToken? _inFlight;
  final ProductRepository repository;
  static final _barcodeRegExp = RegExp(r'^\d{8,13}$');
  
  SearchBloc(this.repository) : super(const SearchEmpty()) {
    on<SearchTermsChanged>(
      _onSearchTermsChanged,
      transformer:(events, mapper) => restartable<SearchTermsChanged>()(
        debounced(events,const Duration(milliseconds: 300)),
        mapper
      ),
      );
    on<SearchPageRequested>(
      _onSearchPageRequested,
      transformer: restartable(),
      );
  }

  Future<void> _onSearchPageRequested(SearchPageRequested event, Emitter<SearchState> emit) async {
    await _onSearch(_terms, emit, page: event.page);
  }

  Future<void> _onSearchTermsChanged(SearchTermsChanged event, Emitter<SearchState> emit) async {
    _terms = event.terms.trim();
    await _onSearch(_terms, emit, page: 1);
  }

  Future<void> _onSearch(String rawTerms, Emitter<SearchState> emit, {int page = 1}) async {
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
        final product = await repository.fetchByBarcode(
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
        final pageResult = await repository.search(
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