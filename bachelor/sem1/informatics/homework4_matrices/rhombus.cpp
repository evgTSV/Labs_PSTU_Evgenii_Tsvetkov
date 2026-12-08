#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>

// Task: draw a rhombus inscribed into an n x n square (n is odd): the
// border of the rhombus is drawn with one symbol and its inside with
// another. The cell (i, j) belongs to the rhombus when its Manhattan
// distance to the centre is not greater than n / 2.
std::vector<std::string> rhombus(int n, char border, char inside) {
    int c = n / 2;
    std::vector<std::string> pic(n, std::string(n, ' '));
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            int d = std::abs(i - c) + std::abs(j - c);
            if (d == c) pic[i][j] = border;
            else if (d < c) pic[i][j] = inside;
        }
    }
    return pic;
}

int main() {
    int n;
    char border, inside;
    std::cout << "Odd size n: " << std::endl;
    if (!(std::cin >> n) || n < 1 || n % 2 == 0) {
        std::cerr << "Expected a positive odd number.\n";
        return 1;
    }
    std::cout << "Border and inside symbols: " << std::endl;
    if (!(std::cin >> border >> inside)) {
        std::cerr << "Expected two symbols.\n";
        return 1;
    }
    for (const std::string& line : rhombus(n, border, inside)) {
        for (char ch : line) std::cout << ch << ' ';
        std::cout << '\n';
    }
    return 0;
}
