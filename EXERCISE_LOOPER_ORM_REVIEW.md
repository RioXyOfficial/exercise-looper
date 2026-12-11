# Exercise Looper — Revue de notre ORM Ruby

Tu es dans le dépôt `exercise-looper`. Fais une revue du code actuel en français. Je veux savoir ce que j’ai déjà réussi à intégrer, ce qui risque de casser et quelle partie reprendre en premier avec mon binôme. Appuie chaque constat sur le code ou sur un test.

**Pour cette première passe, fais uniquement la revue.** Exécute les tests appropriés et rends ton rapport dans le chat. Préserve les fichiers, les changements locaux, la branche et les données de développement. Attends ma demande avant de corriger le code.

## Contexte

Exercise Looper est un projet scolaire développé à deux. On crée des questionnaires, on y ajoute des questions, puis on enregistre et on modifie des soumissions avec leurs réponses. L’application utilise Ruby, Rack, Puma, ERB et MariaDB via `mysql2`. On construit notre propre ORM selon le modèle **Data Mapper**. Garde cette architecture et la pile existante comme cadre de la revue.

## Architecture visée

```mermaid
flowchart TD
    H["Requête HTTP"] --> R["Router"]
    R --> C["Controller"]
    C --> S["Service"]
    S --> E["Model / Entity"]
    S --> O["ORM / Persistence Engine"]
    O -->|Demande une requête| Q["Query Builder"]
    Q -->|SQL et paramètres| O
    O -.->|Lit les métadonnées et hydrate| E
    O --> D["Database Manager"]
    D -->|Exécute le SQL| B[("MariaDB")]
```

Le service porte les règles métier. Les entités sont des objets Ruby. Le moteur de persistance utilise les correspondances entre objets et tables, coordonne la requête et transforme les lignes reçues en objets. Le Query Builder produit le SQL et les paramètres. Le Database Manager est le seul composant qui dialogue avec `mysql2`.

## Retrouver mon travail

1. Lis les consignes du dépôt, le README, le Gemfile, le schéma SQL et la configuration des tests. Retrouve les noms réels des tables, des clés et des classes, notamment pour les soumissions (`fulfillments` ou `submissions`).
2. Examine la branche active, les commits pertinents, `git status --short`, `git diff`, `git diff --cached` et les nouveaux fichiers utiles. Si la branche de base est identifiable, compare aussi les commits depuis leur ancêtre commun. Précise le périmètre vérifié. Attribue le travail à une personne uniquement si l’historique le permet.
3. Cherche les traces de **#38** (singleton de base de données et test de transaction), **#39** (`Question` et `QuestionType`) et **#40** (intégration du `QueryBuilder`). Ce sont des pistes à confirmer. Les identifiants ORM ci-dessous désignent notre découpage initial et peuvent différer des numéros GitHub.
4. Suis deux parcours réels depuis leurs routes jusqu’à MariaDB, puis jusqu’au résultat affiché. Examine l’ajout d’une question et la modification d’une soumission. Indique les méthodes appelées, les passages par l’ORM et les appels qui utilisent encore les anciens repositories ou du SQL direct.

## Six tickets à évaluer

La répartition prévue représente neuf points par personne. Vérifie le comportement de chaque opération, même si le projet utilise d’autres noms de méthodes.

