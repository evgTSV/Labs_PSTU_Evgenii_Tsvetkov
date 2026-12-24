#include <cmath>
#include <cstdarg>
#include <iomanip>
#include <initializer_list>
#include <iostream>
#include <limits>
#include <string>

// Variant 25.
// 1) default parameters: print surname, course and group;
// 2) variable number of parameters: maximum of the elements
//    on even places;
// 3) overloaded functions and 4) function template: remove
//    the element with a given key from a dynamic array
//    (char, int, double);
// 5) iteration method for x - 2 + sin(1/x) = 0 on [1; 2],
//    exact root 1.3077.
// Newton's and bisection methods are added for comparison.

struct Group {
    std::string name;
    int year;
    int number;
};

void printStudent(const std::string& surname = "Tsvetkov",
                  int course = 1,
                  const Group& group = {"ASU", 26, 1}) {
    std::cout << "Surname: " << surname << ", course: " << course
              << ", group: " << group.name << '-' << group.year << '-'
              << group.number << "b\n";
}

// count - number of the following int arguments;
// places are numbered from 1.
int maxOnEvenPlaces(int count, ...) {
    va_list args;
    va_start(args, count);
    int result = std::numeric_limits<int>::min();
    for (int place = 1; place <= count; ++place) {
        int value = va_arg(args, int);
        if (place % 2 == 0 && value > result) result = value;
    }
    va_end(args);
    return result;
}

int findKey(const char* a, int n, char key) {
    int pos = -1;
    for (int i = 0; i < n && pos < 0; ++i)
        if (a[i] == key) pos = i;
    return pos;
}

int findKey(const int* a, int n, int key) {
    int pos = -1;
    for (int i = 0; i < n && pos < 0; ++i)
        if (a[i] == key) pos = i;
    return pos;
}

int findKey(const double* a, int n, double key) {
    int pos = -1;
    for (int i = 0; i < n && pos < 0; ++i)
        if (std::fabs(a[i] - key) < 1e-9) pos = i;
    return pos;
}

// Removes the first element equal to key; returns the new size.
int removeKey(char*& a, int n, char key) {
    int pos = findKey(a, n, key);
    if (pos >= 0) {
        char* b = new char[n - 1];
        for (int i = 0; i < pos; ++i) b[i] = a[i];
        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];
        delete[] a;
        a = b;
    }
    return pos >= 0 ? n - 1 : n;
}

int removeKey(int*& a, int n, int key) {
    int pos = findKey(a, n, key);
    if (pos >= 0) {
        int* b = new int[n - 1];
        for (int i = 0; i < pos; ++i) b[i] = a[i];
        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];
        delete[] a;
        a = b;
    }
    return pos >= 0 ? n - 1 : n;
}

int removeKey(double*& a, int n, double key) {
    int pos = findKey(a, n, key);
    if (pos >= 0) {
        double* b = new double[n - 1];
        for (int i = 0; i < pos; ++i) b[i] = a[i];
        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];
        delete[] a;
        a = b;
    }
    return pos >= 0 ? n - 1 : n;
}

template <typename T>
int findKeyT(const T* a, int n, T key) {
    int pos = -1;
    for (int i = 0; i < n && pos < 0; ++i)
        if (a[i] == key) pos = i;
    return pos;
}

template <typename T>
int removeKeyT(T*& a, int n, T key) {
    int pos = findKeyT(a, n, key);
    if (pos >= 0) {
        T* b = new T[n - 1];
        for (int i = 0; i < pos; ++i) b[i] = a[i];
        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];
        delete[] a;
        a = b;
    }
    return pos >= 0 ? n - 1 : n;
}

template int findKeyT<char>(const char*, int, char);
template int findKeyT<int>(const int*, int, int);
template int findKeyT<double>(const double*, int, double);
template int removeKeyT<char>(char*&, int, char);
template int removeKeyT<int>(int*&, int, int);
template int removeKeyT<double>(double*&, int, double);

template <typename T>
void printArray(const T* a, int n) {
    std::cout << '[';
    for (int i = 0; i < n; ++i) std::cout << (i ? " " : "") << a[i];
    std::cout << "]\n";
}

template <typename T>
T* makeArray(std::initializer_list<T> values) {
    T* a = new T[values.size()];
    int i = 0;
    for (T v : values) a[i++] = v;
    return a;
}

// ------------------------------------------------------ equation
using Func = double (*)(double);

