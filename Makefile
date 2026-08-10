FILE =
FILE2 =

all: $(FILE)

$(FILE): $(FILE).asm
	nasm -f elf64 -l $(FILE).lst $(FILE).asm
	gcc -m64 -o $(FILE) $(FILE).o

two: $(FILE).asm $(FILE).asm
	nasm -f elf64 -l $(FILE).lst $(FILE).asm
	nasm -f elf64 -l $(FILE2).lst $(FILE2).asm
	gcc -m64 -o $(FILE) $(FILE2).o $(FILE).o
run: $(FILE)
	./$(FILE)

clean:
	rm *.o *.lst
