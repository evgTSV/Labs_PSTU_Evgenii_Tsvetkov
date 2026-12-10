#let SIZE = 14pt
#let LEAD = 1.063em      // межстрочный 1.5 (как в Word)
#let SINGLE = 0.488em  // одинарный — для подписей и таблиц
#let LINE = 1.725em  // одна «пустая строка»
#let IND = 1.25cm
#set document(title: "Задача о N ферзях. Поиск с возвратом и визуализация", author: "Е. Д. Цветков")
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
#par[#"по дисциплине «Информатика», «Основы алгоритмизации и программирования», «Введение в инженерную деятельность»"]
#v(1 * LINE)
#par[#"по теме:"]
#par[#strong[#"ЗАДАЧА О N ФЕРЗЯХ. ПОИСК С ВОЗВРАТОМ И ВИЗУАЛИЗАЦИЯ"]]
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
// Доска по строкам вывода программы: Q – ферзь, x – клетка под боем, . – свободная клетка.
#let board(rows, cell: 5mm, checker: false) = {
  let n = rows.len()
  let files = range(n).map(c => str.from-unicode(97 + c))
  set text(size: cell * 0.55)
  set par(first-line-indent: 0pt, justify: false, leading: 0pt)
  grid(
    columns: (cell * 0.7,) + (cell,) * n,
    rows: (cell,) * n + (cell * 0.7,),
    align: center + horizon,
    ..range(n).map(r => (
      text(size: cell * 0.45, str(r + 1)),
      ..range(n).map(c => {
        let ch = rows.at(r).at(c)
        box(width: cell, height: cell, stroke: 0.4pt + black,
          fill: if ch == "x" { luma(205) } else if checker and calc.rem(r + c, 2) == 1 { luma(245) } else { white },
          align(center + horizon, if ch == "Q" { text(font: "DejaVu Sans", size: cell * 0.8, "♛") }))
      }),
    )).flatten(),
    [], ..files.map(f => text(size: cell * 0.45, f)),
  )
}
#let console(source) = block(
  breakable: true, width: 100%, above: LEAD, below: LEAD,
  stroke: 0.5pt + black, inset: 6pt,
  {
    set par(justify: false, first-line-indent: 0pt, leading: 0.35em)
    show raw: set text(font: ("Courier New", "Liberation Mono"), size: 10pt)
    raw(source, block: true)
  },
)
#let step-board(title, rows) = block(breakable: false, {
  set par(first-line-indent: 0pt, justify: false, leading: SINGLE)
  align(center, board(rows))
  v(0.2em)
  align(center, text(size: 10pt, title))
})
#gost-toc()

