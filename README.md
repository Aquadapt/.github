Aquadapt : conventions de l'organisation
========================================

Ce dépôt réunit ce qui vaut pour tous les dépôts de l'organisation GitHub `Aquadapt` :

- [`CONTRIBUTING.md`](CONTRIBUTING.md) : rôle de chaque dépôt, nommage, branches, messages de commit,
  pull requests, versions, fichiers lourds ;
- [`pull_request_template.md`](pull_request_template.md) : modèle de description des pull requests ;
- [`scripts/appliquer_reglages.sh`](scripts/appliquer_reglages.sh) : applique à tous les dépôts (ou à
  ceux qu'on nomme) les réglages de fusion communs : squash seulement, titre du commit = titre de la PR,
  branche supprimée après fusion. À lancer par un administrateur (`gh auth login` puis
  `scripts/appliquer_reglages.sh --essai` pour voir l'état, sans `--essai` pour appliquer). Un nouveau
  dépôt créé depuis `module-template` doit aussi le passer : GitHub ne recopie pas ces réglages.

Les règles de protection de `main` (pull request obligatoire, tests verts, pas de force-push) sont
définies une seule fois au niveau de l'organisation (Organization settings → Repository → Rulesets) et
s'appliquent à tous les dépôts, y compris les futurs.

Quand ce dépôt est **public**, GitHub utilise ces deux fichiers par défaut dans chaque dépôt de
l'organisation qui n'a pas les siens. Tant qu'il est privé, ils servent de référence à consulter.
Ils ne contiennent ni secret ni donnée.

Pour changer une convention : pull request sur ce dépôt, titre `docs: …`.
