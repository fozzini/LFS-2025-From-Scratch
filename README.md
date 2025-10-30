# 🧱 Linux From Scratch 2025 — Build Your Own Linux  
### 🇫🇷 & 🇬🇧 Documentation bilingue (Français / English)

![Progress](https://img.shields.io/badge/Progress-1%2F7%20Étapes%20terminées%20%2F%201%2F7%20Steps%20Completed-green?style=for-the-badge&logo=linux)

## 🇫🇷 Présentation

Bienvenue dans **LFS-2025-From-Scratch**, un projet éducatif complet visant à construire un système Linux **entièrement compilé à la main**, depuis le code source.

L’objectif est d’apprendre comment un système GNU/Linux fonctionne en profondeur — de la toolchain initiale jusqu’au bootloader — tout en documentant chaque étape proprement.

### 🎯 Objectifs du projet

- Comprendre les fondations d’un système Linux  
- Compiler manuellement chaque composant (GCC, Glibc, Bash, etc.)  
- Créer un environnement stable, reproductible et documenté  
- Partager l’expérience sur GitHub  

## 🇫🇷 Structure du projet

| Dossier | Description |
|----------|-------------|
| `docs/` | Documentation complète, étape par étape (01 → 07) |
| `scripts/` | Scripts Bash/PowerShell utilisés pour automatiser certaines étapes |
| `logs/` | Rapports de vérification, résultats de compilation, etc. |
| `sources/` | Liens de téléchargement et checksums des paquets LFS |
| `screenshots/` | Captures d’écran de chaque étape |

## 🇫🇷 Progression du projet

| Étape | Titre | Statut |
|-------|--------|--------|
| 1️⃣ | Préparation de l’environnement hôte | ✅ Terminé |
| 2️⃣ | Partition et montage du disque (`/mnt/lfs`) | 🔧 En cours |
| 3️⃣ | Construction de la Toolchain temporaire | ⏳ À venir |
| 4️⃣ | Entrée dans le chroot et configuration du système | ⏳ À venir |
| 5️⃣ | Compilation du système de base | ⏳ À venir |
| 6️⃣ | Installation du noyau Linux et GRUB | ⏳ À venir |
| 7️⃣ | Tests, nettoyage et premier démarrage | ⏳ À venir |

📊 **Progression globale :** 1 / 7 étapes complétées

## 🇬🇧 Project Overview

Welcome to **LFS-2025-From-Scratch**, a full educational project designed to build a **Linux system entirely from source code**.

The goal is to understand how a GNU/Linux system works internally — from the initial toolchain to the bootloader — while documenting every step along the way.

### 🎯 Project Goals

- Understand the fundamentals of a Linux system  
- Manually compile each package (GCC, Glibc, Bash, etc.)  
- Build a stable, reproducible, and documented environment  
- Share the complete process on GitHub  

## 📖 Documentation (Docs)

📖 [Étape 1 / Step 1 — Préparation de l’environnement hôte](./docs/01-host-environment.md)
📄 [Liste des 35 outils essentiels pour LFS](docs/35-outils-LFS.md)

---

## 🧑‍💻 Auteur / Author

**Florian Foezon**  
📍 Djeddah, KSA  
🔗 [GitHub — FlorianFoezon](https://github.com/FlorianFoezon)

## 📜 Licence / License

Distributed under the **MIT License** — see [LICENSE](./LICENSE) for details.

---

_Projet éducatif open-source — Maintenu par Florian Foezon_  
_Educational open-source project — Maintained by Florian Foezon_
