#include "codegen.hpp"
#include <fstream>

//the .s file we are writing
ofstream out;

//name of func rn
string current_name;
//the function we are writing right now
Node* function_now = nullptr;
//every function of the file we are writing so a call can look up what its inputs are
vector<Node*> functions;

//one file of the program
//the main file has the name "" and an included file has its name like console
struct Unit {
    string name;
    Node* program;
};
//the main file and every file it includes
vector<Unit> units;
//what goes in front of every label of the file we are writing
//"" for the main file and console. for the file console
string unit_prefix;

//one string written in the program
struct Text {
    string label;
    string letters;
};
//every string so far so they can all be written at the bottom of the file
vector<Text> texts;

//where one variable lives
struct Slot {
    string name;
    int offset;
    int level;
    //how many bytes it is
    int size;
    //true if it can never be negative
    bool is_unsigned;
};

//every variable of the function we are writing
vector<Slot> slots;
//every global variable of the program
//they are level 0 and live in .data under their own label so the offset is 0
vector<Slot> globals;
//the next free offset
int next_offset = 0;
//how deep the block we are in is
int slot_level = 1;
//how many labels we made so far
//never goes back to 0 because labels are shared by the whole file
int label_count = 0;

//the two spots a loop can be left to
struct Loop {
    //where break jumps
    string end_label;
    //where continue jumps
    string continue_label;
};

//every loop we are inside right now
//the last one is the closest loop
vector<Loop> loops;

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
void gen_if(Node* node);
void gen_while(Node* node);
void gen_for(Node* node);
void gen_break(Node* node);
void gen_continue(Node* node);
void gen_value(Node* node);
void gen_wide_value(Node* node);
void gen_wide_binary(Node* node);
void gen_wide_compare(Node* node);
bool is_wide(Node* node);
void gen_wide_unary(Node* node);
void gen_cast(Node* node);
void gen_follow(Node* node);
void gen_load(Node* node);
void gen_store(Node* node);
int letter_number(string text);
void gen_assign_follow(Node* node);
void gen_globals(Node* program);
void add_unit(string name, Node* program);
void gen_unit(Unit unit);
void gen_texts();
int count_letters(string letters);
Node* find_unit_function(string unit_name, string name);
Slot find_global(string name);
bool type_is_unsigned(Node* type);
Node* find_function(string name);
void gen_binary(Node* node);
void gen_unary(Node* node);
void gen_call(Node* node);
int size_of(Node* type);
unsigned long long number_from_text(string text);

// writes the whole program as assembly into the file at out_path
// gives back false if the file cant be made
bool generate(Node* program, string out_path) {
    //make the file
    out.open(out_path);
    if (out.is_open() == false) {
        return false;
    }

    //the program is the main file plus every file it includes
    units.clear();
    texts.clear();
    add_unit("", program);

    //write them one after the other
    for (size_t i = 0; i < units.size(); i = i + 1) {
        gen_unit(units[i]);
    }

    //the strings go at the bottom
    gen_texts();

    //done writing
    out.close();
    return true;
}

// adds a file to the list and then every file it includes
void add_unit(string name, Node* program) {
    //already in the list
    for (size_t i = 0; i < units.size(); i = i + 1) {
        if (units[i].name == name) {
            return;
        }
    }
    Unit unit;
    unit.name = name;
    unit.program = program;
    units.push_back(unit);

    //the files tree hangs on the left of each Include node
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* child = program->children[i];
        if (child->kind == NodeKind::Include && child->left != nullptr) {
            add_unit(child->text, child->left);
        }
    }
}

// writes one file of the program
void gen_unit(Unit unit) {
    //the labels of an included file get its name in front like console.print
    unit_prefix = "";
    if (unit.name != "") {
        unit_prefix = unit.name + ".";
    }

    //the globals go first in their own part of the file
    out << endl;
    gen_globals(unit.program);

    //everything after this is code
    out << endl;
    out << ".section .text" << endl;

    //list every function first
    //a call can come before the function it calls
    functions.clear();
    for (size_t i = 0; i < unit.program->children.size(); i = i + 1) {
        Node* child = unit.program->children[i];
        if (child->kind == NodeKind::Function) {
            functions.push_back(child);
        }
    }

    //hand every function to gen_function
    //an extern one has its code somewhere else so nothing is written for it
    for (size_t i = 0; i < functions.size(); i = i + 1) {
        if (is_extern(functions[i]) == false) {
            gen_function(functions[i]);
        }
    }
}

// writes every string of the program at the bottom of the file
void gen_texts() {
    if (texts.size() == 0) {
        return;
    }
    out << endl;
    //strings never change so they go in the read only part
    out << ".section .rodata" << endl;
    for (size_t i = 0; i < texts.size(); i = i + 1) {
        out << texts[i].label << ":" << endl;
        out << "    .ascii \"" << texts[i].letters << "\"" << endl;
    }
}

// counts the letters of a string
// an escape like \n is two characters in the code but one letter
int count_letters(string letters) {
    int count = 0;
    for (size_t i = 0; i < letters.size(); i = i + 1) {
        if (letters[i] == '\\') {
            //skip the character after the backslash
            i = i + 1;
        }
        count = count + 1;
    }
    return count;
}

