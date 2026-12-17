Conventions Git d'Aquadapt
==========================

Conventions communes à tous les dépôts de l'organisation GitHub `Aquadapt` (version 1, décembre 2026).
Chaque dépôt peut les compléter par son propre `CONTRIBUTING.md` (structure, règles du métier) ;
il ne les contredit pas.

1. Organisation des dépôts
--------------------------

**Un dépôt = un rôle.** On ne crée pas un dépôt par démo, par personne ou par essai.

| Rôle | Dépôt | Règle |
|---|---|---|
| Modules d'IA et de science des données (un dépôt par module) | `risk-exposure-mapping` (module « Comprendre le risque ») | produit des données ; pas d'application web |
| API | `back-end` | point d'accès des fronts aux données |
| Interface (application Angular) | `front-end` | lit l'API ; ne recalcule rien |
| Interface (plateforme et site sur Replit) | `aquadapt-web` | lit l'API ; ne recalcule rien |
| Documentation publique | `docs-website` | |
| Gabarits de rapports | `report_template`, `typst` | |
| Conventions et profil de l'organisation | `.github` (ce dépôt) | |

- **Deux fronts coexistent** pour le moment : `front-end` (Angular) et `aquadapt-web` (Replit, qui
  gère son propre déploiement). Tous deux lisent les mêmes données par l'API ; on n'en crée pas un
  troisième. Une nouvelle page va dans l'un d'eux, pas dans un nouveau dépôt.
- Deux dépôts communiquent par un **contrat de données** écrit dans le dépôt producteur (exemple :
  `risk-exposure-mapping/references/contrat_donnees_front.md`), jamais par un chemin de fichier d'un
  autre dépôt ni par copie de données.
- Une démo ou un prototype vit dans le dépôt qui produit ses données (`reports/demo/` pour un dépôt de
  science des données) ; sa version produit est une page d'un front.
- Un dépôt que plus personne ne fait évoluer est **archivé** (Settings → Archive), pas supprimé.

**Modules d'IA** : chaque pipeline d'IA est un module, avec son propre dépôt, nommé d'après ce
qu'il produit (`risk-exposure-mapping`, et par exemple plus tard `adaptation-measures`). Tous les
modules suivent la même structure (*Cookiecutter Data Science* : `data/`, `src/`, `notebooks/`,
`references/`, `reports/`, `tests/`), publient leurs sorties selon un contrat de données, et ne
dépendent pas les uns des autres par des chemins de fichiers. Du code commun à plusieurs modules
ira dans un dépôt partagé le jour où il existera, pas avant.

**Nommage des dépôts** : anglais, minuscules, mots séparés par des tirets (`risk-exposure-mapping`),
nom du rôle et pas de la technologie ni de la personne.

2. Règles communes
------------------

### Contenu minimal d'un dépôt

- `README.md` : ce que fait le dépôt (2 phrases), comment l'installer et le lancer, où sont les
  choses, liens vers la documentation détaillée.
- `.gitignore` adapté au langage, avec au moins `.env`, `.venv/`, `node_modules/`, `.DS_Store`,
  `__pycache__/`.
- Aucun secret dans le code ni dans l'historique : identifiants dans `.env` (ignoré), et un
  `.env.example` sans valeurs qui liste les variables attendues.
- Fichiers générés (pages HTML, figures, tables, code généré depuis un schéma OpenAPI) : toujours
  produits par un script cité dans le README ou dans le fichier lui-même ; on modifie le script ou le
  gabarit, jamais la sortie à la main.

### Branches

- La branche par défaut (`main`, ou `develop` là où elle existe déjà) doit toujours fonctionner. Dès
  qu'on est deux sur un dépôt, pas de commit direct dessus : on passe par une pull request.
- Branches de travail : `<type>/<sujet-court>`, en minuscules avec tirets, par exemple
  `feat/carte-exposition`, `fix/ordre-lat-lon`, `data/cadastre-2a215`. Les branches créées par
  Claude Code (`claude/…`) suivent la même logique de fusion.
- Une branche fusionnée est supprimée (réglage « Automatically delete head branches »).

### Messages de commit

Format : `<type>(<portée facultative>): <description>`, description en français, au présent, sans
point final, 72 caractères au plus sur la première ligne ; détails éventuels après une ligne vide.

| Type | Usage |
|---|---|
| `feat` | nouvelle fonctionnalité, nouvelle page, nouvelle sortie |
| `fix` | correction d'un bug ou d'une erreur de données |
| `data` | ajout ou mise à jour de données (brutes ou traitées) |
| `model` | nouvel essai ou changement de modèle |
| `docs` | documentation, rapports |
| `refactor` | réorganisation sans changement de comportement ni de résultat |
| `test` | tests |
| `chore` | configuration, dépendances, ménage |

Exemples : `feat(demo): carte d'exposition de San Giovanni`, `fix(api): /me renvoie l'utilisateur
connecté`, `chore: range les gabarits HTML`.

Les commits automatiques d'outils (par exemple « Published your App » de Replit) sont tolérés tels
quels.

### Pull requests

- Titre au même format que les commits ; description selon le modèle de ce dépôt (quoi, pourquoi,
  comment vérifier).
- Relecture par une autre personne quand c'est possible ; fusion en *squash* pour garder un
  historique d'une ligne par changement.

### Versions

- Une publication utilisée par un autre dépôt (jeu de données pour le back-end, version de l'API)
  porte une étiquette de **version sémantique** [SemVer](https://semver.org/lang/fr/) `vMAJEURE.MINEURE.CORRECTIF`
  (`v1.4.2`) et une release GitHub qui dit ce qui change.
  - **majeure** : changement incompatible du contrat de données ou de l'API (clé renommée ou retirée, sens ou unité
    d'un champ changé) : les dépôts qui lisent la publication doivent s'adapter ;
  - **mineure** : ajout compatible (nouvelle clé, nouvelle sortie, nouvelles données) ;
  - **correctif** : correction sans changement de format (erreur de données ou de règle corrigée).
- Tant que le contrat n'est pas stabilisé (premiers consommateurs, démos), on reste en `v0.y.z` : une mineure peut
  alors casser le contrat, la release le dit en tête. On passe en `v1.0.0` quand un dépôt de production (back-end,
  front) lit la publication.
- La release donne aussi l'**état des sources** quand il compte (par exemple « décret-liste consolidé au 17/12/2026,
  cahier Fonds vert 2026 ») : la date n'est pas dans le numéro de version, elle est dans les notes.
- Un dépôt qui en lit un autre suit une étiquette précise (jamais une branche), écrite à un seul endroit de son code.

### Nommage des fichiers

- Code, données, dossiers : minuscules, sans espace ni accent ; `snake_case` en Python,
  `kebab-case` pour les fichiers des fronts quand le framework le veut (Angular, React).
- Exception : les livrables destinés à l'extérieur (rapports PDF, tableurs remis) peuvent garder un
  nom lisible (`Rapport modélisation - Pineau.pdf`).
- Langue : documentation, commits et rapports en français ; identifiants de code en anglais. Les clés
  des données publiées restent telles que leur contrat les décrit.

### Fichiers lourds

- Rien au-dessus de 50 Mo dans Git (GitHub refuse au-delà de 100 Mo). Données volumineuses ou
  téléchargeables : ignorées par Git, avec le script qui les télécharge et leur provenance dans un
  `README.md` du dossier.
