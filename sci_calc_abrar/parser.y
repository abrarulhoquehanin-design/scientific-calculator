%{
#include <iostream>
#include <cmath>
#include <bitset>
#include <iomanip>
#include <string>
#include <vector>

using namespace std;

extern int yylex();
void yyerror(const char* s);

const double PI = 3.14159265358979323846;
bool is_degree = true; // Default DEG mode like Casio 991ES

enum OutputMode { OUT_DEC, OUT_HEX, OUT_OCT, OUT_BIN };
OutputMode current_mode = OUT_DEC;

// AST Node for LL(1) Expression Evaluation & Calculus
enum NodeType {
    N_NUM, N_VAR_X,
    N_ADD, N_SUB, N_MUL, N_DIV, N_MOD, N_POW, N_NEG, N_FACT,
    N_SIN, N_COS, N_TAN, N_ASIN, N_ACOS, N_ATAN,
    N_SINH, N_COSH, N_TANH,
    N_SQRT, N_CBRT, N_ABS, N_LOG, N_LN,
    N_NPR, N_NCR,
    N_DIFF, N_INTEG
};

struct Node {
    NodeType type;
    double val;
    Node* left;
    Node* right;
    Node* third;
    Node(NodeType t, double v = 0, Node* l = nullptr, Node* r = nullptr, Node* th = nullptr)
        : type(t), val(v), left(l), right(r), third(th) {}
};

double to_rad(double angle) {
    return is_degree ? (angle * PI / 180.0) : angle;
}

double from_rad(double rad) {
    return is_degree ? (rad * 180.0 / PI) : rad;
}

double factorial_calc(double n) {
    if (n < 0 || floor(n) != n) {
        yyerror("Factorial requires a non-negative integer");
        return 0;
    }
    double res = 1;
    for (int i = 2; i <= (int)n; ++i) res *= i;
    return res;
}

double eval(Node* n, double x_val = 0.0) {
    if (!n) return 0.0;
    switch (n->type) {
        case N_NUM:   return n->val;
        case N_VAR_X: return x_val;
        case N_ADD:   return eval(n->left, x_val) + eval(n->right, x_val);
        case N_SUB:   return eval(n->left, x_val) - eval(n->right, x_val);
        case N_MUL:   return eval(n->left, x_val) * eval(n->right, x_val);
        case N_DIV: {
            double d = eval(n->right, x_val);
            if (d == 0) { yyerror("Division by zero"); return 0; }
            return eval(n->left, x_val) / d;
        }
        case N_MOD:   return fmod(eval(n->left, x_val), eval(n->right, x_val));
        case N_POW:   return pow(eval(n->left, x_val), eval(n->right, x_val));
        case N_NEG:   return -eval(n->left, x_val);
        case N_FACT:  return factorial_calc(eval(n->left, x_val));

        case N_SIN: {
            double v = eval(n->left, x_val);
            if (is_degree && fmod(v, 180.0) == 0.0) return 0.0;
            return sin(to_rad(v));
        }
        case N_COS: {
            double v = eval(n->left, x_val);
            if (is_degree && fmod(fabs(v), 180.0) == 90.0) return 0.0;
            return cos(to_rad(v));
        }
        case N_TAN: {
            double v = eval(n->left, x_val);
            if (is_degree && fmod(fabs(v), 180.0) == 90.0) {
                yyerror("Math ERROR (tan undefined at 90 deg)");
                return NAN;
            }
            if (is_degree && fmod(v, 180.0) == 0.0) return 0.0;
            return tan(to_rad(v));
        }
        case N_ASIN:  return from_rad(asin(eval(n->left, x_val)));
        case N_ACOS:  return from_rad(acos(eval(n->left, x_val)));
        case N_ATAN:  return from_rad(atan(eval(n->left, x_val)));

        case N_SINH:  return sinh(eval(n->left, x_val));
        case N_COSH:  return cosh(eval(n->left, x_val));
        case N_TANH:  return tanh(eval(n->left, x_val));

        case N_SQRT:  return sqrt(eval(n->left, x_val));
        case N_CBRT:  return cbrt(eval(n->left, x_val));
        case N_ABS:   return fabs(eval(n->left, x_val));
        case N_LOG:   return log10(eval(n->left, x_val));
        case N_LN:    return log(eval(n->left, x_val));

        case N_NPR: {
            double nn = eval(n->left, x_val), rr = eval(n->right, x_val);
            return factorial_calc(nn) / factorial_calc(nn - rr);
        }
        case N_NCR: {
            double nn = eval(n->left, x_val), rr = eval(n->right, x_val);
            return factorial_calc(nn) / (factorial_calc(rr) * factorial_calc(nn - rr));
        }
        case N_DIFF: {
            // Central Difference Formula: (f(x+h) - f(x-h)) / (2h)
            double pt = eval(n->right, x_val);
            double h = 1e-6;
            double deriv = (eval(n->left, pt + h) - eval(n->left, pt - h)) / (2.0 * h);
            return (fabs(deriv) < 1e-10) ? 0.0 : deriv;
        }
        case N_INTEG: {
            // Composite Simpson's 1/3 Rule
            double a = eval(n->right, x_val);
            double b = eval(n->third, x_val);
            int steps = 1000;
            double h = (b - a) / steps;
            double sum = eval(n->left, a) + eval(n->left, b);
            for (int i = 1; i < steps; i++) {
                double x = a + i * h;
                sum += (i % 2 == 0 ? 2.0 : 4.0) * eval(n->left, x);
            }
            double res = sum * h / 3.0;
            return (fabs(res) < 1e-10) ? 0.0 : res;
        }
    }
    return 0.0;
}

string to_binary_str(long long val) {
    if (val == 0) return "0b0";
    unsigned long long uval = static_cast<unsigned long long>(val);
    string b = bitset<64>(uval).to_string();
    b.erase(0, b.find_first_not_of('0'));
    return "0b" + b;
}

void print_in_mode(double val, OutputMode mode) {
    if (isnan(val)) return;
    if (fabs(val) < 1e-12) val = 0.0;
    long long int_val = llround(val);
    switch (mode) {
        case OUT_DEC:
            cout << "= " << setprecision(10) << val << endl;
            break;
        case OUT_HEX:
            cout << "= 0x" << hex << uppercase << int_val << dec << endl;
            break;
        case OUT_OCT:
            cout << "= 0o" << oct << int_val << dec << endl;
            break;
        case OUT_BIN:
            cout << "= " << to_binary_str(int_val) << endl;
            break;
    }
}
%}

