#!/bin/bash
#Lister les archives de .sh-toolbox
if [ ! -d ".sh-toolbox" ]
then 
	echo "Le fichier .sh-toolbox n'existe pas !"
	exit 1
fi
	
	
echo "les archives disponibles sont : "
ls .sh-toolbox | grep -E '.tar.gz'

echo "Choisi un archive a verifier: "
read archive
touch ".sh-toolbox/temp.txt"
echo "$archive" > ".sh-toolbox/temp.txt"

if [ ! -f ".sh-toolbox/$archive" ]
then 
	echo "Archive introuvable!"
	exit 2
fi
if [[ "$archive" != *.tar.gz ]] 
then
	echo "Le fichier "$archive" n'a pas l'extension .gz"
	exit 1
fi
echo "Vous avez choisi $archive"
	
	
#decompresser le fichier archive dans un dossier temp

mkdir -p .sh-toolbox/doss_temp
 
if ! tar -xzf .sh-toolbox/$archive -C .sh-toolbox/doss_temp 2>/dev/null
then
	echo "Erreur lors de décompression"
	exit 3
fi
	
#parcourir le fichier des logs
chemin_log=".sh-toolbox/doss_temp/var/log/auth.log"
if [ ! -f "$chemin_log" ]
then 
	echo "Le fichier des logs est manquant!"
	exit 4
fi
   
echo "Veuillez patienter quelques instants..."
while read -r i
do
	echo "$i" > file_temp #pour ne pas afficher le contenu de fichier des log sur le terminal alors on le stocke dans un fichier temporaire
done < "$chemin_log" 
	
	
#recuperer la dernier ligne qui contient motif admin
ligne=$(grep " admin" "$chemin_log" | tail -n 1)
	
#recuperer la date et l'heure de derniere connexion de l'admin
derniere_conx=$(echo "$ligne" | cut -d' ' -f1,2,3)
derniere_conx=$(date -d "$derniere_conx" +%s)
echo -e "\nL'attaque a été opéré à cette date: $derniere_conx\n"

#question 5
chemin_data=".sh-toolbox/doss_temp/data"

if [ -z "$(ls -A "$chemin_data")" ]
then 
	echo "Le dossier de donnee est vide"
	exit 5
fi
	



mkdir -p dossier_chiff
mkdir -p dossier_clair

for file in $(find "$chemin_data" -type f)
do
	fdate=$(stat -c %Y "$file")
	if [ "$fdate" -ge "$derniere_conx" ]
	then 
		echo "Ce fichier est modifié apres la derniere connexion de admin: "$file". (Fichier chiffré)."
		doss=$(basename "$(dirname "$file")")
		mkdir -p "dossier_chiff/$doss"
		cp "$file" "dossier_chiff/$doss/"
	else 
	   	echo "Ce fichier n'a pas été modifié apres la derniere connexion de admin: "$file". (Fichier preservé)."
	   	doss=$(basename "$(dirname "$file")")
	   	mkdir -p "dossier_clair/$doss"
		cp "$file" "dossier_clair/$doss/"
	fi
done

echo
for file in $(find "$chemin_data" -type f)
do
    fdate=$(stat -c %Y "$file")
    if [ "$fdate" -ge "$derniere_conx" ]
    then
        nom=$(basename "$file")
        taille=$(wc -c < "$file")
        echo "Fichier modifié détecté : $file"
        
        for fich in $(find "$chemin_data" -type f)
        do
            fdate2=$(stat -c %Y "$fich")
            if [ "$fdate2" -lt "$derniere_conx" ]
            then
                if [ "$(basename "$fich")" = "$nom" ]
                then
                    if [ "$(wc -c < "$fich")" -eq "$taille" ]
                    then
                        echo "Le fichier non modifié correspondant est $fich"
                    fi
                fi
            fi
        done

        echo
    fi
done

make -C src
mv src/decipher ./decipher
mv src/findkey ./findkey

cle=""
trouver="Faux"
for fichier_clair in $(find dossier_clair -type f)
do
	for fichier_chiff in $(find dossier_chiff -type f)
	do 
		if [[ $(basename "$fichier_clair") == $(basename "$fichier_chiff") ]]
		then 
			base64 -w 0 "$fichier_clair" > clair64
			base64 -w 0 "$fichier_chiff" > chiff64
			echo -e "\nLa taille de la clé est: "
			cle=$(./findkey clair64 chiff64 )
			trouver="Vrai"
			break
		fi
	done
	if [[ "$trouver" == "Vrai" ]]
	then
		break
	fi
done

if [[ -z "$cle" ]]
then
	echo -e "\nAucune clé n'a été trouvé."
	exit 1
fi

champ_cle=$(grep "$archive" ".sh-toolbox/archives" | cut -d':' -f3)
champ_4=$(grep "$archive" ".sh-toolbox/archives" | cut -d':' -f4)
echo -e "\nLa clé a été trouvé avec succès\nen base64: $cle"
cle=$(echo "$cle" | base64 -d -w 0)
echo -e "en version décodé: $cle\n"
teste=$(echo "$cle" | awk '/[^[:print:]]/ {print "cara_non_impr"}')

if [[ -z "$champ_cle"  &&  -z "$teste" && -z "$champ_4" ]]
then
	sed -i "/$archive/ s/$/$cle:s/" .sh-toolbox/archives
	if ! grep -q "$cle:s" .sh-toolbox/archives
	then
		echo "L'archive n'a pas été mise à jour."
    		exit 3
	fi
	
fi

if [[ -z "$champ_cle" && ! -z "$teste" && -z "$champ_4" ]]
then
	sed -i "/$archive/ s/$/:f/" .sh-toolbox/archives
	if ! grep -q ":f" .sh-toolbox/archives
	then
		echo "L'archive n'a pas été mise à jour."
    		exit 3
	fi
	mkdir -p .sh-toolbox/$(basename $archive .tar.gz)
	touch .sh-toolbox/$(basename $archive .tar.gz)/KEY
	echo "$cle" > .sh-toolbox/$(basename $archive .tar.gz)/KEY
fi

rm clair64
rm chiff64
exit 0


















