CFLAGS ?= -g
CC ?= gcc


TOUS: decipher findkey libvig.a

decipher: decipher.o libvig.a
	${CC} ${CFLAGS} decipher.o -o decipher libvig.a

findkey: findkey.o libvig.a
	${CC} ${CFLAGS} findkey.o -o findkey libvig.a

decipher.o: decipher.c
	${CC} ${CFLAGS} -c decipher.c

findkey.o: findkey.c
	${CC} ${CFLAGS} -c findkey.c
	
fonctions.o: fonctions.c
	${CC} ${CFLAGS} -c fonctions.c

libvig.a: fonctions.o
	ar rcs libvig.a fonctions.o
	
clean:
	rm -f *.o decipher findkey fonctions libvig.a