double F(double x) { return x - 2 + std::sin(1 / x); }
double dF(double x) { return 1 - std::cos(1 / x) / (x * x); }
double phi(double x) { return 2 - std::sin(1 / x); }

void printStep(int n, double x) {
    std::cout << std::setw(4) << n << std::setw(12) << x << '\n';
}

double iterations(Func f, double x0, double eps, int& steps) {
    double prev = x0, x = f(x0);
    steps = 1;
    printStep(steps, x);
    while (std::fabs(x - prev) >= eps) {
        prev = x;
        x = f(prev);
        ++steps;
        printStep(steps, x);
    }
    return x;
}

double newton(Func f, Func df, double x0, double eps, int& steps) {
    double prev = x0, x = x0 - f(x0) / df(x0);
    steps = 1;
    printStep(steps, x);
    while (std::fabs(x - prev) >= eps) {
        prev = x;
        x = prev - f(prev) / df(prev);
        ++steps;
        printStep(steps, x);
    }
    return x;
}

double bisection(Func f, double a, double b, double eps, int& steps) {
    steps = 0;
    while (b - a >= eps) {
        double c = (a + b) / 2;
        ++steps;
        printStep(steps, c);
        if (f(a) * f(c) <= 0) b = c;
        else a = c;
    }
    return (a + b) / 2;
}

void report(const std::string& method, double root, int steps) {
    const double exact = 1.3077;
    std::cout << method << ": x = " << root << ", steps = " << steps
              << "\n    F(x) = " << std::scientific << F(root)
              << ", |x - 1.3077| = " << std::fabs(root - exact)
              << std::fixed << "\n\n";
}

void demoDefaults() {
    std::cout << "1. Default parameters\n";
    printStudent("Ivanov", 2, {"IVT", 25, 2});
    printStudent();
    printStudent("Petrov");
    printStudent("Sidorova", 3);
}

void demoVariadic() {
    std::cout << "\n2. Variable number of parameters\n";
    std::cout << "max(5, 1, 9, 3, 7) on even places = "
              << maxOnEvenPlaces(5, 5, 1, 9, 3, 7) << '\n';
    std::cout << "max(4, -8, 6, -2) on even places = "
              << maxOnEvenPlaces(4, 4, -8, 6, -2) << '\n';
    std::cout << "max(10, 20) on even places = "
              << maxOnEvenPlaces(2, 10, 20) << '\n';
    std::cout << "max(1, 15, 2, 4, 3, 11, 8) on even places = "
              << maxOnEvenPlaces(7, 1, 15, 2, 4, 3, 11, 8) << '\n';
}

void demoRemove() {
    std::cout << "\n3. Overloaded functions: remove by key\n";
    char* c = makeArray({'k', 'e', 'y', 'b', 'o', 'a', 'r', 'd'});
    int nc = removeKey(c, 8, 'b');
    printArray(c, nc);
    int* i = makeArray({4, -2, 7, 0, 7, 3});
    int ni = removeKey(i, 6, 7);
    printArray(i, ni);
    double* d = makeArray({1.5, 2.25, -0.5, 3.75});
    int nd = removeKey(d, 4, 2.25);
    printArray(d, nd);
    nd = removeKey(d, nd, 9.0);
    printArray(d, nd);

    std::cout << "\n4. Function template: remove by key\n";
    nc = removeKeyT(c, nc, 'y');
    printArray(c, nc);
    ni = removeKeyT(i, ni, 4);
    printArray(i, ni);
    nd = removeKeyT(d, nd, -0.5);
    printArray(d, nd);
    delete[] c;
    delete[] i;
    delete[] d;
}

void demoEquation() {
    std::cout << "\n5. x - 2 + sin(1/x) = 0 on [1; 2], eps = 1e-4\n";
    std::cout << std::fixed << std::setprecision(6);
    const double a = 1, b = 2, eps = 1e-4;
    int steps = 0;
    std::cout << "Iteration method, x = 2 - sin(1/x), x0 = 1.5\n";
    double x = iterations(phi, (a + b) / 2, eps, steps);
    report("Iterations", x, steps);
    std::cout << "Newton's method, x0 = 2\n";
    x = newton(F, dF, b, eps, steps);
    report("Newton", x, steps);
    std::cout << "Bisection method\n";
    x = bisection(F, a, b, eps, steps);
    report("Bisection", x, steps);
}

int main() {
    demoDefaults();
    demoVariadic();
    demoRemove();
    demoEquation();
    return 0;
}
