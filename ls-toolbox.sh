#!/bin/bash

if [ ! -d .sh-toolbox ]
then
	echo "Le dossier .sh-toolbox n'existe pas."
	exit 1
fi
cd .sh-toolbox
if [ ! -f archives ]
then
	echo "Le fichier archives n'existe pas."
	exit 2
fi


for i in `cat archives | tail -n +2` #pour commencer par la ligne 2 
do
  verifier=0
  nom=`echo $i | cut -d':' -f1` # pour recuperer le nom de fichier
  echo $nom 
  date_ajout=`echo $i | cut -d':' -f2` #pour recuperer la date d'ajout
  echo $date_ajout
  cle=`echo $i | cut -d':' -f3`
  if [[ $cle = '' ]] #pour verifier si la clé est connue ou non
  then 
     echo "la clé est vide"
  else
     echo "la clé est connue"
  fi
  for fichier in `ls .`
  do
  	
	if [[ "$nom" == "$fichier" ]]
	then
		verifier=1
	fi
  done
  if [ "$verifier" -eq 0 ]
  	then
	echo "Erreur le fichier $nom n'existe pas dans .sh-toolbox"
	exit 3
  fi  
done


for fichier in `ls .` #pour commencer par la ligne 2 
do
  verifier=0
  for i in `cat archives | tail -n +2`
  do
  	nom=`echo $i | cut -d':' -f1` # pour recuperer le nom de fichier
	if [[ "$nom" == "$fichier" ]]
	then
		verifier=1
	fi
  done
  if [ "$verifier" -eq 0 ]
  then
  	if [[ $fichier != "archives" ]]
  	then
		echo "Erreur le fichier $fichier n'est pas mentioné dans archives"
		exit 3
	fi
  fi  
done

echo "Tout fonctionne"
exit 0

