# Disque où tu stockera ton partage
$Disk = "C:"

# Dossier où tu stockera tes partages de sous dossier
$Dossier = "Partages"


#Création dossier Partages 
$Partageounon = Read-Host "Avez vous le dossier Partage de crée ?"
               #Non ou rien
               If($Partageounon -eq "non")
               {
                New-Item -ItemType Directory -Path "$Disk\$Dossier"
               }
               Else {}

do {
#Création sous dossier Partagés
$Sousdossier = Read-Host "Quelle sera le nom du sous dossier ?"
New-Item -ItemType Directory -Path "$Disk\$Dossier\$Sousdossier"

#Création des permissions SMB
$R = Read-Host "Nom du groupe local Read"
$RW = Read-Host "Nom du groupe local Read & Write"
$TC = Read-Host "Nom du groupe local TC"

New-SmbShare -Name "$Sousdossier" -Path "$Disk\$Dossier\$Sousdossier" `
-FullAccess "$TC" `
-ChangeAccess "$RW" `
-ReadAccess "$R"


$NTFS = Get-Acl "$Disk\$Dossier\$Sousdossier"

# Mettre le deuxieme en false pour que tout dans sécurité sois supprimé
$NTFS.SetAccessRuleProtection($true, $false)

$TC_NTFS = New-Object System.Security.AccessControl.FileSystemAccessRule($TC,"FullControl","ContainerInherit,ObjectInherit","None","Allow")
$RW_NTFS = New-Object System.Security.AccessControl.FileSystemAccessRule($RW,"Modify","ContainerInherit,ObjectInherit","None","Allow")
$R_NTFS = New-Object System.Security.AccessControl.FileSystemAccessRule($R,"ReadAndExecute","ContainerInherit,ObjectInherit","None","Allow")

# Ajout des règles du dessus
$NTFS.AddAccessRule($TC_NTFS)
$NTFS.AddAccessRule($RW_NTFS)
$NTFS.AddAccessRule($R_NTFS)

# Ajout des règles sur le dossier
Set-Acl "$Disk\$Dossier\$Sousdossier" $NTFS

    do {
        $boucle = Read-Host -Prompt "Voulez-vous créer d'autres dossiers ? (oui/non)"
        $valide = $boucle -eq "oui" -or $boucle -eq "non"
        
        if (-not $valide) {
            Write-Host "Réponse invalide, veuillez répondre par oui ou non." -ForegroundColor Red
        }
    } until ($valide)

} while ($boucle -eq "oui")