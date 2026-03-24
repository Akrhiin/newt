all: newt.y lex.l
	bison -d newt.y
	flex -l lex.l
	gcc -o newt newt.tab.c lex.yy.c -lm

clean:
	rm newt
	rm newt.tab.*
	rm lex.yy.c
