#include <iostream>
#include <new>

// Task: write a function that changes the length of a dynamic array.
// The old values are kept, new cells get the value given by the caller.
// The array is enlarged and then reduced.
bool resize(int*& a, int& n, int newSize, int filler) {
    int* b = new (std::nothrow) int[newSize];
    if (b == nullptr) return false;
    for (int i = 0; i < newSize; ++i) {
        if (i < n) b[i] = a[i];
        else b[i] = filler;
    }
    delete[] a;
    a = b;
    n = newSize;
    return true;
}

void print(const char* label, const int* a, int n) {
    std::cout << label << " (" << n << "):";
    for (int i = 0; i < n; ++i) std::cout << ' ' << a[i];
    std::cout << '\n';
}

int main() {
    int n = 6;
    int* a = new int[n]{4, -2, 17, 0, 9, 31};
    print("Initial", a, n);
    int bigger, smaller;
    std::cout << "New bigger size: " << std::endl;
    if (!(std::cin >> bigger) || bigger < n
        || !resize(a, n, bigger, -1)) {
        std::cerr << "Cannot enlarge the array.\n";
        delete[] a;
        return 1;
    }
    print("Enlarged", a, n);
    std::cout << "New smaller size: " << std::endl;
    if (!(std::cin >> smaller) || smaller < 1 || smaller > n
        || !resize(a, n, smaller, -1)) {
        std::cerr << "Cannot reduce the array.\n";
        delete[] a;
        return 1;
    }
    print("Reduced", a, n);
    delete[] a;
    return 0;
}
