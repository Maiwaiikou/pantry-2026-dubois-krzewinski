# Séance 4 · TP : réseau, sérialisation, états d'interface

Deux exercices, un par créneau de TP. À l'issue de la séance, l'application interroge un service
réel, convertit ses réponses en modèle de domaine, et affiche les quatre états d'un écran qui
dépend du réseau.

| | Exercice | Créneau |
|---|---|---|
| 1 | Client HTTP, repository, parsing manuel, écran de recherche | TP 1, 60 min |
| 2 | Génération de code, quatre états, erreurs nommées, annulation | TP 2, 60 min |

L'exercice 2 suppose l'exercice 1 terminé. Si le temps manque, **l'exercice 1 est la priorité en
séance** : il porte le parsing défensif, qui est le sujet principal. La modélisation des états de
l'exercice 2 peut se terminer en dehors.

## Démarrer

```bash
git switch session-04-start
flutter pub get
flutter run -d chrome
```

Le `pubspec.yaml` déclare désormais `dio`, le client HTTP du code fourni. Les paquets de la
génération de code arrivent à l'exercice 2.

Travailler sur une branche personnelle :

```bash
git switch -c tp04-<nom>
```

## Le service

L'application interroge le service du cours, qui reproduit la forme d'Open Food Facts.

| Appel | Réponse |
|---|---|
| `GET /api/v2/product/{code}.json` | une fiche produit |
| `GET /api/v2/search?search_terms=&page=&page_size=` | une page de résultats |

L'URL de base est lue à la compilation, et ne s'écrit nulle part dans le code :

```dart
const String apiBaseUrl = String.fromEnvironment('PANTRY_API_BASE_URL', …);
```

**Par défaut, l'application interroge le service du cours**, `https://pantry.systmd.tech/`, qui
sert le corpus français d'Open Food Facts. Quand il est injoignable, un intercepteur fourni répond
depuis `assets/mocks/`, dix-huit fiches du service :

```bash
flutter run -d chrome --dart-define=PANTRY_OFFLINE=true
```

Le code écrit est le même dans les deux cas : seul le transport change.

### Pannes injectées

Une panne se demande au lancement de l'application :

```bash
flutter run -d chrome --dart-define=PANTRY_FAULT=500
flutter run -d chrome --dart-define=PANTRY_DELAY_MS=3000
```

| Valeur de `PANTRY_FAULT` | Effet |
|---|---|
| `500`, `503` | erreur du serveur |
| `429` | débit dépassé, avec `Retry-After: 5` |
| `401` | jeton absent ou expiré |
| `empty` | corps de réponse vide |
| `malformed` | JSON tronqué |
| `timeout` | aucune réponse : un délai du client y met fin ; dans Chrome, faute d'en-têtes reçus, l'erreur est un `connectionTimeout` |
| `offline` | service injoignable |

`PANTRY_DELAY_MS` retarde toutes les réponses, pour rendre l'état de chargement visible.

**La valeur est fixée à la compilation.** Un hot reload ne la relit pas : pour en changer, arrêter
l'application et la relancer.

Ces valeurs sont posées sur chaque requête par `FaultInjectionInterceptor`, sous la forme des
paramètres `_fault` et `_delay_ms`, que le service et l'intercepteur hors ligne reconnaissent
tous deux.

## Point de départ

La branche part du corrigé de la séance 3. Le stock démarre désormais **vide** : les produits
mockés ont disparu, et c'est la recherche qui remplit le garde-manger.

Fourni, et hors sujet du TP :

| Fichier | Rôle |
|---|---|
| `assets/mocks/` | dix-huit réponses réelles du service |
| `lib/data/offline_mocks_interceptor.dart` | sert ces réponses à la place du réseau |
| `lib/data/fault_injection_interceptor.dart` | pose les paramètres de panne sur chaque requête |
| `lib/data/repository_scope.dart` | portée qui expose le repository, sur le modèle de `StockScope` |
| `lib/ui/widgets/product_image.dart` | photo distante, avec chargement et repli |
| `lib/ui/add_product_page.dart` | formulaire, désormais pré-rempli par la recherche |

À écrire :

| Fichier | État |
|---|---|
| `lib/core/api_client.dart` | constantes d'environnement et intercepteurs fournis, `createDio()` sans délai ni `validateStatus` |
| `lib/data/product_repository.dart` | les signatures et `ProductPage` sont fournis, les corps sont à écrire |
| `lib/ui/search_page.dart` | un écran vide, à construire |

La route `/search` est déjà déclarée : les chemins restent imposés, comme en séance 3.

---

## Exercice 1 · client, repository, parsing manuel

### Travail attendu

