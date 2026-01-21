CC=gcc
CFLAGS=-Wall -pthread

all:
	$(CC) MT25026_Part_A_Program_A.c MT25026_Part_B.c -o MT25026_Part_A_Program_A
	$(CC) MT25026_Part_A_Program_B.c MT25026_Part_B.c -o MT25026_Part_A_Program_B -pthread

clean:
	rm -rf bin *.txt