%union {
    double dval;
    struct Node* node;
}

%token <dval> NUMBER
%token VAR_X
%token PLUS MINUS MUL DIV MOD CARET BANG LPAREN RPAREN COMMA EOL
%token SIN COS TAN ASIN ACOS ATAN SINH COSH TANH
%token SQRT CBRT ABS LOG LN POW FACT NPR NCR
%token DIFF INTEG
%token CMD_DEC CMD_BIN CMD_HEX CMD_OCT
%token MODE_DEG MODE_RAD

%type <node> Expr ExprPrime Term TermPrime Power PowerPrime Unary Factor

%%

Input:
    /* empty */
    | Line Input
    ;

Line:
    EOL
    | Expr EOL                      { print_in_mode(eval($1), current_mode); }
    | CMD_DEC LPAREN Expr RPAREN EOL { print_in_mode(eval($3), OUT_DEC); }
    | CMD_BIN LPAREN Expr RPAREN EOL { print_in_mode(eval($3), OUT_BIN); }
    | CMD_HEX LPAREN Expr RPAREN EOL { print_in_mode(eval($3), OUT_HEX); }
    | CMD_OCT LPAREN Expr RPAREN EOL { print_in_mode(eval($3), OUT_OCT); }
    | CMD_DEC EOL                   { current_mode = OUT_DEC; cout << "[Mode: DEC]" << endl; }
    | CMD_BIN EOL                   { current_mode = OUT_BIN; cout << "[Mode: BIN]" << endl; }
    | CMD_HEX EOL                   { current_mode = OUT_HEX; cout << "[Mode: HEX]" << endl; }
    | CMD_OCT EOL                   { current_mode = OUT_OCT; cout << "[Mode: OCT]" << endl; }
    | MODE_DEG EOL                  { is_degree = true;  cout << "[Angle: DEG]" << endl; }
    | MODE_RAD EOL                  { is_degree = false; cout << "[Angle: RAD]" << endl; }
    | error EOL                     { yyerrok; }
    ;

