#include "codegen.hpp"
#include <fstream>

//the .s file we are writing
ofstream out;

//name of func rn
string current_name;

//where one variable lives
struct Slot {
    string name;
    int offset;
    int level;
};

//every variable of the function we are writing
vector<Slot> slots;
//the next free offset
int next_offset = 0;
//how deep the block we are in is
int slot_level = 1;

// writes one instruction line into the file with its comment lined up
void print_line(string code, string comment) {
    //four spaces then the instruction
    string line = "    " + code;
    //add spaces until the comment column
    while (line.size() < 28) {
        line = line + " ";
    }
    //the comment goes after
    out << line << "# " << comment << endl;
}

//promises
void gen_function(Node* node);
void gen_statement(Node* node);
void gen_return(Node* node);
void gen_declare(Node* node);
void gen_assign(Node* node);
void gen_value(Node* node);
void gen_binary(Node* node);
void gen_unary(Node* node);

// writes the whole program as assembly into the file at out_path
// gives back false if the file cant be made
bool generate(Node* program, string out_path) {
    //make the file
    out.open(out_path);
    if (out.is_open() == false) {
        return false;
    }

    //everything after this is code
    out << ".section .text" << endl;

    //hand every function to gen_function
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* child = program->children[i];
        if (child->kind == NodeKind::Function) {
            gen_function(child);
        }
    }

    //done writing
    out.close();
    return true;
}

// the boss for lines
// looks at the kind and hands the node to the right worker
void gen_statement(Node* node) {
    switch (node->kind) {
        case NodeKind::Return:
            gen_return(node);
            break;
        case NodeKind::Declare:
            gen_declare(node);
            break;
        case NodeKind::Assign:
            gen_assign(node);
            break;
        default:
            //not built yet
            break;
    }
}

// adds up how many bytes of stack the variables under a node need
int count_bytes(Node* node) {
    //nothing here
    if (node == nullptr) {
        return 0;
    }
    int total = 0;
    //every variable is 4 bytes for now
    if (node->kind == NodeKind::Declare) {
        total = total + 4;
    }
    //every piece of math needs a spare slot for its left side
    if (node->kind == NodeKind::Binary) {
        total = total + 4;
    }
    //look under it on every side
    total = total + count_bytes(node->left);
    total = total + count_bytes(node->right);
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        total = total + count_bytes(node->children[i]);
    }
    return total;
}

// gives a new variable the next free slot
// gives back its offset
int add_slot(string name) {
    Slot slot;
    slot.name = name;
    slot.offset = next_offset;
    slot.level = slot_level;
    slots.push_back(slot);
    //the next variable goes 4 higher
    next_offset = next_offset + 4;
    return slot.offset;
}

// gives back the offset of a variable
// looks from the end so the newest one wins
int find_slot(string name) {
    for (int i = slots.size() - 1; i >= 0; i = i - 1) {
        if (slots[i].name == name) {
            return slots[i].offset;
        }
    }
    //the checker made sure every name exists
    //so we never get here
    return 0;
}

// writes one whole function
void gen_function(Node* node) {
    current_name = node->text;

    //a new function starts with an empty list
    slots.clear();
    next_offset = 0;
    slot_level = 1;

    //how many bytes of stack this function takes
    //its variables plus 4 for ra
    int chunk = count_bytes(node) + 4;
    //round up to a multiple of 16
    while (chunk % 16 != 0) {
        chunk = chunk + 4;
    }
//blank
    out << endl;
    out << ".globl " << node->text << endl;
    //the label
    out << node->text << ":" << endl;

    //take the chunk and save ra in the top slot
    print_line("addi sp, sp, -" + to_string(chunk), "gen_function: take the stack chunk");
    print_line("sw   ra, " + to_string(chunk - 4) + "(sp)", "gen_function: save the return address");

    //write every line inside the function
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        gen_statement(node->children[i]);
    }

    //every return jumps here
    out << node->text << "_end:" << endl;
    //load ra back and give the chunk back
    print_line("lw   ra, " + to_string(chunk - 4) + "(sp)", "gen_function: load the return address back");
    print_line("addi sp, sp, " + to_string(chunk), "gen_function: give the stack chunk back");
    print_line("ret", "gen_function: go back to the caller");
}

// writes one return line
void gen_return(Node* node) {
    //work out the value if there is one
    //it ends up in a0
    if (node->left != nullptr) {
        gen_value(node->left);
    }
    //skip to the bottom of the function
    print_line("j    " + current_name + "_end", "gen_return: go to the end of the function");
}