#gost-h(1, "1", (text: "Постановка задачи", body: [Постановка задачи]), newpage: true)
#par[#"Расставить N ферзей на доске размером N × N так, чтобы ни один ферзь не бил другого: никакие два ферзя не должны стоять в одной строке, одном столбце или на одной диагонали. Классический вариант задачи – восемь ферзей на шахматной доске [1]."]
#par[#"Требуется найти все расстановки для заданного N и показать, как алгоритм перебора с возвратом строит первую из них: каждую постановку и каждое снятие ферзя вместе с полями, которые находятся под боем. Размер доски и задержку между шагами анимации вводит пользователь."]
#gost-h(1, "2", (text: "Анализ задачи", body: [Анализ задачи]), newpage: true)
#par[#"В каждой строке может стоять не больше одного ферзя, а ферзей ровно N, поэтому в каждой строке стоит ровно один. Решение можно хранить массивом queen, где queen[r] – номер столбца ферзя в строке r. Значение −1 означает, что в строке ферзя ещё нет."]
#par[#"Функция solve ставит ферзя в строку row. Она перебирает столбцы по порядку и для каждого свободного поля ставит ферзя и рекурсивно переходит к следующей строке. После возврата из рекурсии ферзь снимается, и перебор продолжается со следующего столбца. Если в строке не осталось свободных полей, функция завершается, и управление возвращается к предыдущей строке. Это и есть поиск с возвратом. Когда row = N, все строки заняты и найдено очередное решение. Его учитывает функция countSolution."]
#par[#"Чтобы проверка поля выполнялась за O(1), занятые линии отмечаются флагами. Массив column длины N отмечает столбцы. На одной диагонали, идущей вниз вправо, разность row − col постоянна, поэтому для mainDiag используется индекс row − col + N − 1. На диагонали, идущей вниз влево, постоянна сумма row + col, она и служит индексом sideDiag. Оба массива диагоналей имеют длину 2N − 1. Функция place одним вызовом занимает или освобождает строку, столбец и обе диагонали, функция attacked проверяет поле."]
#par[#"Для визуализации функция draw печатает доску. Столбцы подписаны буквами, строки – номерами, как на шахматной доске. Знак Q обозначает ферзя, x – поле под боем, точка – свободное поле. Функция cellChar выбирает знак для одного поля. Все поля строки, где уже стоит ферзь, помечены как битые, а для остальных строк используется та же проверка флагов, что и в переборе."]
#par[#"Функция main вводит и проверяет размер доски и задержку. Если ввод верный, функция run создаёт доску, запускает перебор и выводит итог. Каждая функция имеет один выход: в ветвлениях нет досрочного return, поэтому на блок-схемах обе ветви каждого условия сходятся в одну точку."]
#par[#"Функция showStep увеличивает счётчик шагов и печатает доску с подписью хода. Шагом считается каждая постановка и каждое снятие ферзя. Пока не найдено первое решение, флаг trace установлен и выводится каждый шаг. После первого решения флаг сбрасывается, и перебор продолжается без вывода, только для подсчёта всех решений."]
#par[#"Если задержка больше нуля, перед каждой доской выводится управляющая последовательность ESC[H ESC[2J, которая очищает экран терминала. Доска перерисовывается на том же месте, и получается анимация. При нулевой задержке доски печатаются друг за другом, такой вывод удобно сохранять в файл."]
#gost-h(2, "2.1", (text: "Блок-схемы", body: [Блок-схемы]), newpage: true)
#par[#"Блок-схемы выполнены по ГОСТ 19.701-90 [2]. В блоках приведены операторы C++ из листинга. Вызовы функций программы и библиотечных функций показаны символом «предопределённый процесс», ввод и вывод – символом «данные»."]
#report-figure("img/n_queens_main.svg", 153.75mm, "1", "Блок-схема алгоритма функции main")

#report-figure("img/n_queens_run_p1.svg", 94.98mm, "2", "Блок-схема алгоритма функции run (лист 1 из 2)")

#report-figure("img/n_queens_run_p2.svg", 94.98mm, "3", "Блок-схема алгоритма функции run (лист 2 из 2)")

#report-figure("img/n_queens_solve.svg", 165.00mm, "4", "Блок-схема алгоритма функции solve")

#report-figure("img/n_queens_countSolution.svg", 84.98mm, "5", "Блок-схема алгоритма функции countSolution")

#report-figure("img/n_queens_place.svg", 58.50mm, "6", "Блок-схема алгоритма функции place")

#report-figure("img/n_queens_attacked.svg", 88.50mm, "7", "Блок-схема алгоритма функции attacked")

#report-figure("img/n_queens_showStep.svg", 107.12mm, "8", "Блок-схема алгоритма функции showStep")

#report-figure("img/n_queens_draw_p1.svg", 105.87mm, "9", "Блок-схема алгоритма функции draw (лист 1 из 3)")

#report-figure("img/n_queens_draw_p2.svg", 105.87mm, "10", "Блок-схема алгоритма функции draw (лист 2 из 3)")

#report-figure("img/n_queens_draw_p3.svg", 105.87mm, "11", "Блок-схема алгоритма функции draw (лист 3 из 3)")