| Ticket | Responsable prévu | Critères à vérifier |
| --- | --- | --- |
| ORM-01 · Accès MariaDB | Pedro · 3 pts | Requêtes préparées, configuration centralisée, même connexion pendant toute la transaction, validation ou annulation et libération de la connexion après erreur. |
| ORM-02 · Entités | Binôme · 2 pts | Les entités questionnaire, question, réponse et soumission sont utilisables hors connexion. L’ORM connaît leur table, leur clé primaire et leurs colonnes réelles. |
| ORM-03 · Écritures | Pedro · 3 pts | Le Query Builder et le moteur prennent en charge `insert`, `update` et `delete` pour `Question` et `Answer`. L’insertion récupère l’ID généré. Les autres opérations ciblent une seule ligne par clé primaire. |
| ORM-04 · Lectures | Binôme · 4 pts | `find` et `where` renvoient des objets et gèrent les résultats absents. Vérifier filtres, tri, limite, jointures, ordre des questions et rattachement des réponses à la bonne soumission. |
| ORM-05 · Questionnaires | Pedro · 3 pts | `QuestionnairesService` et `QuestionsService` utilisent l’ORM. Les routes et formulaires existants permettent toujours de gérer les questionnaires et les questions, avec leurs statuts, leur ordre et le caractère obligatoire. |
| ORM-06 · Soumissions | Binôme · 3 pts | `AnswersService` lit, crée et modifie les soumissions via l’ORM. La soumission et ses réponses sont enregistrées dans une seule transaction. Une erreur remonte au service et annule toutes les écritures de l’opération. |

## Vérifications prioritaires

- **Singleton et Puma.** Si un singleton existe, identifie ce qu’il partage réellement. Vérifie si deux requêtes simultanées peuvent utiliser le même client `Mysql2::Client` pendant une transaction. Distingue ce que montre le code de ce qu’un test a reproduit.
- **Génération SQL.** Suis une valeur contenant une apostrophe jusqu’à la requête préparée. Vérifie l’ordre des paramètres, la validation des colonnes et du tri, et le comportement d’une modification ou suppression sans clé primaire.
- **Jointures.** Retrouve l’équivalent de `find_answers_by_questionnaire`. Prends deux questions et deux soumissions qui répondent différemment à la première question. La deuxième reste sans réponse. Vérifie que les réponses restent distinctes et que la question vide reste visible. Compare aussi le cas sans soumission au comportement attendu par la vue.
- **Annulation.** Examine le test de transaction existant. Vérifie ce qu’il prouve si la deuxième écriture échoue, à la création puis à la modification. Après une modification annulée, les valeurs précédentes doivent être intactes.

Utilise les commandes de test prévues par le dépôt. Commence par les tests ciblés puis lance la suite si possible. Réserve les tests qui écrivent en base à une base de test isolée et identifiée. Si elle est indisponible, poursuis les tests indépendants de MariaDB et l’analyse statique. Signale les scénarios manquants et donne les commandes exactes pour reproduire les vérifications possibles. Garde les secrets hors du rapport.

## Rapport attendu dans le chat

1. **Bilan en trois phrases.** Explique ce qui fonctionne déjà de bout en bout, ce qui est seulement implémenté en partie et le principal risque.
2. **Problèmes par ordre de priorité.** Pour chaque problème concret, donne `fichier:ligne`, méthode, scénario déclencheur, comportement observé ou déduit, conséquence et correction minimale proposée. Sépare les régressions introduites par les changements des problèmes préexistants. Signale clairement les hypothèses.
3. **Avancement des six tickets.** Fais un tableau avec les colonnes `Ticket`, `État`, `Preuve dans le code ou les tests` et `Reste à faire`. Utilise les états « Validé », « Partiel », « Absent » ou « À vérifier ». Réserve « Validé » aux critères effectivement vérifiés.
4. **Tests.** Liste les commandes lancées, les résultats chiffrés disponibles et les vérifications bloquées avec leur raison. Distingue un test proposé d’un test exécuté.
5. **Prochaine étape pour le binôme.** Propose une tâche concrète pour Pedro et une pour son binôme, réalisables en parallèle si possible. Donne pour chacune le premier fichier à ouvrir et un test qui permettra de la clôturer. Si un contrat commun doit être fixé avant de commencer, indique lequel.

Concentre-toi sur les problèmes qui affectent le fonctionnement ou l’intégration de l’ORM. Si tu ne trouves aucun défaut démontrable, indique les parcours vérifiés et les risques qui restent à tester.
