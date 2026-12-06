#Builds compiler
#make
#make clean

build/rivetc.exe: src/main.cpp src/token.cpp src/lexer.cpp src/ast.cpp src/parser.cpp src/checker.cpp src/global_math.cpp src/codegen.cpp src/token.hpp src/lexer.hpp src/ast.hpp src/parser.hpp src/checker.hpp src/global_math.hpp src/codegen.hpp
	mkdir -p build
	g++ -std=c++20 -Wall -Wextra -g src/main.cpp src/token.cpp src/lexer.cpp src/ast.cpp src/parser.cpp src/checker.cpp src/global_math.cpp src/codegen.cpp -o build/rivetc.exe

clean:
	rm -rf build