#report-figure("img/n_queens_cellChar.svg", 146.35mm, "12", "Блок-схема алгоритма функции cellChar")

#report-figure("img/n_queens_cellName.svg", 88.50mm, "13", "Блок-схема алгоритма функции cellName")

#gost-h(2, "2.2", (text: "Код на C++", body: [Код на C++]), newpage: true)
#par[#"Текст программы приведён в листинге. Исходный файл – n_queens.cpp."]
#listing("#include <chrono>\n#include <iostream>\n#include <string>\n#include <thread>\n#include <vector>\n\n// Task: place N queens on an N x N board so that none attacks another.\n// Backtracking puts one queen per row; the busy columns and diagonals are\n// kept in flags, so a check takes O(1). Every placement and removal is\n// drawn until the first solution is found, the rest are only counted.\nstruct Board {\n    int n;\n    std::vector<int> queen;  // queen[r] - column of the queen in row r, -1 if none\n    std::vector<bool> column, mainDiag, sideDiag;\n    long long solutions = 0;\n    int step = 0;\n    int delayMs = 0;\n    bool trace = true;\n};\n\nvoid place(Board& b, int row, int col, bool busy) {\n    b.queen[row] = busy ? col : -1;\n    b.column[col] = busy;\n    b.mainDiag[row - col + b.n - 1] = busy;\n    b.sideDiag[row + col] = busy;\n}\n\nbool attacked(const Board& b, int row, int col) {\n    return b.column[col] || b.mainDiag[row - col + b.n - 1]\n           || b.sideDiag[row + col];\n}\n\nstd::string cellName(int row, int col) {\n    return std::string(1, static_cast<char>('a' + col)) + std::to_string(row + 1);\n}\n\nchar cellChar(const Board& b, int row, int col) {\n    char cell = '.';\n    if (b.queen[row] == col) cell = 'Q';\n    else if (b.queen[row] >= 0 || attacked(b, row, col)) cell = 'x';\n    return cell;\n}\n\nvoid draw(const Board& b, const std::string& title) {\n    if (b.delayMs > 0) std::cout << \"\\033[H\\033[2J\";\n    std::cout << title << '\\n' << \"   \";\n    for (int c = 0; c < b.n; ++c) std::cout << ' ' << static_cast<char>('a' + c);\n    std::cout << '\\n';\n    for (int r = 0; r < b.n; ++r) {\n        std::cout << (r + 1 < 10 ? \"  \" : \" \") << r + 1;\n        for (int c = 0; c < b.n; ++c) std::cout << ' ' << cellChar(b, r, c);\n        std::cout << '\\n';\n    }\n    std::cout << '\\n';\n    if (b.delayMs > 0) {\n        std::cout.flush();\n        std::this_thread::sleep_for(std::chrono::milliseconds(b.delayMs));\n    }\n}\n\nvoid showStep(Board& b, const std::string& action, int row, int col) {\n    if (b.trace) {\n        ++b.step;\n        draw(b, \"Step \" + std::to_string(b.step) + \": \" + action + \" \"\n                + cellName(row, col));\n    }\n}\n\nvoid countSolution(Board& b) {\n    ++b.solutions;\n    if (b.trace) {\n        draw(b, \"Solution found after \" + std::to_string(b.step) + \" steps\");\n        b.trace = false;\n    }\n}\n\nvoid solve(Board& b, int row) {\n    if (row == b.n) {\n        countSolution(b);\n    } else {\n        for (int col = 0; col < b.n; ++col) {\n            if (!attacked(b, row, col)) {\n                place(b, row, col, true);\n                showStep(b, \"put queen on\", row, col);\n                solve(b, row + 1);\n                place(b, row, col, false);\n                showStep(b, \"take queen from\", row, col);\n            }\n        }\n    }\n}\n\nvoid run(int n, int delay) {\n    Board b;\n    b.n = n;\n    b.delayMs = delay;\n    b.queen.assign(n, -1);\n    b.column.assign(n, false);\n    b.mainDiag.assign(2 * n - 1, false);\n    b.sideDiag.assign(2 * n - 1, false);\n    solve(b, 0);\n    if (b.solutions == 0) std::cout << \"No solution, steps: \" << b.step << '\\n';\n    std::cout << \"Total solutions: \" << b.solutions << '\\n';\n}")

