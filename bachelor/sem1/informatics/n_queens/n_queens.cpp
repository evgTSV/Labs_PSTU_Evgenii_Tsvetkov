#include <chrono>
#include <iostream>
#include <string>
#include <thread>
#include <vector>

// Task: place N queens on an N x N board so that none attacks another.
// Backtracking puts one queen per row; the busy columns and diagonals are
// kept in flags, so a check takes O(1). Every placement and removal is
// drawn until the first solution is found, the rest are only counted.
struct Board {
    int n;
    std::vector<int> queen;  // queen[r] - column of the queen in row r, -1 if none
    std::vector<bool> column, mainDiag, sideDiag;
    long long solutions = 0;
    int step = 0;
    int delayMs = 0;
    bool trace = true;
};

void place(Board& b, int row, int col, bool busy) {
    b.queen[row] = busy ? col : -1;
    b.column[col] = busy;
    b.mainDiag[row - col + b.n - 1] = busy;
    b.sideDiag[row + col] = busy;
}

bool attacked(const Board& b, int row, int col) {
    return b.column[col] || b.mainDiag[row - col + b.n - 1]
           || b.sideDiag[row + col];
}

std::string cellName(int row, int col) {
    return std::string(1, static_cast<char>('a' + col)) + std::to_string(row + 1);
}

char cellChar(const Board& b, int row, int col) {
    char cell = '.';
    if (b.queen[row] == col) cell = 'Q';
    else if (b.queen[row] >= 0 || attacked(b, row, col)) cell = 'x';
    return cell;
}

void draw(const Board& b, const std::string& title) {
    if (b.delayMs > 0) std::cout << "\033[H\033[2J";
    std::cout << title << '\n' << "   ";
    for (int c = 0; c < b.n; ++c) std::cout << ' ' << static_cast<char>('a' + c);
    std::cout << '\n';
    for (int r = 0; r < b.n; ++r) {
        std::cout << (r + 1 < 10 ? "  " : " ") << r + 1;
        for (int c = 0; c < b.n; ++c) std::cout << ' ' << cellChar(b, r, c);
        std::cout << '\n';
    }
    std::cout << '\n';
    if (b.delayMs > 0) {
        std::cout.flush();
        std::this_thread::sleep_for(std::chrono::milliseconds(b.delayMs));
    }
}

void showStep(Board& b, const std::string& action, int row, int col) {
    if (b.trace) {
        ++b.step;
        draw(b, "Step " + std::to_string(b.step) + ": " + action + " "
                + cellName(row, col));
    }
}

void countSolution(Board& b) {
    ++b.solutions;
    if (b.trace) {
        draw(b, "Solution found after " + std::to_string(b.step) + " steps");
        b.trace = false;
    }
}

void solve(Board& b, int row) {
    if (row == b.n) {
        countSolution(b);
    } else {
        for (int col = 0; col < b.n; ++col) {
            if (!attacked(b, row, col)) {
                place(b, row, col, true);
                showStep(b, "put queen on", row, col);
                solve(b, row + 1);
                place(b, row, col, false);
                showStep(b, "take queen from", row, col);
            }
        }
    }
}

void run(int n, int delay) {
    Board b;
    b.n = n;
    b.delayMs = delay;
    b.queen.assign(n, -1);
    b.column.assign(n, false);
    b.mainDiag.assign(2 * n - 1, false);
    b.sideDiag.assign(2 * n - 1, false);
    solve(b, 0);
    if (b.solutions == 0) std::cout << "No solution, steps: " << b.step << '\n';
    std::cout << "Total solutions: " << b.solutions << '\n';
}

int main() {
    int n = 0, delay = 0;
    std::cout << "Board size N (1..12): " << std::endl;
    bool ok = (std::cin >> n) && n >= 1 && n <= 12;
    if (!ok) {
        std::cerr << "Expected an integer from 1 to 12.\n";
    } else {
        std::cout << "Delay between steps, ms (0 - print steps one after another): "
                  << std::endl;
        ok = (std::cin >> delay) && delay >= 0 && delay <= 5000;
        if (!ok) std::cerr << "Expected an integer from 0 to 5000.\n";
        else run(n, delay);
    }
    return ok ? 0 : 1;
}
