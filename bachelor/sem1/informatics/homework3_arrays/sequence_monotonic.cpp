#include <iostream>

// Task: a sequence of integers ends with 0 (the 0 is not a member).
// Check whether it is strictly increasing. The program also prints the
// length of the sequence and the number of the first member that breaks
// the order.
int main() {
    std::cout << "Enter integers, 0 ends the input:" << std::endl;
    int prev;
    if (!(std::cin >> prev) || prev == 0) {
        std::cout << "The sequence is empty\n";
        return 0;
    }
    int length = 1;
    int breakAt = 0;
    int x;
    while (std::cin >> x && x != 0) {
        ++length;
        if (breakAt == 0 && x <= prev) breakAt = length;
        prev = x;
    }
    std::cout << "Length: " << length << '\n';
    if (breakAt == 0) {
        std::cout << "The sequence is strictly increasing\n";
    } else {
        std::cout << "The sequence is not increasing, member #"
                  << breakAt << " is not greater than the previous\n";
    }
    return 0;
}
