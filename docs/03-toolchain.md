# Étape 3 / Step 3: la toolchain / the toolchain

🇫🇷 On fabrique un compilateur qui ne dépend plus d'Ubuntu. Il servira à construire tout le reste.

🇬🇧 This step builds a compiler that no longer depends on Ubuntu. It will build everything else.

| Paquet / Package | Rôle / Purpose |
|---|---|
| Binutils 2.45 | assembleur et éditeur de liens / assembler and linker |
| GCC 15.2.0 | compilateur / compiler |
| Linux 6.16.1 | en-têtes du noyau / kernel headers |
| Glibc 2.42 | bibliothèque C / C library |
| Libstdc++ | bibliothèque C++ / C++ library |

## Commandes / Commands

```bash
sudo ./scripts/04-prepare.sh
sudo ./scripts/05-toolchain.sh
```

🇫🇷 Le premier script télécharge les sources du livre, vérifie leur somme de contrôle et crée l'utilisateur `lfs`, qui n'a aucun droit sur Ubuntu. Le second compile les cinq paquets. En cas d'arrêt, le relancer : il reprend au paquet interrompu.

🇬🇧 The first script downloads the sources of the book, checks their checksums and creates the `lfs` user, who has no rights on Ubuntu. The second builds the five packages. If it stops, run it again: it resumes at the interrupted package.

## Vérifier / Check

🇫🇷 À la fin, le script compile un programme C++ et contrôle qu'il utilise les bibliothèques de `/mnt/lfs` et non celles d'Ubuntu. La dernière ligne doit commencer par `Toolchain ready`.

🇬🇧 At the end, the script compiles a C++ program and checks that it uses the libraries in `/mnt/lfs`, not those of Ubuntu. The last line must start with `Toolchain ready`.

🇫🇷 GitHub Actions refait les étapes 1 à 3 sur une machine Ubuntu neuve à chaque changement des scripts.

🇬🇧 GitHub Actions repeats steps 1 to 3 on a clean Ubuntu machine whenever the scripts change.

Source : [LFS 12.4, Compiling a Cross-Toolchain](https://www.linuxfromscratch.org/lfs/view/12.4/chapter05/chapter05.html)
