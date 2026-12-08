#include <iostream>
#include <vector>

// Task: find the largest element of a two-dimensional array and its
// position. Here the matrix is entered by the user and both extremes
// (maximum and minimum) are located in one pass.
using Matrix = std::vector<std::vector<int>>;

int main() {
    int rows, cols;
    std::cout << "Rows and columns: " << std::endl;
    if (!(std::cin >> rows >> cols) || rows < 1 || cols < 1) {
        std::cerr << "Expected two positive sizes.\n";
        return 1;
    }
    Matrix m(rows, std::vector<int>(cols));
    std::cout << "Enter the matrix row by row:" << std::endl;
    for (auto& row : m) {
        for (int& x : row) {
            if (!(std::cin >> x)) {
                std::cerr << "Expected an integer.\n";
                return 1;
            }
        }
    }
    int maxR = 0, maxC = 0, minR = 0, minC = 0;
    for (int i = 0; i < rows; ++i) {
        for (int j = 0; j < cols; ++j) {
            if (m[i][j] > m[maxR][maxC]) {
                maxR = i;
                maxC = j;
            }
            if (m[i][j] < m[minR][minC]) {
                minR = i;
                minC = j;
            }
        }
    }
    std::cout << "Max = " << m[maxR][maxC] << " at [" << maxR << "]["
              << maxC << "]\n";
    std::cout << "Min = " << m[minR][minC] << " at [" << minR << "]["
              << minC << "]\n";
    return 0;
}
