#include <iostream>
#include <vector>

// Task: fill an n x n matrix with ones and put zeros into the region
// bounded by the two diagonals. The reference task zeroes only the top
// triangle; here the user chooses any of the four triangles.
//   main diagonal  i == j        secondary diagonal  i + j == n - 1
//   above main     i < j         above secondary     i + j < n - 1
using Matrix = std::vector<std::vector<int>>;

bool inRegion(int region, int i, int j, int n) {
    switch (region) {
    case 1:
        return i < j && i + j < n - 1;
    case 2:
        return i < j && i + j > n - 1;
    case 3:
        return i > j && i + j > n - 1;
    default:
        return i > j && i + j < n - 1;
    }
}

void print(const Matrix& m) {
    for (const auto& row : m) {
        for (int x : row) std::cout << x << ' ';
        std::cout << '\n';
    }
}

int main() {
    int n, region;
    std::cout << "Matrix size n: " << std::endl;
    if (!(std::cin >> n) || n < 1) {
        std::cerr << "Expected a positive size.\n";
        return 1;
    }
    std::cout << "Region (1 top, 2 right, 3 bottom, 4 left): "
              << std::endl;
    if (!(std::cin >> region) || region < 1 || region > 4) {
        std::cerr << "Expected a number from 1 to 4.\n";
        return 1;
    }
    Matrix m(n, std::vector<int>(n, 1));
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            if (inRegion(region, i, j, n)) m[i][j] = 0;
        }
    }
    print(m);
    return 0;
}
