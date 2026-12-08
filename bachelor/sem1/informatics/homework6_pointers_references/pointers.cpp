#include <iostream>

// Tracing exercises on references and pointers. Each scenario changes
// variables through aliases; after every step the program prints the
// state so the trace on paper can be checked.
void showAB(const char* step, int a, int b) {
    std::cout << "  " << step << ": a = " << a << ", b = " << b << '\n';
}

void showABC(const char* step, int a, int b, int c) {
    std::cout << "  " << step << ": a = " << a << ", b = " << b
              << ", c = " << c << '\n';
}

// 1. A reference is another name of the same variable.
void referenceAlias() {
    int a = 7, b = 30;
    int& r = a;
    showAB("start", a, b);
    r = b;
    showAB("r = b", a, b);
    r -= 5;
    showAB("r -= 5", a, b);
    b = r * 2;
    showAB("b = r * 2", a, b);
}

// 2. A copy taken through a pointer does not follow the original.
void pointerCopy() {
    int a = 15, b = 0;
    int* p = &a;
    b = *p;
    showAB("b = *p", a, b);
    *p *= 3;
    showAB("*p *= 3", a, b);
    ++b;
    showAB("++b", a, b);
}

// 3. Two pointers and a reference: redirecting a pointer does not move
//    the reference.
void redirectPointers() {
    int a = 6, b = 11;
    int* p = &a;
    int* q = p;
    int& r = *p;
    showAB("start", a, b);
    p = &b;
    *q += *p;
    showAB("p = &b; *q += *p", a, b);
    *p = r - 4;
    showAB("*p = r - 4", a, b);
    q = p;
    *q -= r;
    showAB("q = p; *q -= r", a, b);
}

// 4. Several references to one variable versus an independent copy.
void manyReferences() {
    int a = 3, b = 12;
    int& r = a;
    int& s = r;
    int c = a;  // an independent copy
    showABC("start", a, b, c);
    r = b;
    showABC("r = b", a, b, c);
    s *= 2;
    showABC("s *= 2", a, b, c);
    b = c + s;
    showABC("b = c + s", a, b, c);
}

// 5. A pointer that walks over three variables and a reference to one.
void walkingPointer() {
    int a = 1, b = 4, c = 9;
    int* p = &a;
    int& r = a;
    int copy = *p;
    showABC("start", a, b, c);
    *p = c;
    showABC("*p = c", a, b, c);
    p = &b;
    r += *p;
    showABC("p = &b; r += *p", a, b, c);
    p = &c;
    *p = r - copy;
    showABC("p = &c; *p = r - copy", a, b, c);
    r--;
    showABC("r--", a, b, c);
}

int main() {
    std::cout << "1. Reference alias\n";
    referenceAlias();
    std::cout << "2. Copy through a pointer\n";
    pointerCopy();
    std::cout << "3. Redirected pointers\n";
    redirectPointers();
    std::cout << "4. Many references\n";
    manyReferences();
    std::cout << "5. Walking pointer\n";
    walkingPointer();
    return 0;
}
