# Étape 2 / Step 2: le disque / the disk

🇫🇷 LFS est construit dans un fichier image et non sur un vrai disque. Une erreur ne peut donc pas effacer le PC, et l'image pourra démarrer dans une machine virtuelle.

🇬🇧 LFS is built in an image file, not on a real disk. A mistake cannot erase the PC, and the image can later boot in a virtual machine.

| Partition | Taille / Size | Rôle / Purpose |
|---|---|---|
| 1 `grub` | 1 Mo / MB | GRUB sur un disque GPT (BIOS) |
| 2 `boot` | 512 Mo / MB | `/boot`, noyaux / kernels |
| 3 `lfs-root` | le reste / the rest | système LFS / LFS system |

## Commandes / Commands

```bash
./scripts/02-create-image.sh lfs.img 30G
sudo ./scripts/03-mount.sh lfs.img
```

🇫🇷 Le second script formate l'image la première fois, puis la monte sur `/mnt/lfs`. Le relancer après un redémarrage ne reformate rien.

🇬🇧 The second script formats the image the first time, then mounts it on `/mnt/lfs`. Running it again after a reboot does not format anything.

## Vérifier / Check

```bash
findmnt -R /mnt/lfs | tee logs/02-mount.log
```

🇫🇷 On doit voir `/mnt/lfs` et `/mnt/lfs/boot`. / 🇬🇧 Both mount points must be listed.

## Démonter / Unmount

```bash
sudo ./scripts/03-mount.sh --umount
```

Source : [LFS, Creating a New Partition](https://www.linuxfromscratch.org/lfs/view/stable/chapter02/creatingpartition.html)
