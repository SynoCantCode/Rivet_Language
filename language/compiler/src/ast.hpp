//Abstract Syntax Tree

#pragma once
#include <string>
#include <vector>
using namespace std;

//what kind of node it is

enum class NodeKind {
    Number,
    Name,
    Binary,
    Unary,
    Error,
    Assign,
    Blank,
    Program,
    Declare,
    Type,
    Modifier,
    Size,
    If,
    Branch,
    While,
    For,
    Parts,
    Function,
    Inputs,
    Return,
    Break,
    Continue,
    Call,
    Field,
    Index,
    Follow,
    Bool,
    String,
    Character,
    List,
    Struct,
    Enum,
    Class,
    Access,
    This,
    Undefined,
    Cast,
    Choice,
    Include,
    Load,
    Store,
};

//one node of the tree
struct Node {
    NodeKind kind;
    string text;
    int line;
    Node* left = nullptr;
    Node* right = nullptr;
    vector<Node*> children;
    //the type of this value like int or unsigned char
    //the checker fills it in and the code generator reads it
    //stays nullptr on nodes that arent values
    Node* type = nullptr;
};

//promises, the bodies are in ast.cpp
Node* make_node(NodeKind kind, string text, int line);
Node* make_binary_node(string op, Node* left_side, Node* right_side, int line);
Node* make_unary_node(string op, Node* side, int line);
string node_kind_name(NodeKind kind);
bool is_extern(Node* function);
void print_tree(Node* node, int depth, string label);