// gives back a function from another file of the program
// gives back nullptr if that file is not included or has no function with that name
Node* find_unit_function(string unit_name, string name) {
    for (size_t u = 0; u < units.size(); u = u + 1) {
        if (units[u].name != unit_name) {
            continue;
        }
        Node* program = units[u].program;
        for (size_t i = 0; i < program->children.size(); i = i + 1) {
            Node* child = program->children[i];
            if (child->kind == NodeKind::Function && child->text == name) {
                return child;
            }
        }
    }
    return nullptr;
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
        case NodeKind::If:
            gen_if(node);
            break;
        case NodeKind::While:
            gen_while(node);
            break;
        case NodeKind::For:
            gen_for(node);
            break;
        case NodeKind::Break:
            gen_break(node);
            break;
        case NodeKind::Continue:
            gen_continue(node);
            break;
        case NodeKind::Store:
            gen_store(node);
            break;
        case NodeKind::Call:
            //a call on its own line like draw(hp)
            //the answer is left in a0 and nobody uses it
            gen_call(node);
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
    //a variable never takes more than 4 bytes with its gap
    //so this is the most the function can need
    if (node->kind == NodeKind::Declare) {
        total = total + 4;
        //a long is 8 bytes and its gap can be 4 so thats 12
        if (size_of(node->left) == 8) {
            total = total + 8;
        }
    }
    //writing through a pointer keeps the address in a spare slot
    //and so does a store
    if (node->kind == NodeKind::Assign || node->kind == NodeKind::Store) {
        total = total + 4;
    }
    //every piece of math needs a spare slot for its left side
    //8 bytes so there is room for both halves when the math is on longs
    if (node->kind == NodeKind::Binary) {
        total = total + 8;
    }
    //every input of a call needs a spare slot to wait in
    //8 bytes each so there is room for both halves of a long
    if (node->kind == NodeKind::Call) {
        total = total + 8 * node->children.size();
    }
    //look under it on every side
    total = total + count_bytes(node->left);
    total = total + count_bytes(node->right);
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        total = total + count_bytes(node->children[i]);
    }
    return total;
}

// gives back how many bytes a type is
// the node is a Type node like char or int
int size_of(Node* type) {
    if (type->text == "char" || type->text == "bool") {
        return 1;
    }
    if (type->text == "short") {
        return 2;
    }
    if (type->text == "long") {
        return 8;
    }
    //a str is an address and a length
    if (type->text == "str") {
        return 8;
    }
    //int and everything not built yet
    return 4;
}

// hands out the next free bytes of the chunk
// gives back their offset
int take_bytes(int size) {
    //a value has to start at a multiple of its own size
    //so skip bytes until we are on one
    while (next_offset % size != 0) {
        next_offset = next_offset + 1;
    }
    int offset = next_offset;
    //the next one goes after it
    next_offset = next_offset + size;
    return offset;
}

// gives back true if a type has unsigned in front
// the node is a Type node
bool type_is_unsigned(Node* type) {
    //no type written on the node
    if (type == nullptr) {
        return false;
    }
    //a pointer holds an address and an address is never negative
    if (type->text == "^") {
        return true;
    }
    //the parser hangs the word under the type as a Modifier
    for (size_t i = 0; i < type->children.size(); i = i + 1) {
        Node* child = type->children[i];
        if (child->kind == NodeKind::Modifier && child->text == "unsigned") {
            return true;
        }
    }
    return false;
}

// gives a new variable the next free slot
// the type node tells us its size and if its unsigned
// gives back its offset
int add_slot(string name, Node* type) {
    int size = size_of(type);
    Slot slot;
    slot.name = name;
    slot.offset = take_bytes(size);
    slot.level = slot_level;
    slot.size = size;
    slot.is_unsigned = type_is_unsigned(type);
    slots.push_back(slot);
    return slot.offset;
}

// gives back the slot of a variable
// looks from the end so the newest one wins
Slot find_slot(string name) {
    for (int i = slots.size() - 1; i >= 0; i = i - 1) {
        if (slots[i].name == name) {
            return slots[i];
        }
    }
    //not in this function so it has to be a global
    return find_global(name);
}

// gives back the slot of a global variable
// a global is level 0 and its offset is 0
Slot find_global(string name) {
    for (size_t i = 0; i < globals.size(); i = i + 1) {
        if (globals[i].name == name) {
            return globals[i];
        }
    }
    //the checker made sure every name exists
    //so we never get here
    Slot nothing;
    nothing.offset = 0;
    nothing.level = 0;
    nothing.size = 4;
    nothing.is_unsigned = false;
    return nothing;
}

// writes every global variable into the .data part of the file
// and lists them so the functions can find them
void gen_globals(Node* program) {
    globals.clear();
    out << ".section .data" << endl;

    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* declare = program->children[i];
        //only the variables at the top of the program
        if (declare->kind != NodeKind::Declare) {
            continue;
        }

        //list it
        Slot global;
        global.name = declare->text;
        global.offset = 0;
        global.level = 0;
        global.size = size_of(declare->left);
        global.is_unsigned = type_is_unsigned(declare->left);
        globals.push_back(global);

        //work out the starting value
        //no value means 0
        unsigned long long number = 0;
        Node* value = declare->right;
        if (value != nullptr && value->kind == NodeKind::Number) {
            number = number_from_text(value->text);
        } else if (value != nullptr && value->kind == NodeKind::Bool && value->text == "true") {
            number = 1;
        } else if (value != nullptr && value->kind == NodeKind::Unary && value->text == "-" && value->left->kind == NodeKind::Number) {
            //a negative number like -5
            number = 0 - number_from_text(value->left->text);
        }

        //a value has to start at a multiple of its own size
        out << ".balign " << global.size << endl;
        //the label is the name of its address
        out << unit_prefix << global.name << ":" << endl;
        //write the starting value into the file
        unsigned long long low = number % 4294967296;
        unsigned long long high = number / 4294967296;
        if (global.size == 1) {
            print_line(".byte " + to_string(low % 256), "gen_globals: " + global.name + " is 1 byte");
        } else if (global.size == 2) {
            print_line(".half " + to_string(low % 65536), "gen_globals: " + global.name + " is 2 bytes");
        } else if (global.size == 8) {
            print_line(".word " + to_string(low), "gen_globals: the low half of " + global.name);
            print_line(".word " + to_string(high), "gen_globals: the high half of " + global.name);
        } else {
            print_line(".word " + to_string(low), "gen_globals: " + global.name + " is 4 bytes");
        }
    }
}

