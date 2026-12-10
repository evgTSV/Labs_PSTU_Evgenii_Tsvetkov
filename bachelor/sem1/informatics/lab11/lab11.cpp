#include <cstring>
#include <fstream>
#include <iostream>
#include <stdexcept>

// Variant 25: records hold a char* key. Build a doubly linked list, delete
// the element with a given key, add K elements before the element with a
// given number. The same task is solved with a stack and a queue. All three
// structures are written by hand, no standard containers are used.

// ---------- strings ----------

char* copyString(const char* source) {
    char* result = new char[std::strlen(source) + 1];
    std::strcpy(result, source);
    return result;
}

// Reads one line of any length. Returns nullptr at the end of input.
char* readLine(std::istream& in) {
    int capacity = 16;
    int length = 0;
    char* buffer = new char[capacity];
    std::istream::int_type c;
    while ((c = in.get()) != std::istream::traits_type::eof() && c != '\n') {
        if (length + 1 == capacity) {
            char* bigger = new char[capacity * 2];
            std::memcpy(bigger, buffer, length);
            delete[] buffer;
            buffer = bigger;
            capacity *= 2;
        }
        buffer[length++] = static_cast<char>(c);
    }
    if (c == std::istream::traits_type::eof() && length == 0) {
        delete[] buffer;
        return nullptr;
    }
    if (length > 0 && buffer[length - 1] == '\r') --length;
    buffer[length] = '\0';
    return buffer;
}

int readInt(const char* prompt, int low, int high) {
    std::cout << prompt;
    char* line = readLine(std::cin);
    if (line == nullptr) throw std::runtime_error("Unexpected end of input.");
    char* end = nullptr;
    long value = std::strtol(line, &end, 10);
    bool ok = end != line && *end == '\0' && value >= low && value <= high;
    delete[] line;
    if (!ok) throw std::runtime_error("Invalid number.");
    return static_cast<int>(value);
}

char** readStrings(int count) {
    char** items = new char*[count];
    for (int i = 0; i < count; ++i) {
        items[i] = readLine(std::cin);
        if (items[i] == nullptr) {
            for (int j = 0; j < i; ++j) delete[] items[j];
            delete[] items;
            throw std::runtime_error("Not enough input strings.");
        }
    }
    return items;
}

void deleteStrings(char** items, int count) {
    for (int i = 0; i < count; ++i) delete[] items[i];
    delete[] items;
}

// ---------- doubly linked list ----------

struct ListNode {
    char* key;
    ListNode* prev;
    ListNode* next;
};

struct List {
    ListNode* head = nullptr;
    ListNode* tail = nullptr;
    int size = 0;
};

// The node takes ownership of key.
void insertNodeBefore(List& list, ListNode* place, char* key) {
    ListNode* node = new ListNode{key, nullptr, place};
    node->prev = place != nullptr ? place->prev : list.tail;
    if (node->prev != nullptr) node->prev->next = node;
    else list.head = node;
    if (place != nullptr) place->prev = node;
    else list.tail = node;
    ++list.size;
}

void pushBack(List& list, char* key) {
    insertNodeBefore(list, nullptr, key);
}

List createList(char** items, int count) {
    List list;
    for (int i = 0; i < count; ++i) pushBack(list, copyString(items[i]));
    return list;
}

void printList(const List& list) {
    if (list.head == nullptr) {
        std::cout << "List is empty\n";
        return;
    }
    int number = 1;
    for (ListNode* p = list.head; p != nullptr; p = p->next)
        std::cout << number++ << ". " << p->key << '\n';
}

void printListBackward(const List& list) {
    std::cout << "Backward:";
    for (ListNode* p = list.tail; p != nullptr; p = p->prev)
        std::cout << " [" << p->key << ']';
    std::cout << '\n';
}

