#!/bin/bash

if [ ! -d .sh-toolbox ]
then
	echo "Le dossier .sh-toolbox n'existe pas."
	mkdir .sh-toolbox
	echo "Le dossier .sh-toolbox vient d'être créé avec succès."
else
	echo "Le dossier .sh-toolbox existe déjà."
fi

cd .sh-toolbox

if [ ! -f archives ]
then
	echo "Le fichier archives n'existe pas."
	touch archives
	echo "Le fichier archives vient d'être créé avec succès."
else
	echo "Le fichier archives existe déjà."
fi 

echo "0" > "archives"

nb=$(ls -A | wc -l) #option A affiche tous fichiers sauf . et ..

if [ "$nb" -ne 1 ]
then
	echo "Il y a d'autres fichiers ou sous dossiers dans .sh-toolbox."
	exit 2
fi

cd ..

if ! command -v gcc >/dev/null 2>&1
then
	echo "erreur, le compilateur n'est pas disponible"
	exit 11
fi

if ! [ -e decipher ]
then
    if [ -f src/decipher.c ]
    then
        if  make -C src 
        then
            echo "Decipher est compilé"
            mv src/decipher . # mettre decipher dans le repertoir courant
        else
            echo "Erreur, la compilation a échoué"
            exit 12
        fi
    else        
        echo " decipher.c est introuvable "
        exit 10
    fi
else 
    echo "le fichier binaire decipher existe déja"
fi

if ! [ -e findkey ]
then
    if [ -f src/findkey.c ]
    then
        if make -C src 
        then
            echo "findkey est compilé"
            mv src/findkey .
        else
            echo "Erreur, la compilation a échoué"
            exit 12
        fi
    else 
        echo "findkey.c est introuvable "
        exit 10
    fi  
else 
    echo "le fichier binaire findkey existe déja"
fi

exit 0
