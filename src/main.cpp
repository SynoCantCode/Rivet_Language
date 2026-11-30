// langc is the compiler for the console's language

#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include "lexer.hpp"
#include "parser.hpp"
#include "checker.hpp"
#include "codegen.hpp"
using namespace std;

// reads the whole file at path into text, gives back false if the file can't be opened
bool read_file(const string &path, string &text) {
    //open the file for reading
    ifstream file(path);
    if (file.is_open() == false) {
        //it didn't open
        return false;
    }
    //a string we can pour things into
    stringstream buffer;
    //pour the whole file into it
    buffer << file.rdbuf();
    //take the finished string out
    text = buffer.str();
    return true;
}


// errors

//did the lexer find any mistakes
bool has_error(const vector<Token> &tokens) {
    for (const Token &t : tokens) {
        if (t.kind == TokenKind::Error) {
            return true;
        }
    }
    return false;
}

//print each mistake with its file and line
void print_errors(const string &path, const vector<Token> &tokens) {
    for (const Token &t : tokens) {
        if (t.kind == TokenKind::Error) {
            cerr << path << ":" << t.line << ": lexer error: " << t.text << endl;
        }
    }
}


//print each mistake the parser or checker found with its file and line and which step found it
void print_stage_errors(const string &path, const vector<Node*> &errors, const string &stage) {
    for (Node* error : errors) {
        cerr << path << ":" << error->line << ": " << stage << " error: " << error->text << endl;
    }
}


// printing

//print one token, its line, kind, which keyword, and text
void print_token(const Token &t) {
    string kind = kind_name(t.kind);
    cout << t.line << "\t" << kind;
    if (t.kind == TokenKind::Keyword) {
        string which = keyword_name(t.keyword);
        cout << " " << which;
    }
    cout << "\t" << t.text << endl;
}

//print every token in the list
void print_tokens(const vector<Token> &tokens) {
    for (const Token &t : tokens) {
        print_token(t);
    }
}


// included files

// one included file that was already read
struct LoadedFile {
    string name;
    Node* program;
};

// every included file read so far so a file included twice is only read once
vector<LoadedFile> loaded_files;

// the folders langc looks in for files like console when theyre not next to the program
// in the order they were given with --lib
vector<string> lib_folders;

// the folder part of a path like programs/ from programs/game.lang
string folder_of(const string &path) {
    size_t slash = path.find_last_of("/\\");
    if (slash == string::npos) {
        return "";
    }
    return path.substr(0, slash + 1);
}

// reads every file the program includes and hangs each files tree on the left of its Include node
// folder is where the program itself is
// gives back false if a file is missing or has mistakes
bool load_includes(Node* program, const string &folder) {
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* include = program->children[i];
        if (include->kind != NodeKind::Include) {
            continue;
        }

        //already read so use the same tree again
        bool found = false;
        for (size_t f = 0; f < loaded_files.size(); f = f + 1) {
            if (loaded_files[f].name == include->text) {
                include->left = loaded_files[f].program;
                found = true;
            }
        }
        if (found == true) {
            continue;
        }

        //look next to the program first and then in each lib folder
        string file_path = folder + include->text + ".lang";
        string source;
        bool opened = read_file(file_path, source);
        for (size_t f = 0; f < lib_folders.size() && opened == false; f = f + 1) {
            file_path = lib_folders[f] + "/" + include->text + ".lang";
            opened = read_file(file_path, source);
        }
        if (opened == false) {
            cerr << "langc: line " << include->line << ": can't find " << include->text << ".lang for include " << include->text << endl;
            return false;
        }

        //the same steps the main file goes through
        vector<Token> tokens = lex(source);
        if (has_error(tokens) == true) {
            print_errors(file_path, tokens);
            return false;
        }
        vector<Node*> errors;
        Node* file_program = parse(tokens, errors);
        if (errors.size() > 0) {
            print_stage_errors(file_path, errors, "parser");
            return false;
        }

        //remember it before reading what it includes so two files that include each other dont go forever
        LoadedFile loaded;
        loaded.name = include->text;
        loaded.program = file_program;
        loaded_files.push_back(loaded);
        include->left = file_program;

        //the files it includes
        if (load_includes(file_program, folder_of(file_path)) == false) {
            return false;
        }

        //check it on its own
        check(file_program, errors);
        if (errors.size() > 0) {
            print_stage_errors(file_path, errors, "checker");
            return false;
        }
    }
    return true;
}


// the compiler

int main(int argc, char **argv) {
    //langc [options] FILE.lang, the file is always the last word, the options go in between
    if (argc < 2) {
        cerr << "usage: langc [--tokens] [--ast] [--lib FOLDER] FILE.lang" << endl;
        return 1;
    }

    //the last word is the file
    string path = argv[argc - 1];
    if (path.substr(0, 2) == "--") {
        cerr << "usage: langc [--tokens] [--ast] [--lib FOLDER] FILE.lang" << endl;
        return 1;
    }

    //which things to print, all off until an option turns them on
    bool show_tokens = false;
    bool show_tree = false;

    //every word between the program's name and the file is an option
    for (int i = 1; i < argc - 1; i++) {
        string option = argv[i];
        if (option == "--tokens") {
            show_tokens = true;
        } else if (option == "--ast") {
            show_tree = true;
        } else if (option == "--lib" && i + 1 < argc - 1) {
            //the word after --lib is the folder
            lib_folders.push_back(argv[i + 1]);
            i++;
        } else {
            cerr << "langc: unknown option " << option << endl;
            return 1;
        }
    }

    string source;
    //fills source with the file's text
    bool opened = read_file(path, source);
    if (opened == false) {
        cerr << "langc: can't open " << path << endl;
        return 1;
    }

    //step 1, chop the file into tokens
    vector<Token> tokens = lex(source);

    //step 2, stop if there were mistakes, print each one and exit with 1
    if (has_error(tokens) == true) {
        print_errors(path, tokens);
        return 1;
    }

    //step 3, print the tokens if asked
    if (show_tokens == true) {
        print_tokens(tokens);
    }

    //step 4, read the tokens into a tree, stop if the parser found mistakes
    vector<Node*> errors;
    Node* program = parse(tokens, errors);
    if (errors.size() > 0) {
        print_stage_errors(path, errors, "parser");
        return 1;
    }

    //step 4b, read the files it includes
    if (load_includes(program, folder_of(path)) == false) {
        return 1;
    }

    //step 5, print the tree if asked
    if (show_tree == true) {
        print_tree(program, 0, "");
    }

    //step 6, check the tree for mistakes in meaning
    check(program, errors);
    if (errors.size() > 0) {
        print_stage_errors(path, errors, "checker");
        return 1;
    }

    //step 7, write the assembly file
    //it gets the same name as the source with .s where .lang was
    string out_path = path;
    if (out_path.size() > 5 && out_path.substr(out_path.size() - 5) == ".lang") {
        //cut the .lang off
        out_path = out_path.substr(0, out_path.size() - 5);
    }
    out_path = out_path + ".s";
    bool written = generate(program, out_path);
    if (written == false) {
        cerr << "langc: can't write " << out_path << endl;
        return 1;
    }
    return 0;
}
