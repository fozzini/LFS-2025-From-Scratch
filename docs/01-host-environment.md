# Étape 1 / Step 1: préparer l'hôte / prepare the host

🇫🇷 L'hôte est le Linux déjà installé qui sert à compiler le nouveau système. Matériel conseillé par le livre : 4 cœurs et 8 Go de mémoire.

🇬🇧 The host is the existing Linux used to compile the new system. The book recommends 4 cores and 8 GB of memory.

## 1. Installer les outils / Install the tools (Ubuntu, Debian)

```bash
sudo apt update
sudo apt install build-essential bison gawk m4 patch perl python3 texinfo xz-utils wget
```

## 2. `sh` doit être Bash / `sh` must be Bash

🇫🇷 Sur Ubuntu et Debian, `/bin/sh` pointe vers `dash`. LFS demande Bash.

🇬🇧 On Ubuntu and Debian, `/bin/sh` points to `dash`. LFS requires Bash.

```bash
sudo ln -sf bash /bin/sh
```

## 3. Vérifier / Check

```bash
./scripts/version-check.sh | tee logs/01-version-check.log
```

🇫🇷 La dernière ligne doit afficher `Errors: 0`. Les versions minimales viennent du livre LFS 12.4. Avant la compilation, les comparer à celles de la version suivie.

🇬🇧 The last line must read `Errors: 0`. Minimum versions come from the LFS 12.4 book. Compare them with the version you follow before compiling.

Source : [LFS, Host System Requirements](https://www.linuxfromscratch.org/lfs/view/stable/chapter02/hostreqs.html)
