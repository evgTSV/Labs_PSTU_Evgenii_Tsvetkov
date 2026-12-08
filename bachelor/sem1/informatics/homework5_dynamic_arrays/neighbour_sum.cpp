#include <iostream>
#include <new>

// Task: in a dynamic array replace the first even element by the sum of
// its neighbours. An element at the edge has one neighbour, so it gets
// that neighbour's value (an array of one element gets 0).
int firstEven(const int* a, int n) {
    for (int i = 0; i < n; ++i) {
        if (a[i] % 2 == 0) return i;
    }
    return -1;
}

int neighbourSum(const int* a, int n, int i) {
    int sum = 0;
    if (i > 0) sum += a[i - 1];
    if (i < n - 1) sum += a[i + 1];
    return sum;
}

int main() {
    int n;
    std::cout << "Number of elements: " << std::endl;
    if (!(std::cin >> n) || n < 1) {
        std::cerr << "Expected a positive size.\n";
        return 1;
    }
    int* a = new (std::nothrow) int[n];
    if (a == nullptr) {
        std::cerr << "Not enough memory.\n";
        return 1;
    }
    std::cout << "Enter the elements:" << std::endl;
    for (int i = 0; i < n; ++i) std::cin >> a[i];
    int k = firstEven(a, n);
    if (k == -1) {
        std::cout << "There is no even element\n";
    } else {
        a[k] = neighbourSum(a, n, k);
        std::cout << "a[" << k << "] replaced:";
        for (int i = 0; i < n; ++i) std::cout << ' ' << a[i];
        std::cout << '\n';
    }
    delete[] a;
    return 0;
}
