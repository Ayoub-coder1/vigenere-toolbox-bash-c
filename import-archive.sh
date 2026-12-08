#!/bin/bash

# Vérification du nombre de paramètres
if [ $# -lt 1 ]
then
    echo "Il faut saisir au moins un paramètre"
    exit 1
fi

# Vérification que le dossier .sh-toolbox existe
if [ ! -d .sh-toolbox ]
then
    echo "Le dossier .sh-toolbox n'existe pas."
    exit 1
fi

# Gestion de l'option -f (forcer l'importation)
forcer=0
if [[ "$1" == "-f" ]]
then
    forcer=1
    shift
fi
ligne1=$(head -1 .sh-toolbox/archives | tr -d ' \r\t')
CLE=""

for fichier in "$@"
do
    # Vérification de l'extension
    if [[ "$fichier" != *.tar.gz ]]
	then
        echo "Le fichier $fichier n'a pas l'extension .tar.gz"
        exit 1
    fi

    # Vérification que le fichier existe
    if [ ! -f "$fichier" ]
	then
        echo "Le fichier $fichier n'existe pas"
        exit 1
    fi

    # Récupération du nom de fichier si chemin absolu
    if [[ "$fichier" = /* ]]
	then
        FILENAME=$(basename "$fichier")
    else
        FILENAME="$fichier"
    fi

    # Vérification si le fichier existe déjà dans .sh-toolbox
    existe=0
    if [ -f ".sh-toolbox/$FILENAME" ]
	then
        existe=1
        if [ "$forcer" -eq 1 ]
		then
            cp -f "$fichier" ".sh-toolbox/$FILENAME"
            echo "Le fichier $FILENAME a été écrasé (forcé)."
        else
            echo "Le fichier $FILENAME existe déjà. Voulez-vous l'écraser ? (oui/non miniscule svp)"
            read reponse
            if [[ "$reponse" == "oui" ]]
			then
                cp -f "$fichier" ".sh-toolbox/$FILENAME"
                echo "Le fichier $FILENAME a été écrasé."
            else
                echo "Importation de $FILENAME est annulée."
                continue
            fi
        fi
    fi

    # Si le fichier n'existe pas encore
    if [ $existe -eq 0 ]
	then
        cp "$fichier" ".sh-toolbox/$FILENAME"
        echo "Le fichier $FILENAME a bien été copié."
        ligne1=$((ligne1 + 1))
        sed -i "1s/.*/$ligne1/" .sh-toolbox/archives
        DATE=$(date +"%Y%m%d-%H%M")
        echo "$FILENAME:$DATE:$CLE " >> .sh-toolbox/archives
    fi
done

exit 0
