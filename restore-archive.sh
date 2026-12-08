#!/bin/bash

if [ "$#" -ne 1 ];
then
	echo "Erreur, ce scripte ne prend en paramètre que un dossier de destination."
	exit 1
fi

if [ ! -d "$1" ]
then
	mkdir "$1"
	echo "Le dossier destination vient d'être créé avec succès."
fi


if [ ! -d "$1" ]
then
	echo "erreur de creation de "$1" "
	exit 2
fi

./check-archive.sh

echo -e "\n-----Liste des fichiers réparés: -----\n"
for fichier_chiff in $(find dossier_chiff -type f)
do
    # récupérer le nom du fichier
    fichier=$(basename "$fichier_chiff")
	
    # déchiffrer le fichier dans le bon dossier
    nom_archive=$(cat ".sh-toolbox/temp.txt")
    cle=$(grep "$nom_archive" ".sh-toolbox/archives" | cut -d':' -f3)
    if [[ ! -z "$cle" ]]
    then
    	cle=$(echo -n "$cle" | base64 -w 0)
    else
		if [ -f .sh-toolbox/$(basename "$nom_archive" .tar.gz)/KEY ]
		then
			cle=$(cat ".sh-toolbox/$(basename "$nom_archive" .tar.gz)/KEY")
			cle=$(echo -n "$cle" | base64 -w 0)
		fi
    fi
	if [[ -z "$cle" ]]
	then
		echo "Aucun fichier n'a été réparé car aucune clé n'a été retrouvée."
		echo -e "\n-----------Fin de la liste------------\n"
		exit 4
	fi
     # récupérer le dossier parent
     parent=$(basename "$(dirname "$fichier_chiff")")
    
     # création le dossier parent dans la destination
     mkdir -p "$1/$parent"
    
     #Encodage en base64
     base64 -w 0 "$fichier_chiff" > file64

     #déchiffrement 
     ./decipher "$cle" file64
     echo "Le fichier $fichier_chiff à été réparé avec succès."
	
	#Décodage depuis la base64
     base64 -d file64 > "$1/$parent/$fichier"

	rm file64    
done
echo -e "-----------Fin de la liste------------\n"

rm .sh-toolbox/temp.txt
echo -e "\nLe programme s'est exécuté avec succès."
