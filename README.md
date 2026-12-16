# git-review

Un client Git de bureau, pensé pour relire du code avec Claude.

Ce dépôt contient le site de présentation, publié sur **https://hodess.github.io/git-review-releases**, et les
[versions](https://github.com/hodess/git-review-releases/releases) de l'app (paquet `.deb` et AppImage, Linux x86_64).
Le code source de git-review n'est pas public.

## Comment il est mis à jour

Le workflow `Release` du dépôt de git-review publie chaque nouvelle version ici, puis passe la ligne `version:` de
`_config.yml` à cette version, que la page (`index.html`) affiche en bas. Chaque version contient aussi ses paquets
sans numéro (`git-review_amd64.deb`, `git-review_amd64.AppImage`) : les liens de la page et `install.sh` passent par
`releases/latest/download/`, qui donne toujours la dernière version. Le reste du site se modifie à la main, dans ce
dépôt.

`install.sh` est le script de `curl -fsSL https://hodess.github.io/git-review-releases/install.sh | sh`.

## Langues

L'anglais est la langue par défaut du site : une page anglaise est à la racine, sa jumelle française dans `fr/`, sous
le même nom (`security.html`, `fr/security.html`). Leur front matter porte `lang`, `alt` (l'autre langue, qui fait
apparaître le sélecteur EN · FR de l'en-tête) et, dans `fr/`, `root: ../`. Les pages pas encore traduites restent en
français, à la racine.

## Retours

Les formulaires d'issue (`.github/ISSUE_TEMPLATE/`) : « Bug » et « Idea », sans issue vide. Un problème de sécurité se
signale en privé (Security ▸ Report a vulnerability).