// gives back the store instruction for a size
// sb is 1 byte and sh is 2 and sw is 4
string store_word(int size) {
    if (size == 1) {
        return "sb  ";
    }
    if (size == 2) {
        return "sh  ";
    }
    return "sw  ";
}

// gives back the load instruction for a size
// lb is 1 byte and lh is 2 and lw is 4
// the u ones fill the rest of the register with zeros for unsigned
string load_word(int size, bool is_unsigned) {
    if (size == 1 && is_unsigned == true) {
        return "lbu ";
    }
    if (size == 1) {
        return "lb  ";
    }
    if (size == 2 && is_unsigned == true) {
        return "lhu ";
    }
    if (size == 2) {
        return "lh  ";
    }
    return "lw  ";
}

// going into a block so new variables get a higher level
void open_slot_level() {
    slot_level = slot_level + 1;
}

// leaving a block so its variables come off the list
// their bytes on the stack stay taken
void close_slot_level() {
    //the newest levels variables are always the last ones in the list
    while (slots.size() > 0 && slots.back().level == slot_level) {
        slots.pop_back();
    }
    slot_level = slot_level - 1;
}

// gives back a label name nobody used yet
// like endif_1 then endif_2
string new_label(string word) {
    label_count = label_count + 1;
    return word + "_" + to_string(label_count);
}

// writes one whole function
void gen_function(Node* node) {
    //an included files functions get the files name in front
    current_name = unit_prefix + node->text;
    function_now = node;

    //a new function starts with an empty list
    slots.clear();
    next_offset = 0;
    slot_level = 1;
    loops.clear();

    //how many bytes of stack this function takes
    //its variables plus 4 for ra
    int chunk = count_bytes(node) + 4;
    //round up to a multiple of 16
    while (chunk % 16 != 0) {
        chunk = chunk + 4;
    }
//blank
    out << endl;
    out << ".globl " << current_name << endl;
    //the label
    out << current_name << ":" << endl;

    //take the chunk and save ra in the top slot
    print_line("addi sp, sp, -" + to_string(chunk), "gen_function: take the stack chunk");
    print_line("sw   ra, " + to_string(chunk - 4) + "(sp)", "gen_function: save the return address");

    //the inputs come in a0 a1 a2 and so on
    //every value we work out goes through a0 so store them in slots first
    Node* inputs = node->right;
    //which a register the next input is in
    int reg = 0;
    for (size_t i = 0; i < inputs->children.size(); i = i + 1) {
        Node* input = inputs->children[i];
        //an input is a variable like any other
        int size = size_of(input->left);
        int offset = add_slot(input->text, input->left);

        if (size == 8) {
            //a long comes in two registers
            //the pair always starts on an even one like a0 or a2
            if (reg % 2 != 0) {
                reg = reg + 1;
            }
            print_line("sw   a" + to_string(reg) + ", " + to_string(offset) + "(sp)", "gen_function: store the low half of the input " + input->text);
            print_line("sw   a" + to_string(reg + 1) + ", " + to_string(offset + 4) + "(sp)", "gen_function: store the high half of the input " + input->text);
            reg = reg + 2;
        } else {
            print_line(store_word(size) + " a" + to_string(reg) + ", " + to_string(offset) + "(sp)", "gen_function: store the input " + input->text);
            reg = reg + 1;
        }
    }

    //write every line inside the function
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        gen_statement(node->children[i]);
    }

    //every return jumps here
    out << current_name << "_end:" << endl;
    //load ra back and give the chunk back
    print_line("lw   ra, " + to_string(chunk - 4) + "(sp)", "gen_function: load the return address back");
    print_line("addi sp, sp, " + to_string(chunk), "gen_function: give the stack chunk back");
    print_line("ret", "gen_function: go back to the caller");
}

// writes one return line
void gen_return(Node* node) {
    //work out the value if there is one
    //it ends up in a0
    //a function that gives a long gets both halves in a0 and a1
    if (node->left != nullptr) {
        if (size_of(function_now->left) == 8) {
            gen_wide_value(node->left);
        } else {
            gen_value(node->left);
        }
    }
    //skip to the bottom of the function
    print_line("j    " + current_name + "_end", "gen_return: go to the end of the function");
}

// writes one line that makes a variable like int x = 5
void gen_declare(Node* node) {
    //work out the starting value if there is one
    //it ends up in a0
    bool has_value = node->right != nullptr && node->right->kind != NodeKind::Undefined;
    int size = size_of(node->left);

    //a long is two halves in a0 and a1
    if (size == 8) {
        if (has_value == true) {
            gen_wide_value(node->right);
        }
        int offset = add_slot(node->text, node->left);
        if (has_value == true) {
            print_line("sw   a0, " + to_string(offset) + "(sp)", "gen_declare: store the low half of " + node->text);
            print_line("sw   a1, " + to_string(offset + 4) + "(sp)", "gen_declare: store the high half of " + node->text);
        }
        return;
    }

    if (has_value == true) {
        gen_value(node->right);
    }
    //now the variable gets its slot
    int offset = add_slot(node->text, node->left);
    //put the value in the slot
    if (has_value == true) {
        print_line(store_word(size) + " a0, " + to_string(offset) + "(sp)", "gen_declare: store it in " + node->text);
    }
}

