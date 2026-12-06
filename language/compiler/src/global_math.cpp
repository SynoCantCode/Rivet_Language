//works out a starting value while compiling
//a variable outside every function is written into the program file with its value already in it
//nothing runs before main so the compiler has to do the math itself
//it can use numbers and math on numbers and variables declared on earlier lines

#include "global_math.hpp"

// these two live in codegen.cpp
unsigned long long number_from_text(string text);
int letter_number(string text);

// finds a variable declared outside every function on a line before before_line
// gives back nullptr if there is none
Node* find_earlier_global(Node* program, string name, int before_line) {
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* line = program->children[i];
        if (line->kind == NodeKind::Declare && line->text == name && line->line < before_line) {
            return line;
        }
    }
    return nullptr;
}

// works out the number of an enum choice like State::Walk
// the first choice is 0 and the next is 1 and so on
// gives back false if the enum or the choice is not in this file
bool work_out_choice(Node* choice, Node* program, long long &result) {
    if (choice->left == nullptr) {
        return false;
    }
    for (size_t i = 0; i < program->children.size(); i = i + 1) {
        Node* line = program->children[i];
        if (line->kind != NodeKind::Enum || line->text != choice->left->text) {
            continue;
        }
        long long count = 0;
        for (size_t c = 0; c < line->children.size(); c = c + 1) {
            Node* child = line->children[c];
            if (child->kind != NodeKind::Name) {
                continue;
            }
            if (child->text == choice->text) {
                result = count;
                return true;
            }
            count = count + 1;
        }
    }
    return false;
}

// cuts a number down to what the variable can hold
// the program does this too so the answer here matches what running it would give
long long wrap(long long number, int size, bool is_unsigned) {
    //8 bytes holds everything
    if (size == 8) {
        return number;
    }
    //keep the low 32 bits
    unsigned int low = (unsigned int) number;
    if (is_unsigned == true) {
        return (long long) low;
    }
    //for a signed number the top bit of those 32 is the sign
    return (long long) (int) low;
}

// works out the math of two whole numbers
// gives back false for dividing by 0 or a sign that can't be used here
bool work_out_int_math(string sign, long long left, long long right, bool is_unsigned, long long &result) {
    if (sign == "+") {
        result = left + right;
    } else if (sign == "-") {
        result = left - right;
    } else if (sign == "*") {
        result = left * right;
    } else if (sign == "/") {
        if (right == 0) {
            return false;
        }
        result = left / right;
    } else if (sign == "%") {
        if (right == 0) {
            return false;
        }
        result = left % right;
    } else if (sign == "AND") {
        result = left & right;
    } else if (sign == "OR") {
        result = left | right;
    } else if (sign == "XOR") {
        result = left ^ right;
    } else if (sign == "SHL") {
        //the CPU only looks at the low 5 bits of how far to move
        result = left << (right & 31);
    } else if (sign == "SHR") {
        if (is_unsigned == true) {
            //zeros come in at the top
            result = (long long) ((unsigned long long) left >> (right & 31));
        } else {
            //copies of the sign come in at the top
            result = left >> (right & 31);
        }
    } else {
        return false;
    }
    return true;
}