1. **`createDio()`** : un délai de connexion, un délai de réception, et un `validateStatus` qui
   laisse passer les `4xx` comme des réponses. L'URL de base et l'enregistrement des deux
   intercepteurs sont fournis.
2. **Un objet de transport**, qui lit une fiche telle que le service la renvoie, et une méthode qui
   le projette sur `Product`. Parsing écrit à la main pour cet exercice.
3. **`ProductRepository`** : `fetchByBarcode` et `search`, qui renvoient des `Product` et des
   `ProductPage`, jamais une `Response`.
4. **`SearchPage`** : un champ de saisie, une liste de résultats, et l'ouverture du formulaire
   d'ajout au toucher d'un résultat. Un `FutureBuilder` suffit pour cet exercice.

La saisie est interprétée : **une saisie faite uniquement de chiffres** est un code-barres et part
en lecture directe, tout le reste part en recherche plein texte. La longueur n'est pas vérifiée
par l'écran : c'est le service qui juge un code valide.

### Les réponses du service

Trois réponses de la lecture produit, à distinguer :

| Saisie | Statut HTTP | Corps |
|---|---|---|
| `3017620422003` | `200` | `status: 1`, et une clé `product` |
| `3770123456783` | **`404`** | `status: 0`, **aucune clé `product`** |
| `123` | **`200`** | `status: 0`, et le code normalisé `00000123` |

### Critères d'acceptation

- [ ] `3017620422003` affiche Nutella, et la contenance « 400 g e » telle que la fiche la porte
- [ ] `6111180000231` apparaît dans les résultats **sans marque** ; ajoutée au stock, sa fiche
      affiche « Non évalué » dans la section Nutri-Score
- [ ] `5449000054227` affiche « Coca-Cola Original Taste », bien que son nom français soit vide
- [ ] `3770123456783` affiche un état vide, pas une erreur
- [ ] `123` affiche le même état vide, et non une fiche sans contenu
- [ ] La recherche « bjorg » renvoie des produits de la marque Bjorg, « zzzzzz » aucun
- [ ] Lancée avec `PANTRY_FAULT=timeout`, l'application affiche une erreur au bout du délai fixé
      dans `createDio()`, et non un chargement sans fin
- [ ] Un résultat touché ouvre le formulaire, pré-rempli, et l'ajout fait apparaître le produit
      dans le stock
- [ ] Aucun widget ne manipule de JSON, et ni le client, ni le repository, ni l'objet de transport
      n'importent `material.dart`
- [ ] `flutter analyze` ne signale rien

### Points d'attention

**La frontière entre une exception et une valeur.** Un produit absent n'est pas une panne : c'est
une réponse du service, et elle vaut `null`. Une panne réseau, elle, empêche de répondre à la
question posée. Les deux ne s'affichent pas de la même façon, donc ne se représentent pas de la
même façon.

**Un `404` et un `401` ne disent pas la même chose.** Le premier dit que le produit n'existe pas,
le second que la requête n'a pas abouti. Les confondre affiche « produit introuvable » quand la
session a expiré.

**Les champs vides ne sont pas des champs absents.** La base contient `""` aussi souvent que
l'absence de clé, et les deux signifient la même chose pour l'application. La levure porte une
marque vide, le Coca-Cola un nom français vide.

**La contenance est du texte libre.** Le Nutella porte « 400 g e », où « e » tient lieu du signe ℮
de la quantité estimée. L'afficher tel quel, sans chercher à l'analyser.

**Un Nutri-Score n'est pas n'importe quelle chaîne.** La levure porte `not-applicable`, qui est du
texte parfaitement valide et n'est pas une note. Le modèle n'accepte que l'échelle `a` à `e`.

**Un transtypage échoue à l'exécution.** Un objet de transport qui reprend `product_quantity` le
reçoit sous forme de nombre : `as String?` lève un `TypeError`. Lire le type dans la fiche de
`assets/mocks/` plutôt que le supposer.

**`BuildContext` après un `await`.** Le widget peut avoir disparu pendant la requête. Le lint
`use_build_context_synchronously` le signale, et `mounted` est la réponse.

---

## Exercice 2 · génération de code, états, erreurs

### Paquets à ajouter

```bash
flutter pub add freezed_annotation:3.1.0 json_annotation:4.12.0 dev:build_runner:2.16.0 dev:freezed:4.0.0 dev:json_serializable:6.14.1 dev:source_helper:1.3.13
dart run build_runner build
```

Le préfixe `dev:` range un paquet dans `dev_dependencies` : `build_runner`, `freezed` et
`json_serializable` écrivent du code pendant le développement et ne partent pas dans
l'application. Les fichiers générés ne sont pas versionnés : `dart run build_runner build` les
reconstruit à partir des annotations, après chaque modification d'une classe annotée.