// writes one line that changes a variable like x = x + 1
void gen_assign(Node* node) {
    //p^ = 5 writes through a pointer
    if (node->left->kind == NodeKind::Follow) {
        gen_assign_follow(node);
        return;
    }
    //only plain variables and pointers for now
    if (node->left->kind != NodeKind::Name) {
        return;
    }
    Slot slot = find_slot(node->left->text);

    //work out the new value first
    //a long is two halves in a0 and a1
    if (slot.size == 8) {
        gen_wide_value(node->right);
    } else {
        gen_value(node->right);
    }

    //a local is found from sp
    string base = "sp";
    if (slot.level == 0) {
        //a global is found by its label
        print_line("la   t0, " + unit_prefix + slot.name, "gen_assign: the address of " + slot.name);
        base = "t0";
    }

    //put it in the variable
    if (slot.size == 8) {
        print_line("sw   a0, " + to_string(slot.offset) + "(" + base + ")", "gen_assign: store the low half of " + node->left->text);
        print_line("sw   a1, " + to_string(slot.offset + 4) + "(" + base + ")", "gen_assign: store the high half of " + node->left->text);
        return;
    }
    print_line(store_word(slot.size) + " a0, " + to_string(slot.offset) + "(" + base + ")", "gen_assign: store it in " + node->left->text);
}

// writes one whole if with its elifs and its else
void gen_if(Node* node) {
    //the name of the spot after the whole if
    string end_label = new_label("endif");

    //one turn for the if and one for every elif and else
    for (size_t b = 0; b < node->children.size(); b = b + 1) {
        Node* branch = node->children[b];

        if (branch->left != nullptr) {
            //an if or an elif so it has a condition
            //the name of the spot where the next branch starts
            string next_label = new_label("next");

            //work out the condition
            //a0 ends up 1 or 0
            gen_value(branch->left);
            //0 means false so go try the next branch
            print_line("beqz a0, " + next_label, "gen_if: false so go to the next branch");

            //write every line inside the branch
            //its variables are gone after it
            open_slot_level();
            for (size_t i = 0; i < branch->children.size(); i = i + 1) {
                gen_statement(branch->children[i]);
            }
            close_slot_level();
            //this branch ran so skip all the others
            print_line("j    " + end_label, "gen_if: done so skip the other branches");

            //the next branch starts here
            out << next_label << ":" << endl;
        } else {
            //an else so no condition
            //write every line inside the branch
            //its variables are gone after it
            open_slot_level();
            for (size_t i = 0; i < branch->children.size(); i = i + 1) {
                gen_statement(branch->children[i]);
            }
            close_slot_level();
        }
    }

    //the spot after the whole if
    out << end_label << ":" << endl;
}

// writes one whole while
void gen_while(Node* node) {
    //the name of the spot where the check is
    string start_label = new_label("while");
    //the name of the spot after the whole while
    string end_label = new_label("endwhile");

    //remember where break and continue go while we are inside this loop
    //a while has no step so continue goes straight to the check
    Loop loop;
    loop.end_label = end_label;
    loop.continue_label = start_label;
    loops.push_back(loop);

    //every lap comes back here
    out << start_label << ":" << endl;
    //work out the condition
    //a0 ends up 1 or 0
    gen_value(node->left);
    //0 means false so the loop is over
    print_line("beqz a0, " + end_label, "gen_while: false so leave the loop");

    //write every line inside the while
    //its variables are gone after it
    open_slot_level();
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        gen_statement(node->children[i]);
    }
    close_slot_level();
    //one lap done
    print_line("j    " + start_label, "gen_while: go check again");

    //the spot after the whole while
    out << end_label << ":" << endl;
    //we are out of this loop now
    loops.pop_back();
}

// writes one whole for
// a for is a while with a start line before it and a step line at the bottom
void gen_for(Node* node) {
    //the start like int i = 0 and the step like i = i + 1
    Node* start = node->right->left;
    Node* step = node->right->right;

    //the name of the spot where the check is
    string start_label = new_label("for");
    //the name of the spot after the whole for
    string end_label = new_label("endfor");
    //the name of the spot where the step is
    string step_label = new_label("step");

    //remember where break and continue go while we are inside this loop
    //continue goes to the step so the step still runs
    Loop loop;
    loop.end_label = end_label;
    loop.continue_label = step_label;
    loops.push_back(loop);

    //the start runs one time before the loop
    //its variable like i belongs to the loop so the level opens first
    open_slot_level();
    gen_statement(start);

    //every lap comes back here
    out << start_label << ":" << endl;
    //work out the check
    //a0 ends up 1 or 0
    gen_value(node->left);
    //0 means false so the loop is over
    print_line("beqz a0, " + end_label, "gen_for: false so leave the loop");

    //write every line inside the for
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        gen_statement(node->children[i]);
    }

    //continue lands here
    out << step_label << ":" << endl;
    //the step runs at the bottom of every lap
    gen_statement(step);
    //one lap done
    print_line("j    " + start_label, "gen_for: go check again");

    //the spot after the whole for
    out << end_label << ":" << endl;
    //i and the variables inside are gone now
    close_slot_level();
    //we are out of this loop now
    loops.pop_back();
}

// writes one break line
// the node is not used yet
void gen_break(Node* node) {
    (void)node;
    //the closest loop is the last one in the list
    string end_label = loops.back().end_label;
    print_line("j    " + end_label, "gen_break: leave the loop");
}

// writes one continue line
// the node is not used yet
void gen_continue(Node* node) {
    (void)node;
    //the closest loop is the last one in the list
    string continue_label = loops.back().continue_label;
    print_line("j    " + continue_label, "gen_continue: go to the next lap");
}

