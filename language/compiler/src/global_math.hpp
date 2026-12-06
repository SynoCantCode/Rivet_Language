//works out a starting value while compiling

#pragma once
#include "ast.hpp"

// works out a whole number value like 2 + 3 or MAX * 2
// program is the tree of the file and before_line is the line the variable is declared on
// size is how many bytes the variable is and is_unsigned is true if it can never be negative
// gives back false if the value can't be worked out while compiling
bool work_out_int(Node* value, Node* program, int before_line, int size, bool is_unsigned, long long &result);

// the same for a decimal value like 1.5 + 2.0
// is_double is true for a double and false for a float
bool work_out_float(Node* value, Node* program, int before_line, bool is_double, double &result);
