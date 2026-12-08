#!/bin/bash
#probleme 1

if [ ! -d .sh-toolbox ]
then
	echo "Erreur,le dossier .sh-toolbox n'existe pas, voulez vous le créer ?(oui/non)"
	read reponse
	if [[ "$reponse" == "non" ]]
	then 
	   exit 1
	else 
 	   mkdir .sh-toolbox
 	fi
 fi
 
 cd .sh-toolbox
 
 #probleme 2
 if [ ! -f archives ]
 then 
 	echo "Erreur,le fichier archives n'existe pas ,vous voulez le creer?(oui/non)"
 	read reponse
 	if [[ "$reponse" == "non" ]]
	then 
	   exit 1
	else 
 	   echo "0" > "archives"
 	fi
 fi
 #probleme 3
 cmpt=1
 for elt in `cat archives | tail -n +2` #pour commencer par la ligne 2 
 do
	  cmpt=$((cmpt + 1))
	  verifier=0
	  nom=$(echo $elt | cut -d':' -f1) # pour recuperer le nom de fichier
	  for fichier in $(ls)
	  do
		if [[ "$nom" == "$fichier" ]]
		then
			verifier=1
		fi
	  done
	  if [ "$verifier" -eq 0 ]
		then
		echo "Erreur le fichier $nom n'existe pas dans .sh-toolbox,vous voulez reparer l'erreur?(oui/non)"
		read reponse
		if [[ "$reponse" == "non" ]]
		then
			exit 1
		else 
			ligne1=$(head -1 archives | tr -d ' \r\t')
			ligne1=$((ligne1 - 1))
			sed -i "1s/.*/$ligne1/" archives
			sed -i "${cmpt}d" archives
		fi		
	  fi  
done

#problème 4
for fichier in *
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
		echo "Erreur le fichier $fichier n'est pas mentioné dans archives,vous voulez reparer l'erreur ?(oui/non)"
		read reponse 
		if [[ "$reponse" == "non" ]]
		then 
			exit 1
		else
			ligne1=$(head -1 archives | tr -d ' \r\t')
			ligne1=$((ligne1 + 1))
			sed -i "1s/.*/$ligne1/" archives
			DATE=$(date +"%Y%m%d-%H%M")
			echo "$fichier:$DATE:$CLE " >> archives
		fi 
	fi
  fi  
done
