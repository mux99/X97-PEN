# X97-PEN - Lab autonome S4 : extension partenaire Norvantec
 
Maxime Dourov
 
## Contexte et règles d'engagement
 
Norvantec Precision vient de reprendre une petite société partenaire et a modifié son infrastructure en conséquence : nouveaux accès en DMZ et serveur DNS interne. Avant la mise en production, le client vous demande une **nouvelle évaluation externe et DMZ**.
 
Ce lab se fait **seul et à distance**. Il valide les séances S1 à S3 (énumération DMZ). La particularité : vous construisez **votre propre boîte à outils**. Chaque objectif demande un script (Bash ou recon-ng) qui automatise ce que nous avons fait à la main en cours. Les outils vus en cours (nmap, dig, recon-ng, ftp, ssh) restent autorisés pour vérifier vos scripts.
 
**Règles d'engagement**
 
Cible : uniquement le lab Norvantec et les réseaux du lab. Pour vous documenter, vous êtes libres d'utiliser toutes les ressources externes que vous voulez (IA incluse).

| | |
| --- | --- |
| Domaine | `norvantec.lab` |
| Cibles autorisées | `127.0.0.100` et la DMZ `10.60.10.0/24` |
| Hors périmètre | Les autres réseaux `10.60.x.0/24` et les passerelles en `.254` et `.1` |
| Autorisé | Reconnaissance, scans, énumération (pas d'exploitation ni de brute-force) |
 
## Prérequis : introduction à Git
 
Le lab Norvantec est distribué dans un dépôt Git. Git est un outil de gestion de versions : il garde l'historique de chaque modification d'un projet et permet de récupérer la dernière version publiée en une commande.
 
En cas de question sur l'utilisation de Git, vous pouvez consulter [https://git-scm.com/learn](https://git-scm.com/learn).
 
**Le vocabulaire à connaître**
 
- **Dépôt (repository)** : le dossier du projet avec tout son historique.
- **Clone** : votre copie locale du dépôt distant.
- **Commit** : une modification enregistrée, avec un auteur, une date et un message.
- **Remote (`origin`)** : le dépôt distant d'où vient votre clone.
- **Pull** : récupérer les nouveaux commits du dépôt distant et les appliquer à votre copie.
 
### Étape 1 - Installer et configurer Git
 
1. Installer Git : [Git for Windows](https://git-scm.com/install/windows) sous Windows, ou `sudo apt install git` sous Linux (Kali/Debian).
2. Vérifier l'installation : `git --version`.
3. Configurer votre identité (une seule fois par machine) :
 
```bash
git config --global user.name "Prénom Nom"
git config --global user.email "prenom.nom@exemple.be"
```
 
### Étape 2 - Cloner le projet
 
1. Se placer dans le dossier de travail, puis cloner le dépôt : `git clone https://github.com/mux99/X97-PEN.git X97-PEN`.
2. Entrer dans le dossier : `cd X97-PEN`.
3. Explorer : `git status` (état de votre copie), `git log --oneline` (historique), `git remote -v` (d'où vient le clone).
 
**Réussi si :** `git status` indique *« Your branch is up to date with 'origin/main' »* et `git log --oneline` affiche l'historique du projet.
 
### Étape 3 - Récupérer les mises à jour
 
1. Avant chaque séance, mettre à jour : `git pull`.
2. Si `git pull` refuse à cause de vos modifications locales :
   - `git stash` pour les mettre de côté, puis `git pull`, puis `git stash pop` pour les réappliquer ;
   - ou `git restore .` pour les abandonner et revenir à la version du dépôt.
3. Reconstruire le lab après une mise à jour : `docker compose up -d --build`.
 
**Réussi si :** ce document se trouve dans le dossier `slides` du dépôt.
 
## Objectifs
 
Chaque objectif indique ce que vous devez obtenir, l'outil à écrire et comment savoir que c'est réussi.
 
### Objectif 0 - Préparer le poste
 
1. Mettre à jour le lab (`git pull`), le reconstruire et vérifier que tous les conteneurs tournent.
2. Démarrer la journalisation de la session : `script -a session.log`.
3. Créer un nouveau workspace recon-ng nommé `s4-<nom>`.
 
### Objectif 1 - Cadrer la mission
 
1. Rédiger 3 à 5 questions au client pour confirmer le périmètre : plages d'adresses, noms de domaine, hôtes exclus, horaires autorisés, contact en cas d'incident, tout ce qui peut vous sembler utile.
2. Consigner les questions dans `scope.md`.
 
### Objectif 2 - Énumérer le DNS interne
 
**Outil à écrire : `tools/dnsenum`**
 
1. Identifier le serveur DNS de `norvantec.lab`.
2. Interroger les enregistrements de base : `SOA`, `NS`, `MX`, `TXT`.
3. Faire une résolution inverse (`PTR`) de chaque adresse des réseaux DMZ du périmètre.
 
**Réussi si :** vous avez une liste d'hôtes nom ↔ IP et vous savez expliquer d'où vient chaque entrée.
 
### Objectif 3 - Découvrir les hôtes et les ports
 
**Outil à écrire : `tools/portscan`**
 
1. Écrire un scan TCP qui liste les ports ouverts de chaque IP cible.
2. Écrire un scan UDP nmap ciblé (ports UDP courants) sur la DMZ.
 
**Réussi si :** vous avez trouvé tous les services exposés, y compris ceux qui ne tournent pas sur leur port habituel et ceux en UDP.
 
### Objectif 4 - Énumérer les services de la DMZ
 
**Outil à écrire : `tools/enumsvc`**
 
**Aide : Les slides 04 sont disponible dans le dossier slides**
 
1. **Bannières :** se connecter à chaque port TCP ouvert et enregistrer la bannière renvoyée.
2. **FTP :** tester la connexion anonyme (`ftplib` ou `ftp`), lister l'arborescence et télécharger tout ce qui est lisible dans `loot/`.
3. **SSH :** relever la bannière et les méthodes d'authentification acceptées sur chaque serveur SSH (`ssh -v` ou script NSE `ssh-auth-methods`), sans essayer de mot de passe.
4. **UDP :** identifier le service derrière chaque port UDP ouvert et ce qu'il laisse lire sans authentification.
5. Lire les fichiers récupérés et noter toute information utile (noms d'utilisateur, noms d'hôtes, procédures).
 
**Réussi si :** chaque service exposé a une ligne de résultat dans la sortie de votre outil.
 
### Objectif 5 - Vulnérabilités (pour aller plus loin)
 
**Outil à écrire : `tools/enumvuln`**
 
On passe de « quelle version tourne ? » à « quelles vulnérabilités sont connues pour cette version ? ». On **identifie** seulement : aucune exploitation.
 
1. Lancer `nmap -sV` sur les services trouvés et enregistrer le résultat en XML (`-oX`).
2. Pour chaque service, extraire du XML le produit et la version (par exemple `vsftpd 3.0.3`, `OpenSSH 9.6`).
3. Chercher automatiquement chaque produit et sa version dans la base locale d'Exploit-DB : `searchsploit "<produit> <version>"` (ajoutez `--json` pour une sortie facile à traiter dans un script).
4. Pour chaque résultat, noter la CVE associée et son score CVSS (fiche de la CVE sur [nvd.nist.gov](https://nvd.nist.gov), en lecture seulement).
5. Classer chaque résultat : **confirmé** (la version et la configuration correspondent) ou **hypothèse** (seule la version correspond ; elle peut être corrigée par un rétroportage).
6. Ajouter chaque résultat dans la table `vulnerabilities` de recon-ng.
 
**Réussi si :** vous avez un tableau *service, version, CVE, CVSS, statut* pour chaque service exposé, même quand aucune vulnérabilité n'est trouvée.
 
### Objectif 6 - Consolider dans recon-ng
 
1. Importer le XML nmap dans recon-ng (module d'import) pour remplir `hosts` et `ports`.
2. Exporter les résultats sous forme de rapport (modules `reporting/html` ou `reporting/csv`).
 
**Réussi si :** chaque service et constat trouvé apparaît dans le rapport exporté et peut être retrouvé dans le journal.
 
### Objectif 7 - Bonus : chaîner la boîte à outils
 
1. Écrire `tools/recon.sh`, qui enchaîne `dnsenum`, `portscan` et `enumsvc` sur une cible donnée et remplit le workspace recon-ng sans intervention.
2. Le relancer sur un lab réinitialisé et vérifier qu'il retrouve les mêmes résultats.
 
## Livrables
 
À remettre en fin de séance : une archive `s4-<nom>.zip` de votre dossier de travail. Elle contient vos scripts, le journal `session.log` et les rapports que vous avez produits, soit générés par recon-ng, soit rédigés à la main (en markdown par exemple).
 
Envoyez cette archive par e-mail à [teach.elliptic385@passinbox.com](mailto:teach.elliptic385@passinbox.com).
 