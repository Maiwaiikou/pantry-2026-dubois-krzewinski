import 'package:flutter/material.dart';

import 'package:pantry/data/product_repository.dart';

/// Rend le [ProductRepository] disponible pour tout le sous-arbre.
///
/// **Ce fichier n'est pas l'objet du TP.** C'est le montage de la séance 3,
/// repris tel quel : une portée au-dessus du routeur, un `of(context)` comme
/// point d'entrée. Les écrans ne construisent pas leur dépendance, ils la
/// lisent.
///
/// Une différence avec `StockScope` : le repository ne change jamais. La lecture passe donc par `getInheritedWidgetOfExactType`
/// plutôt que par `dependOnInheritedWidgetOfExactType`, ce qui **n'inscrit
/// aucune dépendance** : rien ne doit se reconstruire pour une valeur qui est
/// posée une fois pour toutes.
///
/// Ce câblage à la main est ce que le conteneur d'injection de la séance 6
/// remplacera.
class RepositoryScope extends InheritedWidget {
  const RepositoryScope({
    required this.repository,
    required super.child,
    super.key,
  });

  final ProductRepository repository;

  static ProductRepository of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<RepositoryScope>();
    assert(
      scope != null,
      'Aucun RepositoryScope au-dessus de ce widget. '
      "Envelopper l'application dans un RepositoryScope.",
    );
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(RepositoryScope oldWidget) =>
      !identical(oldWidget.repository, repository);
}
