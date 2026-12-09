
import 'package:flutter_bloc/flutter_bloc.dart';

class FavoritesCubit extends Cubit<Set<String>>{
  FavoritesCubit() : super(const <String>{});

  void toggle(String barcode){
    final updated = Set<String>.of(state);
    if(!updated.add(barcode)){
      updated.remove(barcode);
    }
    emit(updated);

  }
}