#pagebreak(weak: true)

#par[#"Основная функция"]
#listing("int main() {\n    int n = 0, delay = 0;\n    std::cout << \"Board size N (1..12): \" << std::endl;\n    bool ok = (std::cin >> n) && n >= 1 && n <= 12;\n    if (!ok) {\n        std::cerr << \"Expected an integer from 1 to 12.\\n\";\n    } else {\n        std::cout << \"Delay between steps, ms (0 - print steps one after another): \"\n                  << std::endl;\n        ok = (std::cin >> delay) && delay >= 0 && delay <= 5000;\n        if (!ok) std::cerr << \"Expected an integer from 0 to 5000.\\n\";\n        else run(n, delay);\n    }\n    return ok ? 0 : 1;\n}")

#gost-h(2, "2.3", (text: "Визуализация и результаты", body: [Визуализация и результаты]), newpage: true)
#par[#"Программа собрана компилятором g++ с параметрами -std=c++20 -O2 -Wall -Wextra -Wpedantic. При сборке предупреждений не было."]
#par[#"Ниже приведено начало вывода для N = 4 с нулевой задержкой: первые три шага перебора. Первый ферзь поставлен на a1, второй – на c2, после чего в третьей строке не осталось свободных полей, и ферзь с c2 снят."]
#console("Board size N (1..12): \nDelay between steps, ms (0 - print steps one after another): \nStep 1: put queen on a1\n    a b c d\n  1 Q x x x\n  2 x x . .\n  3 x . x .\n  4 x . . x\n\nStep 2: put queen on c2\n    a b c d\n  1 Q x x x\n  2 x x Q x\n  3 x x x x\n  4 x . x x\n\nStep 3: take queen from c2\n    a b c d\n  1 Q x x x\n  2 x x . .\n  3 x . x .\n  4 x . . x")

#par[#"Все 12 шагов перебора для N = 4 перенесены на доски на рисунке 14. Серым отмечены поля под боем."]
#block(breakable: false, width: 100%, above: LEAD + LINE * 0.5, below: LEAD + LINE * 0.5)[
  #grid(columns: 4, column-gutter: 0.4cm, row-gutter: 0.5cm, align: center,
  step-board("Шаг 1: ферзь на a1", ("Qxxx", "xx..", "x.x.", "x..x")),
  step-board("Шаг 2: ферзь на c2", ("Qxxx", "xxQx", "xxxx", "x.xx")),
  step-board("Шаг 3: снят с c2", ("Qxxx", "xx..", "x.x.", "x..x")),
  step-board("Шаг 4: ферзь на d2", ("Qxxx", "xxxQ", "x.xx", "xx.x")),
  step-board("Шаг 5: ферзь на b3", ("Qxxx", "xxxQ", "xQxx", "xxxx")),
  step-board("Шаг 6: снят с b3", ("Qxxx", "xxxQ", "x.xx", "xx.x")),
  step-board("Шаг 7: снят с d2", ("Qxxx", "xx..", "x.x.", "x..x")),
  step-board("Шаг 8: снят с a1", ("....", "....", "....", "....")),
  step-board("Шаг 9: ферзь на b1", ("xQxx", "xxx.", ".x.x", ".x..")),
  step-board("Шаг 10: ферзь на d2", ("xQxx", "xxxQ", ".xxx", ".x.x")),
  step-board("Шаг 11: ферзь на a3", ("xQxx", "xxxQ", "Qxxx", "xx.x")),
  step-board("Шаг 12: ферзь на c4", ("xQxx", "xxxQ", "Qxxx", "xxQx")))
  #v(0.4em)
  #cap(align(center)[Рисунок 14 – Шаги поиска с возвратом для N = 4])
]