bool removeByKey(List& list, const char* key) {
    ListNode* p = list.head;
    while (p != nullptr && std::strcmp(p->key, key) != 0) p = p->next;
    if (p == nullptr) return false;
    if (p->prev != nullptr) p->prev->next = p->next;
    else list.head = p->next;
    if (p->next != nullptr) p->next->prev = p->prev;
    else list.tail = p->prev;
    delete[] p->key;
    delete p;
    --list.size;
    return true;
}

// number = size + 1 means "after the last element".
void insertBefore(List& list, int number, char** items, int count) {
    if (number < 1 || number > list.size + 1)
        throw std::out_of_range("No element with this number.");
    ListNode* place = list.head;
    for (int i = 1; i < number; ++i) place = place->next;
    for (int i = 0; i < count; ++i) insertNodeBefore(list, place, copyString(items[i]));
}

void saveList(const List& list, const char* fileName) {
    std::ofstream out(fileName);
    if (!out) throw std::runtime_error("Cannot open the file for writing.");
    for (ListNode* p = list.head; p != nullptr; p = p->next) out << p->key << '\n';
}

void destroyList(List& list) {
    while (list.head != nullptr) {
        ListNode* next = list.head->next;
        delete[] list.head->key;
        delete list.head;
        list.head = next;
    }
    list.tail = nullptr;
    list.size = 0;
}

List loadList(const char* fileName) {
    std::ifstream in(fileName);
    if (!in) throw std::runtime_error("Cannot open the file for reading.");
    List list;
    while (char* line = readLine(in)) pushBack(list, line);
    return list;
}

// ---------- stack ----------

struct StackNode {
    char* key;
    StackNode* next;
};

struct Stack {
    StackNode* top = nullptr;
    int size = 0;
};

void push(Stack& stack, char* key) {
    stack.top = new StackNode{key, stack.top};
    ++stack.size;
}

// The caller becomes the owner of the returned string.
char* pop(Stack& stack) {
    if (stack.top == nullptr) throw std::logic_error("Pop from an empty stack.");
    StackNode* node = stack.top;
    char* key = node->key;
    stack.top = node->next;
    delete node;
    --stack.size;
    return key;
}

bool isEmpty(const Stack& stack) {
    return stack.top == nullptr;
}

// Moves every element of from onto to; the order is reversed.
void moveAll(Stack& from, Stack& to) {
    while (!isEmpty(from)) push(to, pop(from));
}

Stack createStack(char** items, int count) {
    Stack stack;
    for (int i = 0; i < count; ++i) push(stack, copyString(items[i]));
    return stack;
}

// Elements are numbered from the top.
void printStack(Stack& stack) {
    if (isEmpty(stack)) {
        std::cout << "Stack is empty\n";
        return;
    }
    Stack temp;
    int number = 1;
    while (!isEmpty(stack)) {
        char* key = pop(stack);
        std::cout << number++ << ". " << key << '\n';
        push(temp, key);
    }
    moveAll(temp, stack);
}

bool removeByKey(Stack& stack, const char* key) {
    Stack temp;
    bool found = false;
    while (!isEmpty(stack) && !found) {
        char* current = pop(stack);
        if (std::strcmp(current, key) == 0) {
            delete[] current;
            found = true;
        } else {
            push(temp, current);
        }
    }
    moveAll(temp, stack);
    return found;
}

void insertBefore(Stack& stack, int number, char** items, int count) {
    if (number < 1 || number > stack.size + 1)
        throw std::out_of_range("No element with this number.");
    Stack above;
    for (int i = 1; i < number; ++i) push(above, pop(stack));
    for (int i = count - 1; i >= 0; --i) push(stack, copyString(items[i]));
    moveAll(above, stack);
}

void saveStack(Stack& stack, const char* fileName) {
    std::ofstream out(fileName);
    if (!out) throw std::runtime_error("Cannot open the file for writing.");
    Stack temp;
    while (!isEmpty(stack)) {
        char* key = pop(stack);
        out << key << '\n';
        push(temp, key);
    }
    moveAll(temp, stack);
}

