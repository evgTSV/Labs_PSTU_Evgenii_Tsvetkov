#let SIZE = 14pt
#let LEAD = 1.063em      // межстрочный 1.5 (как в Word)
#let SINGLE = 0.488em  // одинарный — для подписей и таблиц
#let LINE = 1.725em  // одна «пустая строка»
#let IND = 1.25cm
#set document(title: "Лабораторная работа № 11. Информационные динамические структуры. Вариант 25", author: "Е. Д. Цветков")
#set page(paper: "a4", margin: (left: 30mm, right: 15mm, top: 20mm, bottom: 20mm),
  footer: context {
    let n = counter(page).get().first()
    if n > 1 { align(center, text(size: SIZE, str(n))) }
  }, footer-descent: 35%)
#set text(font: "Times New Roman", size: SIZE, lang: "ru", hyphenate: true, fill: black)
#set par(justify: true, leading: LEAD, spacing: LEAD, first-line-indent: (amount: IND, all: true))
#show raw: set text(font: "Courier New", size: 10pt)
#let toc-mark(level, title) = [#metadata((level: level, title: title))<gost-toc>]
#let hd(body, centered: false, indent: true) = block(sticky: true, width: 100%, above: LEAD + LINE, below: LEAD + LINE,
  {
    set text(weight: "bold", hyphenate: false)
    set par(justify: false, first-line-indent: (amount: if indent and not centered { IND } else { 0pt }, all: true))
    if centered { align(center, body) } else { par(body) }
  })
