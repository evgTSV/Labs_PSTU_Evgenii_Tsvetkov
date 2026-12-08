#include <iostream>
#include <vector>

// Task: find the maximum and the minimum of an array, the positions of
// their first and last occurrences and how many times each one occurs.
struct Extreme {
    int value;
    int first;
    int last;
    int count;
};

void update(Extreme& e, int x, int i, bool better) {
    if (better) {
        e.value = x;
        e.first = i;
        e.last = i;
        e.count = 1;
    } else if (x == e.value) {
        e.last = i;
        ++e.count;
    }
}

void report(const char* label, const Extreme& e) {
    std::cout << label << " = " << e.value << ", first index "
              << e.first << ", last index " << e.last
              << ", occurs " << e.count << " time(s)\n";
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
    Extreme hi{a[0], 0, 0, 1};
    Extreme lo{a[0], 0, 0, 1};
    for (int i = 1; i < n; ++i) {
        update(hi, a[i], i, a[i] > hi.value);
        update(lo, a[i], i, a[i] < lo.value);
    }
    report("Max", hi);
    report("Min", lo);
    return 0;
}
