# DC01 - corrections du 01/12/2026 (audit CP8) - Charles Maduba
# A executer dans PowerShell en administrateur, apres un instantane de la VM.

# 1. Pare-feu actif sur les 3 profils (la carte reseau du DC est en profil Public)
Set-NetFirewallProfile -Profile Private,Public -Enabled True
Get-NetFirewallProfile | Format-Table Name, Enabled

# 2. RDP autorise uniquement depuis le poste d'administration
Get-NetFirewallRule -Group "@FirewallAPI.dll,-28752" | Set-NetFirewallRule -RemoteAddress 192.168.56.1
Get-NetFirewallRule -Group "@FirewallAPI.dll,-28752" | Get-NetFirewallAddressFilter | Format-Table RemoteAddress

# 3. Suppression des roles inutiles (IIS et FTP), puis redemarrage
Uninstall-WindowsFeature Web-Server, Web-Ftp-Server -IncludeManagementTools
# Restart-Computer