#let gost-struct(title, toc: true) = { pagebreak(weak: true); if toc { toc-mark(1, title) }; hd(centered: true, upper(title)) }
#let gost-h(level, num, title, newpage: false, toc: true) = {
  if newpage { pagebreak(weak: true) }
  if toc { toc-mark(level, num + " " + title.text) }
  hd([#num #title.body])
}
#let cap(body) = {
  set par(justify: false, first-line-indent: 0pt, leading: if true { SINGLE } else { LEAD })
  set text(hyphenate: false)
  body
}
#let gost-toc() = {
  pagebreak(weak: true)
  hd(centered: true)[СОДЕРЖАНИЕ]
  context {
    for m in query(<gost-toc>) {
      let v = m.value
      let pg = counter(page).at(m.location()).first()
      let ind = if v.level == 1 { 0cm } else if v.level == 2 { 0.5cm } else { 1cm }
      block(above: LEAD, below: LEAD, pad(left: ind,
        par(justify: false, first-line-indent: 0pt)[#v.title #h(1fr) #str(pg)]))
    }
  }
}

#page(footer: none)[
#set par(justify: false, first-line-indent: 0pt, leading: SINGLE, spacing: SINGLE)
#set text(hyphenate: false)
#align(center)[
#"МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ" \
#"«ПЕРМСКИЙ НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ ПОЛИТЕХНИЧЕСКИЙ УНИВЕРСИТЕТ»" \
#"(ПНИПУ)"]
#v(1fr)
#align(center)[
#par[#strong[#"ОТЧЁТ"]]
#par[#"ПО ЛАБОРАТОРНОЙ РАБОТЕ № 11"]
#par[#"по дисциплине «Информатика», «Основы алгоритмизации и программирования», «Введение в инженерную деятельность»"]
#v(1 * LINE)
#par[#"по теме:"]
#par[#strong[#"ЛАБОРАТОРНАЯ РАБОТА № 11 ВАРИАНТ № 25"]]
]
#v(1fr)
#grid(columns: (1fr, 3.5cm, 1fr), column-gutter: 0.6cm, row-gutter: 1.2em,
  [#"Выполнил" \
#"студент гр. АСУ-26-1б"],
  align(bottom)[#box(width: 100%, repeat[\_])],
  align(bottom)[#"Е. Д. Цветков"],
  [#"Проверил" \
#"доцент кафедры ИТАС"],
  align(bottom)[#box(width: 100%, repeat[\_])],
  align(bottom)[#"О. А. Полякова"])

#v(1fr)
#align(center)[#"Пермь 2026"]
]



#let report-figure(file, width, number, label) = block(
  breakable: false, width: 100%, above: LEAD + LINE * 0.5, below: LEAD + LINE * 0.5,
)[
  #align(center, image(file, width: width))
  #v(0.4em)
  #cap(align(center)[Рисунок #number – #label])
]
#let listing(source) = block(
  breakable: true, width: 100%, above: LEAD, below: LEAD,
  stroke: 0.5pt + black, inset: 6pt,
  {
    set par(justify: false, first-line-indent: 0pt, leading: 0.35em)
    raw(source, block: true, lang: "cpp")
  },
)
#gost-toc()


#gost-h(1, "1", (text: "Постановка задачи", body: [#"Постановка задачи"]), newpage: true, toc: true)
#par[#"Цель работы – познакомиться с динамическими информационными структурами на примере одно- и двунаправленных списков [1]."]
#par[#"Вариант 25. Записи в линейном списке содержат ключевое поле типа char* (строка символов). Сформировать двунаправленный список. Удалить из него элемент с заданным ключом. Добавить K элементов перед элементом с заданным номером."]
#par[#"Для структуры требуется написать функции создания, добавления и удаления элементов по варианту, печати, записи в файл, уничтожения и восстановления из файла. После каждого изменения структура печатается. Затем она записывается в файл и уничтожается, печать должна сообщить, что структура пустая. После восстановления из файла структура печатается и уничтожается."]
#par[#"Готовые контейнеры стандартной библиотеки использовать нельзя. Кроме двунаправленного списка, то же задание выполняется с собственными стеком и очередью."]
#gost-h(1, "2", (text: "Анализ задачи", body: [#"Анализ задачи"]), newpage: true, toc: true)
#par[#"Ключ хранится как строка char*, память под которую выделяется операцией new[]. Функция copyString создаёт копию строки, readLine читает строку произвольной длины из потока: буфер при заполнении увеличивается вдвое. Строки могут содержать пробелы и быть пустыми. Класс std::string и контейнеры не используются, только функции strlen, strcpy и strcmp из <cstring>."]
#par[#"Исходные данные вводятся один раз: количество строк n, сами строки, ключ удаляемого элемента, номер p, число K и K новых строк. Затем одно и то же задание по очереди выполняется для списка, стека и очереди. Номер p проверяется по размеру структуры после удаления m: допустимы значения от 1 до m + 1, где m + 1 означает добавление в конец. Так добавление возможно и в пустую структуру."]
#par[#"Узел двунаправленного списка ListNode содержит ключ и указатели prev и next на соседние узлы, структура List хранит указатели на первый и последний узлы и число элементов. Основная операция – insertNodeBefore: она вставляет узел перед заданным узлом, а при нулевом указателе – в конец списка, и исправляет четыре связи. Через неё работают создание списка (pushBack), добавление K элементов перед узлом с номером p и восстановление из файла. Новые элементы вставляются по одному перед одним и тем же узлом, поэтому их порядок сохраняется. Функция removeByKey находит первый узел с заданным ключом, связывает его соседей и освобождает память. Печать идёт от головы, функция printListBackward проходит список от хвоста по указателям prev и показывает, что обратные связи верны."]
#par[#"Стек Stack реализован односвязным списком с вершиной top. Доступны только операции push, pop и проверка isEmpty, поэтому остальные функции перекладывают элементы во вспомогательный стек и обратно. При перекладывании порядок меняется на обратный, а повторное перекладывание его восстанавливает. Элементы нумеруются от вершины. При удалении элементы снимаются до найденного ключа, а затем возвращаются. При добавлении снимаются p − 1 элементов, новые строки кладутся в обратном порядке, чтобы первая из них оказалась выше, после чего снятые элементы возвращаются. Стек записывается в файл от вершины, при восстановлении строки читаются во вспомогательный стек и перекладываются в результат."]
#par[#"Очередь Queue хранит указатели на начало front и конец back и поддерживает операции enqueue и dequeue. Печать, удаление, добавление и запись выполняются за один полный оборот: каждый элемент извлекается из начала и снова ставится в конец. При удалении первый элемент с заданным ключом обратно не ставится. При добавлении перед возвратом элемента с номером p в конец ставятся K новых строк, поэтому после оборота они оказываются перед ним."]
#par[#"Функции уничтожения удаляют все узлы вместе со строками ключей. Функции pop и dequeue возвращают строку вызывающей функции, и она отвечает за её освобождение. Программа проверена с AddressSanitizer: утечек памяти и обращений к освобождённой памяти не обнаружено."]
#gost-h(2, "2.1", (text: "Код на C++", body: [#"Код на C++"]), newpage: true, toc: true)
#par[#"Текст программы приведён в листингах. Исходный файл – lab11.cpp."]
#par[#"Заголовочные файлы и функции для работы со строками"]
#listing("#include <cstring>\n#include <fstream>\n#include <iostream>\n#include <stdexcept>\n\n// Variant 25: records hold a char* key. Build a doubly linked list, delete\n// the element with a given key, add K elements before the element with a\n// given number. The same task is solved with a stack and a queue. All three\n// structures are written by hand, no standard containers are used.\n\n// ---------- strings ----------\n\nchar* copyString(const char* source) {\n    char* result = new char[std::strlen(source) + 1];\n    std::strcpy(result, source);\n    return result;\n}\n\n// Reads one line of any length. Returns nullptr at the end of input.\nchar* readLine(std::istream& in) {\n    int capacity = 16;\n    int length = 0;\n    char* buffer = new char[capacity];\n    std::istream::int_type c;\n    while ((c = in.get()) != std::istream::traits_type::eof() && c != '\\n') {\n        if (length + 1 == capacity) {\n            char* bigger = new char[capacity * 2];\n            std::memcpy(bigger, buffer, length);\n            delete[] buffer;\n            buffer = bigger;\n            capacity *= 2;\n        }\n        buffer[length++] = static_cast<char>(c);\n    }\n    if (c == std::istream::traits_type::eof() && length == 0) {\n        delete[] buffer;\n        return nullptr;\n    }\n    if (length > 0 && buffer[length - 1] == '\\r') --length;\n    buffer[length] = '\\0';\n    return buffer;\n}\n\nint readInt(const char* prompt, int low, int high) {\n    std::cout << prompt;\n    char* line = readLine(std::cin);\n    if (line == nullptr) throw std::runtime_error(\"Unexpected end of input.\");\n    char* end = nullptr;\n    long value = std::strtol(line, &end, 10);\n    bool ok = end != line && *end == '\\0' && value >= low && value <= high;\n    delete[] line;\n    if (!ok) throw std::runtime_error(\"Invalid number.\");\n    return static_cast<int>(value);\n}\n\nchar** readStrings(int count) {\n    char** items = new char*[count];\n    for (int i = 0; i < count; ++i) {\n        items[i] = readLine(std::cin);\n        if (items[i] == nullptr) {\n            for (int j = 0; j < i; ++j) delete[] items[j];\n            delete[] items;\n            throw std::runtime_error(\"Not enough input strings.\");\n        }\n    }\n    return items;\n}\n\nvoid deleteStrings(char** items, int count) {\n    for (int i = 0; i < count; ++i) delete[] items[i];\n    delete[] items;\n}")

#par[#"Двунаправленный список"]
#listing("// ---------- doubly linked list ----------\n\nstruct ListNode {\n    char* key;\n    ListNode* prev;\n    ListNode* next;\n};\n\nstruct List {\n    ListNode* head = nullptr;\n    ListNode* tail = nullptr;\n    int size = 0;\n};\n\n// The node takes ownership of key.\nvoid insertNodeBefore(List& list, ListNode* place, char* key) {\n    ListNode* node = new ListNode{key, nullptr, place};\n    node->prev = place != nullptr ? place->prev : list.tail;\n    if (node->prev != nullptr) node->prev->next = node;\n    else list.head = node;\n    if (place != nullptr) place->prev = node;\n    else list.tail = node;\n    ++list.size;\n}\n\nvoid pushBack(List& list, char* key) {\n    insertNodeBefore(list, nullptr, key);\n}\n\nList createList(char** items, int count) {\n    List list;\n    for (int i = 0; i < count; ++i) pushBack(list, copyString(items[i]));\n    return list;\n}\n\nvoid printList(const List& list) {\n    if (list.head == nullptr) {\n        std::cout << \"List is empty\\n\";\n        return;\n    }\n    int number = 1;\n    for (ListNode* p = list.head; p != nullptr; p = p->next)\n        std::cout << number++ << \". \" << p->key << '\\n';\n}\n\nvoid printListBackward(const List& list) {\n    std::cout << \"Backward:\";\n    for (ListNode* p = list.tail; p != nullptr; p = p->prev)\n        std::cout << \" [\" << p->key << ']';\n    std::cout << '\\n';\n}\n\nbool removeByKey(List& list, const char* key) {\n    ListNode* p = list.head;\n    while (p != nullptr && std::strcmp(p->key, key) != 0) p = p->next;\n    if (p == nullptr) return false;\n    if (p->prev != nullptr) p->prev->next = p->next;\n    else list.head = p->next;\n    if (p->next != nullptr) p->next->prev = p->prev;\n    else list.tail = p->prev;\n    delete[] p->key;\n    delete p;\n    --list.size;\n    return true;\n}\n\n// number = size + 1 means \"after the last element\".\nvoid insertBefore(List& list, int number, char** items, int count) {\n    if (number < 1 || number > list.size + 1)\n        throw std::out_of_range(\"No element with this number.\");\n    ListNode* place = list.head;\n    for (int i = 1; i < number; ++i) place = place->next;\n    for (int i = 0; i < count; ++i) insertNodeBefore(list, place, copyString(items[i]));\n}\n\nvoid saveList(const List& list, const char* fileName) {\n    std::ofstream out(fileName);\n    if (!out) throw std::runtime_error(\"Cannot open the file for writing.\");\n    for (ListNode* p = list.head; p != nullptr; p = p->next) out << p->key << '\\n';\n}\n\nvoid destroyList(List& list) {\n    while (list.head != nullptr) {\n        ListNode* next = list.head->next;\n        delete[] list.head->key;\n        delete list.head;\n        list.head = next;\n    }\n    list.tail = nullptr;\n    list.size = 0;\n}\n\nList loadList(const char* fileName) {\n    std::ifstream in(fileName);\n    if (!in) throw std::runtime_error(\"Cannot open the file for reading.\");\n    List list;\n    while (char* line = readLine(in)) pushBack(list, line);\n    return list;\n}")

#pagebreak(weak: true)

#par[#"Стек"]
#listing("// ---------- stack ----------\n\nstruct StackNode {\n    char* key;\n    StackNode* next;\n};\n\nstruct Stack {\n    StackNode* top = nullptr;\n    int size = 0;\n};\n\nvoid push(Stack& stack, char* key) {\n    stack.top = new StackNode{key, stack.top};\n    ++stack.size;\n}\n\n// The caller becomes the owner of the returned string.\nchar* pop(Stack& stack) {\n    if (stack.top == nullptr) throw std::logic_error(\"Pop from an empty stack.\");\n    StackNode* node = stack.top;\n    char* key = node->key;\n    stack.top = node->next;\n    delete node;\n    --stack.size;\n    return key;\n}\n\nbool isEmpty(const Stack& stack) {\n    return stack.top == nullptr;\n}\n\n// Moves every element of from onto to; the order is reversed.\nvoid moveAll(Stack& from, Stack& to) {\n    while (!isEmpty(from)) push(to, pop(from));\n}\n\nStack createStack(char** items, int count) {\n    Stack stack;\n    for (int i = 0; i < count; ++i) push(stack, copyString(items[i]));\n    return stack;\n}\n\n// Elements are numbered from the top.\nvoid printStack(Stack& stack) {\n    if (isEmpty(stack)) {\n        std::cout << \"Stack is empty\\n\";\n        return;\n    }\n    Stack temp;\n    int number = 1;\n    while (!isEmpty(stack)) {\n        char* key = pop(stack);\n        std::cout << number++ << \". \" << key << '\\n';\n        push(temp, key);\n    }\n    moveAll(temp, stack);\n}\n\nbool removeByKey(Stack& stack, const char* key) {\n    Stack temp;\n    bool found = false;\n    while (!isEmpty(stack) && !found) {\n        char* current = pop(stack);\n        if (std::strcmp(current, key) == 0) {\n            delete[] current;\n            found = true;\n        } else {\n            push(temp, current);\n        }\n    }\n    moveAll(temp, stack);\n    return found;\n}\n\nvoid insertBefore(Stack& stack, int number, char** items, int count) {\n    if (number < 1 || number > stack.size + 1)\n        throw std::out_of_range(\"No element with this number.\");\n    Stack above;\n    for (int i = 1; i < number; ++i) push(above, pop(stack));\n    for (int i = count - 1; i >= 0; --i) push(stack, copyString(items[i]));\n    moveAll(above, stack);\n}\n\nvoid saveStack(Stack& stack, const char* fileName) {\n    std::ofstream out(fileName);\n    if (!out) throw std::runtime_error(\"Cannot open the file for writing.\");\n    Stack temp;\n    while (!isEmpty(stack)) {\n        char* key = pop(stack);\n        out << key << '\\n';\n        push(temp, key);\n    }\n    moveAll(temp, stack);\n}\n\nvoid destroyStack(Stack& stack) {\n    while (!isEmpty(stack)) delete[] pop(stack);\n}\n\n// The file is written from the top, so the read lines are reversed twice.\nStack loadStack(const char* fileName) {\n    std::ifstream in(fileName);\n    if (!in) throw std::runtime_error(\"Cannot open the file for reading.\");\n    Stack temp;\n    while (char* line = readLine(in)) push(temp, line);\n    Stack stack;\n    moveAll(temp, stack);\n    return stack;\n}")

#pagebreak(weak: true)

#par[#"Очередь"]
#listing("// ---------- queue ----------\n\nstruct QueueNode {\n    char* key;\n    QueueNode* next;\n};\n\nstruct Queue {\n    QueueNode* front = nullptr;\n    QueueNode* back = nullptr;\n    int size = 0;\n};\n\nvoid enqueue(Queue& queue, char* key) {\n    QueueNode* node = new QueueNode{key, nullptr};\n    if (queue.back != nullptr) queue.back->next = node;\n    else queue.front = node;\n    queue.back = node;\n    ++queue.size;\n}\n\n// The caller becomes the owner of the returned string.\nchar* dequeue(Queue& queue) {\n    if (queue.front == nullptr) throw std::logic_error(\"Dequeue from an empty queue.\");\n    QueueNode* node = queue.front;\n    char* key = node->key;\n    queue.front = node->next;\n    if (queue.front == nullptr) queue.back = nullptr;\n    delete node;\n    --queue.size;\n    return key;\n}\n\nbool isEmpty(const Queue& queue) {\n    return queue.front == nullptr;\n}\n\nQueue createQueue(char** items, int count) {\n    Queue queue;\n    for (int i = 0; i < count; ++i) enqueue(queue, copyString(items[i]));\n    return queue;\n}\n\n// One full turn: every element leaves the front and returns to the back.\nvoid printQueue(Queue& queue) {\n    if (isEmpty(queue)) {\n        std::cout << \"Queue is empty\\n\";\n        return;\n    }\n    int count = queue.size;\n    for (int i = 1; i <= count; ++i) {\n        char* key = dequeue(queue);\n        std::cout << i << \". \" << key << '\\n';\n        enqueue(queue, key);\n    }\n}\n\nbool removeByKey(Queue& queue, const char* key) {\n    bool found = false;\n    int count = queue.size;\n    for (int i = 0; i < count; ++i) {\n        char* current = dequeue(queue);\n        if (!found && std::strcmp(current, key) == 0) {\n            delete[] current;\n            found = true;\n        } else {\n            enqueue(queue, current);\n        }\n    }\n    return found;\n}\n\nvoid insertBefore(Queue& queue, int number, char** items, int count) {\n    if (number < 1 || number > queue.size + 1)\n        throw std::out_of_range(\"No element with this number.\");\n    int size = queue.size;\n    for (int i = 1; i <= size; ++i) {\n        if (i == number)\n            for (int j = 0; j < count; ++j) enqueue(queue, copyString(items[j]));\n        enqueue(queue, dequeue(queue));\n    }\n    if (number == size + 1)\n        for (int j = 0; j < count; ++j) enqueue(queue, copyString(items[j]));\n}\n\nvoid saveQueue(Queue& queue, const char* fileName) {\n    std::ofstream out(fileName);\n    if (!out) throw std::runtime_error(\"Cannot open the file for writing.\");\n    int count = queue.size;\n    for (int i = 0; i < count; ++i) {\n        char* key = dequeue(queue);\n        out << key << '\\n';\n        enqueue(queue, key);\n    }\n}\n\nvoid destroyQueue(Queue& queue) {\n    while (!isEmpty(queue)) delete[] dequeue(queue);\n}\n\nQueue loadQueue(const char* fileName) {\n    std::ifstream in(fileName);\n    if (!in) throw std::runtime_error(\"Cannot open the file for reading.\");\n    Queue queue;\n    while (char* line = readLine(in)) enqueue(queue, line);\n    return queue;\n}")

#par[#"Выполнение задания для каждой структуры"]
#listing("// ---------- the task ----------\n\nstruct Task {\n    char** items;\n    int count;\n    char* key;\n    int number;\n    char** added;\n    int addedCount;\n};\n\nvoid runList(const Task& t) {\n    std::cout << \"\\n===== Doubly linked list =====\\n\";\n    List list = createList(t.items, t.count);\n    std::cout << \"Created list:\\n\";\n    printList(list);\n    printListBackward(list);\n\n    if (removeByKey(list, t.key)) std::cout << \"\\nAfter deleting \\\"\" << t.key << \"\\\":\\n\";\n    else std::cout << \"\\nKey \\\"\" << t.key << \"\\\" not found:\\n\";\n    printList(list);\n\n    insertBefore(list, t.number, t.added, t.addedCount);\n    std::cout << \"\\nAfter adding \" << t.addedCount << \" element(s) before number \"\n              << t.number << \":\\n\";\n    printList(list);\n\n    saveList(list, \"list.txt\");\n    destroyList(list);\n    std::cout << \"\\nSaved to list.txt and destroyed:\\n\";\n    printList(list);\n\n    list = loadList(\"list.txt\");\n    std::cout << \"\\nRestored from list.txt:\\n\";\n    printList(list);\n    printListBackward(list);\n    destroyList(list);\n}\n\nvoid runStack(const Task& t) {\n    std::cout << \"\\n===== Stack (numbered from the top) =====\\n\";\n    Stack stack = createStack(t.items, t.count);\n    std::cout << \"Created stack:\\n\";\n    printStack(stack);\n\n    if (removeByKey(stack, t.key)) std::cout << \"\\nAfter deleting \\\"\" << t.key << \"\\\":\\n\";\n    else std::cout << \"\\nKey \\\"\" << t.key << \"\\\" not found:\\n\";\n    printStack(stack);\n\n    insertBefore(stack, t.number, t.added, t.addedCount);\n    std::cout << \"\\nAfter adding \" << t.addedCount << \" element(s) before number \"\n              << t.number << \":\\n\";\n    printStack(stack);\n\n    saveStack(stack, \"stack.txt\");\n    destroyStack(stack);\n    std::cout << \"\\nSaved to stack.txt and destroyed:\\n\";\n    printStack(stack);\n\n    stack = loadStack(\"stack.txt\");\n    std::cout << \"\\nRestored from stack.txt:\\n\";\n    printStack(stack);\n    destroyStack(stack);\n}\n\nvoid runQueue(const Task& t) {\n    std::cout << \"\\n===== Queue (numbered from the front) =====\\n\";\n    Queue queue = createQueue(t.items, t.count);\n    std::cout << \"Created queue:\\n\";\n    printQueue(queue);\n\n    if (removeByKey(queue, t.key)) std::cout << \"\\nAfter deleting \\\"\" << t.key << \"\\\":\\n\";\n    else std::cout << \"\\nKey \\\"\" << t.key << \"\\\" not found:\\n\";\n    printQueue(queue);\n\n    insertBefore(queue, t.number, t.added, t.addedCount);\n    std::cout << \"\\nAfter adding \" << t.addedCount << \" element(s) before number \"\n              << t.number << \":\\n\";\n    printQueue(queue);\n\n    saveQueue(queue, \"queue.txt\");\n    destroyQueue(queue);\n    std::cout << \"\\nSaved to queue.txt and destroyed:\\n\";\n    printQueue(queue);\n\n    queue = loadQueue(\"queue.txt\");\n    std::cout << \"\\nRestored from queue.txt:\\n\";\n    printQueue(queue);\n    destroyQueue(queue);\n}")

#pagebreak(weak: true)

#par[#"Основная функция"]
#listing("int main() {\n    Task t{nullptr, 0, nullptr, 0, nullptr, 0};\n    int status = 0;\n    try {\n        t.count = readInt(\"Number of elements: \", 0, 1000);\n        std::cout << \"Enter \" << t.count << \" strings:\\n\";\n        t.items = readStrings(t.count);\n\n        std::cout << \"Key to delete: \";\n        t.key = readLine(std::cin);\n        if (t.key == nullptr) throw std::runtime_error(\"Unexpected end of input.\");\n\n        int size = t.count;\n        for (int i = 0; i < t.count; ++i)\n            if (std::strcmp(t.items[i], t.key) == 0) {\n                --size;\n                break;\n            }\n        std::cout << \"Add before element number (1..\" << size + 1 << \"): \";\n        t.number = readInt(\"\", 1, size + 1);\n\n        t.addedCount = readInt(\"Number of elements to add K: \", 1, 1000);\n        std::cout << \"Enter \" << t.addedCount << \" strings:\\n\";\n        t.added = readStrings(t.addedCount);\n\n        runList(t);\n        runStack(t);\n        runQueue(t);\n    } catch (const std::exception& error) {\n        std::cerr << \"Error: \" << error.what() << '\\n';\n        status = 1;\n    }\n    if (t.items != nullptr) deleteStrings(t.items, t.count);\n    if (t.added != nullptr) deleteStrings(t.added, t.addedCount);\n    delete[] t.key;\n    return status;\n}")

#gost-h(2, "2.2", (text: "Вывод результатов работы", body: [#"Вывод результатов работы"]), newpage: true, toc: true)
#par[#"Программа собрана компилятором g++ с параметрами -std=c++20 -O2 -Wall -Wextra -Wpedantic. При сборке предупреждений не было."]
#par[#"На рисунке 1 показан ввод исходных данных: пять названий городов, ключ Kazan, номер 2 и две новые строки Ufa и Sochi."]
#report-figure("img/console0.png", 40.8%, "1", "Ввод исходных данных")
#par[#"На рисунке 2 показана работа двунаправленного списка. Элемент Kazan удалён, строки Ufa и Sochi добавлены перед элементом номер 2, при этом Perm сдвинулся на четвёртое место. После записи в файл и уничтожения печать сообщает, что список пуст. Восстановленный список совпадает с записанным, обход от хвоста даёт те же элементы в обратном порядке."]
#report-figure("img/console1.png", 60.0%, "2", "Работа двунаправленного списка")
#par[#"На рисунке 3 показана работа стека. Строки помещались в стек в порядке ввода, поэтому на вершине находится Tver и нумерация идёт от неё. Новые строки добавлены перед вторым элементом Omsk в порядке ввода. После восстановления из файла порядок элементов сохранился."]
#report-figure("img/console2.png", 48.2%, "3", "Работа стека")
#par[#"На рисунке 4 показана работа очереди. Нумерация идёт от начала очереди и совпадает с нумерацией списка, поэтому результаты всех операций такие же, как у списка."]
#report-figure("img/console3.png", 49.3%, "4", "Работа очереди")
#par[#"Дополнительно проверены пустая исходная структура, отсутствующий ключ, добавление в начало и в конец, пустые строки и строки с пробелами, а также недопустимый номер и неполный ввод."]
#gost-h(1, "3", (text: "Выводы", body: [#"Выводы"]), newpage: true, toc: true)
#par[#"Реализованы двунаправленный список, стек и очередь со строковыми ключами без использования контейнеров стандартной библиотеки. Для каждой структуры написаны функции создания, печати, удаления элемента с заданным ключом, добавления K элементов перед элементом с заданным номером, записи в файл, уничтожения и восстановления. В списке операции выполняются изменением связей соседних узлов. В стеке и очереди доступен только один конец, поэтому те же операции выполняются перекладыванием элементов во вспомогательный стек или полным оборотом очереди."]

#gost-struct("СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ", toc: true)

#par[#"1. Викентьева, О. Л. Программирование на языке С++ : лабораторный практикум для студентов специальности АСУ / О. Л. Викентьева, О. А. Полякова. – Пермь : ПГТУ, 2003. – Текст : непосредственный."]
