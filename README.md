# git-review

Un client Git de bureau, pensé pour relire du code avec Claude.

Ce dépôt contient le site de présentation, publié sur **https://hodess.github.io/git-review-releases**, et les
[versions](https://github.com/hodess/git-review-releases/releases) de l'app (paquet `.deb` et AppImage, Linux x86_64).
Le code source de git-review n'est pas public.

## Comment il est mis à jour

Le workflow `Release` du dépôt de git-review publie chaque nouvelle version ici, puis passe la ligne `version:` de
`_config.yml` à cette version. La page (`index.html`) s'en sert pour afficher la version et construire ses liens de
téléchargement. Le reste du site se modifie à la main, dans ce dépôt.