bool work_out_int(Node* value, Node* program, int before_line, int size, bool is_unsigned, long long &result) {
    if (value == nullptr) {
        return false;
    }

    //a number like 5 or 0x1F, a decimal number is not a whole number
    if (value->kind == NodeKind::Number) {
        if (value->text.find('.') != string::npos) {
            return false;
        }
        result = wrap((long long) number_from_text(value->text), size, is_unsigned);
        return true;
    }

    //true is 1 and false is 0
    if (value->kind == NodeKind::Bool) {
        result = 0;
        if (value->text == "true") {
            result = 1;
        }
        return true;
    }

    //a letter like 'q' is its number
    if (value->kind == NodeKind::Character) {
        result = letter_number(value->text);
        return true;
    }

    //an enum choice like State::Walk
    if (value->kind == NodeKind::Choice) {
        return work_out_choice(value, program, result);
    }

    //the name of a variable declared on an earlier line
    //its own starting value gets worked out the same way
    if (value->kind == NodeKind::Name) {
        Node* other = find_earlier_global(program, value->text, before_line);
        if (other == nullptr) {
            return false;
        }
        //an array is not one value
        if (other->children.size() > 0) {
            return false;
        }
        //no starting value means 0
        if (other->right == nullptr) {
            result = 0;
            return true;
        }
        long long other_value = 0;
        if (work_out_int(other->right, program, other->line, size, is_unsigned, other_value) == false) {
            return false;
        }
        result = wrap(other_value, size, is_unsigned);
        return true;
    }

    //one sign in front like -5 or NOT 5
    if (value->kind == NodeKind::Unary) {
        long long inside = 0;
        if (work_out_int(value->left, program, before_line, size, is_unsigned, inside) == false) {
            return false;
        }
        if (value->text == "-") {
            result = wrap(0 - inside, size, is_unsigned);
            return true;
        }
        if (value->text == "NOT") {
            result = wrap(~inside, size, is_unsigned);
            return true;
        }
        return false;
    }

    //math with two sides like 2 + 3
    if (value->kind == NodeKind::Binary) {
        long long left = 0;
        long long right = 0;
        if (work_out_int(value->left, program, before_line, size, is_unsigned, left) == false) {
            return false;
        }
        if (work_out_int(value->right, program, before_line, size, is_unsigned, right) == false) {
            return false;
        }
        long long answer = 0;
        if (work_out_int_math(value->text, left, right, is_unsigned, answer) == false) {
            return false;
        }
        result = wrap(answer, size, is_unsigned);
        return true;
    }

    //anything else needs the program to be running, like a function call
    return false;
}

// cuts a decimal number down to what a float can hold
// a double keeps everything
double round_to(double number, bool is_double) {
    if (is_double == true) {
        return number;
    }
    return (double) (float) number;
}

// turns the text of a decimal number like 1_000.5 into the number
double decimal_from_text(string text) {
    //take the _ out
    string digits;
    for (size_t i = 0; i < text.size(); i = i + 1) {
        if (text[i] != '_') {
            digits = digits + text[i];
        }
    }
    return stod(digits);
}

bool work_out_float(Node* value, Node* program, int before_line, bool is_double, double &result) {
    if (value == nullptr) {
        return false;
    }

    //a decimal number like 2.5, a whole number is not a decimal number
    if (value->kind == NodeKind::Number) {
        if (value->text.find('.') == string::npos) {
            return false;
        }
        result = round_to(decimal_from_text(value->text), is_double);
        return true;
    }

    //the name of a variable declared on an earlier line
    if (value->kind == NodeKind::Name) {
        Node* other = find_earlier_global(program, value->text, before_line);
        if (other == nullptr) {
            return false;
        }
        //an array is not one value
        if (other->children.size() > 0) {
            return false;
        }
        //no starting value means 0
        if (other->right == nullptr) {
            result = 0.0;
            return true;
        }
        double other_value = 0.0;
        if (work_out_float(other->right, program, other->line, is_double, other_value) == false) {
            return false;
        }
        result = round_to(other_value, is_double);
        return true;
    }

    //a minus in front like -2.5
    if (value->kind == NodeKind::Unary) {
        double inside = 0.0;
        if (value->text != "-") {
            return false;
        }
        if (work_out_float(value->left, program, before_line, is_double, inside) == false) {
            return false;
        }
        result = 0.0 - inside;
        return true;
    }

    //math with two sides like 1.5 + 2.0
    if (value->kind == NodeKind::Binary) {
        double left = 0.0;
        double right = 0.0;
        if (work_out_float(value->left, program, before_line, is_double, left) == false) {
            return false;
        }
        if (work_out_float(value->right, program, before_line, is_double, right) == false) {
            return false;
        }
        if (value->text == "+") {
            result = round_to(left + right, is_double);
        } else if (value->text == "-") {
            result = round_to(left - right, is_double);
        } else if (value->text == "*") {
            result = round_to(left * right, is_double);
        } else if (value->text == "/") {
            if (right == 0.0) {
                return false;
            }
            result = round_to(left / right, is_double);
        } else {
            return false;
        }
        return true;
    }

    return false;
}
