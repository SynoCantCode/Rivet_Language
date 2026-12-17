#include "codegen.hpp"
#include "global_math.hpp"
#include <sstream>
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
//the class whose functions we are writing
//nullptr when the function is not inside a class
Node* class_now = nullptr;
// AI gen floats
// true while the starting values of a float or double array are written
bool list_is_float = false;
// one decimal number that gets written at the bottom of the file
struct FloatText {
    string label;
    string text;
    bool is_double;
};
vector<FloatText> float_texts;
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
    //1 means it lives in s1 and 0 means it lives on the stack
    int reg = 0;
    //true if that register is fs1 and not s1
    bool in_float = false;
};

//how many variables are in registers right now
int regs_used = 0;
int float_regs_used = 0;
//s1 to s11 can hold variables
const int MOST_REGS = 11;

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

// AI gen big numbers
// promise bc print_line uses it and its written further down
bool print_far(string code, string comment);

// writes one instruction line into the file with its comment lined up
void print_line(string code, string comment) {
    //a number too big to sit inside the instruction gets split into more lines
    if (print_far(code, comment) == true) {
        return;
    }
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
bool is_int_math(Node* node);
void gen_math(Node* node, string target);
void gen_branch_false(Node* condition, string label);
bool is_simple_value(Node* node);
bool gen_quick_item(Node* node);
bool leaves_t0_alone(Node* value);
int shift_for(int size);
void gen_float_value(Node* node, bool is_double);
void gen_float_math(Node* node, bool is_double, string target);
bool is_float_type(Node* type);
bool is_double_type(Node* type);
string float_end(bool is_double);
string float_load(bool is_double);
string float_store(bool is_double);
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
// AI gen inputs past the registers
struct InputPlace {
    //0 plain and 1 long and 2 float and 3 double and 4 struct
    int kind;
    //which register it travels in or -1 when none was left
    int reg;
    //where it sits in the callers chunk when no register was left
    int stack;
};
vector<InputPlace> place_inputs(Node* function, int first_reg, int& stack_bytes);
Node* called_function(Node* call, int& first_reg);
int count_out_bytes(Node* node);
int choice_number(Node* node);
// AI gen floats
bool is_float_type(Node* type);
bool is_double_type(Node* type);
string float_store(bool is_double);
string float_load(bool is_double);
string float_data_text(Node* value);
void gen_float_texts();
void gen_float_value(Node* node, bool is_double);
void gen_float_compare(Node* node);
void gen_float_cast(Node* node, bool is_double);
void gen_cast_from_float(Node* node);
void gen_assign_float(Node* node);
vector<Node*> fields_of(Node* owner);
Node* find_method(Node* class_node, string name);
Node* class_of_method(Node* class_node, string name);
string method_label(Node* class_node, string prefix, string name);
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
bool is_unit_name(string name);
Slot find_global(string name);
bool type_is_unsigned(Node* type);
Node* find_function(string name);
void gen_binary(Node* node);
void gen_unary(Node* node);
void gen_call(Node* node);
int size_of(Node* type);
unsigned long long number_from_text(string text);
string new_label(string word);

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
    float_texts.clear();
    add_unit("", program);

    //write them one after the other
    for (size_t i = 0; i < units.size(); i = i + 1) {
        gen_unit(units[i]);
    }

    //the strings go at the bottom
    gen_texts();
    //and the decimal numbers
    gen_float_texts();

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
    //the labels of an included file get its name in front like print.print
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

    //then the functions inside every class
    for (size_t i = 0; i < unit.program->children.size(); i = i + 1) {
        Node* child = unit.program->children[i];
        if (child->kind != NodeKind::Class) {
            continue;
        }
        class_now = child;
        //each thing in a class hangs under an Access node
        for (size_t j = 0; j < child->children.size(); j = j + 1) {
            Node* member = child->children[j]->left;
            if (member != nullptr && member->kind == NodeKind::Function) {
                gen_function(member);
            }
        }
        class_now = nullptr;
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

// true if name is the name of an included file like timer
bool is_unit_name(string name) {
    for (size_t u = 0; u < units.size(); u = u + 1) {
        if (units[u].name != "" && units[u].name == name) {
            return true;
        }
    }
    return false;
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
        //a call on an object like hero.heal(5) keeps the objects address too
        total = total + 4;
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
    //AI gen floats
    //float is 4 like everything not listed
    if (type->text == "double" && type->left == nullptr) {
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

        //AI gen floats
        //the assembler turns a decimal number into its bits
        if (is_float_type(declare->left) == true) {
            out << ".balign " << global.size << endl;
            out << unit_prefix << global.name << ":" << endl;
            //a plain number is written as it is
            string float_text = float_data_text(declare->right);
            Node* float_value = declare->right;
            bool is_plain = float_value == nullptr || float_value->kind == NodeKind::Number ||
                            (float_value->kind == NodeKind::Unary && float_value->left->kind == NodeKind::Number);
            if (is_plain == false) {
                //math like 1.5 + 2.0 gets worked out here, the checker made sure it can be
                double decimal = 0.0;
                work_out_float(float_value, program, declare->line, global.size == 8, decimal);
                //enough digits so the assembler gets back the exact same number
                ostringstream digits;
                digits.precision(17);
                digits << decimal;
                float_text = digits.str();
            }
            if (global.size == 8) {
                print_line(".double " + float_text, "gen_globals: " + global.name + " is a double");
            } else {
                print_line(".float " + float_text, "gen_globals: " + global.name + " is a float");
            }
            continue;
        }

        //a string is two words, the address of its letters and how many there are
        //the letters go at the bottom of the file with the other strings
        if (declare->right != nullptr && declare->right->kind == NodeKind::String) {
            Text text;
            text.label = new_label("str");
            text.letters = declare->right->text;
            texts.push_back(text);
            out << ".balign 4" << endl;
            out << unit_prefix << global.name << ":" << endl;
            print_line(".word " + text.label, "gen_globals: the address of the letters of " + global.name);
            print_line(".word " + to_string(count_letters(declare->right->text)), "gen_globals: how many letters " + global.name + " has");
            continue;
        }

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
        } else if (value != nullptr && value->kind == NodeKind::Choice) {
            //an enum choice like State::Walk
            number = choice_number(value);
        } else if (value != nullptr && value->kind == NodeKind::Character) {
            //a letter like 'q'
            number = letter_number(value->text);
        } else if (value != nullptr) {
            //math like 2 + 3 or the name of an earlier variable gets worked out here
            //the checker made sure it can be
            long long worked_out = 0;
            work_out_int(value, program, declare->line, global.size, global.is_unsigned, worked_out);
            number = (unsigned long long) worked_out;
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
        if (slots.back().reg > 0 && slots.back().in_float == true) {
            float_regs_used = float_regs_used - 1;
        } else if (slots.back().reg > 0) {
            regs_used = regs_used - 1;
        }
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

unsigned long long number_from_text(string text);

// the register a variable lives in like s1 or nothing if this is not one
string register_of(Node* node) {
    if (node->kind != NodeKind::Name) {
        return "";
    }
    Slot slot = find_slot(node->text);
    if (slot.reg == 0 || slot.in_float == true) {
        return "";
    }
    return "s" + to_string(slot.reg);
}

// the float register a variable lives in like fs1 or nothing
string float_register_of(Node* node) {
    if (node->kind != NodeKind::Name) {
        return "";
    }
    Slot slot = find_slot(node->text);
    if (slot.reg == 0 || slot.in_float == false) {
        return "";
    }
    return "fs" + to_string(slot.reg);
}

// is node a written number small enough to sit inside an addi
bool is_small_number(Node* node) {
    return node->kind == NodeKind::Number && number_from_text(node->text) <= 2047;
}

// writes target = variable + number as one addi when the variable is in a register
// gives back false if node is not that shape
bool gen_register_addi(Node* node, string target) {
    if (node->kind != NodeKind::Binary || (node->text != "+" && node->text != "-")) {
        return false;
    }
    string left = register_of(node->left);
    if (left == "" || is_small_number(node->right) == false) {
        return false;
    }
    string sign = "";
    if (node->text == "-") {
        sign = "-";
    }
    string number = sign + to_string(number_from_text(node->right->text));
    print_line("addi " + target + ", " + left + ", " + number, "gen_register_addi: add straight from the register");
    return true;
}

// how far to shift a number to multiply it by size or -1 if a shift cant
int shift_for(int size) {
    for (int shift = 0; shift <= 4; shift = shift + 1) {
        if (size == (1 << shift)) {
            return shift;
        }
    }
    return -1;
}

// the address of array[i] when i sits in a register or is a small number
// gives back false for every other kind of item
bool gen_quick_item(Node* node) {
    Node* owner = node->left;
    Node* index = node->right;
    if (owner->kind != NodeKind::Name || owner->type == nullptr || owner->type->text != "[]") {
        return false;
    }
    int shift = shift_for(size_of(node->type));
    string reg = register_of(index);
    if (shift < 0 || (reg == "" && is_small_number(index) == false)) {
        return false;
    }
    Slot slot = find_slot(owner->text);
    if (slot.level == 0) {
        print_line("la   t0, " + unit_prefix + slot.name, "gen_quick_item: where item 0 is");
    } else {
        print_line("addi t0, sp, " + to_string(slot.offset), "gen_quick_item: where item 0 is");
    }
    if (reg == "") {
        unsigned long long away = number_from_text(index->text) << shift;
        print_line("li   a0, " + to_string(away), "gen_quick_item: how far in the item is");
        print_line("add  a0, t0, a0", "gen_quick_item: the address of the item");
    } else if (shift == 0) {
        print_line("add  a0, t0, " + reg, "gen_quick_item: the address of the item");
    } else {
        print_line("slli a0, " + reg + ", " + to_string(shift), "gen_quick_item: how far in the item is");
        print_line("add  a0, t0, a0", "gen_quick_item: the address of the item");
    }
    return true;
}

// can value be worked out into a0 while something waits in t0
bool leaves_t0_alone(Node* value) {
    if (is_simple_value(value) == true) {
        return true;
    }
    if (is_int_math(value) == false) {
        return false;
    }
    bool one_in_register = register_of(value->left) != "" || register_of(value->right) != "";
    return one_in_register && is_simple_value(value->left) && is_simple_value(value->right);
}

// is & used on this name anywhere inside node
bool address_taken(Node* node, string name) {
    if (node == nullptr) {
        return false;
    }
    if (node->kind == NodeKind::Unary && node->text == "&") {
        if (node->left->kind == NodeKind::Name && node->left->text == name) {
            return true;
        }
    }
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        if (address_taken(node->children[i], name) == true) {
            return true;
        }
    }
    return address_taken(node->left, name) || address_taken(node->right, name);
}

// is there a for or while anywhere under node
bool has_loop(Node* node) {
    if (node == nullptr) {
        return false;
    }
    if (node->kind == NodeKind::For || node->kind == NodeKind::While) {
        return true;
    }
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        if (has_loop(node->children[i]) == true) {
            return true;
        }
    }
    return has_loop(node->left) || has_loop(node->right);
}

// is there a call anywhere under node
// a long divide or shift calls a helper in long_math.s so it counts too
bool makes_call(Node* node) {
    if (node == nullptr) {
        return false;
    }
    if (node->kind == NodeKind::Call) {
        return true;
    }
    //only a long divide or remainder or shift calls a helper
    if (node->kind == NodeKind::Binary && (is_wide(node) == true || is_wide(node->left) == true || is_wide(node->right) == true)) {
        if (node->text == "/" || node->text == "%" || node->text == "SHL" || node->text == "SHR") {
            return true;
        }
    }
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        if (makes_call(node->children[i]) == true) {
            return true;
        }
    }
    return makes_call(node->left) || makes_call(node->right);
}

// can this variable live in a register
// only a plain int that nothing takes the address of
// in a function without a loop saving the register costs more than it gives
bool can_use_register(Node* declare) {
    if (has_loop(function_now) == false) {
        return false;
    }
    if (declare->children.size() > 0 || declare->left->text != "int") {
        return false;
    }
    return address_taken(function_now, declare->text) == false;
}

// only a float that nothing takes the address of
// a double stays on the stack
bool can_use_float_register(Node* declare) {
    if (has_loop(function_now) == false || declare->children.size() > 0) {
        return false;
    }
    if (is_float_type(declare->left) == false || is_double_type(declare->left) == true) {
        return false;
    }
    return address_taken(function_now, declare->text) == false;
}

int count_float_variables(Node* node) {
    if (node == nullptr) {
        return 0;
    }
    int total = count_float_variables(node->left) + count_float_variables(node->right);
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        total = total + count_float_variables(node->children[i]);
    }
    if (node->kind == NodeKind::Declare && can_use_float_register(node) == true) {
        total = total + 1;
    }
    return total;
}

