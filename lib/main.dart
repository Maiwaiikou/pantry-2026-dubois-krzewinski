import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:pantry/core/api_client.dart';
import 'package:pantry/data/product_repository.dart';
import 'package:pantry/data/repository_scope.dart';
import 'package:pantry/data/stock_scope.dart';
import 'package:pantry/router.dart';
import 'package:pantry/theme/pantry_theme.dart';
import 'package:pantry/theme/theme_mode_scope.dart';

void main() => runApp(const PantryApp());

/// Racine de l'application.
///
/// Quatre enveloppes, et rien d'autre : `RepositoryScope` porte l'accès au
/// service, `StockScope` porte le stock et le rend lisible depuis n'importe
/// quel écran, `ThemeModeScope` porte le mode choisi (exercice bonus de la
/// séance 3), `MaterialApp.router` porte les thèmes et la table de routage.
///
/// L'ordre compte. Les portées sont **au-dessus** de `MaterialApp.router` :
/// les écrans construits par le routeur doivent les voir depuis leur
/// contexte.
///
/// Aucune donnée n'est persistée : le stock repart des produits mockés à
/// chaque rechargement. La persistance est le sujet de la séance 7.
class PantryApp extends StatefulWidget {
  const PantryApp({super.key});

  @override
  State<PantryApp> createState() => _PantryAppState();
}

class _PantryAppState extends State<PantryApp> {
  /// Le routeur est construit **une seule fois**.
  ///
  /// Le reconstruire à chaque build réinitialiserait la pile de navigation :
  /// l'écran courant reviendrait à la liste au moindre changement de stock.
  late final GoRouter _router = createRouter();

  /// Le client HTTP et le repository le sont également.
  ///
  /// Un `Dio` reconstruit à chaque build rouvrirait ses connexions et perdrait
  /// ses intercepteurs. Ce câblage manuel est ce que le conteneur d'injection
  /// de la séance 6 reprendra.
  late final ProductRepository _repository = ProductRepository(createDio());

  @override
  Widget build(BuildContext context) {
    return RepositoryScope(
      repository: _repository,
      child: StockScope(
        child: ThemeModeScope(
          // Mode choisi dans le menu de la liste (bonus de la séance 3).
          // `Builder` fournit un contexte situé sous `ThemeModeScope` : celui
          // de cette méthode est au-dessus, et n'y verrait aucune portée.
          child: Builder(
            builder: (context) => MaterialApp.router(
              title: 'Pantry',
              debugShowCheckedModeBanner: false,
              theme: PantryTheme.light,
              darkTheme: PantryTheme.dark,
              // `ThemeMode.system` tant que rien n'est choisi dans le menu : le
              // réglage de l'appareil décide. Les widgets ne citent aucune
              // couleur et lisent des color roles.
              themeMode: ThemeModeScope.of(context).value,
              routerConfig: _router,
            ),
          ),
        ),
      ),
    );
  }
}
