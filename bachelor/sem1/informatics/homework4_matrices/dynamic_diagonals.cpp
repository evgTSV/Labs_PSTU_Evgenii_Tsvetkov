#include <iomanip>
#include <iostream>

// Task: create a dynamic n x n matrix filled with 1, 2, ..., n*n and
// replace both diagonals with zeros. In addition the program prints the
// sum of the removed values (the centre of an odd matrix is counted once).
int** create(int n) {
    int** a = new int*[n];
    for (int i = 0; i < n; ++i) a[i] = new int[n];
    return a;
}

void fill(int** a, int n) {
    int value = 1;
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) a[i][j] = value++;
    }
}

long long clearDiagonals(int** a, int n) {
    long long removed = 0;
    for (int i = 0; i < n; ++i) {
        removed += a[i][i];
        a[i][i] = 0;
        removed += a[i][n - 1 - i];
        a[i][n - 1 - i] = 0;
    }
    return removed;
}

void print(int** a, int n) {
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) std::cout << std::setw(4) << a[i][j];
        std::cout << '\n';
    }
}

void destroy(int** a, int n) {
    for (int i = 0; i < n; ++i) delete[] a[i];
    delete[] a;
}

int main() {
    int n;
    std::cout << "Matrix size n: " << std::endl;
    if (!(std::cin >> n) || n < 1) {
        std::cerr << "Expected a positive size.\n";
        return 1;
    }
    int** a = create(n);
    fill(a, n);
    std::cout << "Before:\n";
    print(a, n);
    long long removed = clearDiagonals(a, n);
    std::cout << "After:\n";
    print(a, n);
    std::cout << "Sum of removed values: " << removed << '\n';
    destroy(a, n);
    return 0;
}
