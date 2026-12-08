#include <iostream>

using namespace std;

extern int yyparse();

int main() {
    cout << "=========================================================" << endl;
    cout << "   Casio fx-991ES Style Scientific Calculator (LL(1))    " << endl;
    cout << "=========================================================" << endl;
    cout << "Angle Mode : DEG (default) | Type 'rad' or 'deg' to switch" << endl;
    cout << "Trig       : sin, cos, tan, asin, acos, atan, sinh, cosh, tanh" << endl;
    cout << "Calculus   : diff(expr, x)  e.g. diff(x^2 + 3*x, 2)" << endl;
    cout << "             int(expr, a, b) e.g. int(x^2, 0, 3)" << endl;
    cout << "Math       : sqrt, cbrt, log, ln, abs, nCr(n,r), nPr(n,r), 5!" << endl;
    cout << "Base Input : 25 (Dec), 0x1A (Hex), 0b1010 (Bin), 0o77 (Oct)" << endl;
    cout << "Base Conv  : dec(0xFF), bin(25), hex(0b1111), oct(64)" << endl;
    cout << "---------------------------------------------------------" << endl;

    yyparse();
    return 0;
}