// writes the instructions that work out a value
// the value always ends up in a0
void gen_value(Node* node) {
    switch (node->kind) {
        case NodeKind::Number: {
            //print it as a plain number because the assembler doesnt know the _ in 1_000
            unsigned long long number = number_from_text(node->text);
            print_line("li   a0, " + to_string(number), "gen_value: the number " + node->text);
            break;
        }
        case NodeKind::Name: {
            //a variable so load it from its slot
            Slot slot = find_slot(node->text);
            //a local is found from sp
            string base = "sp";
            if (slot.level == 0) {
                //a global is found by its label
                print_line("la   t0, " + unit_prefix + slot.name, "gen_value: the address of " + slot.name);
                base = "t0";
            }
            print_line(load_word(slot.size, slot.is_unsigned) + " a0, " + to_string(slot.offset) + "(" + base + ")", "gen_value: load " + node->text);
            break;
        }
        case NodeKind::Character:
            //a letter is the number the ASCII table gives it
            print_line("li   a0, " + to_string(letter_number(node->text)), "gen_value: the letter " + node->text);
            break;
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
        case NodeKind::Call:
            gen_call(node);
            break;
        case NodeKind::Cast:
            gen_cast(node);
            break;
        case NodeKind::Follow:
            gen_follow(node);
            break;
        case NodeKind::Load:
            gen_load(node);
            break;
        default:
            //not built yet
            break;
    }
}

// writes math with two sides like x + y
// the answer ends up in a0
void gen_binary(Node* node) {
    //a compare of two longs has its own function
    if (is_wide(node->left) == true || is_wide(node->right) == true) {
        gen_wide_compare(node);
        return;
    }

    //the left side into a0
    gen_value(node->left);
    //keep it in a spare slot while the right side is worked out
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_binary: keep the left side of " + node->text);

    //the right side into a0
    gen_value(node->right);
    //get the left side back into t0
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_binary: get the left side of " + node->text + " back");

    //the checker wrote each sides type on its node
    //unsigned numbers need their own compare and divide
    bool is_unsigned = type_is_unsigned(node->left->type) || type_is_unsigned(node->right->type);
    //slt and div for normal numbers
    string slt = "slt ";
    string div = "div ";
    string rem = "rem ";
    if (is_unsigned == true) {
        slt = "sltu";
        div = "divu";
        rem = "remu";
    }

    //do the math with left in t0 and right in a0
    if (node->text == "+") {
        print_line("add  a0, t0, a0", "gen_binary: left + right");
    } else if (node->text == "-") {
        print_line("sub  a0, t0, a0", "gen_binary: left - right");
    } else if (node->text == "*") {
        print_line("mul  a0, t0, a0", "gen_binary: left * right");
    } else if (node->text == "/") {
        print_line(div + " a0, t0, a0", "gen_binary: left / right");
    } else if (node->text == "%") {
        print_line(rem + " a0, t0, a0", "gen_binary: what is left over after left / right");
    } else if (node->text == "<") {
        print_line(slt + " a0, t0, a0", "gen_binary: 1 if left < right");
    } else if (node->text == ">") {
        //the same question with the two swapped
        print_line(slt + " a0, a0, t0", "gen_binary: 1 if left > right");
    } else if (node->text == "<=") {
        //work out > then flip it
        print_line(slt + " a0, a0, t0", "gen_binary: 1 if left > right");
        print_line("xori a0, a0, 1", "gen_binary: flip it so 1 if left <= right");
    } else if (node->text == ">=") {
        //work out < then flip it
        print_line(slt + " a0, t0, a0", "gen_binary: 1 if left < right");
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
    //& gives where a variable is and not whats in it
    //so the variable is not loaded
    if (node->text == "&") {
        if (node->left->kind == NodeKind::Name) {
            Slot slot = find_slot(node->left->text);
            if (slot.level == 0) {
                //a global is found by its label
                print_line("la   a0, " + unit_prefix + slot.name, "gen_unary: the address of " + slot.name);
            } else {
                //a local is some bytes above sp
                print_line("addi a0, sp, " + to_string(slot.offset), "gen_unary: the address of " + slot.name);
            }
        }
        return;
    }

    //the one side into a0
    gen_value(node->left);
    if (node->text == "-") {
        print_line("neg  a0, a0", "gen_unary: flip the sign");
    } else if (node->text == "not") {
        //seqz gives 1 when a0 is 0 and gives 0 for anything else
        print_line("seqz a0, a0", "gen_unary: not so 0 becomes 1 and 1 becomes 0");
    }
}

// writes one function call like add_two(3, 4)
// the answer ends up in a0
void gen_call(Node* node) {
    //the function being called so we know which inputs are longs
    //and the label to call
    Node* called = node->left;
    Node* function = nullptr;
    string label;
    if (called->kind == NodeKind::Field && called->left->kind == NodeKind::Name) {
        //console.print is a function in another file
        function = find_unit_function(called->left->text, called->text);
        label = called->left->text + "." + called->text;
    } else {
        //a function in this file
        function = find_function(called->text);
        label = unit_prefix + called->text;
    }

    //where each input waits
    //a long waits in two slots and the high half is 4 after the low half
    vector<int> spares;
    //which inputs are longs
    vector<bool> wides;

    //work out every input and keep it in a spare slot
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        bool wide = false;
        if (function != nullptr) {
            Node* input = function->right->children[i];
            wide = size_of(input->left) == 8;
        }
        wides.push_back(wide);

        if (wide == true) {
            //the input into a0 and a1
            gen_wide_value(node->children[i]);
            int spare_low = take_bytes(4);
            int spare_high = take_bytes(4);
            spares.push_back(spare_low);
            print_line("sw   a0, " + to_string(spare_low) + "(sp)", "gen_call: keep the low half of input " + to_string(i + 1));
            print_line("sw   a1, " + to_string(spare_high) + "(sp)", "gen_call: keep the high half of input " + to_string(i + 1));
        } else {
            //the input into a0
            gen_value(node->children[i]);
            int spare = take_bytes(4);
            spares.push_back(spare);
            print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_call: keep input " + to_string(i + 1));
        }
    }

    //now put them where the function looks for them
    //input 1 in a0 and input 2 in a1 and so on
    //which a register the next input goes in
    int reg = 0;
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        if (wides[i] == true) {
            //a long takes two registers
            //the pair always starts on an even one like a0 or a2
            if (reg % 2 != 0) {
                reg = reg + 1;
            }
            print_line("lw   a" + to_string(reg) + ", " + to_string(spares[i]) + "(sp)", "gen_call: the low half of input " + to_string(i + 1) + " into a" + to_string(reg));
            print_line("lw   a" + to_string(reg + 1) + ", " + to_string(spares[i] + 4) + "(sp)", "gen_call: the high half of input " + to_string(i + 1) + " into a" + to_string(reg + 1));
            reg = reg + 2;
        } else {
            print_line("lw   a" + to_string(reg) + ", " + to_string(spares[i]) + "(sp)", "gen_call: input " + to_string(i + 1) + " into a" + to_string(reg));
            reg = reg + 1;
        }
    }

    //go run the function
    print_line("call " + label, "gen_call: the answer comes back in a0");
}

