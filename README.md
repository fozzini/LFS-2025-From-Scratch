# Linux From Scratch

🇫🇷 Construire un système Linux complet à partir du code source, en suivant le livre [Linux From Scratch](https://www.linuxfromscratch.org/), et documenter chaque étape.

🇬🇧 Building a complete Linux system from source code, following the [Linux From Scratch](https://www.linuxfromscratch.org/) book, and documenting every step.

<p dir="rtl">🇸🇦 بناء نظام Linux كامل من الشيفرة المصدرية باتباع كتاب <a href="https://www.linuxfromscratch.org/">Linux From Scratch</a>، مع توثيق كل خطوة.</p>

## Avancement / Progress

| Étape / Step | Statut / Status |
|---|---|
| 1. [Préparer l'hôte / Prepare the host](docs/01-host-environment.md) | ✅ Fait / Done |
| 2. [Disque et montage / Disk and mount](docs/02-disk.md) | ✅ Fait / Done |
| 3. [Toolchain croisée / Cross-toolchain](docs/03-toolchain.md) | ✅ Fait / Done |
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
- `scripts/` : hôte, image disque, sources et toolchain / host, disk image, sources and toolchain
- `logs/` : résultats des vérifications / check results

## Auteur / Author

Florian Foezon · [foezon.com](https://foezon.com) · [GitHub](https://github.com/fozzini)

Licence [MIT](LICENSE)
