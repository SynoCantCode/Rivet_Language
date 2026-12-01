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
//where a function that gives a struct keeps the address its answer goes to
int return_spot = 0;
//the tree of the file we are writing
//find_struct looks through it
Node* program_now = nullptr;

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
// AI gen arrays
void gen_address(Node* node);
void gen_index(Node* node);
void gen_assign_index(Node* node);
void gen_declare_array(Node* node);
void gen_global_array(Node* declare);
void gen_len(Node* node);
// this one is in checker.cpp
Node* declared_type(Node* declare);
void gen_globals(Node* program);
Node* find_struct(string name);
Node* find_enum(string name);
void gen_choice(Node* node);
int line_up_of(Node* type);
int field_spot(Node* struct_node, string field_name);
int struct_size(Node* struct_node);
int field_place(Node* node);
void gen_field(Node* node);
void gen_assign_field(Node* node);
void gen_copy_struct(Node* from, int size);
void gen_global_struct(Node* declare);
bool is_struct_type(Node* type);
void gen_copy_bytes(string from, int size);
bool has_defaults(Node* struct_node);
void gen_field_defaults(Node* struct_node, int offset);
void write_struct(Node* struct_node);
unsigned long long constant_of(Node* value);
int take_array_bytes(int size, int item_size);
void gen_zero_bytes(int offset, int size, string name);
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

    //find_struct looks through this files tree
    program_now = unit.program;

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
        //a struct is all of its fields plus a gap
        if (find_struct(node->left->text) != nullptr) {
            total = total + size_of(node->left) + 8;
            //a copy keeps an address in a spare slot
            total = total + 4;
        }
        //AI gen arrays
        //an array is all of its items plus a gap
        if (node->children.size() > 0) {
            total = total + size_of(declared_type(node)) + 8;
        }
    }
    //AI gen arrays
    //an item like scores[2] keeps where the array starts in a spare slot
    if (node->kind == NodeKind::Index) {
        total = total + 4;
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
        //a call that gives a struct needs room for the answer
        if (is_struct_type(node->type) == true) {
            total = total + size_of(node->type) + 8;
        }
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
    //AI gen arrays
    //an array is how many items times the size of one
    if (type->text == "[]") {
        int amount = 1;
        if (type->right != nullptr && type->right->kind == NodeKind::Number) {
            amount = number_from_text(type->right->text);
        }
        return amount * size_of(type->left);
    }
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
    //a struct is all of its fields
    Node* struct_node = find_struct(type->text);
    if (struct_node != nullptr) {
        return struct_size(struct_node);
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
    //a struct starts on a multiple of its biggest field and not of its whole size
    //for every other type line_up_of is the same number as the size
    slot.offset = take_array_bytes(size, line_up_of(type));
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
        //AI gen arrays
        if (declare->children.size() > 0) {
            gen_global_array(declare);
            continue;
        }
        //a struct variable at the top of the program
        if (find_struct(declare->left->text) != nullptr) {
            gen_global_struct(declare);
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
    //and 4 more for where a struct answer goes
    int chunk = count_bytes(node) + 8;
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
    //a function that gives a struct gets the address its answer goes to in a0
    //so the inputs start at a1
    if (is_struct_type(node->left) == true) {
        return_spot = take_bytes(4);
        print_line("sw   a0, " + to_string(return_spot) + "(sp)", "gen_function: keep where the answer goes");
        reg = 1;
    }
    for (size_t i = 0; i < inputs->children.size(); i = i + 1) {
        Node* input = inputs->children[i];
        //an input is a variable like any other
        int size = size_of(input->left);
        int offset = add_slot(input->text, input->left);

        if (is_struct_type(input->left) == true) {
            //a struct comes in as its address
            //copy it so changing the input doesnt change the callers struct
            print_line("addi t0, sp, " + to_string(offset), "gen_function: where the input " + input->text + " goes");
            gen_copy_bytes("a" + to_string(reg), size);
            reg = reg + 1;
        } else if (size == 8) {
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
        if (is_struct_type(function_now->left) == true) {
            //a struct answer is copied to the address the caller gave
            gen_address(node->left);
            print_line("lw   t0, " + to_string(return_spot) + "(sp)", "gen_return: where the answer goes into t0");
            gen_copy_bytes("a0", size_of(function_now->left));
            //the caller finds the answer by its address
            print_line("lw   a0, " + to_string(return_spot) + "(sp)", "gen_return: the address of the answer");
        } else if (size_of(function_now->left) == 8) {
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
    //AI gen arrays
    if (node->children.size() > 0) {
        gen_declare_array(node);
        return;
    }

    //a struct variable like Player hero
    if (find_struct(node->left->text) != nullptr) {
        int offset = add_slot(node->text, node->left);
        //every field starts at 0 unless it says = undefined
        if (node->right == nullptr) {
            gen_zero_bytes(offset, size_of(node->left), node->text);
            //then the starting values written in the struct like int hp = 100
            gen_field_defaults(find_struct(node->left->text), offset);
        } else if (node->right->kind != NodeKind::Undefined) {
            //Player b = a copies every byte of a
            print_line("addi a0, sp, " + to_string(offset), "gen_declare: where " + node->text + " starts");
            gen_copy_struct(node->right, size_of(node->left));
        }
        return;
    }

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
    //hero = enemy copies a whole struct
    if (node->left->type != nullptr && find_struct(node->left->type->text) != nullptr) {
        gen_address(node->left);
        gen_copy_struct(node->right, size_of(node->left->type));
        return;
    }
    //p^ = 5 writes through a pointer
    if (node->left->kind == NodeKind::Follow) {
        gen_assign_follow(node);
        return;
    }
    //hero.y = 40 writes one field
    if (node->left->kind == NodeKind::Field) {
        gen_assign_field(node);
        return;
    }
    //AI gen arrays
    //scores[2] = 5 writes one item
    if (node->left->kind == NodeKind::Index) {
        gen_assign_index(node);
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
        //AI gen arrays
        case NodeKind::Index:
            gen_index(node);
            break;
        case NodeKind::Field:
            gen_field(node);
            break;
        case NodeKind::Choice:
            gen_choice(node);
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
    } else if (node->text == "AND") {
        //AI gen bit operators
        print_line("and  a0, t0, a0", "gen_binary: keep the bits that are 1 in both");
    } else if (node->text == "OR") {
        print_line("or   a0, t0, a0", "gen_binary: keep the bits that are 1 in either");
    } else if (node->text == "XOR") {
        print_line("xor  a0, t0, a0", "gen_binary: keep the bits that are different");
    } else if (node->text == "SHL") {
        print_line("sll  a0, t0, a0", "gen_binary: move the bits of left up by right places");
    } else if (node->text == "SHR") {
        if (is_unsigned == true) {
            //zeros come in at the top
            print_line("srl  a0, t0, a0", "gen_binary: move the bits of left down by right places");
        } else {
            //copies of the sign bit come in at the top so a negative stays negative
            print_line("sra  a0, t0, a0", "gen_binary: move the bits of left down and keep the sign");
        }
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
        } else {
            //AI gen arrays
            //the address of an item like &scores[2]
            gen_address(node->left);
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
    } else if (node->text == "NOT") {
        //AI gen bit operators
        print_line("not  a0, a0", "gen_unary: flip every bit");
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
        //a struct input is handed over as its address
        bool is_struct = false;
        if (function != nullptr) {
            Node* input = function->right->children[i];
            is_struct = is_struct_type(input->left);
            wide = size_of(input->left) == 8 && is_struct == false;
        }
        wides.push_back(wide);

        if (is_struct == true) {
            //where the struct is into a0
            gen_address(node->children[i]);
            int spare = take_bytes(4);
            spares.push_back(spare);
            print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_call: keep where input " + to_string(i + 1) + " is");
        } else if (wide == true) {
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
    //a function that gives a struct wants the address its answer goes to in a0
    //so the inputs start at a1
    if (function != nullptr && is_struct_type(function->left) == true) {
        int room = take_array_bytes(size_of(function->left), line_up_of(function->left));
        print_line("addi a0, sp, " + to_string(room), "gen_call: where the answer goes into a0");
        reg = 1;
    }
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
        //AI gen arrays
        case NodeKind::Index:
            gen_index(node);
            break;
        case NodeKind::Field:
            gen_field(node);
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
    } else if (node->text == "AND") {
        //AI gen bit operators
        print_line("and  a0, t0, a0", "gen_wide_binary: the low halves");
        print_line("and  a1, t1, a1", "gen_wide_binary: the high halves");
    } else if (node->text == "OR") {
        print_line("or   a0, t0, a0", "gen_wide_binary: the low halves");
        print_line("or   a1, t1, a1", "gen_wide_binary: the high halves");
    } else if (node->text == "XOR") {
        print_line("xor  a0, t0, a0", "gen_wide_binary: the low halves");
        print_line("xor  a1, t1, a1", "gen_wide_binary: the high halves");
    } else if (node->text == "SHL" || node->text == "SHR") {
        //bits cross from one half to the other so it lives in lib.s and we call it
        string helper = "long_shift_left";
        if (node->text == "SHR") {
            helper = "long_shift_right";
            if (type_is_unsigned(node->left->type) == true) {
                helper = helper + "_unsigned";
            }
        }
        //the helper wants left in a0 a1 and how many places in a2
        print_line("mv   a2, a0", "gen_wide_binary: how many places into a2");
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
    //a struct or an array can be 8 bytes too but its not a long
    if (node->type->text == "[]" || is_struct_type(node->type) == true) {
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
    } else if (node->text == "NOT") {
        //AI gen bit operators
        print_line("not  a0, a0", "gen_wide_unary: flip every bit of the low half");
        print_line("not  a1, a1", "gen_wide_unary: flip every bit of the high half");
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

// AI gen arrays
// everything from here down is for arrays

// gives back the type of one item at the very bottom
// for int grid[3][4] thats int
Node* innermost_type(Node* type) {
    while (type->text == "[]") {
        type = type->left;
    }
    return type;
}

// can this value have items picked out of it
// only an array or a pointer or a str
bool has_items(Node* node) {
    if (node->type == nullptr) {
        return false;
    }
    string text = node->type->text;
    return text == "[]" || text == "^" || text == "str";
}

// hands out the bytes for a whole array
// the array starts at a multiple of the size of one item
int take_array_bytes(int size, int item_size) {
    while (next_offset % item_size != 0) {
        next_offset = next_offset + 1;
    }
    int offset = next_offset;
    next_offset = next_offset + size;
    return offset;
}

// gives back the number a starting value of a global stands for
// only plain numbers and true and negative numbers
unsigned long long constant_of(Node* value) {
    if (value->kind == NodeKind::Number) {
        return number_from_text(value->text);
    }
    if (value->kind == NodeKind::Bool && value->text == "true") {
        return 1;
    }
    if (value->kind == NodeKind::Character) {
        return letter_number(value->text);
    }
    if (value->kind == NodeKind::Unary && value->text == "-" && value->left->kind == NodeKind::Number) {
        return 0 - number_from_text(value->left->text);
    }
    return 0;
}

// writes the instructions that work out where something is
// the address ends up in a0
void gen_address(Node* node) {
    if (node->kind == NodeKind::Name) {
        Slot slot = find_slot(node->text);
        if (slot.level == 0) {
            //a global is found by its label
            print_line("la   a0, " + unit_prefix + slot.name, "gen_address: the address of " + slot.name);
        } else {
            //a local is some bytes above sp
            print_line("addi a0, sp, " + to_string(slot.offset), "gen_address: the address of " + slot.name);
        }
        return;
    }

    if (node->kind == NodeKind::Follow) {
        //p^ is at the address p holds
        gen_value(node->left);
        return;
    }

    if (node->kind == NodeKind::Call) {
        //a function that gives a struct leaves the address of its answer in a0
        gen_call(node);
        return;
    }

    if (node->kind == NodeKind::Field) {
        Node* owner = node->left;
        Node* struct_type = owner->type;
        if (struct_type->text == "^") {
            //p.hp so the struct is at the address p holds
            gen_value(owner);
            struct_type = struct_type->left;
        } else {
            //hero.hp or enemies[2].hp so the struct is where the owner is
            gen_address(owner);
        }
        //plus how far into the struct the field is
        Node* struct_node = find_struct(struct_type->text);
        int spot = field_spot(struct_node, node->text);
        print_line("addi a0, a0, " + to_string(spot), "gen_address: the field " + node->text + " is " + to_string(spot) + " bytes in");
        return;
    }

    if (node->kind == NodeKind::Index) {
        Node* owner = node->left;
        //where item 0 is
        if (owner->type != nullptr && owner->type->text == "[]") {
            //an array so its where the array is
            gen_address(owner);
        } else if (owner->type != nullptr && owner->type->text == "str") {
            //a str so its the address half
            gen_wide_value(owner);
        } else {
            //a pointer so its the address it holds
            gen_value(owner);
        }
        //keep it in a spare slot while the item number is worked out
        int spare = take_bytes(4);
        print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_address: keep where item 0 is");

        //the item number into a0
        if (is_wide(node->right) == true) {
            gen_wide_value(node->right);
        } else {
            gen_value(node->right);
        }
        //times the size of one item
        int item_size = size_of(node->type);
        print_line("li   t0, " + to_string(item_size), "gen_address: the size of one item");
        print_line("mul  a0, a0, t0", "gen_address: the item number times the size");
        print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_address: where item 0 is back into t0");
        print_line("add  a0, a0, t0", "gen_address: the address of the item");
        return;
    }
}

// writes a read of one item like scores[2]
// the answer ends up in a0 and for a long in a0 and a1
void gen_index(Node* node) {
    //only arrays and pointers and strs have items
    if (has_items(node->left) == false) {
        return;
    }
    gen_address(node);

    //one row of a bigger array like grid[2] is not loaded
    //its address is the answer
    if (node->type->text == "[]" || find_struct(node->type->text) != nullptr) {
        return;
    }
    int size = size_of(node->type);
    if (size == 8) {
        print_line("mv   t0, a0", "gen_index: the address into t0");
        print_line("lw   a0, 0(t0)", "gen_index: load the low half of the item");
        print_line("lw   a1, 4(t0)", "gen_index: load the high half of the item");
        return;
    }
    print_line(load_word(size, type_is_unsigned(node->type)) + " a0, 0(a0)", "gen_index: load the item");
}

// writes a line that changes one item like scores[2] = 5
void gen_assign_index(Node* node) {
    Node* item = node->left;
    if (has_items(item->left) == false) {
        return;
    }

    //the address of the item into a0
    gen_address(item);
    //keep it in a spare slot while the value is worked out
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_assign_index: keep the address");

    int size = size_of(item->type);
    if (size == 8) {
        gen_wide_value(node->right);
        print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_index: the address back into t0");
        print_line("sw   a0, 0(t0)", "gen_assign_index: store the low half in the item");
        print_line("sw   a1, 4(t0)", "gen_assign_index: store the high half in the item");
        return;
    }
    gen_value(node->right);
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_index: the address back into t0");
    print_line(store_word(size) + " a0, 0(t0)", "gen_assign_index: store it in the item");
}

// writes the starting values of a local array like [10, 20, 30]
// offset is where the next item goes and it gives back the one after
int store_list(Node* list, Node* item_type, int offset) {
    int size = size_of(item_type);
    for (size_t i = 0; i < list->children.size(); i = i + 1) {
        Node* value = list->children[i];
        //a list in a list is one row
        if (value->kind == NodeKind::List) {
            offset = store_list(value, item_type, offset);
            continue;
        }
        if (size == 8) {
            gen_wide_value(value);
            print_line("sw   a0, " + to_string(offset) + "(sp)", "store_list: store the low half of an item");
            print_line("sw   a1, " + to_string(offset + 4) + "(sp)", "store_list: store the high half of an item");
        } else {
            gen_value(value);
            print_line(store_word(size) + " a0, " + to_string(offset) + "(sp)", "store_list: store an item");
        }
        offset = offset + size;
    }
    return offset;
}

// writes a loop that sets every byte of a local variable to 0
// offset is where it starts and size is how many bytes it is
void gen_zero_bytes(int offset, int size, string name) {
    string label = new_label("zero");
    print_line("addi t0, sp, " + to_string(offset), "gen_zero_bytes: where " + name + " starts");
    print_line("li   t1, " + to_string(size), "gen_zero_bytes: how many bytes it is");
    print_line("add  t1, t0, t1", "gen_zero_bytes: where it ends");
    out << label << ":" << endl;
    print_line("sb   zero, 0(t0)", "gen_zero_bytes: one byte to 0");
    print_line("addi t0, t0, 1", "gen_zero_bytes: the next byte");
    print_line("bltu t0, t1, " + label, "gen_zero_bytes: again until the end");
}

// writes one line that makes an array like int scores[3]
void gen_declare_array(Node* node) {
    Node* type = declared_type(node);
    Node* item_type = innermost_type(type);
    int size = size_of(type);

    //the array gets its slot
    Slot slot;
    slot.name = node->text;
    slot.offset = take_array_bytes(size, line_up_of(item_type));
    slot.level = slot_level;
    slot.size = size;
    slot.is_unsigned = type_is_unsigned(item_type);
    slots.push_back(slot);

    //= undefined leaves the bytes how they are
    if (node->right != nullptr && node->right->kind == NodeKind::Undefined) {
        return;
    }

    //every byte starts at 0
    gen_zero_bytes(slot.offset, size, node->text);

    //then the starting values
    if (node->right != nullptr && node->right->kind == NodeKind::List) {
        store_list(node->right, item_type, slot.offset);
    }

    //an array of structs whose fields have starting values like int hp = 100
    Node* struct_node = find_struct(item_type->text);
    int item_size = size_of(item_type);
    if (struct_node != nullptr && has_defaults(struct_node) == true) {
        //set up item 0
        gen_field_defaults(struct_node, slot.offset);
        //then copy each item into the one after it
        if (size > item_size) {
            print_line("addi a0, sp, " + to_string(slot.offset), "gen_declare_array: where item 0 is");
            print_line("addi t0, a0, " + to_string(item_size), "gen_declare_array: where item 1 is");
            gen_copy_bytes("a0", size - item_size);
        }
    }
}

// writes the starting values of a global array into the file
// gives back how many bytes it wrote
int write_list(Node* list, int size) {
    int written = 0;
    for (size_t i = 0; i < list->children.size(); i = i + 1) {
        Node* value = list->children[i];
        if (value->kind == NodeKind::List) {
            written = written + write_list(value, size);
            continue;
        }
        unsigned long long number = constant_of(value);
        unsigned long long low = number % 4294967296;
        unsigned long long high = number / 4294967296;
        if (size == 1) {
            print_line(".byte " + to_string(low % 256), "write_list: an item");
        } else if (size == 2) {
            print_line(".half " + to_string(low % 65536), "write_list: an item");
        } else if (size == 8) {
            print_line(".word " + to_string(low), "write_list: the low half of an item");
            print_line(".word " + to_string(high), "write_list: the high half of an item");
        } else {
            print_line(".word " + to_string(low), "write_list: an item");
        }
        written = written + size;
    }
    return written;
}

// writes one global array into the .data part and lists it
void gen_global_array(Node* declare) {
    Node* type = declared_type(declare);
    Node* item_type = innermost_type(type);
    int size = size_of(type);
    int item_size = size_of(item_type);

    //list it
    Slot global;
    global.name = declare->text;
    global.offset = 0;
    global.level = 0;
    global.size = size;
    global.is_unsigned = type_is_unsigned(item_type);
    globals.push_back(global);

    out << ".balign " << line_up_of(item_type) << endl;
    out << unit_prefix << global.name << ":" << endl;

    //an array of structs gets each ones starting values
    Node* struct_node = find_struct(item_type->text);
    if (struct_node != nullptr) {
        for (int i = 0; i < size / item_size; i = i + 1) {
            write_struct(struct_node);
        }
        return;
    }

    //the starting values then zeros for the rest
    int written = 0;
    if (declare->right != nullptr && declare->right->kind == NodeKind::List) {
        written = write_list(declare->right, item_size);
    }
    if (written < size) {
        print_line(".zero " + to_string(size - written), "gen_global_array: the rest of " + global.name + " is 0");
    }
}

// writes how many items something has like scores.len
// the answer ends up in a0
void gen_len(Node* node) {
    if (node->text != "len" || node->left->type == nullptr) {
        return;
    }
    Node* owner_type = node->left->type;
    //the dot works through a pointer too
    if (owner_type->text == "^") {
        owner_type = owner_type->left;
    }
    if (owner_type->text == "[]") {
        //the amount is written in the code so its just a number
        int amount = size_of(owner_type) / size_of(owner_type->left);
        print_line("li   a0, " + to_string(amount), "gen_len: how many items it has");
        return;
    }
    if (owner_type->text == "str") {
        //the length is the second half of a str
        gen_wide_value(node->left);
        print_line("mv   a0, a1", "gen_len: the length half");
    }
}

// structs

// finds a struct by its name
// gives back nullptr if there is no struct with that name
Node* find_struct(string name) {
    for (size_t i = 0; i < program_now->children.size(); i = i + 1) {
        Node* child = program_now->children[i];
        if (child->kind == NodeKind::Struct && child->text == name) {
            return child;
        }
    }
    return nullptr;
}

// gives back what a type has to start on a multiple of
int line_up_of(Node* type) {
    //an array lines up like one of its items
    if (type->text == "[]") {
        return line_up_of(type->left);
    }
    //a struct lines up like its biggest field
    Node* struct_node = find_struct(type->text);
    if (struct_node != nullptr) {
        int biggest = 1;
        for (size_t i = 0; i < struct_node->children.size(); i = i + 1) {
            Node* field = struct_node->children[i];
            if (field->kind != NodeKind::Declare) {
                continue;
            }
            int line = line_up_of(declared_type(field));
            if (line > biggest) {
                biggest = line;
            }
        }
        return biggest;
    }
    //everything else lines up on its own size
    return size_of(type);
}

// gives back how many bytes into a struct a field is
int field_spot(Node* struct_node, string field_name) {
    int total = 0;
    for (size_t i = 0; i < struct_node->children.size(); i = i + 1) {
        Node* field = struct_node->children[i];
        if (field->kind != NodeKind::Declare) {
            continue;
        }
        //the full type so an array field counts all of its items
        Node* type = declared_type(field);
        int size = size_of(type);
        int line = line_up_of(type);
        //skip bytes until the field is on a multiple
        while (total % line != 0) {
            total = total + 1;
        }
        //this is the one we want so stop here
        if (field->text == field_name) {
            return total;
        }
        //the next field goes after it
        total = total + size;
    }
    //the checker made sure the field exists
    //so we never get here
    return 0;
}

// gives back how many bytes a whole struct is
int struct_size(Node* struct_node) {
    int total = 0;
    int biggest = 1;
    for (size_t i = 0; i < struct_node->children.size(); i = i + 1) {
        Node* field = struct_node->children[i];
        if (field->kind != NodeKind::Declare) {
            continue;
        }
        Node* type = declared_type(field);
        int size = size_of(type);
        int line = line_up_of(type);
        //skip bytes until the field is on a multiple
        while (total % line != 0) {
            total = total + 1;
        }
        total = total + size;
        //remember the biggest thing a field lines up on
        if (line > biggest) {
            biggest = line;
        }
    }
    //round up so the next struct in an array starts on a multiple too
    while (total % biggest != 0) {
        total = total + 1;
    }
    return total;
}

// gives back how many bytes above sp a field like hero.y is
// gives back -1 when that cant be known while compiling
int field_place(Node* node) {
    Node* owner = node->left;
    //the owner has to be a struct
    if (owner->type == nullptr) {
        return -1;
    }
    Node* struct_node = find_struct(owner->type->text);
    if (struct_node == nullptr) {
        return -1;
    }

    //where the owner starts
    int start = -1;
    if (owner->kind == NodeKind::Name) {
        Slot slot = find_slot(owner->text);
        //a global is not above sp
        if (slot.level != 0) {
            start = slot.offset;
        }
    } else if (owner->kind == NodeKind::Field) {
        //a field of a field like hero.pos.x
        start = field_place(owner);
    }
    if (start == -1) {
        return -1;
    }
    //plus how far into the struct the field is
    return start + field_spot(struct_node, node->text);
}

// writes a read of a field like hero.y
// the answer ends up in a0 and for a long in a0 and a1
void gen_field(Node* node) {
    //the owner is a struct or a pointer to one
    Node* owner_type = node->left->type;
    if (owner_type != nullptr && owner_type->text == "^") {
        owner_type = owner_type->left;
    }
    //scores.len is not a field of a struct
    if (owner_type == nullptr || find_struct(owner_type->text) == nullptr) {
        gen_len(node);
        return;
    }
    int place = field_place(node);
    //the spot is only known when the program runs
    //like p.hp or enemies[i].hp or a global
    if (place == -1) {
        //the address of the field into a0
        gen_address(node);
        //a field that is a whole struct or array is not loaded
        //its address is the answer
        if (node->type->text == "[]" || find_struct(node->type->text) != nullptr) {
            return;
        }
        int size = size_of(node->type);
        if (size == 8) {
            print_line("mv   t0, a0", "gen_field: the address into t0");
            print_line("lw   a0, 0(t0)", "gen_field: load the low half of the field " + node->text);
            print_line("lw   a1, 4(t0)", "gen_field: load the high half of the field " + node->text);
            return;
        }
        print_line(load_word(size, type_is_unsigned(node->type)) + " a0, 0(a0)", "gen_field: load the field " + node->text);
        return;
    }

    //the checker wrote the fields type on the node
    int size = size_of(node->type);
    if (size == 8) {
        print_line("lw   a0, " + to_string(place) + "(sp)", "gen_field: load the low half of the field " + node->text);
        print_line("lw   a1, " + to_string(place + 4) + "(sp)", "gen_field: load the high half of the field " + node->text);
        return;
    }
    print_line(load_word(size, type_is_unsigned(node->type)) + " a0, " + to_string(place) + "(sp)", "gen_field: load the field " + node->text);
}

// writes a line that changes a field like hero.y = 40
void gen_assign_field(Node* node) {
    Node* field = node->left;
    int place = field_place(field);
    //the spot is only known when the program runs
    //like p.hp or enemies[i].hp or a global
    if (place == -1) {
        //the address of the field into a0
        gen_address(field);
        //keep it in a spare slot while the value is worked out
        int spare = take_bytes(4);
        print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_assign_field: keep the address");

        int size = size_of(field->type);
        if (size == 8) {
            gen_wide_value(node->right);
            print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_field: the address back into t0");
            print_line("sw   a0, 0(t0)", "gen_assign_field: store the low half in the field " + field->text);
            print_line("sw   a1, 4(t0)", "gen_assign_field: store the high half in the field " + field->text);
            return;
        }
        gen_value(node->right);
        print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_field: the address back into t0");
        print_line(store_word(size) + " a0, 0(t0)", "gen_assign_field: store it in the field " + field->text);
        return;
    }

    //work out the new value then put it in the field
    int size = size_of(field->type);
    if (size == 8) {
        gen_wide_value(node->right);
        print_line("sw   a0, " + to_string(place) + "(sp)", "gen_assign_field: store the low half in the field " + field->text);
        print_line("sw   a1, " + to_string(place + 4) + "(sp)", "gen_assign_field: store the high half in the field " + field->text);
        return;
    }
    gen_value(node->right);
    print_line(store_word(size) + " a0, " + to_string(place) + "(sp)", "gen_assign_field: store it in the field " + field->text);
}

// writes a loop that copies a whole struct
// a0 already holds the address to copy to
// from is the struct to copy and size is how many bytes it is
void gen_copy_struct(Node* from, int size) {
    //keep where it goes in a spare slot while the other address is worked out
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_copy_struct: keep where it goes");
    //the address to copy from into a0
    gen_address(from);
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_copy_struct: where it goes back into t0");
    gen_copy_bytes("a0", size);
}

// writes a loop that copies bytes from one address to another
// from is the register holding the address to copy from
// t0 already holds the address to copy to
void gen_copy_bytes(string from, int size) {
    print_line("li   t1, " + to_string(size), "gen_copy_bytes: how many bytes to copy");
    print_line("add  t1, " + from + ", t1", "gen_copy_bytes: where the bytes to copy end");

    string label = new_label("copy");
    out << label << ":" << endl;
    print_line("lbu  t2, 0(" + from + ")", "gen_copy_bytes: load one byte");
    print_line("sb   t2, 0(t0)", "gen_copy_bytes: store it at the other address");
    print_line("addi " + from + ", " + from + ", 1", "gen_copy_bytes: the next byte to copy");
    print_line("addi t0, t0, 1", "gen_copy_bytes: the next byte to fill");
    print_line("bltu " + from + ", t1, " + label, "gen_copy_bytes: again until the end");
}

// gives back true if a type is a struct
bool is_struct_type(Node* type) {
    if (type == nullptr) {
        return false;
    }
    return find_struct(type->text) != nullptr;
}

// gives back true if any field of a struct has a starting value
// it looks inside the structs in it too
bool has_defaults(Node* struct_node) {
    for (size_t i = 0; i < struct_node->children.size(); i = i + 1) {
        Node* field = struct_node->children[i];
        if (field->kind != NodeKind::Declare) {
            continue;
        }
        if (field->right != nullptr && field->right->kind != NodeKind::Undefined) {
            return true;
        }
        //a field that is a struct has its own starting values
        Node* inner = find_struct(field->left->text);
        if (field->children.size() == 0 && inner != nullptr && has_defaults(inner) == true) {
            return true;
        }
    }
    return false;
}

// writes the starting values of a local struct like int hp = 100
// offset is where the struct starts
void gen_field_defaults(Node* struct_node, int offset) {
    for (size_t i = 0; i < struct_node->children.size(); i = i + 1) {
        Node* field = struct_node->children[i];
        if (field->kind != NodeKind::Declare) {
            continue;
        }
        int place = offset + field_spot(struct_node, field->text);

        //a field that is a struct has its own starting values
        Node* inner = find_struct(field->left->text);
        if (field->children.size() == 0 && inner != nullptr) {
            gen_field_defaults(inner, place);
            continue;
        }
        //no starting value so it stays 0
        if (field->right == nullptr || field->right->kind == NodeKind::Undefined || field->children.size() > 0) {
            continue;
        }

        int size = size_of(field->left);
        if (size == 8) {
            gen_wide_value(field->right);
            print_line("sw   a0, " + to_string(place) + "(sp)", "gen_field_defaults: the low half of the field " + field->text);
            print_line("sw   a1, " + to_string(place + 4) + "(sp)", "gen_field_defaults: the high half of the field " + field->text);
        } else {
            gen_value(field->right);
            print_line(store_word(size) + " a0, " + to_string(place) + "(sp)", "gen_field_defaults: the field " + field->text + " starts with its value");
        }
    }
}

// writes one whole struct into the .data part with its starting values
void write_struct(Node* struct_node) {
    int total = 0;
    for (size_t i = 0; i < struct_node->children.size(); i = i + 1) {
        Node* field = struct_node->children[i];
        if (field->kind != NodeKind::Declare) {
            continue;
        }
        Node* type = declared_type(field);
        int size = size_of(type);
        int line = line_up_of(type);
        //the gap before the field
        int gap = 0;
        while ((total + gap) % line != 0) {
            gap = gap + 1;
        }
        if (gap > 0) {
            print_line(".zero " + to_string(gap), "write_struct: the gap before " + field->text);
        }
        total = total + gap + size;

        Node* inner = find_struct(field->left->text);
        if (field->children.size() > 0) {
            //an array field starts as zeros
            print_line(".zero " + to_string(size), "write_struct: the field " + field->text);
        } else if (inner != nullptr) {
            //a field that is a struct
            write_struct(inner);
        } else {
            //a plain field with its starting value or 0
            unsigned long long number = 0;
            if (field->right != nullptr) {
                number = constant_of(field->right);
            }
            unsigned long long low = number % 4294967296;
            unsigned long long high = number / 4294967296;
            if (size == 1) {
                print_line(".byte " + to_string(low % 256), "write_struct: the field " + field->text);
            } else if (size == 2) {
                print_line(".half " + to_string(low % 65536), "write_struct: the field " + field->text);
            } else if (size == 8) {
                print_line(".word " + to_string(low), "write_struct: the low half of the field " + field->text);
                print_line(".word " + to_string(high), "write_struct: the high half of the field " + field->text);
            } else {
                print_line(".word " + to_string(low), "write_struct: the field " + field->text);
            }
        }
    }
    //the gap at the end so the whole struct is its full size
    int size = struct_size(struct_node);
    if (total < size) {
        print_line(".zero " + to_string(size - total), "write_struct: the gap at the end");
    }
}

// writes one global struct variable into the .data part and lists it
void gen_global_struct(Node* declare) {
    int size = size_of(declare->left);

    //list it
    Slot global;
    global.name = declare->text;
    global.offset = 0;
    global.level = 0;
    global.size = size;
    global.is_unsigned = false;
    globals.push_back(global);

    //it starts on a multiple of its biggest field
    out << ".balign " << line_up_of(declare->left) << endl;
    out << unit_prefix << global.name << ":" << endl;
    //every field with its starting value or 0
    write_struct(find_struct(declare->left->text));
}

// enums

// finds an enum by its name
// gives back nullptr if there is no enum with that name
Node* find_enum(string name) {
    for (size_t i = 0; i < program_now->children.size(); i = i + 1) {
        Node* child = program_now->children[i];
        if (child->kind == NodeKind::Enum && child->text == name) {
            return child;
        }
    }
    return nullptr;
}

// writes one enum choice like State::Jump
// the number ends up in a0
void gen_choice(Node* node) {
    //the enum is named on the left of the node
    Node* enum_node = find_enum(node->left->text);
    if (enum_node == nullptr) {
        return;
    }
    //the first choice is 0 and the next is 1 and so on
    int count = 0;
    for (size_t i = 0; i < enum_node->children.size(); i = i + 1) {
        Node* child = enum_node->children[i];
        //skip anything that isnt a choice like a blank line
        if (child->kind != NodeKind::Name) {
            continue;
        }
        if (child->text == node->text) {
            print_line("li   a0, " + to_string(count), "gen_choice: " + node->left->text + "::" + node->text + " is " + to_string(count));
            return;
        }
        count = count + 1;
    }
}
