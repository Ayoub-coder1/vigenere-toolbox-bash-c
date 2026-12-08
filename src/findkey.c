#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "fonctions.c"

int main(int argc, char* argv[]){
	char* fichier_clair = argv[1];
	char* fichier_chiffrer = argv[2];
	char* destination = argv[4];
	if(argc != 3 && argc != 5){
		perror("Erreur, entrer un bon nombre de paramètres dans findkey.");
		return 1;
	}
	if(argc == 5){
		if(strcmp(argv[3],"-o") != 0){
			perror("Faites attention au troisième argument dans findkey. Peut être -o ?");
			return 1;
		}
	}
	FILE* fichierClair = fopen(fichier_clair, "rb");
    	if (fichierClair == NULL) {
        	perror("Erreur lors de l'ouverture du fichier.");
        	return 1;
    	}
    	FILE* fichierChiffrer = fopen(fichier_chiffrer, "rb");
    	if (fichierChiffrer == NULL) {
        	perror("Erreur lors de l'ouverture du fichier.");
        	return 1;
    	}
    	int maximum = 4092;
    	char cle[maximum + 2];
    	char temp[4092];
    	char buffer_fichierClair[maximum];
    	char buffer_fichierChiffrer[maximum];
    	
    	int ref_fichierClair = fread(buffer_fichierClair, sizeof(char), maximum, fichierClair);
    	buffer_fichierClair[ref_fichierClair] = '\0';
    	
    	int ref_fichierChiffrer = fread(buffer_fichierChiffrer, sizeof(char), maximum, fichierChiffrer);
	buffer_fichierChiffrer[ref_fichierChiffrer] = '\0';
	
    	find_key(buffer_fichierChiffrer, buffer_fichierClair, cle, temp);
    	
    	int c;
    	int indice = 0;
    	int taille_cle = strlen(cle);
	fclose(fichierClair);
	fclose(fichierChiffrer);
	
	fichierClair = fopen(fichier_clair, "rb");
	if(fichierClair == NULL){
        	perror("Erreur lors de l'ouverture du fichier.");
        	return 1;
    	}
    	int n = compter_egal(fichier_clair);
	fichierChiffrer = fopen(fichier_chiffrer, "rb");
    	if (fichierChiffrer == NULL) {
        	perror("Erreur lors de l'ouverture du fichier.");
        	return 1;
    	}
    	int len = strlen(cle);
    	indice = 0;
    	int cclair;
    	int cchiffrer;
        fclose(fichierClair);
	fclose(fichierChiffrer);
        int padding = (4 - (len % 4)) % 4;
        for(int i = 0; i < padding; i++){
        	cle[len + i] = '=';
        }
        cle[len + padding] = '\0';
        if(argc == 3){
    		printf("%s",cle);
    	}else{
    		FILE* fdest = fopen(destination, "wb");
    		if (fdest == NULL) {
        		perror("Erreur: la destination n'existe pas, faites attention au dernier argument de findkey.");
        		return 1;
    		}
    		fputs(cle, fdest);
    	}
	fprintf(stderr, "%d\n",len);

	return 0;
}
