#include <iostream>

// Task: compute Fibonacci numbers recursively (F1 = 0, F2 = 1,
// Fn = Fn-1 + Fn-2). The program prints the first n members and finds
// their sum with a second recursive function.
long long fib(int n) {
    if (n == 1) return 0;
    if (n == 2) return 1;
    return fib(n - 1) + fib(n - 2);
}

long long fibSum(int n) {
    if (n == 0) return 0;
    return fib(n) + fibSum(n - 1);
}

int main() {
    int n;
    std::cout << "How many members (1..40): " << std::endl;
    if (!(std::cin >> n) || n < 1 || n > 40) {
        std::cerr << "Expected an integer from 1 to 40.\n";
        return 1;
    }
    std::cout << "Members:";
    for (int i = 1; i <= n; ++i) std::cout << ' ' << fib(i);
    std::cout << '\n';
    std::cout << "F" << n << " = " << fib(n) << '\n';
    std::cout << "Sum of the first " << n << " members: " << fibSum(n)
              << '\n';
    return 0;
}
