 #include <stdio.h>
#include <stdlib.h>
#include <string.h>

void initialisation(char** vig){
	char alphabet[64] = {"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"};
	for(int i=0; i<64; i++){
		for(int j=0; j<64; j++){
			vig[i][j] = alphabet[(i+j)%64];
		}
	}
	return;
}

int taille_reel(char *str){
	int compteur=0;
	int i=0;
	while(str[i] != '\0' && str[i] != '='){
		compteur++;
		i++;
	}
	return compteur;
}

int compter_egal(char *nom_fichier) {
    FILE *f = fopen(nom_fichier, "rb");
    if (f == NULL) {
        perror("Erreur d'ouverture du fichier");
        return -1;
    }

    fseek(f, 0, SEEK_END);  // Aller à la fin du fichier
    long taille = ftell(f); // Obtenir la taille du fichier
    if (taille == -1) {
        perror("Erreur lors de l'obtention de la taille du fichier");
        fclose(f);
        return -1;
    }

    long i = taille - 1;
    int compteur = 0;


    while (i >= 0) {
        fseek(f, i, SEEK_SET);   // Déplacer le curseur à la position i
        char c = fgetc(f);       // Lire un caractère

        if (c == EOF) {
            break;
        }

        if (c == '\n' || c == '\r') {
            i--;
            continue;
        }

        if (c == '=') {
            compteur++;
        } 
        else{
            break;
        }

        i--;
    }

    fclose(f);
    return compteur;
}

void ajouter_n_egal(char *nom_fichier, int n){
	FILE *f = fopen(nom_fichier, "ab");
    	if (f == NULL){
        	perror("Erreur d'ouverture du fichier.");
        	return;
    	}

    	for (int i = 0; i < n; i++) {
        	fputc('=', f);
    	}
	fclose(f);
    	return;
}
int trouver_index(char c){
	char alphabet[64]={"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"};
	for (int i = 0; i < 64; i++){
		if (alphabet[i] == c){
            	return i;
        	}
    	}
    	return -1;
}
int dechiffrement(char* str, char* cle, char* dest, char** vig, int compteur_global, int taille_effective) {
    int t_cle = taille_reel(cle);
    for(int i_bloc = 0; i_bloc < taille_effective; i_bloc++) {
        // Ignorer les caractères de padding ou invalides pour le déchiffrement direct
        if (str[i_bloc] == '=' || str[i_bloc] == '\n' || str[i_bloc] == '\r') {
            dest[i_bloc] = str[i_bloc];
            continue;
        }
        if (str[i_bloc] == '\0'){
        	break;
        }

        int col = -1;
        char char_cle = cle[(compteur_global + i_bloc) % t_cle];
        for(int i = 0; i < 64; i++) {
            if(vig[0][i] == char_cle) {
                col = i;
                break;
            }
        }

        for(int i = 0; i < 64; i++) {
            if(vig[i][col] == str[i_bloc]) {
                dest[i_bloc] = vig[i][0];
                break;
            }
        }
    }
    return compteur_global + taille_effective;
}

void dechiffrer_fichier(char* nom_fichier, char* cle, char** vig) {
    FILE* f = fopen(nom_fichier, "rb");
    FILE* f2 = fopen("temp.txt", "wb");
    if(!f || !f2) {
        if(f) fclose(f);
        if(f2) fclose(f2);
        return;
    }

    int compteur_global = 0;
    int maximum = 4096;
    char buffer[maximum];
    char dest[maximum];
    size_t lus;

    while((lus = fread(buffer, 1, maximum, f)) > 0) {
        // Correction : On passe 'lus' (taille réelle) et non MAX_BUF
        compteur_global = dechiffrement(buffer, cle, dest, vig, compteur_global, (int)lus);
        fwrite(dest, 1, lus, f2);
    }

    fclose(f);
    fclose(f2);
    remove(nom_fichier);
    rename("temp.txt", nom_fichier);
}


char* decalage(char* chiffrer, char* dechiffrer, char* dest){
	char alphabet[64] = {"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"};
	int len_str = strlen(chiffrer);
	int temp;
	for(int i = 0; i<len_str; i++){
		if(trouver_index(chiffrer[i]) == -1){
			break;
		}
		temp = (trouver_index(chiffrer[i]) -  trouver_index(dechiffrer[i])+64)%64;
		dest[i] = alphabet[temp];
	}
	dest[len_str] = '\0';
	return dest;
}

char decalage_char(char c_chiffrer, char c_dechiffrer){
    char alphabet[64] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    
    int idx_c = trouver_index(c_chiffrer);
    int idx_d = trouver_index(c_dechiffrer);

    if (idx_c == -1 || idx_d == -1){
        return '\0';
    }
    int temp = (idx_c - idx_d + 64) % 64;
    return alphabet[temp];
}

int verifier(char *str, char *cle){
	int len_str = strlen(str);
	int len_cle = strlen(cle);
    for (int i = 0; i < len_str; i++) {
        if (str[i] != cle[i % len_cle])
            return 0;
    }
    return 1;
}

char* find_key_aux(char *str, char *dest){
    int len = strlen(str);

    for (int i = 1; i <= len / 2; i++){
        for(int k = 0; k<i; k++){
		dest[k] = str[k];
	}
        dest[i] = '\0';
        if (verifier(str, dest) == 1) {
            return dest;
        }
    }
    strcpy(dest, str);
    return dest;
}

char* find_key(char* chiffrer, char* dechiffrer, char* dest, char* dest2){
	return find_key_aux(decalage(chiffrer,dechiffrer,dest2),dest);
}