// writes one line that makes a variable like int x = 5
void gen_declare(Node* node) {
    //work out the starting value if there is one
    //it ends up in a0
    bool has_value = node->right != nullptr && node->right->kind != NodeKind::Undefined;
    if (has_value == true) {
        gen_value(node->right);
    }
    //now the variable gets its slot
    int offset = add_slot(node->text);
    //put the value in the slot
    if (has_value == true) {
        print_line("sw   a0, " + to_string(offset) + "(sp)", "gen_declare: store it in " + node->text);
    }
}

// writes one line that changes a variable like x = x + 1
void gen_assign(Node* node) {
    //work out the new value
    //it ends up in a0
    gen_value(node->right);
    //put it in the variables slot
    if (node->left->kind == NodeKind::Name) {
        int offset = find_slot(node->left->text);
        print_line("sw   a0, " + to_string(offset) + "(sp)", "gen_assign: store it in " + node->left->text);
    }
}

// writes the instructions that work out a value
// the value always ends up in a0
void gen_value(Node* node) {
    switch (node->kind) {
        case NodeKind::Number:
            //the number is already text
            print_line("li   a0, " + node->text, "gen_value: the number " + node->text);
            break;
        case NodeKind::Name: {
            //a variable so load it from its slot
            int offset = find_slot(node->text);
            print_line("lw   a0, " + to_string(offset) + "(sp)", "gen_value: load " + node->text);
            break;
        }
        case NodeKind::Bool:
            //true is 1 and false is 0
            if (node->text == "true") {
                print_line("li   a0, 1", "gen_value: true");
            } else {
                print_line("li   a0, 0", "gen_value: false");
            }
            break;
        case NodeKind::Binary:
            gen_binary(node);
            break;
        case NodeKind::Unary:
            gen_unary(node);
            break;
        default:
            //not built yet
            break;
    }
}

// writes math with two sides like x + y
// the answer ends up in a0
void gen_binary(Node* node) {
    //the left side into a0
    gen_value(node->left);
    //keep it in a spare slot while the right side is worked out
    int spare = next_offset;
    next_offset = next_offset + 4;
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_binary: keep the left side of " + node->text);

    //the right side into a0
    gen_value(node->right);
    //get the left side back into t0
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_binary: get the left side of " + node->text + " back");

    //do the math with left in t0 and right in a0
    if (node->text == "+") {
        print_line("add  a0, t0, a0", "gen_binary: left + right");
    } else if (node->text == "-") {
        print_line("sub  a0, t0, a0", "gen_binary: left - right");
    } else if (node->text == "*") {
        print_line("mul  a0, t0, a0", "gen_binary: left * right");
    } else if (node->text == "/") {
        print_line("div  a0, t0, a0", "gen_binary: left / right");
    } else if (node->text == "%") {
        print_line("rem  a0, t0, a0", "gen_binary: what is left over after left / right");
    } else if (node->text == "<") {
        print_line("slt  a0, t0, a0", "gen_binary: 1 if left < right");
    } else if (node->text == ">") {
        //the same question with the two swapped
        print_line("slt  a0, a0, t0", "gen_binary: 1 if left > right");
    } else if (node->text == "<=") {
        //work out > then flip it
        print_line("slt  a0, a0, t0", "gen_binary: 1 if left > right");
        print_line("xori a0, a0, 1", "gen_binary: flip it so 1 if left <= right");
    } else if (node->text == ">=") {
        //work out < then flip it
        print_line("slt  a0, t0, a0", "gen_binary: 1 if left < right");
        print_line("xori a0, a0, 1", "gen_binary: flip it so 1 if left >= right");
    } else if (node->text == "==") {
        //equal numbers give 0 when subtracted
        print_line("sub  a0, t0, a0", "gen_binary: left - right");
        print_line("seqz a0, a0", "gen_binary: 1 if that was 0 so left == right");
    } else if (node->text == "!=") {
        print_line("sub  a0, t0, a0", "gen_binary: left - right");
        print_line("snez a0, a0", "gen_binary: 1 if that was not 0 so left != right");
    } else if (node->text == "and") {
        print_line("and  a0, t0, a0", "gen_binary: 1 if both are 1");
    } else if (node->text == "or") {
        print_line("or   a0, t0, a0", "gen_binary: 1 if either is 1");
    }
}

// writes math with one side like -x or not done
// the answer ends up in a0
void gen_unary(Node* node) {
    //the one side into a0
    gen_value(node->left);
    if (node->text == "-") {
        print_line("neg  a0, a0", "gen_unary: flip the sign");
    } else if (node->text == "not") {
        //seqz gives 1 when a0 is 0 and gives 0 for anything else
        print_line("seqz a0, a0", "gen_unary: not so 0 becomes 1 and 1 becomes 0");
    }
}
