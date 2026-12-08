# 🔐 Boîte à outils Vigenère : restauration d'archives (Bash + C)

Après une **attaque simulée**, des archives `.tar.gz` ont été chiffrées avec le **chiffre de Vigenère**.
Ce projet fournit une boîte à outils en ligne de commande pour gérer ces archives, **retrouver la clé de chiffrement** et **restaurer les fichiers**.
Projet réalisé en binôme dans le cadre d'une SAE en Licence Informatique à l'UPJV.

## Fonctionnalités

**Partie C** (dossier `src/`)
- `decipher` : déchiffre un fichier (encodé en base64) avec une clé de Vigenère
- `findkey` : retrouve la clé à partir d'un fichier en clair et de sa version chiffrée
- Fonctions communes regroupées dans une bibliothèque statique `libvig.a`

**Partie Bash** (scripts à la racine)
- `init-toolbox.sh` : crée l'espace de travail caché `.sh-toolbox` et compile les outils C si besoin
- `import-archive.sh` : importe une ou plusieurs archives (option `-f` pour écraser)
- `ls-toolbox.sh` : liste les archives avec leur date d'import et l'état de leur clé
- `check-archive.sh` : analyse une archive et cherche la clé de chiffrement
- `restore-archive.sh` : déchiffre et restaure les fichiers dans un dossier de destination
- `restore-toolbox.sh` : répare l'espace de travail s'il est incomplet

## Technologies

- C (gestion de fichiers, allocation dynamique, Makefile, bibliothèque statique)
- Bash (scripts, `tar`, `base64`, gestion des erreurs)
- Linux

## Lancer le projet

Sous Linux (ou WSL), avec `gcc` et `make` :

```bash
./init-toolbox.sh                       # prépare l'environnement et compile
./import-archive.sh mon_archive.tar.gz  # importe une archive
./ls-toolbox.sh                         # liste les archives
./check-archive.sh                      # cherche la clé
./restore-archive.sh dossier_sortie     # restaure les fichiers
```

Pour compiler seulement la partie C : `make -C src`

Les guides détaillés sont dans `README_BASH.pdf` et `src/README_C.pdf`.

## Auteurs

- Ayoub INSSI
- Melissa (binôme)

L3 Informatique, UPJV
