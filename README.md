# Audit de vulnérabilités et durcissement – Site A (AD + GLPI)

**Auteur : Charles Maduba** – Titre professionnel Administrateur d'Infrastructures Sécurisées (AIS), GRETA Essonne
**Période : du 28/11/2026 au 01/12/2026** – [English version below](#english-version)

Audit de sécurité d'une petite infrastructure d'entreprise en laboratoire (contrôleur de domaine Windows + serveur GLPI Linux), suivi des corrections et d'une mesure avant/après.

**Résultat :** score Lynis de glpi01 passé de **66 à 75**, **0 avertissement**, **78 correctifs de sécurité installés**, et pare-feu du contrôleur de domaine **réactivé** (il était inactif en pratique).

> Les noms de comptes et le nom d'utilisateur Windows sont floutés sur les captures. Les adresses 192.168.56.x sont privées : le laboratoire n'est pas joignable depuis Internet.

---

## 1. Périmètre

| Machine | Système | IP | Rôle |
| --- | --- | --- | --- |
| DC01 | Windows Server 2022 | 192.168.56.10 | Contrôleur de domaine `exemple.lan` (Active Directory, DNS) |
| glpi01 | Debian 13 | 192.168.56.20 | GLPI 11 (Apache, PHP, MariaDB), authentification LDAP sur DC01 |
| Poste d'administration | Windows 11 | 192.168.56.1 | Poste qui réalise l'audit |

Réseau VirtualBox host-only 192.168.56.0/24.

## 2. Méthode et outils

- **Nmap 7.99** depuis le poste d'administration : ports ouverts, versions (`-sV`), scripts NSE « safe » (SMB, RDP).
- **Lynis 3.1.4** sur glpi01 : audit de durcissement (environ 270 tests).
- **Commandes système** : PowerShell (pare-feu, RDP, comptes AD), `apt`, `journalctl`, `sshd -T`, `fail2ban-client`, `curl`, `dig`.
- Précautions : outils en lecture seule pendant l'audit, instantané VirtualBox avant chaque changement, copie `.bak` des fichiers modifiés, test de syntaxe avant redémarrage d'un service, nouvelle session SSH testée avant de fermer l'ancienne.

## 3. Avant / après

| Machine | Indicateur | Avant | Après |
| --- | --- | --- | --- |
| glpi01 | Score Lynis | 66 / 100 | **75 / 100** |
| glpi01 | Avertissements Lynis | 1 | **0** |
| glpi01 | Suggestions Lynis | 52 | **41** |
| glpi01 | Mises à jour en attente | 144 (dont 78 de sécurité) | **0**, mises à jour de sécurité automatiques |
| glpi01 | Version affichée par Apache | Apache 2.4.67 (Debian) | **Apache** (sans version) |
| glpi01 | Comptes avec sudo | 2 | **1** (compte nominatif) |
| glpi01 | Protection force brute | aucune | **Fail2ban** (3 échecs / 10 min → 10 min de bannissement) |
| DC01 | Pare-feu Windows | actif seulement en profil Domaine, carte réseau en profil Public | **actif sur les 3 profils** |
| DC01 | Ports inutilisés | « closed » (986) | **« filtered »** (987) |
| DC01 | Accès RDP | tout le réseau | **192.168.56.1 uniquement** |
| DC01 | Rôles inutiles | IIS + FTP | **désinstallés** |

| Avant | Après |
| --- | --- |
| ![Lynis 66](captures/08-lynis-initial-66.png) | ![Lynis 75](captures/23-lynis-final-75.png) |

## 4. Constats principaux

| N° | Machine | Constat | Gravité | Statut |
| --- | --- | --- | --- | --- |
| 19 | DC01 | Pare-feu inactif en pratique (profil Public désactivé) | Élevée | Corrigé |
| 21 | glpi01 | 144 mises à jour en attente, dont 78 de sécurité | Élevée | Corrigé |
| 5 | DC01 | LDAP 389 non chiffré entre GLPI et l'AD | Moyenne à élevée | À traiter (LDAPS) |
| 2 | glpi01 | GLPI en HTTP | Moyenne | À traiter (HTTPS) |
| 4 | DC01 | Serveur web IIS inutile sur le DC | Moyenne | Corrigé |
| 6 | DC01 | RDP ouvert à tout le réseau | Moyenne | Corrigé |
| 13 | glpi01 | Compte générique « stagiaire » avec sudo | Moyenne | Corrigé |
| 14 | glpi01 | Pas de protection contre la force brute SSH | Moyenne | Corrigé |
| 18 | glpi01 | SSH accepte les mots de passe | Moyenne | À traiter (clés) |
| 22 | glpi01 | Réglages SSH par défaut | Moyenne | Corrigé |
| 3 | glpi01 | Apache affiche sa version | Faible | Corrigé |
| 16 / 17 | glpi01 / DC01 | DNS de secours dépendant de la box, ~15 s d'attente | Faible | Corrigé / atténué |
| 20 | DC01 | Rôle FTP installé et inutilisé | Faible | Corrigé |
| 23 | glpi01 | Pas de bannière légale | Faible | Corrigé |
| 8 / 9 | DC01 | RDP avec NLA + TLS ; SMBv1 désactivé, signature SMB exigée | – | Conforme |

Le tableau complet (23 constats) : [constats-complets.md](constats-complets.md).

## 5. Corrections, avec preuves

### glpi01 – mises à jour (29/11)
`apt upgrade` de 144 paquets (Apache 2.4.71, PHP 8.4.28, MariaDB 11.8.9, noyau 6.12.118), choix de `/dev/sda` à la question GRUB (la VM est un clone), redémarrage, vérification des services.

![GRUB](captures/11-grub-dev-sda.png)
![Redémarrage](captures/13-redemarrage-noyau.png)

### glpi01 – Fail2ban (30/11), testé
![Bannissement](captures/17a-fail2ban-test-ban.png)
![Statut](captures/17b-fail2ban-statut-banni.png)

### glpi01 – SSH, sudo, Apache, bannière, mises à jour automatiques (30/11 et 01/12)
![SSH](captures/18-ssh-durcissement.png)
![sudo](captures/19-sudo-stagiaire-retire.png)
![Apache](captures/20b-curl-apres.png)
![Bannière](captures/21-banniere-legale.png)
![unattended-upgrades](captures/22-mises-a-jour-auto.png)

Fichiers de configuration : [`config/`](config/).

### DC01 – pare-feu, RDP, IIS/FTP (01/12)
| Avant | Après |
| --- | --- |
| ![Pare-feu avant](captures/25-dc01-pare-feu-avant.png) | ![Pare-feu après](captures/26-dc01-pare-feu-apres.png) |

![RDP restreint](captures/27a-rdp-restreint.png)
![RDP bloqué depuis glpi01](captures/27c-rdp-glpi01-bloque.png)
![Nmap DC01 final](captures/29-nmap-dc01-final.png)

## 6. Difficultés et solutions

| Difficulté | Diagnostic | Solution |
| --- | --- | --- |
| Script Nmap RDP en erreur | Bug du script, pas du serveur | Vérification directe en PowerShell : NLA = 1, TLS = 2 |
| Connexion GLPI refusée après la mise à jour | Services OK, source AD OK, port LDAP OK → mot de passe AD expiré (politique 42 jours) | Réinitialisation ; la mise à jour n'était pas en cause |
| Requêtes DNS Internet très lentes | DC01 n'a ni accès Internet ni redirecteur | Proxy DNS VirtualBox + `timeout:1` : 15 s → 1 s |
| Profil réseau « Public » sur DC01 | Réseau host-only sans passerelle, redémarrer NLA ne suffit pas | Pare-feu activé sur tous les profils |

## 7. Actions restantes

1. HTTPS pour GLPI.
2. LDAPS + autorité de certification interne (règle aussi le certificat RDP auto-signé).
3. Authentification SSH par clé, mots de passe désactivés.
4. Limiter WinRM (5985) au poste d'administration.
5. auditd, AIDE, rkhunter, règles de mots de passe (suggestions Lynis restantes).

Toutes les captures : [`captures/`](captures/).

---

## English version

**Vulnerability audit and hardening of a small lab infrastructure** (Windows domain controller + Linux GLPI service-desk server), 28/11/2026 – 01/12/2026, by **Charles Maduba** (AIS – Secure Infrastructure Administrator training, GRETA Essonne).

**Result:** Lynis hardening score on glpi01 raised from **66 to 75**, **0 warnings**, **78 security updates installed**, and the domain controller's firewall **re-enabled** (it was effectively off).

**Scope:** DC01 (Windows Server 2022, AD DS + DNS, 192.168.56.10), glpi01 (Debian 13, GLPI 11 with LDAP authentication against AD, 192.168.56.20), audited from a Windows 11 admin workstation (192.168.56.1) on a VirtualBox host-only network.

**Method:** Nmap 7.99 (port and version scans, safe NSE scripts for SMB and RDP), Lynis 3.1.4, and system commands (PowerShell, apt, journalctl, sshd -T, fail2ban-client). Read-only tools during the audit; VM snapshot, config backup and syntax test before every change.

**Main fixes:**
- glpi01: 144 package updates (78 security), automatic security updates, Fail2ban (3 failures in 10 min → 10 min ban, tested), SSH hardening (MaxAuthTries 3, forwarding disabled, verbose logging, legal banner), sudo removed from a generic account, Apache version hidden, DNS fallback fixed (lookups 15 s → 1 s).
- DC01: firewall enabled on all profiles (the NIC was classified "Public", a profile that was disabled), RDP restricted to the admin workstation, unused IIS and FTP roles removed.

**Compliant already:** RDP requires NLA and forces TLS; SMBv1 disabled and SMB signing required.

**Lessons learned:** two tools complement each other (Nmap sees what is exposed, Lynis/apt see whether it is patched); verify hypotheses one by one (a GLPI login failure after updating turned out to be an expired AD password, not the update); a firewall rule is useless if the active profile is disabled.

**Next steps:** HTTPS for GLPI, LDAPS with an internal CA, SSH key authentication, restrict WinRM, auditd/AIDE/rkhunter.

Screenshots are in [`captures/`](captures/) (account names blurred), configuration files in [`config/`](config/).