// gives back the Function node with this name
// gives back nullptr if no function in this file has it
Node* find_function(string name) {
    for (size_t i = 0; i < functions.size(); i = i + 1) {
        if (functions[i]->text == name) {
            return functions[i];
        }
    }
    return nullptr;
}

// turns the text of a number into the number
// knows 0x and 0b and skips the _ people put in big numbers
unsigned long long number_from_text(string text) {
    //take the _ out
    string digits;
    for (size_t i = 0; i < text.size(); i = i + 1) {
        if (text[i] != '_') {
            digits = digits + text[i];
        }
    }
    //hex is base 16 and binary is base 2
    if (digits.substr(0, 2) == "0x") {
        return stoull(digits.substr(2), nullptr, 16);
    }
    if (digits.substr(0, 2) == "0b") {
        return stoull(digits.substr(2), nullptr, 2);
    }
    return stoull(digits);
}

// writes the instructions that work out a long value
// the low half ends up in a0 and the high half in a1
void gen_wide_value(Node* node) {
    switch (node->kind) {
        case NodeKind::Number: {
            //the compiler splits the number into its two halves
            unsigned long long number = number_from_text(node->text);
            //the low 32 bits
            unsigned long long low = number % 4294967296;
            //the high 32 bits
            unsigned long long high = number / 4294967296;
            print_line("li   a0, " + to_string(low), "gen_wide_value: the low half of " + node->text);
            print_line("li   a1, " + to_string(high), "gen_wide_value: the high half of " + node->text);
            break;
        }
        case NodeKind::Name: {
            //a variable so load both halves from its slot
            Slot slot = find_slot(node->text);
            //a local is found from sp
            string base = "sp";
            if (slot.level == 0) {
                //a global is found by its label
                print_line("la   t0, " + unit_prefix + slot.name, "gen_wide_value: the address of " + slot.name);
                base = "t0";
            }
            print_line("lw   a0, " + to_string(slot.offset) + "(" + base + ")", "gen_wide_value: load the low half of " + node->text);
            print_line("lw   a1, " + to_string(slot.offset + 4) + "(" + base + ")", "gen_wide_value: load the high half of " + node->text);
            break;
        }
        case NodeKind::String: {
            //the letters go at the bottom of the file under a label
            Text text;
            text.label = new_label("str");
            text.letters = node->text;
            texts.push_back(text);
            //a str is the address of its first letter and how many letters it has
            print_line("la   a0, " + text.label, "gen_wide_value: the address of the string");
            print_line("li   a1, " + to_string(count_letters(node->text)), "gen_wide_value: how many letters it has");
            break;
        }
        case NodeKind::Binary:
            gen_wide_binary(node);
            break;
        case NodeKind::Unary:
            gen_wide_unary(node);
            break;
        case NodeKind::Call:
            //a function that gives a long leaves it in a0 and a1
            gen_call(node);
            break;
        case NodeKind::Cast:
            gen_cast(node);
            break;
        case NodeKind::Follow:
            gen_follow(node);
            break;
        case NodeKind::Load:
            gen_load(node);
            break;
        default:
            //not built yet
            break;
    }
}

