#include <iostream>
#include <string>

// Task: check that the brackets (), [] and {} in a line are balanced,
// using a stack built from linked nodes. Besides the verdict, the
// program shows the position (from 1) of the first wrong bracket.
struct Node {
    char bracket;
    int position;
    Node* next;
};

struct Stack {
    Node* top = nullptr;
};

void push(Stack& s, char bracket, int position) {
    s.top = new Node{bracket, position, s.top};
}

void pop(Stack& s) {
    if (s.top == nullptr) return;
    Node* old = s.top;
    s.top = old->next;
    delete old;
}

void clear(Stack& s) {
    while (s.top != nullptr) pop(s);
}

// The opening pair of a closing bracket, or 0 for any other symbol.
char opening(char ch) {
    if (ch == ')') return '(';
    if (ch == ']') return '[';
    if (ch == '}') return '{';
    return 0;
}

// Removes the top bracket if it is the pair of the given one.
bool popPair(Stack& s, char open) {
    if (s.top == nullptr || s.top->bracket != open) return false;
    pop(s);
    return true;
}

// Returns 0 when the brackets are balanced, otherwise the position of
// the first bracket that has no pair.
int check(const std::string& line) {
    Stack s;
    int error = 0;
    for (int i = 0; i < static_cast<int>(line.size()) && error == 0;
         ++i) {
        char ch = line[i];
        char open = opening(ch);
        if (ch == '(' || ch == '[' || ch == '{') push(s, ch, i + 1);
        else if (open != 0 && !popPair(s, open)) error = i + 1;
    }
    if (error == 0 && s.top != nullptr) {
        while (s.top->next != nullptr) pop(s);
        error = s.top->position;
    }
    clear(s);
    return error;
}

int main() {
    std::string line;
    std::cout << "Enter a line: " << std::endl;
    std::getline(std::cin, line);
    int error = check(line);
    if (error == 0) {
        std::cout << "The brackets are balanced\n";
    } else {
        std::cout << "Error at position " << error << ": '"
                  << line[error - 1] << "'\n";
        std::cout << line << '\n'
                  << std::string(error - 1, ' ') << "^\n";
    }
    return 0;
}
