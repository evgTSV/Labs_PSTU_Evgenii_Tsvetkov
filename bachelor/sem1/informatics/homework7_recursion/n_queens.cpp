#include <iostream>
#include <vector>

// Task: place N queens on an N x N board so that none attacks another
// (the classic task is N = 8). Backtracking puts one queen per row; the
// busy columns and diagonals are kept in flags, so a check takes O(1).
// The program counts all solutions and prints the first one found.
struct Board {
    int n;
    std::vector<int> queen;
    std::vector<bool> column, mainDiag, sideDiag;
    std::vector<int> first;
    long long solutions = 0;
};

void place(Board& b, int row, int col, bool busy) {
    b.column[col] = busy;
    b.mainDiag[row - col + b.n - 1] = busy;
    b.sideDiag[row + col] = busy;
}

void solve(Board& b, int row) {
    if (row == b.n) {
        if (b.solutions == 0) b.first = b.queen;
        ++b.solutions;
        return;
    }
    for (int col = 0; col < b.n; ++col) {
        bool free = !b.column[col] && !b.mainDiag[row - col + b.n - 1]
                    && !b.sideDiag[row + col];
        if (free) {
            b.queen[row] = col;
            place(b, row, col, true);
            solve(b, row + 1);
            place(b, row, col, false);
        }
    }
}

void print(const std::vector<int>& queen) {
    int n = static_cast<int>(queen.size());
    for (int r = 0; r < n; ++r) {
        for (int c = 0; c < n; ++c) {
            if (queen[r] == c) std::cout << "Q ";
            else std::cout << ". ";
        }
        std::cout << '\n';
    }
}

int main() {
    int n;
    std::cout << "Board size N (1..12): " << std::endl;
    if (!(std::cin >> n) || n < 1 || n > 12) {
        std::cerr << "Expected an integer from 1 to 12.\n";
        return 1;
    }
    Board b;
    b.n = n;
    b.queen.assign(n, -1);
    b.column.assign(n, false);
    b.mainDiag.assign(2 * n - 1, false);
    b.sideDiag.assign(2 * n - 1, false);
    solve(b, 0);
    std::cout << "Solutions: " << b.solutions << '\n';
    if (b.solutions > 0) {
        std::cout << "First solution:\n";
        print(b.first);
    }
    return 0;
}