void destroyStack(Stack& stack) {
    while (!isEmpty(stack)) delete[] pop(stack);
}

// The file is written from the top, so the read lines are reversed twice.
Stack loadStack(const char* fileName) {
    std::ifstream in(fileName);
    if (!in) throw std::runtime_error("Cannot open the file for reading.");
    Stack temp;
    while (char* line = readLine(in)) push(temp, line);
    Stack stack;
    moveAll(temp, stack);
    return stack;
}

// ---------- queue ----------

struct QueueNode {
    char* key;
    QueueNode* next;
};

struct Queue {
    QueueNode* front = nullptr;
    QueueNode* back = nullptr;
    int size = 0;
};

void enqueue(Queue& queue, char* key) {
    QueueNode* node = new QueueNode{key, nullptr};
    if (queue.back != nullptr) queue.back->next = node;
    else queue.front = node;
    queue.back = node;
    ++queue.size;
}

// The caller becomes the owner of the returned string.
char* dequeue(Queue& queue) {
    if (queue.front == nullptr) throw std::logic_error("Dequeue from an empty queue.");
    QueueNode* node = queue.front;
    char* key = node->key;
    queue.front = node->next;
    if (queue.front == nullptr) queue.back = nullptr;
    delete node;
    --queue.size;
    return key;
}

bool isEmpty(const Queue& queue) {
    return queue.front == nullptr;
}

Queue createQueue(char** items, int count) {
    Queue queue;
    for (int i = 0; i < count; ++i) enqueue(queue, copyString(items[i]));
    return queue;
}

// One full turn: every element leaves the front and returns to the back.
void printQueue(Queue& queue) {
    if (isEmpty(queue)) {
        std::cout << "Queue is empty\n";
        return;
    }
    int count = queue.size;
    for (int i = 1; i <= count; ++i) {
        char* key = dequeue(queue);
        std::cout << i << ". " << key << '\n';
        enqueue(queue, key);
    }
}

bool removeByKey(Queue& queue, const char* key) {
    bool found = false;
    int count = queue.size;
    for (int i = 0; i < count; ++i) {
        char* current = dequeue(queue);
        if (!found && std::strcmp(current, key) == 0) {
            delete[] current;
            found = true;
        } else {
            enqueue(queue, current);
        }
    }
    return found;
}

void insertBefore(Queue& queue, int number, char** items, int count) {
    if (number < 1 || number > queue.size + 1)
        throw std::out_of_range("No element with this number.");
    int size = queue.size;
    for (int i = 1; i <= size; ++i) {
        if (i == number)
            for (int j = 0; j < count; ++j) enqueue(queue, copyString(items[j]));
        enqueue(queue, dequeue(queue));
    }
    if (number == size + 1)
        for (int j = 0; j < count; ++j) enqueue(queue, copyString(items[j]));
}

void saveQueue(Queue& queue, const char* fileName) {
    std::ofstream out(fileName);
    if (!out) throw std::runtime_error("Cannot open the file for writing.");
    int count = queue.size;
    for (int i = 0; i < count; ++i) {
        char* key = dequeue(queue);
        out << key << '\n';
        enqueue(queue, key);
    }
}

void destroyQueue(Queue& queue) {
    while (!isEmpty(queue)) delete[] dequeue(queue);
}

Queue loadQueue(const char* fileName) {
    std::ifstream in(fileName);
    if (!in) throw std::runtime_error("Cannot open the file for reading.");
    Queue queue;
    while (char* line = readLine(in)) enqueue(queue, line);
    return queue;
}

// ---------- the task ----------

struct Task {
    char** items;
    int count;
    char* key;
    int number;
    char** added;
    int addedCount;
};

