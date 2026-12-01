# Liste complète des constats – audit CP8 Site A

Auteur : Charles Maduba – du 28/11/2026 au 01/12/2026

Sur 23 constats : 3 conformes, 13 corrigés ou atténués, 3 acceptés ou notés, 4 à traiter.

| N° | Machine | Constat | Gravité | Statut |
| --- | --- | --- | --- | --- |
| 1 | glpi01 | Seuls les ports 22 (SSH) et 80 (HTTP) sont ouverts, le reste est filtré par UFW | – | Conforme |
| 2 | glpi01 | GLPI est servi en HTTP : les mots de passe circulent en clair | Moyenne | À traiter (HTTPS) |
| 3 | glpi01 | Apache affiche sa version exacte | Faible | Corrigé |
| 4 | DC01 | Serveur web IIS installé sur le contrôleur de domaine, sans utilité | Moyenne | Corrigé (désinstallé) |
| 5 | DC01 | LDAP 389 non chiffré entre GLPI et l'AD | Moyenne à élevée | À traiter (LDAPS) |
| 6 | DC01 | RDP accessible depuis tout le réseau | Moyenne | Corrigé |
| 7 | DC01 | Certificat RDP auto-signé | Faible | À traiter (autorité de certification interne) |
| 8 | DC01 | RDP : NLA exigée et chiffrement TLS forcé | – | Conforme |
| 9 | DC01 | SMBv1 désactivé, signature SMB exigée | – | Conforme |
| 10 | DC01 | WinRM (port 5985, HTTP) ouvert à tout le réseau | Faible | Noté, à restreindre |
| 11 | DC01 | Les ports inutilisés répondent « closed » au lieu d'être ignorés | Faible | Corrigé (via le n° 19) |
| 12 | DC01 | Licence Windows Server d'évaluation | Info | Noté |
| 13 | glpi01 | Le compte générique « stagiaire » a les droits sudo | Moyenne | Corrigé |
| 14 | glpi01 | Aucune protection contre la force brute sur SSH | Moyenne | Corrigé (Fail2ban) |
| 15 | DC01 | Le mot de passe du compte de service GLPI n'expire jamais | Faible | Risque accepté (mot de passe long, aucun droit d'administration, changement annuel) |
| 16 | glpi01 | DNS de secours dépendant de la box Internet (192.168.1.254) | Faible | Corrigé (proxy DNS VirtualBox 10.0.3.3) |
| 17 | DC01 / glpi01 | DC01 ne résout pas les noms Internet : environ 15 s d'attente par requête | Faible à moyenne | Atténué (1 s) ; cible production : redirecteur DNS |
| 18 | glpi01 | SSH accepte encore les mots de passe (pas de clés) | Moyenne | À traiter |
| 19 | DC01 | Pare-feu inactif en pratique : carte en profil Public, profil Public désactivé | Élevée | Corrigé |
| 20 | DC01 | Rôle serveur FTP installé et inutilisé | Faible | Corrigé (désinstallé) |
| 21 | glpi01 | 144 mises à jour en attente, dont 78 de sécurité (Apache, PHP, MariaDB, noyau…) | Élevée | Corrigé + mises à jour automatiques |
| 22 | glpi01 | Réglages SSH par défaut (6 essais, redirections autorisées) | Moyenne | Corrigé |
| 23 | glpi01 | Pas de bannière légale à la connexion | Faible | Corrigé |

## Risques acceptés (suggestions Lynis non appliquées)

| Sujet | Décision | Justification |
| --- | --- | --- |
| Partitions séparées /home et /var | Accepté en laboratoire | Demande une réinstallation ; à prévoir en production |
| Changement du port SSH 22 | Non appliqué | Cache le service sans le protéger ; Fail2ban et les clés sont plus efficaces |
| allow_url_fopen = Off (PHP) | À tester avant | Peut empêcher GLPI de fonctionner |
| Version d'OpenSSH visible | Accepté | Le protocole SSH impose une bannière de version ; elle est à jour |
