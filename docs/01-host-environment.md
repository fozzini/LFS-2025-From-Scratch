# 🧱 Étape 1 : Préparation de l’environnement hôte

> 🎯 Objectif : préparer le système hôte à compiler un Linux From Scratch stable

## ✅ Vérification de l’architecture

```bash
uname -m
```

Résultat attendu : `x86_64`

## 🔧 Mise à jour du système

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install build-essential bison gawk texinfo xz-utils wget vim python3 -y
```

## 🧩 Vérification des outils requis

Crée un script `version-check.sh` :

```bash
cat > version-check.sh << "EOF"
#!/bin/bash
set -e
echo "Checking tool versions..."
bash --version | head -n1
gcc --version | head -n1
g++ --version | head -n1
ld --version | head -n1
make --version | head -n1
tar --version | head -n1
bison --version | head -n1
gawk --version | head -n1
texinfo --version | head -n1
xz --version | head -n1
EOF
chmod +x version-check.sh
./version-check.sh
```

## 🧠 Test GCC 64 bits

```bash
echo 'int main(){}' > dummy.c
cc dummy.c
readelf -l a.out | grep 'Requesting'
```

Résultat attendu :
```
Requesting program interpreter: /lib64/ld-linux-x86-64.so.2
```

Puis nettoyer :
```bash
rm -v dummy.c a.out
```

## 📚 Liste des 35 outils nécessaires

| # | Outil | Rôle |
|--|-------|------|
| 1 | bash | Interpréteur de commandes |
| 2 | binutils | Assembler / linker |
| 3 | gcc | Compilateur C |
| 4 | g++ | Compilateur C++ |
| 5 | glibc | Lib standard du système |
| 6 | coreutils | Commandes de base |
| 7 | make | Système de build |
| 8 | gawk | Traitement de texte |
| 9 | sed | Éditeur de texte |
| 10 | grep | Recherche dans fichiers |
| ... | ... | ... |

_(Voir README ou site LFS pour la liste complète et liens)_