#par[#"Поставив ферзя на a1, алгоритм перебирает все продолжения и убеждается, что ни одно из них не приводит к решению (шаги 2–7). На шаге 8 ферзь снимается с a1 и переходит на b1. Дальше перебор идёт без тупиков: b1, d2, a3, c4. Последняя расстановка – первое найденное решение."]
#par[#"На рисунке 15 показано первое решение для N = 8, найденное за 218 шагов. Ферзи стоят на полях a1, e2, h3, f4, c5, g6, b7, d8."]
#block(breakable: false, width: 100%, above: LEAD + LINE * 0.5, below: LEAD + LINE * 0.5)[
  #align(center, board(("Q.......", "....Q...", ".......Q", ".....Q..", "..Q.....", "......Q.", ".Q......", "...Q...."), cell: 9mm, checker: true))
  #v(0.4em)
  #cap(align(center)[Рисунок 15 – Первое решение для N = 8])
]

#par[#"В таблице 1 приведены число шагов до первого решения и общее число решений для N от 1 до 12. При N = 2 и N = 3 решений нет, и программа выводит весь перебор."]
#block(breakable: false, above: LEAD, below: LEAD)[
  #cap[Таблица 1 – Результаты перебора]
  #v(0.3em)
  #cap(table(columns: (1fr, 2fr, 2fr), align: center,
    [N], [Шагов до первого решения], [Всего решений],
    [1], [1], [1], [2], [4], [0], [3], [10], [0], [4], [12], [2], [5], [5], [10], [6], [56], [4], [7], [11], [40], [8], [218], [92], [9], [73], [352], [10], [194], [724], [11], [93], [2680], [12], [510], [14200]))
]

#par[#"Числа решений совпадают с известными значениями последовательности A000170 [3]. Число шагов до первого решения растёт неравномерно: при N = 5 и N = 7 первое решение находится почти без возвратов, а при N = 6 и N = 8 алгоритм много раз отступает."]
#par[#"Режим анимации проверен для N = 5 и N = 8 с задержками 20 и 200 мс: доска перерисовывается на одном месте, после решения выводится итоговое число расстановок. Проверены также недопустимые размер доски и задержка – программа сообщает об ошибке и завершается с кодом 1."]
#gost-h(1, "3", (text: "Выводы", body: [Выводы]), newpage: true)
#par[#"Задача о N ферзях решена поиском с возвратом. Флаги столбцов и диагоналей позволяют проверить поле за постоянное время, а снятие ферзя после рекурсивного вызова восстанавливает состояние доски для следующего варианта. Пошаговый вывод показывает, как алгоритм заходит в тупик, отступает и находит первую расстановку. Программа нашла 92 решения для N = 8 и 14200 решений для N = 12."]
#gost-struct("СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ", toc: true)
#par[#"1. Вирт, Н. Алгоритмы и структуры данных / Н. Вирт ; пер. с англ. Д. Б. Подшивалова. – Москва : ДМК Пресс, 2010. – 272 с. – Текст : непосредственный."]
#par[#"2. ГОСТ 19.701-90 (ИСО 5807-85). Единая система программной документации. Схемы алгоритмов, программ, данных и систем. Обозначения условные и правила выполнения : издание официальное : дата введения 1992-01-01. – Москва : Стандартинформ, 2010. – 23 с."]
#par[#"3. A000170. Number of ways of placing n nonattacking queens on an n X n board // The On-Line Encyclopedia of Integer Sequences : сайт. – URL: https://oeis.org/A000170 (дата обращения: 10.12.2026). – Текст : электронный."]