// how many variables under node can live in a register
int count_register_variables(Node* node) {
    if (node == nullptr) {
        return 0;
    }
    int total = count_register_variables(node->left) + count_register_variables(node->right);
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        total = total + count_register_variables(node->children[i]);
    }
    if (node->kind == NodeKind::Declare && can_use_register(node) == true) {
        total = total + 1;
    }
    return total;
}

// writes one whole function
void gen_function(Node* node) {
    //an included files functions get the files name in front
    current_name = unit_prefix + node->text;
    //a function inside a class gets the class name in front too like Player.heal
    if (class_now != nullptr) {
        current_name = unit_prefix + class_now->text + "." + node->text;
    }
    function_now = node;

    //a new function starts with an empty list
    slots.clear();
    next_offset = 0;
    slot_level = 1;
    loops.clear();
    regs_used = 0;
    float_regs_used = 0;
    int wanted_regs = count_register_variables(node);
    int wanted_floats = count_float_variables(node);
    for (size_t i = 0; i < node->right->children.size(); i = i + 1) {
        if (can_use_register(node->right->children[i]) == true) {
            wanted_regs = wanted_regs + 1;
        }
        if (can_use_float_register(node->right->children[i]) == true) {
            wanted_floats = wanted_floats + 1;
        }
    }
    int saved_regs = min(wanted_regs, MOST_REGS);
    int saved_floats = min(wanted_floats, MOST_REGS);

    //how many bytes of stack this function takes
    //its variables plus 4 for ra
    //and 4 more for where a struct answer goes
    //and 4 more for this
    //and room at the bottom for the inputs of calls that no register was left for
    int out_bytes = count_out_bytes(node);
    next_offset = out_bytes;
    int chunk = count_bytes(node) + 12 + out_bytes + 4 * saved_regs + 4 * saved_floats;
    //round up to a multiple of 16
    while (chunk % 16 != 0) {
        chunk = chunk + 1;
    }
//blank
    out << endl;
    out << ".globl " << current_name << endl;
    //the label
    out << current_name << ":" << endl;

    //a function that calls nothing never changes ra so it keeps it as is
    bool keeps_ra = makes_call(node);

    //take the chunk and save ra in the top slot
    print_line("addi sp, sp, -" + to_string(chunk), "gen_function: take the stack chunk");
    if (keeps_ra == true) {
        print_line("sw   ra, " + to_string(chunk - 4) + "(sp)", "gen_function: save the return address");
    }

    //our caller keeps its own values in these so save them before we use them
    vector<int> saved_spots;
    for (int i = 1; i <= saved_regs; i = i + 1) {
        saved_spots.push_back(take_bytes(4));
        print_line("sw   s" + to_string(i) + ", " + to_string(saved_spots.back()) + "(sp)", "gen_function: save the callers s" + to_string(i));
    }

    vector<int> float_spots;
    for (int i = 1; i <= saved_floats; i = i + 1) {
        float_spots.push_back(take_bytes(4));
        print_line("fsw  fs" + to_string(i) + ", " + to_string(float_spots.back()) + "(sp)", "gen_function: save the callers fs" + to_string(i));
    }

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
    //a function inside a class gets the address of its object before the written inputs
    //its a variable named this
    if (class_now != nullptr) {
        Slot slot;
        slot.name = "this";
        slot.offset = take_bytes(4);
        slot.level = slot_level;
        slot.size = 4;
        slot.is_unsigned = true;
        slots.push_back(slot);
        print_line("sw   a" + to_string(reg) + ", " + to_string(slot.offset) + "(sp)", "gen_function: store the hidden input this");
        reg = reg + 1;
    }
    //where each written input arrives
    //float and double inputs come in their own registers fa0 fa1 and so on
    int unused = 0;
    vector<InputPlace> places = place_inputs(node, reg, unused);
    for (size_t i = 0; i < inputs->children.size(); i = i + 1) {
        Node* input = inputs->children[i];
        InputPlace place = places[i];
        //an input is a variable like any other
        int size = size_of(input->left);
        int offset = add_slot(input->text, input->left);

        //an input that fits goes straight into a register
        if (place.kind == 0 && regs_used < MOST_REGS && can_use_register(input) == true) {
            regs_used = regs_used + 1;
            slots.back().reg = regs_used;
            string mine = "s" + to_string(regs_used);
            if (place.reg == -1) {
                print_line("lw   " + mine + ", " + to_string(chunk + place.stack) + "(sp)", "gen_function: the input " + input->text + " from the callers chunk");
            } else {
                print_line("mv   " + mine + ", a" + to_string(place.reg), "gen_function: the input " + input->text + " lives in this register");
            }
            continue;
        }
        if (place.kind == 2 && float_regs_used < MOST_REGS && can_use_float_register(input) == true) {
            float_regs_used = float_regs_used + 1;
            slots.back().reg = float_regs_used;
            slots.back().in_float = true;
            string mine = "fs" + to_string(float_regs_used);
            if (place.reg == -1) {
                print_line("flw  " + mine + ", " + to_string(chunk + place.stack) + "(sp)", "gen_function: the input " + input->text + " from the callers chunk");
            } else {
                print_line("fmv.s " + mine + ", fa" + to_string(place.reg), "gen_function: the input " + input->text + " lives in this register");
            }
            continue;
        }

        if (place.reg == -1) {
            //AI gen inputs past the registers
            //no register was left so the caller put it at the bottom of its chunk
            //and that is just above ours
            int from = chunk + place.stack;
            if (place.kind == 4) {
                print_line("lw   t3, " + to_string(from) + "(sp)", "gen_function: the address of the input " + input->text + " from the callers chunk");
                print_line("addi t0, sp, " + to_string(offset), "gen_function: where the input " + input->text + " goes");
                gen_copy_bytes("t3", size);
            } else {
                print_line("lw   t0, " + to_string(from) + "(sp)", "gen_function: the input " + input->text + " from the callers chunk");
                print_line(store_word(size) + " t0, " + to_string(offset) + "(sp)", "gen_function: store the input " + input->text);
                if (size == 8) {
                    print_line("lw   t0, " + to_string(from + 4) + "(sp)", "gen_function: the other half of the input " + input->text);
                    print_line("sw   t0, " + to_string(offset + 4) + "(sp)", "gen_function: store the other half of the input " + input->text);
                }
            }
        } else if (place.kind == 4) {
            //a struct comes in as its address
            //copy it so changing the input doesnt change the callers struct
            print_line("addi t0, sp, " + to_string(offset), "gen_function: where the input " + input->text + " goes");
            gen_copy_bytes("a" + to_string(place.reg), size);
        } else if (place.kind == 2 || place.kind == 3) {
            //AI gen floats
            print_line(float_store(size == 8) + " fa" + to_string(place.reg) + ", " + to_string(offset) + "(sp)", "gen_function: store the input " + input->text);
        } else if (place.kind == 1) {
            //a long comes in two registers
            //the pair always starts on an even one like a0 or a2
            print_line("sw   a" + to_string(place.reg) + ", " + to_string(offset) + "(sp)", "gen_function: store the low half of the input " + input->text);
            print_line("sw   a" + to_string(place.reg + 1) + ", " + to_string(offset + 4) + "(sp)", "gen_function: store the high half of the input " + input->text);
        } else {
            print_line(store_word(size) + " a" + to_string(place.reg) + ", " + to_string(offset) + "(sp)", "gen_function: store the input " + input->text);
        }
    }

    //write every line inside the function
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        gen_statement(node->children[i]);
    }

    //every return jumps here
    out << current_name << "_end:" << endl;
    for (int i = 1; i <= saved_floats; i = i + 1) {
        print_line("flw  fs" + to_string(i) + ", " + to_string(float_spots[i - 1]) + "(sp)", "gen_function: give the caller fs" + to_string(i) + " back");
    }
    for (int i = 1; i <= saved_regs; i = i + 1) {
        print_line("lw   s" + to_string(i) + ", " + to_string(saved_spots[i - 1]) + "(sp)", "gen_function: give the caller s" + to_string(i) + " back");
    }
    //load ra back and give the chunk back
    if (keeps_ra == true) {
        print_line("lw   ra, " + to_string(chunk - 4) + "(sp)", "gen_function: load the return address back");
    }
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
        } else if (is_float_type(function_now->left) == true) {
            //AI gen floats
            //a float or double answer goes back in fa0
            gen_float_value(node->left, is_double_type(function_now->left));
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

    //AI gen floats
    //a float or double is worked out into fa0
    if (is_float_type(node->left) == true) {
        bool is_double = is_double_type(node->left);
        bool float_has_value = node->right != nullptr && node->right->kind != NodeKind::Undefined;
        if (float_has_value == true) {
            gen_float_value(node->right, is_double);
        }
        if (float_regs_used < MOST_REGS && can_use_float_register(node) == true) {
            string mine = "fs" + to_string(float_regs_used + 1);
            add_slot(node->text, node->left);
            float_regs_used = float_regs_used + 1;
            slots.back().reg = float_regs_used;
            slots.back().in_float = true;
            if (float_has_value == true) {
                print_line("fmv.s " + mine + ", fa0", "gen_declare: " + node->text + " lives in this register");
            } else if (node->right == nullptr) {
                print_line("fmv.w.x " + mine + ", zero", "gen_declare: " + node->text + " starts at 0");
            }
            return;
        }
        int offset = add_slot(node->text, node->left);
        if (float_has_value == true) {
            print_line(float_store(is_double) + " fa0, " + to_string(offset) + "(sp)", "gen_declare: store it in " + node->text);
        } else if (node->right == nullptr) {
            //no value so it starts at 0 and all zero bits is 0.0
            print_line("sw   zero, " + to_string(offset) + "(sp)", "gen_declare: " + node->text + " starts at 0");
            if (is_double == true) {
                print_line("sw   zero, " + to_string(offset + 4) + "(sp)", "gen_declare: the other half of " + node->text + " starts at 0");
            }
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
        } else if (node->right == nullptr) {
            //no value so it starts at 0
            print_line("sw   zero, " + to_string(offset) + "(sp)", "gen_declare: the low half of " + node->text + " starts at 0");
            print_line("sw   zero, " + to_string(offset + 4) + "(sp)", "gen_declare: the high half of " + node->text + " starts at 0");
        }
        return;
    }

    if (regs_used < MOST_REGS && can_use_register(node) == true) {
        string mine = "s" + to_string(regs_used + 1);
        if (has_value == true && is_int_math(node->right) == true) {
            gen_math(node->right, mine);
        } else if (has_value == true) {
            gen_value(node->right);
            print_line("mv   " + mine + ", a0", "gen_declare: " + node->text + " lives in this register");
        } else if (node->right == nullptr) {
            //no value so it starts at 0
            print_line("li   " + mine + ", 0", "gen_declare: " + node->text + " starts at 0");
        }
        add_slot(node->text, node->left);
        regs_used = regs_used + 1;
        slots.back().reg = regs_used;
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
    } else if (node->right == nullptr) {
        //no value so it starts at 0
        //= undefined skips this
        print_line(store_word(size) + " zero, " + to_string(offset) + "(sp)", "gen_declare: " + node->text + " starts at 0");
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
    //AI gen floats
    if (is_float_type(node->left->type) == true) {
        gen_assign_float(node);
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

    if (slot.reg > 0 && is_int_math(node->right) == true) {
        gen_math(node->right, "s" + to_string(slot.reg));
        return;
    }

    //work out the new value first
    //a long is two halves in a0 and a1
    if (slot.size == 8) {
        gen_wide_value(node->right);
    } else {
        gen_value(node->right);
    }

    if (slot.reg > 0) {
        print_line("mv   s" + to_string(slot.reg) + ", a0", "gen_assign: keep it in " + node->left->text);
        return;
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
            gen_branch_false(branch->left, next_label);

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
    gen_branch_false(node->left, end_label);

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
    gen_branch_false(node->left, end_label);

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
            if (slot.reg > 0 && slot.in_float == true) {
                print_line("fmv.x.w a0, fs" + to_string(slot.reg), "gen_value: the bits of " + node->text);
                break;
            }
            if (slot.reg > 0) {
                print_line("mv   a0, s" + to_string(slot.reg), "gen_value: " + node->text + " from its register");
                break;
            }
            //a local is found from sp
            string base = "sp";
            if (slot.level == 0) {
                //a global is found by its label, a0 holds the address so t0 stays free
                print_line("la   a0, " + unit_prefix + slot.name, "gen_value: the address of " + slot.name);
                base = "a0";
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
        case NodeKind::This: {
            //this is a variable that holds the address of the object
            Slot slot = find_slot("this");
            print_line("lw   a0, " + to_string(slot.offset) + "(sp)", "gen_value: load this");
            break;
        }
        default:
            //not built yet
            break;
    }
}

// is this value loaded without touching t0
// a number or a letter or true or false or a variable
bool is_simple_value(Node* node) {
    if (node->kind == NodeKind::Number || node->kind == NodeKind::Character || node->kind == NodeKind::Bool) {
        return true;
    }
    return node->kind == NodeKind::Name;
}

// writes math with two sides like x + y
// the answer ends up in a0
// where each side of an int math node sits
// a variable in a register is used right where it is
void gen_sides(Node* node, string &left, string &right) {
    left = register_of(node->left);
    right = register_of(node->right);
    if (right != "") {
        if (left == "") {
            gen_value(node->left);
            left = "a0";
        }
    } else if (left != "") {
        gen_value(node->right);
        right = "a0";
    } else {
        gen_value(node->left);
        if (is_simple_value(node->right) == true) {
            //the right side cant touch t0 so the left side waits there
            print_line("mv   t0, a0", "gen_binary: keep the left side of " + node->text + " in t0");
            gen_value(node->right);
        } else {
            //keep it in a spare slot while the right side is worked out
            int spare = take_bytes(4);
            print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_binary: keep the left side of " + node->text);

            //the right side into a0
            gen_value(node->right);
            //get the left side back into t0
            print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_binary: get the left side of " + node->text + " back");
        }
        left = "t0";
        right = "a0";
    }
}

// plain math or a compare on ints and nothing else
bool is_int_math(Node* node) {
    if (node->kind != NodeKind::Binary || node->text == "and" || node->text == "or") {
        return false;
    }
    if (is_float_type(node->left->type) == true || is_float_type(node->right->type) == true) {
        return false;
    }
    return is_wide(node->left) == false && is_wide(node->right) == false;
}

// works out int math made only of numbers like 7 * 8 + 5
// gives back false if any part is not a plain number or + - *
// value is the 32 bits the cpu would have made
bool constant_math(Node* node, unsigned int &value) {
    //a plain whole number
    if (node->kind == NodeKind::Number) {
        if (is_float_type(node->type) == true || is_wide(node) == true) {
            return false;
        }
        value = (unsigned int)number_from_text(node->text);
        return true;
    }
    //a minus in front of constant math like -5
    if (node->kind == NodeKind::Unary && node->text == "-") {
        unsigned int inside = 0;
        if (constant_math(node->left, inside) == false) {
            return false;
        }
        value = 0 - inside;
        return true;
    }
    //only + - and * on ints from here
    if (is_int_math(node) == false) {
        return false;
    }
    if (node->text != "+" && node->text != "-" && node->text != "*") {
        return false;
    }
    unsigned int left = 0;
    unsigned int right = 0;
    if (constant_math(node->left, left) == false || constant_math(node->right, right) == false) {
        return false;
    }
    //unsigned math wraps at 32 bits the same way the cpu does
    if (node->text == "+") {
        value = left + right;
    } else if (node->text == "-") {
        value = left - right;
    } else {
        value = left * right;
    }
    return true;
}

// writes int math with the answer going straight into target
void gen_math(Node* node, string target) {
    //math made only of numbers is worked out here and not by the cpu
    unsigned int constant = 0;
    if (constant_math(node, constant) == true) {
        bool is_unsigned_answer = type_is_unsigned(node->left->type) || type_is_unsigned(node->right->type);
        if (is_unsigned_answer == true) {
            print_line("li   " + target + ", " + to_string(constant), "gen_math: the answer worked out while compiling");
        } else {
            print_line("li   " + target + ", " + to_string((int)constant), "gen_math: the answer worked out while compiling");
        }
        return;
    }
    //a number can be added straight onto a register
    if (gen_register_addi(node, target) == true) {
        return;
    }
    string left = "";
    string right = "";
    gen_sides(node, left, right);
    string both = left + ", " + right;
    string swapped = right + ", " + left;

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

    //do the math
    if (node->text == "+") {
        print_line("add  " + target + ", " + both, "gen_binary: left + right");
    } else if (node->text == "-") {
        print_line("sub  " + target + ", " + both, "gen_binary: left - right");
    } else if (node->text == "*") {
        print_line("mul  " + target + ", " + both, "gen_binary: left * right");
    } else if (node->text == "/") {
        print_line(div + " " + target + ", " + both, "gen_binary: left / right");
    } else if (node->text == "%") {
        print_line(rem + " " + target + ", " + both, "gen_binary: what is left over after left / right");
    } else if (node->text == "<") {
        print_line(slt + " " + target + ", " + both, "gen_binary: 1 if left < right");
    } else if (node->text == ">") {
        //the same question with the two swapped
        print_line(slt + " " + target + ", " + swapped, "gen_binary: 1 if left > right");
    } else if (node->text == "<=") {
        //work out > then flip it
        print_line(slt + " " + target + ", " + swapped, "gen_binary: 1 if left > right");
        print_line("xori " + target + ", " + target + ", 1", "gen_binary: flip it so 1 if left <= right");
    } else if (node->text == ">=") {
        //work out < then flip it
        print_line(slt + " " + target + ", " + both, "gen_binary: 1 if left < right");
        print_line("xori " + target + ", " + target + ", 1", "gen_binary: flip it so 1 if left >= right");
    } else if (node->text == "==") {
        //equal numbers give 0 when subtracted
        print_line("sub  " + target + ", " + both, "gen_binary: left - right");
        print_line("seqz " + target + ", " + target, "gen_binary: 1 if that was 0 so left == right");
    } else if (node->text == "!=") {
        print_line("sub  " + target + ", " + both, "gen_binary: left - right");
        print_line("snez " + target + ", " + target, "gen_binary: 1 if that was not 0 so left != right");
    } else if (node->text == "AND") {
        //AI gen bit operators
        print_line("and  " + target + ", " + both, "gen_binary: keep the bits that are 1 in both");
    } else if (node->text == "OR") {
        print_line("or   " + target + ", " + both, "gen_binary: keep the bits that are 1 in either");
    } else if (node->text == "XOR") {
        print_line("xor  " + target + ", " + both, "gen_binary: keep the bits that are different");
    } else if (node->text == "SHL") {
        print_line("sll  " + target + ", " + both, "gen_binary: move the bits of left up by right places");
    } else if (node->text == "SHR") {
        if (is_unsigned == true) {
            //zeros come in at the top
            print_line("srl  " + target + ", " + both, "gen_binary: move the bits of left down by right places");
        } else {
            //copies of the sign bit come in at the top so a negative stays negative
            print_line("sra  " + target + ", " + both, "gen_binary: move the bits of left down and keep the sign");
        }
    }
}

// jumps to label when the condition is false
// a compare of ints is one branch with no 1 or 0 made first
void gen_branch_false(Node* condition, string label) {
    string op = condition->text;
    bool is_compare = op == "<" || op == ">" || op == "<=" || op == ">=" || op == "==" || op == "!=";
    if (is_int_math(condition) == false || is_compare == false) {
        gen_value(condition);
        print_line("beqz a0, " + label, "gen_branch_false: false so jump");
        return;
    }
    string left = "";
    string right = "";
    gen_sides(condition, left, right);
    string tail = "";
    if (type_is_unsigned(condition->left->type) || type_is_unsigned(condition->right->type)) {
        tail = "u";
    }
    //each branch is taken on the opposite of the compare
    string branch = "";
    if (op == "<") {
        branch = "bge" + tail + " " + left + ", " + right;
    } else if (op == ">=") {
        branch = "blt" + tail + " " + left + ", " + right;
    } else if (op == ">") {
        branch = "bge" + tail + " " + right + ", " + left;
    } else if (op == "<=") {
        branch = "blt" + tail + " " + right + ", " + left;
    } else if (op == "==") {
        branch = "bne " + left + ", " + right;
    } else {
        branch = "beq " + left + ", " + right;
    }
    print_line(branch + ", " + label, "gen_branch_false: jump when " + op + " is false");
}

void gen_binary(Node* node) {
    //AI gen floats
    //a compare of two floats or doubles has its own function
    if (is_float_type(node->left->type) == true || is_float_type(node->right->type) == true) {
        gen_float_compare(node);
        return;
    }
    //and / or stop early when the left side already decides the answer
    if (node->text == "and" || node->text == "or") {
        string label = new_label("skip");
        //the left side into a0
        gen_value(node->left);
        if (node->text == "and") {
            //false and anything is false and a0 already holds that 0
            print_line("beqz a0, " + label, "gen_binary: left is false so the right side of and is skipped");
        } else {
            //true or anything is true and a0 already holds that 1
            print_line("bnez a0, " + label, "gen_binary: left is true so the right side of or is skipped");
        }
        //the right side is the answer
        gen_value(node->right);
        out << label << ":" << endl;
        return;
    }

    //a compare of two longs has its own function
    if (is_wide(node->left) == true || is_wide(node->right) == true) {
        gen_wide_compare(node);
        return;
    }

    gen_math(node, "a0");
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
    //hero.heal(5) calls a function of a class
    //the object is hero or a pointer to one like this
    Node* object = nullptr;
    Node* object_class = nullptr;
    //the file the class is in with a dot after it like thing. and this files own prefix for a class of this file
    string object_prefix = unit_prefix;
    if (called->kind == NodeKind::Field && called->left->type != nullptr) {
        Node* object_type = called->left->type;
        if (object_type->text == "^") {
            object_type = object_type->left;
        }
        Node* found = find_struct(object_type->text);
        if (found != nullptr && found->kind == NodeKind::Class) {
            object = called->left;
            object_class = found;
            size_t object_dot = object_type->text.find('.');
            if (object_dot != string::npos) {
                object_prefix = object_type->text.substr(0, object_dot + 1);
            }
        }
    }

    //where the address of the object waits
    int object_spare = 0;
    if (object != nullptr) {
        function = find_method(object_class, called->text);
        //the function can be in a parent class so the label has that classes name
        label = method_label(object_class, object_prefix, called->text);
        if (object->type->text == "^") {
            //a pointer already holds the address
            gen_value(object);
        } else {
            gen_address(object);
        }
        object_spare = take_bytes(4);
        print_line("sw   a0, " + to_string(object_spare) + "(sp)", "gen_call: keep the address of the object");
    } else if (called->kind == NodeKind::Field && called->left->kind == NodeKind::Name) {
        //print.print is a function in another file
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
    //which inputs are floats or doubles
    vector<int> float_kinds;

    //work out every input and keep it in a spare slot
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        bool wide = false;
        //a struct input is handed over as its address
        bool is_struct = false;
        //AI gen floats
        //0 for not a float and 1 for float and 2 for double
        int float_kind = 0;
        if (function != nullptr) {
            Node* input = function->right->children[i];
            is_struct = is_struct_type(input->left);
            if (is_float_type(input->left) == true) {
                float_kind = 1;
                if (is_double_type(input->left) == true) {
                    float_kind = 2;
                }
            }
            wide = size_of(input->left) == 8 && is_struct == false && float_kind == 0;
        }
        wides.push_back(wide);
        float_kinds.push_back(float_kind);

        if (float_kind != 0) {
            //the input into fa0
            gen_float_value(node->children[i], float_kind == 2);
            int spare = take_bytes(8);
            spares.push_back(spare);
            print_line(float_store(float_kind == 2) + " fa0, " + to_string(spare) + "(sp)", "gen_call: keep input " + to_string(i + 1));
        } else if (is_struct == true) {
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
    //the address of the object goes before the written inputs
    if (object != nullptr) {
        print_line("lw   a" + to_string(reg) + ", " + to_string(object_spare) + "(sp)", "gen_call: the address of the object into a" + to_string(reg));
        reg = reg + 1;
    }
    //where each written input goes
    //float and double inputs go in their own registers fa0 fa1 and so on
    int unused = 0;
    vector<InputPlace> places;
    if (function != nullptr) {
        places = place_inputs(function, reg, unused);
    }
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        //a function we know nothing about gets its inputs in a0 a1 and so on
        InputPlace place;
        place.kind = 0;
        place.reg = reg + i;
        place.stack = 0;
        if (function != nullptr) {
            place = places[i];
        }

        if (place.reg == -1) {
            //AI gen inputs past the registers
            //no register is left so it goes at the bottom of our chunk
            //the function finds it just above its own chunk
            print_line("lw   t0, " + to_string(spares[i]) + "(sp)", "gen_call: input " + to_string(i + 1) + " has no register left");
            print_line("sw   t0, " + to_string(place.stack) + "(sp)", "gen_call: so it goes at the bottom of the chunk");
            if (place.kind == 1 || place.kind == 3) {
                print_line("lw   t0, " + to_string(spares[i] + 4) + "(sp)", "gen_call: the other half of input " + to_string(i + 1));
                print_line("sw   t0, " + to_string(place.stack + 4) + "(sp)", "gen_call: goes right after it");
            }
        } else if (place.kind == 2 || place.kind == 3) {
            print_line(float_load(place.kind == 3) + " fa" + to_string(place.reg) + ", " + to_string(spares[i]) + "(sp)", "gen_call: input " + to_string(i + 1) + " into fa" + to_string(place.reg));
        } else if (place.kind == 1) {
            //a long takes two registers
            //the pair always starts on an even one like a0 or a2
            print_line("lw   a" + to_string(place.reg) + ", " + to_string(spares[i]) + "(sp)", "gen_call: the low half of input " + to_string(i + 1) + " into a" + to_string(place.reg));
            print_line("lw   a" + to_string(place.reg + 1) + ", " + to_string(spares[i] + 4) + "(sp)", "gen_call: the high half of input " + to_string(i + 1) + " into a" + to_string(place.reg + 1));
        } else {
            print_line("lw   a" + to_string(place.reg) + ", " + to_string(spares[i]) + "(sp)", "gen_call: input " + to_string(i + 1) + " into a" + to_string(place.reg));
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
        //dividing longs is a loop so it lives in long_math.s and we call it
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
        //bits cross from one half to the other so it lives in long_math.s and we call it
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
    //and a double is 8 bytes but it lives in a float register
    if (is_float_type(node->type) == true) {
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
    if (is_float_type(value->type) == true) {
        //AI gen floats
        //a float or double becomes a whole number first
        gen_cast_from_float(node);
        //for a long both halves are done
        from_wide = true;
    } else if (from_wide == true) {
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

    //AI gen floats
    if (is_float_type(node->left->type) == true) {
        bool is_double = is_double_type(node->left->type);
        gen_float_value(node->left, is_double);
        print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_store: the address back into t0");
        print_line(float_store(is_double) + " fa0, 0(t0)", "gen_store: store it at the address");
        return;
    }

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
    if (value->kind == NodeKind::Choice) {
        return choice_number(value);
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
        //a const from an included file like timer.MTIME is at its label
        if (owner->kind == NodeKind::Name && is_unit_name(owner->text) == true) {
            string label = owner->text + "." + node->text;
            print_line("la   a0, " + label, "gen_address: the address of " + label);
            return;
        }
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
        if (gen_quick_item(node) == true) {
            return;
        }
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
        int shift = shift_for(item_size);
        if (shift < 0) {
            print_line("li   t0, " + to_string(item_size), "gen_address: the size of one item");
            print_line("mul  a0, a0, t0", "gen_address: the item number times the size");
        } else if (shift > 0) {
            print_line("slli a0, a0, " + to_string(shift), "gen_address: the item number times the size");
        }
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

    int size = size_of(item->type);
    //a value that leaves t0 alone lets the address wait there
    if (size != 8 && leaves_t0_alone(node->right) == true) {
        print_line("mv   t0, a0", "gen_assign_index: keep the address in t0");
        string from = register_of(node->right);
        if (from == "") {
            gen_value(node->right);
            from = "a0";
        }
        print_line(store_word(size) + " " + from + ", 0(t0)", "gen_assign_index: store it in the item");
        return;
    }
    //keep it in a spare slot while the value is worked out
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_assign_index: keep the address");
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
        if (is_float_type(item_type) == true) {
            //AI gen floats
            gen_float_value(value, size == 8);
            print_line(float_store(size == 8) + " fa0, " + to_string(offset) + "(sp)", "store_list: store an item");
        } else if (size == 8) {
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
        //AI gen floats
        if (list_is_float == true) {
            if (size == 8) {
                print_line(".double " + float_data_text(value), "write_list: an item");
            } else {
                print_line(".float " + float_data_text(value), "write_list: an item");
            }
            written = written + size;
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
    list_is_float = is_float_type(item_type);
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

//finds a struct or class called name in one file's tree
//gives back nullptr if that file has none
Node* struct_in(Node* program, string name) {
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* child = program->children[i];
        if (child->kind == NodeKind::Struct && child->text == name) {
            return child;
        }
        //a class is laid out like a struct
        if (child->kind == NodeKind::Class && child->text == name) {
            return child;
        }
    }
    return nullptr;
}

// finds a struct by its name
// gpu.Triangle is looked for in the file gpu, a plain name in this file first
// then in the other files, for a struct used inside a struct from another file
// gives back nullptr if there is no struct with that name
Node* find_struct(string name) {
    size_t dot = name.find('.');
    if (dot != string::npos) {
        string file = name.substr(0, dot);
        string inner = name.substr(dot + 1);
        for (size_t u = 0; u < units.size(); u = u + 1) {
            if (units[u].name == file) {
                return struct_in(units[u].program, inner);
            }
        }
        return nullptr;
    }
    Node* here = struct_in(program_now, name);
    if (here != nullptr) {
        return here;
    }
    for (size_t u = 0; u < units.size(); u = u + 1) {
        Node* found = struct_in(units[u].program, name);
        if (found != nullptr) {
            return found;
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
        vector<Node*> fields = fields_of(struct_node);
        for (size_t i = 0; i < fields.size(); i = i + 1) {
            Node* field = fields[i];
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
    vector<Node*> fields = fields_of(struct_node);
    for (size_t i = 0; i < fields.size(); i = i + 1) {
        Node* field = fields[i];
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
    vector<Node*> fields = fields_of(struct_node);
    for (size_t i = 0; i < fields.size(); i = i + 1) {
        Node* field = fields[i];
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
    //a const from an included file like timer.MTIME, found by its label
    if (node->left->kind == NodeKind::Name && is_unit_name(node->left->text) == true) {
        string label = node->left->text + "." + node->text;
        //a whole array is not loaded its address is the answer
        if (node->type->text == "[]") {
            print_line("la   a0, " + label, "gen_field: the address of " + label);
            return;
        }
        print_line("la   t0, " + label, "gen_field: the address of " + label);
        int size = size_of(node->type);
        if (size == 8) {
            print_line("lw   a0, 0(t0)", "gen_field: load the low half of " + label);
            print_line("lw   a1, 4(t0)", "gen_field: load the high half of " + label);
            return;
        }
        print_line(load_word(size, type_is_unsigned(node->type)) + " a0, 0(t0)", "gen_field: load " + label);
        return;
    }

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
    vector<Node*> fields = fields_of(struct_node);
    for (size_t i = 0; i < fields.size(); i = i + 1) {
        Node* field = fields[i];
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
    vector<Node*> fields = fields_of(struct_node);
    for (size_t i = 0; i < fields.size(); i = i + 1) {
        Node* field = fields[i];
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
        if (is_float_type(field->left) == true) {
            //AI gen floats
            gen_float_value(field->right, size == 8);
            print_line(float_store(size == 8) + " fa0, " + to_string(place) + "(sp)", "gen_field_defaults: the field " + field->text + " starts with its value");
        } else if (size == 8) {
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
    vector<Node*> fields = fields_of(struct_node);
    for (size_t i = 0; i < fields.size(); i = i + 1) {
        Node* field = fields[i];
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
        } else if (is_float_type(field->left) == true) {
            //AI gen floats
            if (size == 8) {
                print_line(".double " + float_data_text(field->right), "write_struct: the field " + field->text);
            } else {
                print_line(".float " + float_data_text(field->right), "write_struct: the field " + field->text);
            }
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
//finds an enum called name in one file's tree
Node* enum_in(Node* program, string name) {
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* child = program->children[i];
        if (child->kind == NodeKind::Enum && child->text == name) {
            return child;
        }
    }
    return nullptr;
}

//finds an enum by its name, gpu.Blend in the file gpu
Node* find_enum(string name) {
    size_t dot = name.find('.');
    if (dot != string::npos) {
        string file = name.substr(0, dot);
        for (size_t u = 0; u < units.size(); u = u + 1) {
            if (units[u].name == file) {
                return enum_in(units[u].program, name.substr(dot + 1));
            }
        }
        return nullptr;
    }
    return enum_in(program_now, name);
}

// writes one enum choice like State::Jump
// the number ends up in a0
void gen_choice(Node* node) {
    //the enum is named on the left of the node, gpu.Blend::Add has the file in front
    string enum_name = node->left->text;
    if (node->left->kind == NodeKind::Field && node->left->left != nullptr) {
        enum_name = node->left->left->text + "." + node->left->text;
    }
    Node* enum_node = find_enum(enum_name);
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

// classes

// gives back the fields of a struct or a class in order
// for a class the parents fields come first and the functions are left out
vector<Node*> fields_of(Node* owner) {
    vector<Node*> fields;
    if (owner->kind == NodeKind::Struct) {
        for (size_t i = 0; i < owner->children.size(); i = i + 1) {
            if (owner->children[i]->kind == NodeKind::Declare) {
                fields.push_back(owner->children[i]);
            }
        }
        return fields;
    }

    //class Enemy : Player has the name of its parent on its left
    if (owner->left != nullptr) {
        Node* parent = find_struct(owner->left->text);
        if (parent != nullptr) {
            fields = fields_of(parent);
        }
    }
    //each thing in a class hangs under an Access node
    for (size_t i = 0; i < owner->children.size(); i = i + 1) {
        Node* member = owner->children[i]->left;
        if (member != nullptr && member->kind == NodeKind::Declare) {
            fields.push_back(member);
        }
    }
    return fields;
}

// gives back the class that holds a function
// it looks in the class first and then in its parents
Node* class_of_method(Node* class_node, string name) {
    //the steps limit stops two classes that name each other as parent from looping forever
    for (int steps = 0; steps < 50 && class_node != nullptr; steps = steps + 1) {
        for (size_t i = 0; i < class_node->children.size(); i = i + 1) {
            Node* member = class_node->children[i]->left;
            if (member != nullptr && member->kind == NodeKind::Function && member->text == name) {
                return class_node;
            }
        }
        //not in this class so try its parent
        if (class_node->left == nullptr) {
            break;
        }
        class_node = find_struct(class_node->left->text);
    }
    return nullptr;
}

// gives back the label of a function that belongs to a class like thing.Thing.advance
// prefix is the file the class is in with its dot, a parent from another file switches it to that file
string method_label(Node* class_node, string prefix, string name) {
    for (int steps = 0; steps < 50 && class_node != nullptr; steps = steps + 1) {
        for (size_t i = 0; i < class_node->children.size(); i = i + 1) {
            Node* member = class_node->children[i]->left;
            if (member != nullptr && member->kind == NodeKind::Function && member->text == name) {
                return prefix + class_node->text + "." + name;
            }
        }
        if (class_node->left == nullptr) {
            break;
        }
        string parent_name = class_node->left->text;
        size_t dot = parent_name.find('.');
        if (dot != string::npos) {
            prefix = parent_name.substr(0, dot + 1);
        }
        class_node = find_struct(parent_name);
    }
    return prefix + name;
}

// gives back the Function node of a function inside a class
Node* find_method(Node* class_node, string name) {
    Node* holder = class_of_method(class_node, name);
    if (holder == nullptr) {
        return nullptr;
    }
    for (size_t i = 0; i < holder->children.size(); i = i + 1) {
        Node* member = holder->children[i]->left;
        if (member != nullptr && member->kind == NodeKind::Function && member->text == name) {
            return member;
        }
    }
    return nullptr;
}

// AI gen floats
// everything from here down is for float and double

// AI gen floats
// gives back true if a type is float or double
bool is_float_type(Node* type) {
    if (type == nullptr || type->left != nullptr) {
        return false;
    }
    return type->text == "float" || type->text == "double";
}

// AI gen floats
// gives back true if a type is double
bool is_double_type(Node* type) {
    return is_float_type(type) == true && type->text == "double";
}

// AI gen floats
// gives back fsw or fsd and flw or fld
// the s ones are 4 bytes for float and the d ones are 8 bytes for double
string float_store(bool is_double) {
    if (is_double == true) {
        return "fsd ";
    }
    return "fsw ";
}
// AI gen floats
string float_load(bool is_double) {
    if (is_double == true) {
        return "fld ";
    }
    return "flw ";
}

// AI gen floats
// gives back the ending of a float instruction
// fadd.s is for float and fadd.d is for double
string float_end(bool is_double) {
    if (is_double == true) {
        return ".d";
    }
    return ".s";
}

// AI gen floats
// gives back a decimal number the way the assembler wants it
// only plain numbers and negative numbers
string float_data_text(Node* value) {
    string text = "0";
    if (value != nullptr && value->kind == NodeKind::Number) {
        text = value->text;
    } else if (value != nullptr && value->kind == NodeKind::Unary && value->text == "-" && value->left->kind == NodeKind::Number) {
        text = "-" + value->left->text;
    }
    //the assembler doesnt know the _ in 1_000.5
    string clean;
    for (size_t i = 0; i < text.size(); i = i + 1) {
        if (text[i] != '_') {
            clean = clean + text[i];
        }
    }
    return clean;
}

// AI gen floats
// lists a decimal number so it gets written at the bottom of the file
// gives back the label it will have
string float_label(string text, bool is_double) {
    FloatText entry;
    entry.label = new_label("float");
    entry.text = text;
    entry.is_double = is_double;
    float_texts.push_back(entry);
    return entry.label;
}

// AI gen floats
// writes every decimal number of the program at the bottom of the file
void gen_float_texts() {
    if (float_texts.size() == 0) {
        return;
    }
    out << endl;
    out << ".section .rodata" << endl;
    for (size_t i = 0; i < float_texts.size(); i = i + 1) {
        if (float_texts[i].is_double == true) {
            out << ".balign 8" << endl;
            out << float_texts[i].label << ":" << endl;
            out << "    .double " << float_texts[i].text << endl;
        } else {
            out << ".balign 4" << endl;
            out << float_texts[i].label << ":" << endl;
            out << "    .float " << float_texts[i].text << endl;
        }
    }
}

// where each side of float math sits
// a variable in a register is used right where it is
void gen_float_sides(Node* node, bool is_double, string &left, string &right) {
    left = float_register_of(node->left);
    right = float_register_of(node->right);
    if (right != "") {
        if (left == "") {
            gen_float_value(node->left, is_double);
            left = "fa0";
        }
        return;
    }
    if (left != "") {
        gen_float_value(node->right, is_double);
        right = "fa0";
        return;
    }
    //keep the left side in a spare slot while the right side is worked out
    gen_float_value(node->left, is_double);
    int spare = take_bytes(8);
    print_line(float_store(is_double) + " fa0, " + to_string(spare) + "(sp)", "gen_float_sides: keep the left side of " + node->text);
    gen_float_value(node->right, is_double);
    print_line(float_load(is_double) + " ft0, " + to_string(spare) + "(sp)", "gen_float_sides: get the left side of " + node->text + " back");
    left = "ft0";
    right = "fa0";
}

// writes float math with the answer going straight into target
void gen_float_math(Node* node, bool is_double, string target) {
    string left = "";
    string right = "";
    gen_float_sides(node, is_double, left, right);
    string end = float_end(is_double);
    string all = " " + target + ", " + left + ", " + right;
    if (node->text == "+") {
        print_line("fadd" + end + all, "gen_float_math: left + right");
    } else if (node->text == "-") {
        print_line("fsub" + end + all, "gen_float_math: left - right");
    } else if (node->text == "*") {
        print_line("fmul" + end + all, "gen_float_math: left * right");
    } else if (node->text == "/") {
        print_line("fdiv" + end + all, "gen_float_math: left / right");
    }
}

// AI gen floats
// writes the instructions that work out a float or double value
// the value always ends up in fa0
// is_double says which of the two is wanted
void gen_float_value(Node* node, bool is_double) {
    string load = float_load(is_double);
    string end = float_end(is_double);

    switch (node->kind) {
        case NodeKind::Number: {
            //li cant load a decimal number so its bits wait at the bottom of the file
            string label = float_label(float_data_text(node), is_double);
            print_line("la   t0, " + label, "gen_float_value: where the number " + node->text + " is kept");
            print_line(load + " fa0, 0(t0)", "gen_float_value: load the number " + node->text);
            break;
        }
        case NodeKind::Name: {
            Slot slot = find_slot(node->text);
            if (slot.reg > 0 && slot.in_float == true) {
                print_line("fmv.s fa0, fs" + to_string(slot.reg), "gen_float_value: " + node->text + " from its register");
            } else if (slot.level == 0) {
                //a global is found by its label
                print_line("la   t0, " + unit_prefix + slot.name, "gen_float_value: the address of " + slot.name);
                print_line(load + " fa0, 0(t0)", "gen_float_value: load " + node->text);
            } else {
                print_line(load + " fa0, " + to_string(slot.offset) + "(sp)", "gen_float_value: load " + node->text);
            }
            break;
        }
        case NodeKind::Follow:
        case NodeKind::Load:
            //the address into a0 then load from it
            gen_value(node->left);
            print_line(load + " fa0, 0(a0)", "gen_float_value: load from the address");
            break;
        case NodeKind::Index:
        case NodeKind::Field:
            //where the item or the field is into a0 then load from it
            gen_address(node);
            print_line(load + " fa0, 0(a0)", "gen_float_value: load from the address");
            break;
        case NodeKind::Call:
            //a function that gives a float leaves it in fa0
            gen_call(node);
            break;
        case NodeKind::Unary:
            gen_float_value(node->left, is_double);
            if (node->text == "-") {
                print_line("fneg" + end + " fa0, fa0", "gen_float_value: flip the sign");
            }
            break;
        case NodeKind::Binary:
            gen_float_math(node, is_double, "fa0");
            break;
        case NodeKind::Cast:
            gen_float_cast(node, is_double);
            break;
        default:
            //not built yet
            break;
    }
}

// AI gen floats
// writes a compare of two floats or doubles like speed > 2.5
// the answer is 1 or 0 and ends up in a0
void gen_float_compare(Node* node) {
    bool is_double = is_double_type(node->left->type) || is_double_type(node->right->type);
    string end = float_end(is_double);

    string left = "";
    string right = "";
    gen_float_sides(node, is_double, left, right);
    string both = left + ", " + right;
    string swapped = right + ", " + left;

    //the answer of a float compare goes in a normal register
    if (node->text == "<") {
        print_line("flt" + end + " a0, " + both, "gen_float_compare: 1 if left < right");
    } else if (node->text == ">") {
        print_line("flt" + end + " a0, " + swapped, "gen_float_compare: 1 if left > right");
    } else if (node->text == "<=") {
        print_line("fle" + end + " a0, " + both, "gen_float_compare: 1 if left <= right");
    } else if (node->text == ">=") {
        print_line("fle" + end + " a0, " + swapped, "gen_float_compare: 1 if left >= right");
    } else if (node->text == "==") {
        print_line("feq" + end + " a0, " + both, "gen_float_compare: 1 if left == right");
    } else if (node->text == "!=") {
        print_line("feq" + end + " a0, " + both, "gen_float_compare: 1 if left == right");
        print_line("xori a0, a0, 1", "gen_float_compare: flip it so 1 if left != right");
    }
}

// AI gen floats
// writes an as that ends in a float or double like hits as float
// the answer ends up in fa0
void gen_float_cast(Node* node, bool is_double) {
    Node* value = node->left;
    string end = float_end(is_double);

    //a decimal number typed in the code is loaded as what is wanted
    if (value->kind == NodeKind::Number && is_float_type(value->type) == true) {
        gen_float_value(value, is_double);
        return;
    }

    //float to double or double to float
    if (is_float_type(value->type) == true) {
        bool from_double = is_double_type(value->type);
        gen_float_value(value, from_double);
        if (from_double == false && is_double == true) {
            print_line("fcvt.d.s fa0, fa0", "gen_float_cast: float to double");
        } else if (from_double == true && is_double == false) {
            print_line("fcvt.s.d fa0, fa0", "gen_float_cast: double to float");
        }
        return;
    }

    bool from_unsigned = type_is_unsigned(value->type);
    //a long is two halves so its built as high half times 4294967296 plus low half
    if (is_wide(value) == true) {
        gen_wide_value(value);
        if (from_unsigned == true) {
            print_line("fcvt.d.wu fa0, a1", "gen_float_cast: the high half as a double");
        } else {
            print_line("fcvt.d.w fa0, a1", "gen_float_cast: the high half as a double");
        }
        print_line("fcvt.d.wu ft0, a0", "gen_float_cast: the low half as a double");
        string label = float_label("4294967296.0", true);
        print_line("la   t0, " + label, "gen_float_cast: where 4294967296 is kept");
        print_line("fld  ft1, 0(t0)", "gen_float_cast: load 4294967296");
        print_line("fmul.d fa0, fa0, ft1", "gen_float_cast: the high half times 4294967296");
        print_line("fadd.d fa0, fa0, ft0", "gen_float_cast: plus the low half");
        if (is_double == false) {
            print_line("fcvt.s.d fa0, fa0", "gen_float_cast: double to float");
        }
        return;
    }

    //a whole number of 4 bytes or less
    gen_value(value);
    if (from_unsigned == true) {
        print_line("fcvt" + end + ".wu fa0, a0", "gen_float_cast: whole number to decimal");
    } else {
        print_line("fcvt" + end + ".w fa0, a0", "gen_float_cast: whole number to decimal");
    }
}

// AI gen floats
// writes the first half of an as that starts from a float or double like speed as int
// the whole number ends up in a0 and for a long in a0 and a1
// what is after the dot is dropped
void gen_cast_from_float(Node* node) {
    Node* value = node->left;
    Node* target = node->right;
    bool from_double = is_double_type(value->type);
    gen_float_value(value, from_double);

    if (size_of(target) == 8) {
        //a long is worked out from the size without the sign and the sign goes back on after
        if (from_double == false) {
            print_line("fcvt.d.s fa0, fa0", "gen_cast_from_float: float to double");
        }
        string label = float_label("4294967296.0", true);
        print_line("la   t0, " + label, "gen_cast_from_float: where 4294967296 is kept");
        print_line("fld  ft0, 0(t0)", "gen_cast_from_float: load 4294967296");
        print_line("fabs.d ft1, fa0", "gen_cast_from_float: the number without its sign");
        print_line("fdiv.d ft2, ft1, ft0", "gen_cast_from_float: divide by 4294967296");
        print_line("fcvt.wu.d a1, ft2, rtz", "gen_cast_from_float: the high half");
        print_line("fcvt.d.wu ft2, a1", "gen_cast_from_float: the high half as a double");
        print_line("fmul.d ft2, ft2, ft0", "gen_cast_from_float: times 4294967296");
        print_line("fsub.d ft1, ft1, ft2", "gen_cast_from_float: what the high half doesnt cover");
        print_line("fcvt.wu.d a0, ft1, rtz", "gen_cast_from_float: the low half");
        //put the sign back if the number was negative
        string label_done = new_label("cast");
        print_line("fcvt.d.w ft2, zero", "gen_cast_from_float: 0.0");
        print_line("flt.d t0, fa0, ft2", "gen_cast_from_float: 1 if the number is negative");
        print_line("beqz t0, " + label_done, "gen_cast_from_float: not negative so done");
        print_line("snez t1, a0", "gen_cast_from_float: 1 if the low half has to borrow");
        print_line("neg  a0, a0", "gen_cast_from_float: flip the sign of the low half");
        print_line("neg  a1, a1", "gen_cast_from_float: flip the sign of the high half");
        print_line("sub  a1, a1, t1", "gen_cast_from_float: subtract the borrow");
        out << label_done << ":" << endl;
        return;
    }

    //rtz drops what is after the dot
    string end = float_end(from_double);
    if (type_is_unsigned(target) == true) {
        print_line("fcvt.wu" + end + " a0, fa0, rtz", "gen_cast_from_float: decimal to whole number");
    } else {
        print_line("fcvt.w" + end + " a0, fa0, rtz", "gen_cast_from_float: decimal to whole number");
    }
}

// AI gen floats
// writes a line that changes a float or double like speed = speed * 2.0
// the left side can be a variable or p^ or an item or a field
void gen_assign_float(Node* node) {
    Node* target = node->left;
    bool is_double = is_double_type(target->type);

    //a local variable is stored straight into its slot
    if (target->kind == NodeKind::Name) {
        Slot slot = find_slot(target->text);
        if (slot.reg > 0) {
            string mine = "fs" + to_string(slot.reg);
            if (node->right->kind == NodeKind::Binary) {
                gen_float_math(node->right, is_double, mine);
            } else {
                gen_float_value(node->right, is_double);
                print_line("fmv.s " + mine + ", fa0", "gen_assign_float: keep it in " + target->text);
            }
            return;
        }
        if (slot.level != 0) {
            gen_float_value(node->right, is_double);
            print_line(float_store(is_double) + " fa0, " + to_string(slot.offset) + "(sp)", "gen_assign_float: store it in " + target->text);
            return;
        }
    }

    //everything else is stored through its address
    if (target->kind == NodeKind::Follow) {
        //p^ is at the address p holds
        gen_value(target->left);
    } else {
        gen_address(target);
    }
    int spare = take_bytes(4);
    print_line("sw   a0, " + to_string(spare) + "(sp)", "gen_assign_float: keep the address");
    gen_float_value(node->right, is_double);
    print_line("lw   t0, " + to_string(spare) + "(sp)", "gen_assign_float: the address back into t0");
    print_line(float_store(is_double) + " fa0, 0(t0)", "gen_assign_float: store it at the address");
}

// AI gen big numbers
// an instruction only has room for a number from -2048 to 2047
// a function with a lot of variables has offsets bigger than that
// so the number goes into t6 first and the instruction uses t6
// gives back true if it wrote the lines and false if the number fits
bool print_far(string code, string comment) {
    //addi a0, sp, 4000 becomes li t6, 4000 and add a0, sp, t6
    if (code.rfind("addi", 0) == 0) {
        size_t last_comma = code.rfind(", ");
        size_t first_comma = code.find(", ");
        if (last_comma == string::npos || first_comma == last_comma) {
            return false;
        }
        string number = code.substr(last_comma + 2);
        if (number.find_first_not_of("-0123456789") != string::npos || number.size() > 10) {
            return false;
        }
        long amount = stol(number);
        if (amount >= -2048 && amount <= 2047) {
            return false;
        }
        //addi then spaces then the register the answer goes in
        string to = code.substr(4, first_comma - 4);
        to = to.substr(to.find_first_not_of(' '));
        string from = code.substr(first_comma + 2, last_comma - first_comma - 2);
        print_line("li   t6, " + number, "print_far: " + number + " is too big to sit inside one instruction");
        print_line("add  " + to + ", " + from + ", t6", comment);
        return true;
    }

    //sw a0, 4000(sp) becomes li t6, 4000 and add t6, sp, t6 and sw a0, 0(t6)
    size_t open = code.rfind('(');
    size_t close = code.rfind(')');
    size_t comma = code.rfind(", ");
    if (open == string::npos || close != code.size() - 1 || comma == string::npos || comma > open) {
        return false;
    }
    string number = code.substr(comma + 2, open - comma - 2);
    if (number.size() == 0 || number.size() > 10 || number.find_first_not_of("-0123456789") != string::npos) {
        return false;
    }
    long amount = stol(number);
    if (amount >= -2048 && amount <= 2047) {
        return false;
    }
    string base = code.substr(open + 1, close - open - 1);
    string front = code.substr(0, comma + 2);
    print_line("li   t6, " + number, "print_far: " + number + " is too big to sit inside one instruction");
    print_line("add  t6, " + base + ", t6", "print_far: the address it means");
    print_line(front + "0(t6)", comment);
    return true;
}

// AI gen inputs past the registers
// works out where each written input of a function travels
// first_reg is the first a register thats free for them
// stack_bytes comes back as how many bytes had no register left
vector<InputPlace> place_inputs(Node* function, int first_reg, int& stack_bytes) {
    vector<InputPlace> places;
    int reg = first_reg;
    int float_reg = 0;
    int stack = 0;
    Node* inputs = function->right;
    for (size_t i = 0; i < inputs->children.size(); i = i + 1) {
        Node* type = inputs->children[i]->left;
        InputPlace place;
        place.kind = 0;
        place.reg = -1;
        place.stack = 0;
        //how many bytes it takes when it has to go on the stack
        int bytes = 4;

        if (is_struct_type(type) == true) {
            //a struct travels as its address
            place.kind = 4;
            if (reg <= 7) {
                place.reg = reg;
                reg = reg + 1;
            }
        } else if (is_float_type(type) == true) {
            place.kind = 2;
            if (is_double_type(type) == true) {
                place.kind = 3;
                bytes = 8;
            }
            if (float_reg <= 7) {
                place.reg = float_reg;
                float_reg = float_reg + 1;
            }
        } else if (size_of(type) == 8) {
            //a long takes a pair that starts on an even register
            place.kind = 1;
            bytes = 8;
            if (reg % 2 != 0) {
                reg = reg + 1;
            }
            if (reg + 1 <= 7) {
                place.reg = reg;
                reg = reg + 2;
            } else {
                //once one doesnt fit the ones after it dont use registers either
                reg = 8;
            }
        } else {
            if (reg <= 7) {
                place.reg = reg;
                reg = reg + 1;
            }
        }

        //no register was left
        if (place.reg == -1) {
            //8 bytes start on a multiple of 8
            while (stack % bytes != 0) {
                stack = stack + 4;
            }
            place.stack = stack;
            stack = stack + bytes;
        }
        places.push_back(place);
    }
    //keep the room a multiple of 8
    while (stack % 8 != 0) {
        stack = stack + 4;
    }
    stack_bytes = stack;
    return places;
}

// AI gen inputs past the registers
// gives back the Function node a call runs or nullptr if its not known
// first_reg comes back as the first a register thats free for the written inputs
Node* called_function(Node* call, int& first_reg) {
    Node* called = call->left;
    Node* function = nullptr;
    first_reg = 0;

    //hero.heal(5) calls a function of a class and the object takes a register
    if (called->kind == NodeKind::Field && called->left->type != nullptr) {
        Node* object_type = called->left->type;
        if (object_type->text == "^") {
            object_type = object_type->left;
        }
        Node* found = find_struct(object_type->text);
        if (found != nullptr && found->kind == NodeKind::Class) {
            function = find_method(found, called->text);
            first_reg = first_reg + 1;
        }
    }
    if (function == nullptr) {
        if (called->kind == NodeKind::Field && called->left->kind == NodeKind::Name) {
            //print.print is a function in another file
            function = find_unit_function(called->left->text, called->text);
        } else {
            function = find_function(called->text);
        }
    }
    //a struct answer takes a register for its address
    if (function != nullptr && is_struct_type(function->left) == true) {
        first_reg = first_reg + 1;
    }
    return function;
}

// AI gen inputs past the registers
// gives back the most bytes any call under a node has to put on the stack
int count_out_bytes(Node* node) {
    if (node == nullptr) {
        return 0;
    }
    int most = 0;
    if (node->kind == NodeKind::Call) {
        int first_reg = 0;
        Node* function = called_function(node, first_reg);
        if (function != nullptr && function->right != nullptr) {
            place_inputs(function, first_reg, most);
        }
    }
    //look under it on every side
    int under = count_out_bytes(node->left);
    if (under > most) {
        most = under;
    }
    under = count_out_bytes(node->right);
    if (under > most) {
        most = under;
    }
    for (size_t i = 0; i < node->children.size(); i = i + 1) {
        under = count_out_bytes(node->children[i]);
        if (under > most) {
            most = under;
        }
    }
    return most;
}

// AI gen
// gives back the number of an enum choice like State::Jump
// the same counting gen_choice does but for a global where no instruction is written
int choice_number(Node* node) {
    Node* enum_node = find_enum(node->left->text);
    if (enum_node == nullptr) {
        return 0;
    }
    int count = 0;
    for (size_t i = 0; i < enum_node->children.size(); i = i + 1) {
        Node* child = enum_node->children[i];
        if (child->kind != NodeKind::Name) {
            continue;
        }
        if (child->text == node->text) {
            return count;
        }
        count = count + 1;
    }
    return 0;
}