`source_helper` n'est pas utilisé directement : `json_serializable` en dépend, et sa version 1.4.0
ne compile pas avec `json_serializable` 6.14.1 (« 'constructorByName' is imported from both »). La
commande l'épingle à la dernière version compatible.

### Travail attendu

1. **Remplacer le parsing manuel** par `freezed` et `json_serializable`. Les règles de conversion
   défensive de l'exercice 1 restent écrites à la main : le codegen vérifie le type, pas le sens.
2. **Nommer les erreurs** : une hiérarchie `sealed` qui distingue au minimum service injoignable,
   délai dépassé, débit dépassé, non autorisé, erreur serveur et réponse illisible.
3. **Modéliser les quatre états** de l'écran de recherche par une hiérarchie `sealed`, et les
   afficher par un `switch` exhaustif. `FutureBuilder` disparaît.
4. **Annuler la requête en cours** quand une nouvelle recherche part, et quand l'écran est quitté.

### Critères d'acceptation

- [ ] `dart run build_runner build` aboutit, et les fichiers générés ne sont pas versionnés
- [ ] Les quatre états sont des types distincts : aucun booléen `isLoading`, aucune liste nullable
- [ ] Le `switch` qui les affiche n'a pas de cas par défaut
- [ ] Lancée avec `PANTRY_FAULT=500`, l'application affiche un message d'erreur et un bouton pour
      réessayer
- [ ] Avec `PANTRY_FAULT=429`, le message **reprend le délai annoncé** par `Retry-After`
- [ ] Avec `PANTRY_FAULT=401`, le message est distinct de ceux des autres erreurs
- [ ] Avec `PANTRY_FAULT=empty` puis `malformed`, une erreur s'affiche et l'écran ne plante pas
- [ ] Avec `PANTRY_DELAY_MS=3000`, l'état de chargement est visible
- [ ] Une recherche lancée puis remplacée n'écrase pas le résultat de la seconde
- [ ] Contre le service, avec `PANTRY_DELAY_MS=3000` : lancer « pain » puis « bjorg » avant 3 s ;
      dans l'onglet Network des outils de développement de Chrome, la première requête apparaît
      « (canceled) »
- [ ] Quitter l'écran pendant une requête ne produit aucune exception dans la console, et la requête
      apparaît « (canceled) » dans l'onglet Network
- [ ] `flutter analyze` ne signale rien

### Points d'attention

**Rien n'annule un `Future`.** Après les coroutines Kotlin, c'est le contre-réflexe le plus
coûteux : il n'existe ni structured concurrency, ni annulation en cascade. Un `Future` abandonné
continue, et sa réponse arrive quand même. `dio` fournit `CancelToken`, qu'il faut passer à chaque
requête et déclencher explicitement.

**Une réponse tardive peut écraser une réponse récente.** Deux recherches lancées coup sur coup ne
reviennent pas forcément dans l'ordre. L'annulation règle la question, à condition de vérifier
aussi que la réponse reçue est bien celle de la requête courante.

**Dart 3.13 n'accepte plus `final` dans un paramètre de constructeur**, et `freezed` exige une
classe `abstract` depuis sa version 3. Les exemples en ligne, même récents, utilisent l'ancienne
forme.

**Un corps vide arrive comme `null`.** `dio` ne renvoie pas de `Map` pour une réponse vide :
`response.data` se vérifie avant d'être lu.

**Le message affiché n'appartient pas à la couche de données.** Le repository nomme la panne ;
l'écran écrit la phrase affichée. Un message en français dans une classe de `data/` est au mauvais
endroit.

## Pour aller plus loin

**Backoff exponentiel.** Sur un `429` ou un `503`, réessayer automatiquement après le délai de
`Retry-After` s'il est présent, sinon après 1 s, puis en doublant l'attente, trois fois au plus. Le
faire dans un intercepteur plutôt que dans le repository : la règle vaut pour toutes les requêtes,
et la séance 7 y logera aussi le rafraîchissement du jeton. Avec le `validateStatus` du client, le
`429` se lit dans `onResponse` et le `503` dans `onError` : `--dart-define=PANTRY_FAULT=429`, puis
`=503`, vérifie les deux.

## Fin de séance

Committer le travail sur sa branche avant la séance suivante : `git switch` refuse de changer de
branche, ou emporte les modifications en cours, tant qu'elles ne sont pas committées.

```bash
git add -A
git commit -m "TP 4"
```

Le corrigé est publié sur `session-04-solution` à l'issue de la séance.
