# Linux From Scratch

🇫🇷 Construire un système Linux complet à partir du code source, en suivant le livre [Linux From Scratch](https://www.linuxfromscratch.org/), et documenter chaque étape.

🇬🇧 Building a complete Linux system from source code, following the [Linux From Scratch](https://www.linuxfromscratch.org/) book, and documenting every step.

## Avancement / Progress

| Étape / Step | Statut / Status |
|---|---|
| 1. [Préparer l'hôte / Prepare the host](docs/01-host-environment.md) | ✅ Fait / Done |
| 2. [Disque et montage / Disk and mount](docs/02-disk.md) | 🔧 En cours / In progress |
| 3. Toolchain temporaire / Temporary toolchain | À venir / To do |
| 4. Chroot | À venir / To do |
| 5. Système de base / Base system | À venir / To do |
| 6. Noyau et GRUB / Kernel and GRUB | À venir / To do |
| 7. Premier démarrage / First boot | À venir / To do |

## Démarrer / Get started

```bash
git clone https://github.com/fozzini/LFS-2025-From-Scratch
cd LFS-2025-From-Scratch
./scripts/version-check.sh
```

## Contenu / Contents

- `docs/` : une page par étape / one page per step
- `scripts/` : vérification de l'hôte, création et montage de l'image / host check, image creation and mount
- `logs/` : résultats des vérifications / check results

## Auteur / Author

Florian Foezon · [foezon.com](https://foezon.com) · [GitHub](https://github.com/fozzini)

Licence [MIT](LICENSE)
