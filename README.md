# README — Téléchargement, Normalisation et Compilation de Vidéos Réseaux Sociaux

Ces scripts permettent de **télécharger automatiquement toutes les vidéos** d’un compte **Instagram** ou **TikTok**, puis de **les normaliser** (même format, fps, audio) et enfin de **les assembler en une seule vidéo finale**.

---

## 📂 Structure du répertoire

```
urls-insta.txt          # Liste des URLs Instagram (une par ligne)
urls-tiktok.txt         # Liste des URLs TikTok (une par ligne)
get-videos.sh           # Script de téléchargement des vidéos
normalize-clips.sh      # Script de normalisation (taille/fps/audio uniformes)
concat_social-after_normalize.sh  # Script de concaténation finale
compil-insta/           # Vidéos brutes téléchargées depuis Instagram
compil-tiktok/          # Vidéos brutes téléchargées depuis TikTok
normalized/
 ├── insta/             # Vidéos Instagram normalisées
 └── tiktok/            # Vidéos TikTok normalisées
compil_finale.mp4       # Vidéo finale concaténée (sortie)
README.md               # Ce fichier
```

---

## ⚙️ 1. Télécharger les vidéos

### a. Préparer les listes d’URL
Chaque fichier `.txt` doit contenir **une URL par ligne**.

Exemple (`urls-insta.txt`) :
```
https://www.instagram.com/p/DIavv3cN9Zp/
https://www.instagram.com/p/DHoNhNptQfN/
```

Pour TikTok, génération automatique possible :
```bash
yt-dlp --flat-playlist --print "%(webpage_url)s" "https://www.tiktok.com/@esam.38" > urls-tiktok.txt
```

---

### b. Télécharger les vidéos
Assure-toi d’avoir installé **yt-dlp** et **ffmpeg** :
```bash
brew install yt-dlp ffmpeg
```

Puis lance :
```bash
chmod +x get-videos.sh
./get-videos.sh urls-insta.txt compil-insta
./get-videos.sh urls-tiktok.txt compil-tiktok
```

Les vidéos sont sauvegardées dans `compil-insta/` et `compil-tiktok/`.

---

## 🎛️ 2. Normaliser les vidéos

Ce script rend toutes les vidéos homogènes : même codec (H.264), même fréquence d’images (30 fps), même audio, même format visuel (16:9 ou 9:16).

### Exemple d’exécution
```bash
chmod +x normalize-clips.sh
./normalize-clips.sh
```

Le script traite automatiquement :
- `compil-insta` → `normalized/insta`
- `compil-tiktok` → `normalized/tiktok`

### Choisir le format de sortie
- **Vertical (9:16)** *(par défaut)* — idéal pour Reels / TikTok :
  ```bash
  ./normalize-clips.sh
  ```
- **Horizontal (16:9)** — idéal pour YouTube :
  ```bash
  VF="scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30" ./normalize-clips.sh
  ```

---

## 🎬 3. Concaténer toutes les vidéos

Le script `concat_social-after_normalize.sh` crée une seule vidéo en combinant :
1. Les vidéos Instagram (triées par date croissante selon le nom du fichier)  
2. Puis les vidéos TikTok

### Exécution
```bash
chmod +x concat_social-after_normalize.sh
./concat_social-after_normalize.sh
```

Ce script :
- Génère une liste propre des fichiers via Python (gère accents, apostrophes, espaces).  
- Lance `ffmpeg` pour concaténer sans ré-encodage.  
- Produit un fichier final :  
  **`compil_finale.mp4`**

---

## 🧰 4. Dépannage rapide

| Problème | Cause probable | Solution |
|-----------|----------------|-----------|
| `command not found` | Le script n’a pas les droits d’exécution | `chmod +x nom_du_script.sh` |
| `No such file or directory` | Chemin mal spécifié | Exécuter depuis le bon dossier ou corriger le chemin |
| `Enter command:` pendant la normalisation | ffmpeg lit le stdin | Ajout de `-nostdin` et redirection `< /dev/null` (déjà corrigé) |
| Apostrophes / accents dans les noms | ffmpeg échoue sur le nom du fichier | Géré automatiquement dans `concat_social-after_normalize.sh` |
| Vidéo finale change de taille | Sources de formats différents | Utiliser la version mise à jour de `normalize-clips.sh` avec filtre `scale/pad` |

---

## ✅ Résultat attendu

Une vidéo unique :  
```
compil_finale.mp4
```
- Format fixe (vertical ou horizontal selon choix)  
- Ordre chronologique (Insta puis TikTok)  
- Son et image homogènes  

---

## 🧠 Mémo : outils utilisés

| Outil | Rôle |
|--------|------|
| `yt-dlp` | Télécharge les vidéos publiques |
| `ffmpeg` | Normalise et assemble les fichiers vidéo |
| `bash` / `python3` | Automatisation, tri et génération des listes |
| `brew` | Gestionnaire d’installation sur macOS |

---

Auteur : [Chat](https://chat.openai.com/) & Gaël  
Date de mise à jour : 2025  
Version : stable
