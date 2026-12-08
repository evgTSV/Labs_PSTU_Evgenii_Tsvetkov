#include <iostream>
#include <vector>

// Task: decide whether an array is sorted. Unlike a plain yes/no check,
// the program detects the direction of the order and reports the first
// position where the order is broken.
int firstBreak(const std::vector<int>& a, bool ascending) {
    for (int i = 0; i + 1 < static_cast<int>(a.size()); ++i) {
        bool broken = ascending ? a[i] > a[i + 1] : a[i] < a[i + 1];
        if (broken) return i;
    }
    return -1;
}

void printVerdict(const std::vector<int>& a, int up, int down) {
    if (up == -1 && down == -1) {
        std::cout << "All elements are equal\n";
        return;
    }
    if (up == -1) {
        std::cout << "The array is sorted in ascending order\n";
        return;
    }
    if (down == -1) {
        std::cout << "The array is sorted in descending order\n";
        return;
    }
    std::cout << "The array is not sorted: a[" << up << "] = " << a[up]
              << " > a[" << up + 1 << "] = " << a[up + 1] << '\n';
}

int main() {
    int n;
    std::cout << "Number of elements: " << std::endl;
    if (!(std::cin >> n) || n < 1) {
        std::cerr << "Expected a positive size.\n";
        return 1;
    }
    std::vector<int> a(n);
    std::cout << "Enter the elements:" << std::endl;
    for (int& x : a) {
        if (!(std::cin >> x)) {
            std::cerr << "Expected an integer.\n";
            return 1;
        }
    }
    printVerdict(a, firstBreak(a, true), firstBreak(a, false));
    return 0;
}