/* LL(1) Addition & Subtraction */
Expr:
    Term ExprPrime                  { $$ = $2; }
    ;

ExprPrime:
    PLUS Term                       { $<node>$ = new Node(N_ADD, 0, $<node>0, $2); } ExprPrime { $$ = $4; }
    | MINUS Term                    { $<node>$ = new Node(N_SUB, 0, $<node>0, $2); } ExprPrime { $$ = $4; }
    | /* epsilon */                 { $$ = $<node>0; }
    ;

/* LL(1) Multiplication, Division & Modulo */
Term:
    Power TermPrime                 { $$ = $2; }
    ;

TermPrime:
    MUL Power                       { $<node>$ = new Node(N_MUL, 0, $<node>0, $2); } TermPrime { $$ = $4; }
    | DIV Power                     { $<node>$ = new Node(N_DIV, 0, $<node>0, $2); } TermPrime { $$ = $4; }
    | MOD Power                     { $<node>$ = new Node(N_MOD, 0, $<node>0, $2); } TermPrime { $$ = $4; }
    | /* epsilon */                 { $$ = $<node>0; }
    ;

/* Right-Associative Exponentiation */
Power:
    Unary PowerPrime                { $$ = $2 ? new Node(N_POW, 0, $1, $2) : $1; }
    ;

PowerPrime:
    CARET Power                     { $$ = $2; }
    | /* epsilon */                 { $$ = nullptr; }
    ;

Unary:
    MINUS Unary                     { $$ = new Node(N_NEG, 0, $2); }
    | Factor                        { $$ = $1; }
    ;

Factor:
    NUMBER                          { $$ = new Node(N_NUM, $1); }
    | VAR_X                         { $$ = new Node(N_VAR_X); }
    | LPAREN Expr RPAREN            { $$ = $2; }
    | Factor BANG                   { $$ = new Node(N_FACT, 0, $1); }
    | SIN LPAREN Expr RPAREN        { $$ = new Node(N_SIN, 0, $3); }
    | COS LPAREN Expr RPAREN        { $$ = new Node(N_COS, 0, $3); }
    | TAN LPAREN Expr RPAREN        { $$ = new Node(N_TAN, 0, $3); }
    | ASIN LPAREN Expr RPAREN       { $$ = new Node(N_ASIN, 0, $3); }
    | ACOS LPAREN Expr RPAREN       { $$ = new Node(N_ACOS, 0, $3); }
    | ATAN LPAREN Expr RPAREN       { $$ = new Node(N_ATAN, 0, $3); }
    | SINH LPAREN Expr RPAREN       { $$ = new Node(N_SINH, 0, $3); }
    | COSH LPAREN Expr RPAREN       { $$ = new Node(N_COSH, 0, $3); }
    | TANH LPAREN Expr RPAREN       { $$ = new Node(N_TANH, 0, $3); }
    | SQRT LPAREN Expr RPAREN       { $$ = new Node(N_SQRT, 0, $3); }
    | CBRT LPAREN Expr RPAREN       { $$ = new Node(N_CBRT, 0, $3); }
    | ABS LPAREN Expr RPAREN        { $$ = new Node(N_ABS, 0, $3); }
    | LOG LPAREN Expr RPAREN        { $$ = new Node(N_LOG, 0, $3); }
    | LN LPAREN Expr RPAREN         { $$ = new Node(N_LN, 0, $3); }
    | FACT LPAREN Expr RPAREN       { $$ = new Node(N_FACT, 0, $3); }
    | POW LPAREN Expr COMMA Expr RPAREN     { $$ = new Node(N_POW, 0, $3, $5); }
    | NPR LPAREN Expr COMMA Expr RPAREN     { $$ = new Node(N_NPR, 0, $3, $5); }
    | NCR LPAREN Expr COMMA Expr RPAREN     { $$ = new Node(N_NCR, 0, $3, $5); }
    | DIFF LPAREN Expr COMMA Expr RPAREN    { $$ = new Node(N_DIFF, 0, $3, $5); }
    | INTEG LPAREN Expr COMMA Expr COMMA Expr RPAREN { $$ = new Node(N_INTEG, 0, $3, $5, $7); }
    ;

%%

void yyerror(const char* s) {
    cerr << "Error: " << s << endl;
}