// writes math with two long sides like big + more
// the low half of the answer ends up in a0 and the high half in a1
void gen_wide_binary(Node* node) {
    //the left side into a0 and a1
    gen_wide_value(node->left);
    //keep both halves in spare slots while the right side is worked out
    int spare_low = take_bytes(4);
    int spare_high = take_bytes(4);
    print_line("sw   a0, " + to_string(spare_low) + "(sp)", "gen_wide_binary: keep the low half of the left side of " + node->text);
    print_line("sw   a1, " + to_string(spare_high) + "(sp)", "gen_wide_binary: keep the high half of the left side of " + node->text);

    //the right side into a0 and a1
    gen_wide_value(node->right);
    //get the left side back into t0 and t1
    print_line("lw   t0, " + to_string(spare_low) + "(sp)", "gen_wide_binary: the low half of the left side back");
    print_line("lw   t1, " + to_string(spare_high) + "(sp)", "gen_wide_binary: the high half of the left side back");

    //left is in t0 and t1 and right is in a0 and a1
    if (node->text == "+") {
        print_line("add  a0, t0, a0", "gen_wide_binary: add the low halves");
        //the low half came out smaller than what went in so a 1 fell off the top
        print_line("sltu t2, a0, t0", "gen_wide_binary: 1 if the low halves carried");
        print_line("add  a1, t1, a1", "gen_wide_binary: add the high halves");
        print_line("add  a1, a1, t2", "gen_wide_binary: add the carry");
    } else if (node->text == "-") {
        //this has to come before the sub because the sub writes over a0
        print_line("sltu t2, t0, a0", "gen_wide_binary: 1 if the low halves have to borrow");
        print_line("sub  a0, t0, a0", "gen_wide_binary: subtract the low halves");
        print_line("sub  a1, t1, a1", "gen_wide_binary: subtract the high halves");
        print_line("sub  a1, a1, t2", "gen_wide_binary: subtract the borrow");
    } else if (node->text == "*") {
        //the high half of the answer is three pieces added up
        print_line("mul  t2, t1, a0", "gen_wide_binary: left high * right low");
        print_line("mul  t3, t0, a1", "gen_wide_binary: left low * right high");
        print_line("add  t2, t2, t3", "gen_wide_binary: add those two");
        //mulhu gives the top 32 bits of a multiply that mul throws away
        print_line("mulhu t3, t0, a0", "gen_wide_binary: what left low * right low spills over");
        print_line("add  t2, t2, t3", "gen_wide_binary: add that too");
        print_line("mul  a0, t0, a0", "gen_wide_binary: the low half is left low * right low");
        print_line("mv   a1, t2", "gen_wide_binary: the high half");
    } else if (node->text == "/" || node->text == "%") {
        //dividing longs is a loop so it lives in lib.s and we call it
        //pick which helper
        bool is_unsigned = type_is_unsigned(node->left->type) || type_is_unsigned(node->right->type);
        string helper = "long_divide";
        if (node->text == "%") {
            helper = "long_remainder";
        }
        if (is_unsigned == true) {
            helper = helper + "_unsigned";
        }
        //the helper wants left in a0 a1 and right in a2 a3
        print_line("mv   a2, a0", "gen_wide_binary: the low half of the right side into a2");
        print_line("mv   a3, a1", "gen_wide_binary: the high half of the right side into a3");
        print_line("mv   a0, t0", "gen_wide_binary: the low half of the left side into a0");
        print_line("mv   a1, t1", "gen_wide_binary: the high half of the left side into a1");
        print_line("call " + helper, "gen_wide_binary: the answer comes back in a0 and a1");
    }
}

// gives back true if a value is a long
// the checker wrote the type on the node
bool is_wide(Node* node) {
    if (node->type == nullptr) {
        return false;
    }
    return size_of(node->type) == 8;
}

// writes a compare of two longs like big < more
// the answer is 1 or 0 and ends up in a0
void gen_wide_compare(Node* node) {
    //the left side into a0 and a1
    gen_wide_value(node->left);
    //keep both halves in spare slots while the right side is worked out
    int spare_low = take_bytes(4);
    int spare_high = take_bytes(4);
    print_line("sw   a0, " + to_string(spare_low) + "(sp)", "gen_wide_compare: keep the low half of the left side of " + node->text);
    print_line("sw   a1, " + to_string(spare_high) + "(sp)", "gen_wide_compare: keep the high half of the left side of " + node->text);

    //the right side into a0 and a1
    gen_wide_value(node->right);
    //get the left side back into t0 and t1
    print_line("lw   t0, " + to_string(spare_low) + "(sp)", "gen_wide_compare: the low half of the left side back");
    print_line("lw   t1, " + to_string(spare_high) + "(sp)", "gen_wide_compare: the high half of the left side back");

    //left is in t0 and t1 and right is in a0 and a1

    //equal means every bit matches
    if (node->text == "==" || node->text == "!=") {
        print_line("xor  t0, t0, a0", "gen_wide_compare: 0 if the low halves match");
        print_line("xor  t1, t1, a1", "gen_wide_compare: 0 if the high halves match");
        print_line("or   a0, t0, t1", "gen_wide_compare: 0 if both match");
        if (node->text == "==") {
            print_line("seqz a0, a0", "gen_wide_compare: 1 if left == right");
        } else {
            print_line("snez a0, a0", "gen_wide_compare: 1 if left != right");
        }
        return;
    }

    //the high halves hold the sign so unsigned longs need sltu there
    //the low halves never have a sign so they always use sltu
    string slt = "slt ";
    if (type_is_unsigned(node->left->type) == true || type_is_unsigned(node->right->type) == true) {
        slt = "sltu";
    }

    if (node->text == "<" || node->text == ">=") {
        //work out left < right
        print_line(slt + " t2, t1, a1", "gen_wide_compare: 1 if left high < right high");
        print_line("sub  t3, t1, a1", "gen_wide_compare: 0 if the high halves are equal");
        print_line("seqz t3, t3", "gen_wide_compare: 1 if the high halves are equal");
        print_line("sltu t4, t0, a0", "gen_wide_compare: 1 if left low < right low");
        print_line("and  t3, t3, t4", "gen_wide_compare: 1 if the highs are equal and left low < right low");
        print_line("or   a0, t2, t3", "gen_wide_compare: 1 if left < right");
    } else {
        //work out left > right which is the same with the two swapped
        print_line(slt + " t2, a1, t1", "gen_wide_compare: 1 if left high > right high");
        print_line("sub  t3, t1, a1", "gen_wide_compare: 0 if the high halves are equal");
        print_line("seqz t3, t3", "gen_wide_compare: 1 if the high halves are equal");
        print_line("sltu t4, a0, t0", "gen_wide_compare: 1 if left low > right low");
        print_line("and  t3, t3, t4", "gen_wide_compare: 1 if the highs are equal and left low > right low");
        print_line("or   a0, t2, t3", "gen_wide_compare: 1 if left > right");
    }

    //<= is not > and >= is not <
    if (node->text == "<=" || node->text == ">=") {
        print_line("xori a0, a0, 1", "gen_wide_compare: flip it for " + node->text);
    }
}

