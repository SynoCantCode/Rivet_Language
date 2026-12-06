// rivetc is the compiler for the console's language

#include <filesystem>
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

// AI gen library assembly
// the assembly files of the included files like libraries/asm/console.s for console.riv
// run.sh assembles and links these
vector<string> asm_files;

// the folders rivetc looks in for files like console when theyre not next to the program
// in the order they were given with --lib
vector<string> lib_folders;

// the folder the main program is in, includes are looked for here and in all its folders
string program_folder;

// looks for name.riv in folder and in every folder inside it
// every path it finds goes into found
void find_file(const string &folder, const string &name, vector<string> &found) {
    string start = folder;
    if (start == "") {
        start = ".";
    }
    error_code problem;
    filesystem::recursive_directory_iterator walk(start, filesystem::directory_options::skip_permission_denied, problem);
    if (problem) {
        return;
    }
    for (const filesystem::directory_entry &entry : walk) {
        if (entry.is_regular_file() == true && entry.path().filename().string() == name + ".riv") {
            found.push_back(entry.path().generic_string());
        }
    }
}

// true if two paths are the same file, like libraries/print.riv and ./libraries/print.riv
bool same_file(const string &a, const string &b) {
    error_code problem;
    return filesystem::equivalent(a, b, problem);
}

// the folder part of a path like programs/ from programs/game.riv
string folder_of(const string &path) {
    size_t slash = path.find_last_of("/\\");
    if (slash == string::npos) {
        return "";
    }
    return path.substr(0, slash + 1);
}

// reads every file the program includes and hangs each files tree on the left of its Include node
// gives back false if a file is missing or has mistakes
bool load_includes(Node* program) {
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

        //look in the programs folder and each lib folder and all the folders inside them
        //and keep every place the file is
        vector<string> places;
        find_file(program_folder, include->text, places);
        for (size_t f = 0; f < lib_folders.size(); f = f + 1) {
            find_file(lib_folders[f], include->text, places);
        }
        vector<string> found_paths;
        string file_path;
        string source;
        for (size_t p = 0; p < places.size(); p = p + 1) {
            string text;
            //the same file found twice is counted once
            bool seen = false;
            for (size_t s = 0; s < found_paths.size(); s = s + 1) {
                if (same_file(found_paths[s], places[p]) == true) {
                    seen = true;
                }
            }
            if (seen == false && read_file(places[p], text) == true) {
                found_paths.push_back(places[p]);
                file_path = places[p];
                source = text;
            }
        }
        if (found_paths.size() == 0) {
            cerr << "rivetc: line " << include->line << ": can't find " << include->text << ".riv for include " << include->text << endl;
            return false;
        }
        //in two places we dont guess which one is meant
        if (found_paths.size() > 1) {
            cerr << "rivetc: line " << include->line << ": include " << include->text << " is in two places: ";
            cerr << found_paths[0] << " and " << found_paths[1] << ". rename one" << endl;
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

        //AI gen library assembly
        //a file with extern functions has their code in an asm folder next to it in a file with the same name
        //like print.riv and asm/print.s
        bool has_extern = false;
        for (size_t c = 0; c < file_program->children.size(); c = c + 1) {
            Node* child = file_program->children[c];
            if (child->kind == NodeKind::Function && is_extern(child) == true) {
                has_extern = true;
            }
        }
        string asm_path = folder_of(file_path) + "asm/" + include->text + ".s";
        string asm_text;
        if (has_extern == true && read_file(asm_path, asm_text) == true) {
            asm_files.push_back(asm_path);
        }

        //the files it includes
        if (load_includes(file_program) == false) {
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
    //rivetc [options] FILE.riv, the file is always the last word, the options go in between
    if (argc < 2) {
        cerr << "usage: rivetc [--tokens] [--ast] [--lib FOLDER] FILE.riv" << endl;
        return 1;
    }

    //the last word is the file
    string path = argv[argc - 1];
    if (path.substr(0, 2) == "--") {
        cerr << "usage: rivetc [--tokens] [--ast] [--lib FOLDER] FILE.riv" << endl;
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
            cerr << "rivetc: unknown option " << option << endl;
            return 1;
        }
    }

    string source;
    //fills source with the file's text
    bool opened = read_file(path, source);
    if (opened == false) {
        cerr << "rivetc: can't open " << path << endl;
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
    //they are looked for in the programs folder and all the folders inside it
    program_folder = folder_of(path);
    if (load_includes(program) == false) {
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
    //it gets the same name as the source with .s where .riv was
    string out_path = path;
    if (out_path.size() > 4 && out_path.substr(out_path.size() - 4) == ".riv") {
        //cut the .riv off
        out_path = out_path.substr(0, out_path.size() - 4);
    }
    out_path = out_path + ".s";
    bool written = generate(program, out_path);
    if (written == false) {
        cerr << "rivetc: can't write " << out_path << endl;
        return 1;
    }

    //AI gen library assembly
    //one line at the bottom of the .s for each assembly file the program needs
    //run.sh reads these lines and links those files too
    ofstream links(out_path, ios::app);
    for (size_t i = 0; i < asm_files.size(); i = i + 1) {
        links << "# link: " << asm_files[i] << endl;
    }
    return 0;
}
