# Étape 4 / Step 4: les outils temporaires / the temporary tools

🇫🇷 Avec la toolchain de l'étape 3, on compile les outils de base du nouveau système. Ils permettront d'y entrer et de continuer sans Ubuntu.

🇬🇧 The toolchain of step 3 builds the basic tools of the new system. They will make it possible to enter it and continue without Ubuntu.

| Paquet / Package | Rôle / Purpose |
|---|---|
| M4 1.4.20 | macros |
| Ncurses 6.5-20250809 | affichage dans le terminal / terminal display |
| Bash 5.3 | shell |
| Coreutils 9.7 | commandes de base (`ls`, `cp`…) / basic commands (`ls`, `cp`…) |
| Diffutils 3.12, Patch 2.8 | comparer et corriger des fichiers / compare and patch files |
| File 5.46, Findutils 4.10.0 | identifier et trouver des fichiers / identify and find files |
| Gawk 5.3.2, Grep 3.12, Sed 4.9 | traitement de texte / text processing |
| Gzip 1.14, Tar 1.35, Xz 5.8.1 | archives |
| Make 4.4.1 | automatisation des compilations / build automation |
| Binutils 2.45, passe / pass 2 | assembleur et éditeur de liens du nouveau système / assembler and linker of the new system |
| GCC 15.2.0, passe / pass 2 | compilateur du nouveau système / compiler of the new system |

## Commandes / Commands

```bash
sudo ./scripts/06-temporary-tools.sh
```

🇫🇷 Le script compile les 17 paquets avec l'utilisateur `lfs`. En cas d'arrêt, le relancer : il reprend au paquet interrompu. Les journaux sont dans `/home/lfs/logs`.

🇬🇧 The script builds the 17 packages as the `lfs` user. If it stops, run it again: it resumes at the interrupted package. The logs are in `/home/lfs/logs`.

## Vérifier / Check

🇫🇷 À la fin, le script lance les outils dans `/mnt/lfs` avec `chroot`, donc sans accès à Ubuntu, puis y compile et exécute un programme C++. La dernière ligne doit commencer par `Temporary tools ready`.

🇬🇧 At the end, the script runs the tools inside `/mnt/lfs` with `chroot`, so without access to Ubuntu, then compiles and runs a C++ program there. The last line must start with `Temporary tools ready`.

🇫🇷 GitHub Actions refait les étapes 1 à 4 sur une machine Ubuntu neuve à chaque changement des scripts.

🇬🇧 GitHub Actions repeats steps 1 to 4 on a clean Ubuntu machine whenever the scripts change.

Source : [LFS 12.4, Cross Compiling Temporary Tools](https://www.linuxfromscratch.org/lfs/view/12.4/chapter06/chapter06.html)