// writes math with one long side like -big
// the low half of the answer ends up in a0 and the high half in a1
void gen_wide_unary(Node* node) {
    //the one side into a0 and a1
    gen_wide_value(node->left);
    if (node->text == "-") {
        //this is 0 - the number so the low half borrows unless its 0
        print_line("snez t0, a0", "gen_wide_unary: 1 if the low half has to borrow");
        print_line("neg  a0, a0", "gen_wide_unary: flip the sign of the low half");
        print_line("neg  a1, a1", "gen_wide_unary: flip the sign of the high half");
        print_line("sub  a1, a1, t0", "gen_wide_unary: subtract the borrow");
    }
}

// writes one as like x as char
// the answer ends up in a0 and for a long in a0 and a1
void gen_cast(Node* node) {
    Node* value = node->left;
    //the type after as
    Node* target = node->right;

    //work out the value first
    bool from_wide = is_wide(value);
    if (from_wide == true) {
        gen_wide_value(value);
    } else {
        gen_value(value);
    }

    int size = size_of(target);
    bool to_unsigned = type_is_unsigned(target);

    if (size == 1) {
        //keep the bottom 8 bits
        if (to_unsigned == true) {
            print_line("andi a0, a0, 255", "gen_cast: keep the bottom 8 bits and zero the rest");
        } else {
            print_line("slli a0, a0, 24", "gen_cast: push the bottom 8 bits to the top");
            print_line("srai a0, a0, 24", "gen_cast: bring them back and fill with the sign");
        }
    } else if (size == 2) {
        //keep the bottom 16 bits
        print_line("slli a0, a0, 16", "gen_cast: push the bottom 16 bits to the top");
        if (to_unsigned == true) {
            print_line("srli a0, a0, 16", "gen_cast: bring them back and fill with zeros");
        } else {
            print_line("srai a0, a0, 16", "gen_cast: bring them back and fill with the sign");
        }
    } else if (size == 8 && from_wide == false) {
        //a0 is already the low half so only the high half is missing
        if (type_is_unsigned(value->type) == true) {
            print_line("li   a1, 0", "gen_cast: the high half is zeros");
        } else {
            print_line("srai a1, a0, 31", "gen_cast: the high half is copies of the sign");
        }
    }
    //going to int needs nothing because a0 already holds all 32 bits
}

// writes a read through a pointer like p^
// the answer ends up in a0 and for a long in a0 and a1
void gen_follow(Node* node) {
    //the pointer into a0
    //now a0 holds an address
    gen_value(node->left);

    //the checker wrote the type of what it points to on the node
    int size = size_of(node->type);
    if (size == 8) {
        //two halves so the address has to move out of a0 first
        print_line("mv   t0, a0", "gen_follow: the address into t0");
        print_line("lw   a0, 0(t0)", "gen_follow: load the low half from the address");
        print_line("lw   a1, 4(t0)", "gen_follow: load the high half from the address");
        return;
    }
    print_line(load_word(size, type_is_unsigned(node->type)) + " a0, 0(a0)", "gen_follow: load what the address points to");
}

// writes a line that changes what a pointer points to like p^ = 5
void gen_assign_follow(Node* node) {
    //the left side is a Follow and the pointer is under it
    Node* follow = node->left;

    //the pointer into a0
    gen_value(follow->left);
    //keep the address in a spare slot while the value is worked out
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_assign_follow: keep the address");

    //the checker wrote the type of what it points to on the Follow node
    int size = size_of(follow->type);
    if (size == 8) {
        gen_wide_value(node->right);
        print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_follow: the address back into t0");
        print_line("sw   a0, 0(t0)", "gen_assign_follow: store the low half at the address");
        print_line("sw   a1, 4(t0)", "gen_assign_follow: store the high half at the address");
        return;
    }
    gen_value(node->right);
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_follow: the address back into t0");
    print_line(store_word(size) + " a0, 0(t0)", "gen_assign_follow: store it at the address");
}

// gives back the number of a letter written like 'a'
// text is whats between the quotes so a or \n
int letter_number(string text) {
    //an escape is a backslash and one more character
    if (text.size() == 2 && text[0] == '\\') {
        if (text[1] == 'n') {
            //new line
            return 10;
        }
        if (text[1] == 't') {
            //tab
            return 9;
        }
        if (text[1] == '0') {
            return 0;
        }
        //the rest stand for themselves like a backslash or a quote
        return text[1];
    }
    return text[0];
}

// writes a read from an address like load char from UART
// the answer ends up in a0 and for a long in a0 and a1
void gen_load(Node* node) {
    //the address into a0
    gen_value(node->left);

    //the type after load says how many bytes
    int size = size_of(node->right);
    if (size == 8) {
        //two halves so the address has to move out of a0 first
        print_line("mv   t0, a0", "gen_load: the address into t0");
        print_line("lw   a0, 0(t0)", "gen_load: load the low half from the address");
        print_line("lw   a1, 4(t0)", "gen_load: load the high half from the address");
        return;
    }
    print_line(load_word(size, type_is_unsigned(node->right)) + " a0, 0(a0)", "gen_load: load from the address");
}

// writes one store line like store 'A' to UART
void gen_store(Node* node) {
    //the address into a0
    gen_value(node->right);
    //keep the address in a spare slot while the value is worked out
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_store: keep the address");

    //the type of the value says how many bytes
    //a plain number with no type is 4
    int size = 4;
    if (node->left->type != nullptr) {
        size = size_of(node->left->type);
    }
    if (size == 8) {
        gen_wide_value(node->left);
        print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_store: the address back into t0");
        print_line("sw   a0, 0(t0)", "gen_store: store the low half at the address");
        print_line("sw   a1, 4(t0)", "gen_store: store the high half at the address");
        return;
    }
    gen_value(node->left);
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_store: the address back into t0");
    print_line(store_word(size) + " a0, 0(t0)", "gen_store: store it at the address");
}
