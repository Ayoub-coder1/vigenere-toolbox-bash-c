#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "fonctions.c"

int main(int argc, char* argv[]){
	char* fichier = argv[2];
	char* cle = argv[1];

	
	//initialisation du tableau de Vigenère
	char** vig = (char**)malloc(64*sizeof(char*));
	if(vig == NULL){
		perror("Erreur d'alocation.");
		return 1;
	}
	for(int i=0; i<64; i++){
		vig[i] = (char*)malloc(64*sizeof(char));
		if(vig[i] == NULL){
			perror("Erreur d'alocation.");
			return 1;
		}
	}
	initialisation(vig);
	
	int n = compter_egal(fichier);
	dechiffrer_fichier(fichier, cle, vig);
	//ajouter_n_egal(fichier, n);

	
	// Libération mémoire
    	for(int i = 0; i < 64; i++){
        	free(vig[i]);
	}
    	free(vig);
    	printf("\n----------Le déchiffrement du fichier est terminé.----------\n");
	return 0;
}