void runList(const Task& t) {
    std::cout << "\n===== Doubly linked list =====\n";
    List list = createList(t.items, t.count);
    std::cout << "Created list:\n";
    printList(list);
    printListBackward(list);

    if (removeByKey(list, t.key)) std::cout << "\nAfter deleting \"" << t.key << "\":\n";
    else std::cout << "\nKey \"" << t.key << "\" not found:\n";
    printList(list);

    insertBefore(list, t.number, t.added, t.addedCount);
    std::cout << "\nAfter adding " << t.addedCount << " element(s) before number "
              << t.number << ":\n";
    printList(list);

    saveList(list, "list.txt");
    destroyList(list);
    std::cout << "\nSaved to list.txt and destroyed:\n";
    printList(list);

    list = loadList("list.txt");
    std::cout << "\nRestored from list.txt:\n";
    printList(list);
    printListBackward(list);
    destroyList(list);
}

void runStack(const Task& t) {
    std::cout << "\n===== Stack (numbered from the top) =====\n";
    Stack stack = createStack(t.items, t.count);
    std::cout << "Created stack:\n";
    printStack(stack);

    if (removeByKey(stack, t.key)) std::cout << "\nAfter deleting \"" << t.key << "\":\n";
    else std::cout << "\nKey \"" << t.key << "\" not found:\n";
    printStack(stack);

    insertBefore(stack, t.number, t.added, t.addedCount);
    std::cout << "\nAfter adding " << t.addedCount << " element(s) before number "
              << t.number << ":\n";
    printStack(stack);

    saveStack(stack, "stack.txt");
    destroyStack(stack);
    std::cout << "\nSaved to stack.txt and destroyed:\n";
    printStack(stack);

    stack = loadStack("stack.txt");
    std::cout << "\nRestored from stack.txt:\n";
    printStack(stack);
    destroyStack(stack);
}

void runQueue(const Task& t) {
    std::cout << "\n===== Queue (numbered from the front) =====\n";
    Queue queue = createQueue(t.items, t.count);
    std::cout << "Created queue:\n";
    printQueue(queue);

    if (removeByKey(queue, t.key)) std::cout << "\nAfter deleting \"" << t.key << "\":\n";
    else std::cout << "\nKey \"" << t.key << "\" not found:\n";
    printQueue(queue);

    insertBefore(queue, t.number, t.added, t.addedCount);
    std::cout << "\nAfter adding " << t.addedCount << " element(s) before number "
              << t.number << ":\n";
    printQueue(queue);

    saveQueue(queue, "queue.txt");
    destroyQueue(queue);
    std::cout << "\nSaved to queue.txt and destroyed:\n";
    printQueue(queue);

    queue = loadQueue("queue.txt");
    std::cout << "\nRestored from queue.txt:\n";
    printQueue(queue);
    destroyQueue(queue);
}

int main() {
    Task t{nullptr, 0, nullptr, 0, nullptr, 0};
    int status = 0;
    try {
        t.count = readInt("Number of elements: ", 0, 1000);
        std::cout << "Enter " << t.count << " strings:\n";
        t.items = readStrings(t.count);

        std::cout << "Key to delete: ";
        t.key = readLine(std::cin);
        if (t.key == nullptr) throw std::runtime_error("Unexpected end of input.");

        int size = t.count;
        for (int i = 0; i < t.count; ++i)
            if (std::strcmp(t.items[i], t.key) == 0) {
                --size;
                break;
            }
        std::cout << "Add before element number (1.." << size + 1 << "): ";
        t.number = readInt("", 1, size + 1);

        t.addedCount = readInt("Number of elements to add K: ", 1, 1000);
        std::cout << "Enter " << t.addedCount << " strings:\n";
        t.added = readStrings(t.addedCount);

        runList(t);
        runStack(t);
        runQueue(t);
    } catch (const std::exception& error) {
        std::cerr << "Error: " << error.what() << '\n';
        status = 1;
    }
    if (t.items != nullptr) deleteStrings(t.items, t.count);
    if (t.added != nullptr) deleteStrings(t.added, t.addedCount);
    delete[] t.key;
    return status;
}
