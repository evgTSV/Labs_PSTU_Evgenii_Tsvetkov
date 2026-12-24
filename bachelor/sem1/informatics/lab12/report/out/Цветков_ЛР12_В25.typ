#let SIZE = 14pt
#let LEAD = 1.063em      // межстрочный 1.5 (как в Word)
#let SINGLE = 0.488em  // одинарный — для подписей и таблиц
#let LINE = 1.725em  // одна «пустая строка»
#let IND = 1.25cm
#set document(title: "Лабораторная работа № 12. Функции в C++. Численные методы решения уравнений. Вариант 25", author: "Е. Д. Цветков")
#set page(paper: "a4", margin: (left: 30mm, right: 15mm, top: 20mm, bottom: 20mm),
  footer: context {
    let n = counter(page).get().first()
    if n > 1 { align(center, text(size: SIZE, str(n))) }
  }, footer-descent: 35%)
#set text(font: ("Times New Roman", "Liberation Serif"), size: SIZE, lang: "ru", hyphenate: true, fill: black)
#set par(justify: true, leading: LEAD, spacing: LEAD, first-line-indent: (amount: IND, all: true))
#show raw: set text(font: ("Courier New", "Liberation Mono"), size: 10pt)
#show math.equation: set text(font: ("STIX Two Math", "New Computer Modern Math"))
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
#par[#"ПО ЛАБОРАТОРНОЙ РАБОТЕ № 12"]
#par[#"по дисциплине «Информатика», «Основы алгоритмизации и программирования», «Введение в инженерную деятельность»"]
#v(1 * LINE)
#par[#"по теме:"]
#par[#strong[#"ФУНКЦИИ В C++. ЧИСЛЕННЫЕ МЕТОДЫ РЕШЕНИЯ УРАВНЕНИЙ. ВАРИАНТ № 25"]]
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
// Несколько листов одной схемы рядом (соединены соединителями).
#let sheets-figure(files, widths, number, label) = block(
  breakable: false, width: 100%, above: LEAD + LINE * 0.5, below: LEAD + LINE * 0.5,
)[
  #align(center, grid(columns: files.len(), column-gutter: 6mm, align: top,
    ..files.zip(widths).map(((f, w)) => image(f, width: w))))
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
#let console(source) = block(
  breakable: true, width: 100%, above: LEAD, below: LEAD,
  stroke: 0.5pt + black, inset: 6pt,
  {
    set par(justify: false, first-line-indent: 0pt, leading: 0.35em)
    show raw: set text(font: ("Courier New", "Liberation Mono"), size: 10pt)
    raw(source, block: true)
  },
)
#let formula(body, number) = block(above: LEAD + LINE * 0.6, below: LEAD + LINE * 0.6,
  grid(columns: (1fr, auto, 1fr), align: (left, center + horizon, right + horizon), [], body, [(#number)]))
#let where(..rows) = {
  let rs = rows.pos()
  grid(columns: (IND, auto, 1fr), column-gutter: 0.35em, row-gutter: LEAD,
    ..rs.enumerate().map(((k, r)) => ([], if k == 0 [где] else [], [#r.at(0) – #r.at(1)])).flatten())
}
#let tbl(caption, cols, header, rows, size: 12pt) = {
  block(breakable: false, above: LEAD + LINE * 0.5, below: LEAD + LINE * 0.5, {
  block(below: 0.3em, cap[#caption])
  block({
    set text(size: size, hyphenate: true)
    set par(justify: false, first-line-indent: 0pt, leading: SINGLE)
    table(columns: cols, stroke: 0.5pt + black, inset: (x: 4pt, y: 3pt), align: center + horizon,
      table.header(..header), ..rows)
  })
  })
}
#set smartquote(enabled: false)
#gost-toc()

#gost-h(1, "1", (text: "Постановка задачи", body: [Постановка задачи]), newpage: true)

#par[Цель работы – освоить функции с параметрами по умолчанию, функции с переменным числом параметров, перегрузку функций, шаблоны функций и передачу функции в другую функцию через указатель [1].]

#par[Общая постановка задачи:]

#par[1) написать функцию с умалчиваемыми параметрами и показать её вызов с параметрами, заданными явно, с опущенными параметрами и с частью опущенных параметров;]

#par[2) написать функцию с переменным числом параметров и вызвать её с разным числом параметров;]

#par[3) написать перегруженные функции для массивов типа char, int и double и демонстрационную программу для них;]

#par[4) заменить перегруженные функции шаблоном функции и инстанцировать его для типов char, int и double;]

#par[5) решить уравнение методом, указанным в варианте. Уравнение передаётся в функцию решения как параметр с помощью указателя.]

#par[Вариант 25:]

#par[– функция с умалчиваемыми параметрами – печать фамилии, курса и группы;]

#par[– функция с переменным числом параметров – максимальный из элементов в списке параметров, стоящих на чётных местах;]

#par[– перегруженные функции и шаблон функции – удаление элемента с заданным ключом из динамического массива;]

#par[– передача функции как параметра – метод итераций для уравнения]

#formula($x - 2 + sin(1/x) = 0$, "1")

#par[на отрезке [1; 2], точное значение корня 1,3077.]

#par[По заданию отчёта дополнительно уравнение решено методом Ньютона и методом половинного деления. Работа всех трёх методов показана на графиках, результаты сравниваются между собой и с точным значением.]

#gost-h(1, "2", (text: "Анализ задачи", body: [Анализ задачи]), newpage: true)

#gost-h(2, "2.1", (text: "Функция с умалчиваемыми параметрами", body: [Функция с умалчиваемыми параметрами]), newpage: false)

#par[Функция printStudent печатает фамилию, курс и группу. Группа описана структурой Group с полями name (направление), year (год набора) и number (номер группы), как требует методическое указание 1. Все три параметра имеют значения по умолчанию: фамилия Tsvetkov, курс 1, группа ASU-26-1b. Опускать параметры можно только с конца списка, поэтому допустимы вызовы printStudent(), printStudent("Petrov"), printStudent("Sidorova", 3) и вызов со всеми тремя параметрами.]

#gost-h(2, "2.2", (text: "Функция с переменным числом параметров", body: [Функция с переменным числом параметров]), newpage: false)

#par[Функция maxOnEvenPlaces(int count, ...) получает первым параметром количество следующих за ним целых чисел. Числа читаются макросами va\_start, va\_arg и va\_end из заголовка \<cstdarg>. Места нумеруются с единицы, поэтому учитываются второй, четвёртый и следующие чётные параметры. Начальное значение максимума – наименьшее значение типа int. Если чётных мест нет (count \< 2), функция возвращает это значение.]

#gost-h(2, "2.3", (text: "Перегруженные функции и шаблон функции", body: [Перегруженные функции и шаблон функции]), newpage: false)

#par[Удаление выполняется в два шага. Функция findKey ищет индекс первого элемента, равного ключу, и возвращает −1, если такого элемента нет. Функция removeKey выделяет новый массив на один элемент меньше, копирует в него элементы до найденного индекса и после него, освобождает старый массив и записывает в параметр-ссылку указатель на новый. Функция возвращает новый размер массива. Если ключ не найден, массив не меняется.]

#par[Обе функции перегружены для массивов char, int и double. Перегрузки различаются типом параметров. Для double ключ сравнивается с точностью 10#super[−9], а не операцией ==, потому что вещественные значения после вычислений могут отличаться в последних разрядах.]

#par[Шаблоны findKeyT и removeKeyT заменяют три перегрузки одной парой определений с параметром типа T. Они явно инстанцированы для char, int и double (методическое указание 5). Вспомогательные шаблоны makeArray и printArray создают массив из списка инициализации и печатают его.]

#gost-h(2, "2.4", (text: "Решение уравнения", body: [Решение уравнения]), newpage: false)

#par[Левая часть уравнения (1) обозначена F(x) = x − 2 + sin(1/x). Функция F непрерывна на отрезке [1; 2] и меняет на нём знак: F(1) ≈ −0,1585, F(2) ≈ 0,4794. Производная]

#formula($F'(x) = 1 - cos(1\/x) / x^2$, "2")

#par[на отрезке положительна, так как cos(1/x)/x#super[2] ≤ cos 1 ≈ 0,54. Значит, F возрастает и корень на отрезке единственный. График F(x) показан на #box[рисунке 1].]

#report-figure("img/plot_function.svg", 100%, "1", "График функции F(x) = x − 2 + sin(1/x)")

#par[В программе тип указателя на функцию задан как using Func = double (\*)(double). Функции F, dF и phi вычисляют F(x), F′(x) и φ(x). Функции методов iterations, newton и bisection получают их через параметры типа Func. Точность ε = 10#super[−4], это строже требуемых 0,001 и позволяет сравнить результат с точным значением в четырёх знаках.]

#gost-h(3, "2.4.1", (text: "Метод итераций", body: [Метод итераций]), newpage: false)

#par[Уравнение (1) приводится к виду x = φ(x), где]

#formula($phi(x) = 2 - sin(1\/x)$, "3")

#par[Последовательность x#sub[n] = φ(x#sub[n−1]) сходится, если |φ′(x)| ≤ q \< 1 на отрезке. Здесь]

#formula($|phi'(x)| = |cos(1\/x)| / x^2 <= cos 1 approx 0","54 < 1$, "4")

#par[поэтому условие выполнено. Начальное приближение – середина отрезка x#sub[0] = 1,5. Вычисления продолжаются, пока |x#sub[n] − x#sub[n−1]| ≥ ε.]

#gost-h(3, "2.4.2", (text: "Метод Ньютона", body: [Метод Ньютона]), newpage: false)

#par[Следующее приближение – точка пересечения касательной к графику F(x) с осью абсцисс:]

#formula($x_n = x_(n-1) - F(x_(n-1)) / (F'(x_(n-1)))$, "5")

#par[Вторая производная]

#formula($F''(x) = (2x cos(1\/x) - sin(1\/x)) / x^4$, "6")

#par[на отрезке [1; 2] положительна. Начальное приближение должно удовлетворять условию F(x#sub[0])·F″(x#sub[0]) > 0. При x#sub[0] = 2 оно выполнено: F(2) ≈ 0,479, F″(2) ≈ 0,189. Условие окончания то же, что в методе итераций.]

#gost-h(3, "2.4.3", (text: "Метод половинного деления", body: [Метод половинного деления]), newpage: false)

#par[На каждом шаге берётся середина отрезка c = (a + b)/2. Если F(a)·F(c) ≤ 0, корень лежит на [a; c] и b = c, иначе a = c. Деление продолжается, пока длина отрезка b − a не станет меньше ε. Длина отрезка после k шагов равна (b − a)/2#super[k], поэтому нужно 2#super[k] > 10#super[4], k > 13,3, то есть 14 шагов. Результат – середина последнего отрезка.]

#gost-h(2, "2.5", (text: "Блок-схемы", body: [Блок-схемы]), newpage: true)

#par[Блок-схемы выполнены по ГОСТ 19.701-90 [2]. В блоках приведены операторы C++ из листинга. В символе «решение» выход «1» (условие истинно) идёт из левой вершины, выход «0» – из правой. Вызовы функций программы показаны символом «предопределённый процесс», ввод и вывод – символом «данные». Схемы, не помещающиеся на одном листе, разделены на листы и соединены соединителями с буквами.]

#par[Схема алгоритма функции main приведена на #box[рисунке 2].]

#report-figure("img/lab12_main.svg", 52.20mm, "2", "Блок-схема алгоритма функции main")

#par[Схема алгоритма функции demoDefaults приведена на #box[рисунке 3].]

#report-figure("img/lab12_demoDefaults.svg", 64.20mm, "3", "Блок-схема алгоритма функции demoDefaults")

#par[Схема алгоритма функции printStudent приведена на #box[рисунке 4].]

#report-figure("img/lab12_printStudent.svg", 106.20mm, "4", "Блок-схема алгоритма функции printStudent")

#par[Схема алгоритма функции demoVariadic приведена на #box[рисунке 5].]

#report-figure("img/lab12_demoVariadic.svg", 106.20mm, "5", "Блок-схема алгоритма функции demoVariadic")

#par[Схема алгоритма функции maxOnEvenPlaces приведена на #box[рисунке 6].]

#report-figure("img/lab12_maxOnEvenPlaces.svg", 110.02mm, "6", "Блок-схема алгоритма функции maxOnEvenPlaces")

#par[Схема алгоритма функции demoRemove (листы 1 и 2 из 3) приведена на #box[рисунке 7].]

#sheets-figure(("img/lab12_demoRemove_p1.svg", "img/lab12_demoRemove_p2.svg"), (69.72mm, 69.72mm), "7", "Блок-схема алгоритма функции demoRemove (листы 1 и 2 из 3)")

#par[Схема алгоритма функции demoRemove (лист 3 из 3) приведена на #box[рисунке 8].]

#report-figure("img/lab12_demoRemove_p3.svg", 82.20mm, "8", "Блок-схема алгоритма функции demoRemove (лист 3 из 3)")

#par[Схема алгоритма функции findKey для массива char приведена на #box[рисунке 9].]

#report-figure("img/lab12_findKey_char.svg", 97.18mm, "9", "Блок-схема алгоритма функции findKey для массива char")

#par[Схема алгоритма функции findKey для массива int приведена на #box[рисунке 10].]

#report-figure("img/lab12_findKey_int.svg", 97.18mm, "10", "Блок-схема алгоритма функции findKey для массива int")

#par[Схема алгоритма функции findKey для массива double приведена на #box[рисунке 11].]

#report-figure("img/lab12_findKey_double.svg", 145.18mm, "11", "Блок-схема алгоритма функции findKey для массива double")

#par[Схема алгоритма функции removeKey для массива char приведена на #box[рисунке 12].]

#sheets-figure(("img/lab12_removeKey_char_p1.svg", "img/lab12_removeKey_char_p2.svg"), (79.54mm, 79.54mm), "12", "Блок-схема алгоритма функции removeKey для массива char")

#par[Схема алгоритма функции removeKey для массива int приведена на #box[рисунке 13].]

#sheets-figure(("img/lab12_removeKey_int_p1.svg", "img/lab12_removeKey_int_p2.svg"), (79.54mm, 79.54mm), "13", "Блок-схема алгоритма функции removeKey для массива int")

#par[Схема алгоритма функции removeKey для массива double приведена на #box[рисунке 14].]

#sheets-figure(("img/lab12_removeKey_double_p1.svg", "img/lab12_removeKey_double_p2.svg"), (79.62mm, 79.62mm), "14", "Блок-схема алгоритма функции removeKey для массива double")

#par[Схема алгоритма шаблона функции findKeyT приведена на #box[рисунке 15].]

#report-figure("img/lab12_findKeyT.svg", 97.18mm, "15", "Блок-схема алгоритма шаблона функции findKeyT")

#par[Схема алгоритма шаблона функции removeKeyT приведена на #box[рисунке 16].]

#sheets-figure(("img/lab12_removeKeyT_p1.svg", "img/lab12_removeKeyT_p2.svg"), (79.54mm, 79.54mm), "16", "Блок-схема алгоритма шаблона функции removeKeyT")

#par[Схемы алгоритмов шаблонов функций makeArray и printArray приведены на #box[рисунке 17].]

#sheets-figure(("img/lab12_makeArray.svg", "img/lab12_printArray.svg"), (82.20mm, 66.00mm), "17", "Блок-схемы алгоритмов шаблонов функций makeArray и printArray")

#par[Схема алгоритма функции demoEquation приведена на #box[рисунке 18].]

#sheets-figure(("img/lab12_demoEquation_p1.svg", "img/lab12_demoEquation_p2.svg"), (79.46mm, 79.46mm), "18", "Блок-схема алгоритма функции demoEquation")

#par[Схемы алгоритмов функций F, dF и phi приведены на #box[рисунке 19], функций printStep и report – на #box[рисунке 20].]

#sheets-figure(("img/lab12_F.svg", "img/lab12_dF.svg", "img/lab12_phi.svg"), (46.20mm, 58.20mm, 46.20mm), "19", "Блок-схемы алгоритмов функций F, dF и phi")

#sheets-figure(("img/lab12_printStep.svg", "img/lab12_report.svg"), (73.87mm, 84.66mm), "20", "Блок-схемы алгоритмов функций printStep и report")

#par[Схемы алгоритмов функций iterations и newton приведены на #box[рисунке 21].]

#sheets-figure(("img/lab12_iterations.svg", "img/lab12_newton.svg"), (71.32mm, 81.73mm), "21", "Блок-схемы алгоритмов функций iterations и newton")

#par[Схема алгоритма функции bisection приведена на #box[рисунке 22].]

#report-figure("img/lab12_bisection.svg", 114.26mm, "22", "Блок-схема алгоритма функции bisection")

#gost-h(2, "2.6", (text: "Код на C++", body: [Код на C++]), newpage: true)

#par[Текст программы приведён в листинге. Исходный файл – lab12.cpp.]

#listing("#include <cmath>\n#include <cstdarg>\n#include <iomanip>\n#include <initializer_list>\n#include <iostream>\n#include <limits>\n#include <string>\n\n// Variant 25.\n// 1) default parameters: print surname, course and group;\n// 2) variable number of parameters: maximum of the elements\n//    on even places;\n// 3) overloaded functions and 4) function template: remove\n//    the element with a given key from a dynamic array\n//    (char, int, double);\n// 5) iteration method for x - 2 + sin(1/x) = 0 on [1; 2],\n//    exact root 1.3077.\n// Newton's and bisection methods are added for comparison.\n\nstruct Group {\n    std::string name;\n    int year;\n    int number;\n};\n\nvoid printStudent(const std::string& surname = \"Tsvetkov\",\n                  int course = 1,\n                  const Group& group = {\"ASU\", 26, 1}) {\n    std::cout << \"Surname: \" << surname << \", course: \" << course\n              << \", group: \" << group.name << '-' << group.year << '-'\n              << group.number << \"b\\n\";\n}\n\n// count - number of the following int arguments;\n// places are numbered from 1.\nint maxOnEvenPlaces(int count, ...) {\n    va_list args;\n    va_start(args, count);\n    int result = std::numeric_limits<int>::min();\n    for (int place = 1; place <= count; ++place) {\n        int value = va_arg(args, int);\n        if (place % 2 == 0 && value > result) result = value;\n    }\n    va_end(args);\n    return result;\n}")

#listing("int findKey(const char* a, int n, char key) {\n    int pos = -1;\n    for (int i = 0; i < n && pos < 0; ++i)\n        if (a[i] == key) pos = i;\n    return pos;\n}\n\nint findKey(const int* a, int n, int key) {\n    int pos = -1;\n    for (int i = 0; i < n && pos < 0; ++i)\n        if (a[i] == key) pos = i;\n    return pos;\n}\n\nint findKey(const double* a, int n, double key) {\n    int pos = -1;\n    for (int i = 0; i < n && pos < 0; ++i)\n        if (std::fabs(a[i] - key) < 1e-9) pos = i;\n    return pos;\n}\n\n// Removes the first element equal to key; returns the new size.\nint removeKey(char*& a, int n, char key) {\n    int pos = findKey(a, n, key);\n    if (pos >= 0) {\n        char* b = new char[n - 1];\n        for (int i = 0; i < pos; ++i) b[i] = a[i];\n        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];\n        delete[] a;\n        a = b;\n    }\n    return pos >= 0 ? n - 1 : n;\n}\n\nint removeKey(int*& a, int n, int key) {\n    int pos = findKey(a, n, key);\n    if (pos >= 0) {\n        int* b = new int[n - 1];\n        for (int i = 0; i < pos; ++i) b[i] = a[i];\n        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];\n        delete[] a;\n        a = b;\n    }\n    return pos >= 0 ? n - 1 : n;\n}\n\nint removeKey(double*& a, int n, double key) {\n    int pos = findKey(a, n, key);\n    if (pos >= 0) {\n        double* b = new double[n - 1];\n        for (int i = 0; i < pos; ++i) b[i] = a[i];\n        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];\n        delete[] a;\n        a = b;\n    }\n    return pos >= 0 ? n - 1 : n;\n}")

#listing("template <typename T>\nint findKeyT(const T* a, int n, T key) {\n    int pos = -1;\n    for (int i = 0; i < n && pos < 0; ++i)\n        if (a[i] == key) pos = i;\n    return pos;\n}\n\ntemplate <typename T>\nint removeKeyT(T*& a, int n, T key) {\n    int pos = findKeyT(a, n, key);\n    if (pos >= 0) {\n        T* b = new T[n - 1];\n        for (int i = 0; i < pos; ++i) b[i] = a[i];\n        for (int i = pos + 1; i < n; ++i) b[i - 1] = a[i];\n        delete[] a;\n        a = b;\n    }\n    return pos >= 0 ? n - 1 : n;\n}\n\ntemplate int findKeyT<char>(const char*, int, char);\ntemplate int findKeyT<int>(const int*, int, int);\ntemplate int findKeyT<double>(const double*, int, double);\ntemplate int removeKeyT<char>(char*&, int, char);\ntemplate int removeKeyT<int>(int*&, int, int);\ntemplate int removeKeyT<double>(double*&, int, double);\n\ntemplate <typename T>\nvoid printArray(const T* a, int n) {\n    std::cout << '[';\n    for (int i = 0; i < n; ++i) std::cout << (i ? \" \" : \"\") << a[i];\n    std::cout << \"]\\n\";\n}\n\ntemplate <typename T>\nT* makeArray(std::initializer_list<T> values) {\n    T* a = new T[values.size()];\n    int i = 0;\n    for (T v : values) a[i++] = v;\n    return a;\n}")

#listing("// ------------------------------------------------------ equation\nusing Func = double (*)(double);\n\ndouble F(double x) { return x - 2 + std::sin(1 / x); }\ndouble dF(double x) { return 1 - std::cos(1 / x) / (x * x); }\ndouble phi(double x) { return 2 - std::sin(1 / x); }\n\nvoid printStep(int n, double x) {\n    std::cout << std::setw(4) << n << std::setw(12) << x << '\\n';\n}\n\ndouble iterations(Func f, double x0, double eps, int& steps) {\n    double prev = x0, x = f(x0);\n    steps = 1;\n    printStep(steps, x);\n    while (std::fabs(x - prev) >= eps) {\n        prev = x;\n        x = f(prev);\n        ++steps;\n        printStep(steps, x);\n    }\n    return x;\n}\n\ndouble newton(Func f, Func df, double x0, double eps, int& steps) {\n    double prev = x0, x = x0 - f(x0) / df(x0);\n    steps = 1;\n    printStep(steps, x);\n    while (std::fabs(x - prev) >= eps) {\n        prev = x;\n        x = prev - f(prev) / df(prev);\n        ++steps;\n        printStep(steps, x);\n    }\n    return x;\n}\n\ndouble bisection(Func f, double a, double b, double eps, int& steps) {\n    steps = 0;\n    while (b - a >= eps) {\n        double c = (a + b) / 2;\n        ++steps;\n        printStep(steps, c);\n        if (f(a) * f(c) <= 0) b = c;\n        else a = c;\n    }\n    return (a + b) / 2;\n}\n\nvoid report(const std::string& method, double root, int steps) {\n    const double exact = 1.3077;\n    std::cout << method << \": x = \" << root << \", steps = \" << steps\n              << \"\\n    F(x) = \" << std::scientific << F(root)\n              << \", |x - 1.3077| = \" << std::fabs(root - exact)\n              << std::fixed << \"\\n\\n\";\n}")

#listing("void demoDefaults() {\n    std::cout << \"1. Default parameters\\n\";\n    printStudent(\"Ivanov\", 2, {\"IVT\", 25, 2});\n    printStudent();\n    printStudent(\"Petrov\");\n    printStudent(\"Sidorova\", 3);\n}\n\nvoid demoVariadic() {\n    std::cout << \"\\n2. Variable number of parameters\\n\";\n    std::cout << \"max(5, 1, 9, 3, 7) on even places = \"\n              << maxOnEvenPlaces(5, 5, 1, 9, 3, 7) << '\\n';\n    std::cout << \"max(4, -8, 6, -2) on even places = \"\n              << maxOnEvenPlaces(4, 4, -8, 6, -2) << '\\n';\n    std::cout << \"max(10, 20) on even places = \"\n              << maxOnEvenPlaces(2, 10, 20) << '\\n';\n    std::cout << \"max(1, 15, 2, 4, 3, 11, 8) on even places = \"\n              << maxOnEvenPlaces(7, 1, 15, 2, 4, 3, 11, 8) << '\\n';\n}\n\nvoid demoRemove() {\n    std::cout << \"\\n3. Overloaded functions: remove by key\\n\";\n    char* c = makeArray({'k', 'e', 'y', 'b', 'o', 'a', 'r', 'd'});\n    int nc = removeKey(c, 8, 'b');\n    printArray(c, nc);\n    int* i = makeArray({4, -2, 7, 0, 7, 3});\n    int ni = removeKey(i, 6, 7);\n    printArray(i, ni);\n    double* d = makeArray({1.5, 2.25, -0.5, 3.75});\n    int nd = removeKey(d, 4, 2.25);\n    printArray(d, nd);\n    nd = removeKey(d, nd, 9.0);\n    printArray(d, nd);\n\n    std::cout << \"\\n4. Function template: remove by key\\n\";\n    nc = removeKeyT(c, nc, 'y');\n    printArray(c, nc);\n    ni = removeKeyT(i, ni, 4);\n    printArray(i, ni);\n    nd = removeKeyT(d, nd, -0.5);\n    printArray(d, nd);\n    delete[] c;\n    delete[] i;\n    delete[] d;\n}\n\nvoid demoEquation() {\n    std::cout << \"\\n5. x - 2 + sin(1/x) = 0 on [1; 2], eps = 1e-4\\n\";\n    std::cout << std::fixed << std::setprecision(6);\n    const double a = 1, b = 2, eps = 1e-4;\n    int steps = 0;\n    std::cout << \"Iteration method, x = 2 - sin(1/x), x0 = 1.5\\n\";\n    double x = iterations(phi, (a + b) / 2, eps, steps);\n    report(\"Iterations\", x, steps);\n    std::cout << \"Newton's method, x0 = 2\\n\";\n    x = newton(F, dF, b, eps, steps);\n    report(\"Newton\", x, steps);\n    std::cout << \"Bisection method\\n\";\n    x = bisection(F, a, b, eps, steps);\n    report(\"Bisection\", x, steps);\n}")

#pagebreak(weak: true)

#par[Основная функция]

#listing("int main() {\n    demoDefaults();\n    demoVariadic();\n    demoRemove();\n    demoEquation();\n    return 0;\n}")

#gost-h(2, "2.7", (text: "Результаты работы программы", body: [Результаты работы программы]), newpage: true)

#par[Программа собрана компилятором g++ с параметрами -std=c++20 -O2 -Wall -Wextra -Wpedantic. При сборке предупреждений не было. Программа не требует ввода, все тестовые данные заданы в функциях demo. Вывод первых четырёх заданий:]

#console("1. Default parameters\nSurname: Ivanov, course: 2, group: IVT-25-2b\nSurname: Tsvetkov, course: 1, group: ASU-26-1b\nSurname: Petrov, course: 1, group: ASU-26-1b\nSurname: Sidorova, course: 3, group: ASU-26-1b\n\n2. Variable number of parameters\nmax(5, 1, 9, 3, 7) on even places = 3\nmax(4, -8, 6, -2) on even places = -2\nmax(10, 20) on even places = 20\nmax(1, 15, 2, 4, 3, 11, 8) on even places = 15\n\n3. Overloaded functions: remove by key\n[k e y o a r d]\n[4 -2 0 7 3]\n[1.5 -0.5 3.75]\n[1.5 -0.5 3.75]\n\n4. Function template: remove by key\n[k e o a r d]\n[-2 0 7 3]\n[1.5 3.75]\n")

#par[Функция printStudent при вызове без параметров напечатала значения по умолчанию, при вызове с одним и двумя параметрами – заданные фамилию и курс и группу по умолчанию. Функция maxOnEvenPlaces для списка 5, 1, 9, 3, 7 сравнила числа 1 и 3 на втором и четвёртом местах и вернула 3. Для списка из семи чисел на чётных местах стоят 15, 4 и 11, результат 15.]

#par[Перегруженные функции удалили 'b' из массива символов, первую из двух семёрок из массива int и 2.25 из массива double. Удаление отсутствующего ключа 9.0 массив не изменило. Шаблон removeKeyT, инстанцированный для тех же трёх типов, продолжил удаление из уже уменьшенных массивов.]

#pagebreak(weak: true)

#par[Вывод задания 5 – последовательные приближения трёх методов и итог каждого метода:]

#console("5. x - 2 + sin(1/x) = 0 on [1; 2], eps = 1e-4\nIteration method, x = 2 - sin(1/x), x0 = 1.5\n   1    1.381630\n   2    1.337776\n   3    1.320186\n   4    1.312915\n   5    1.309874\n   6    1.308595\n   7    1.308056\n   8    1.307829\n   9    1.307733\nIterations: x = 1.307733, steps = 9\n    F(x) = 4.044714e-05, |x - 1.3077| = 3.268898e-05\n\nNewton's method, x0 = 2\n   1    1.385828\n   2    1.309636\n   3    1.307664\n   4    1.307663\nNewton: x = 1.307663, steps = 4\n    F(x) = 3.854694e-13, |x - 1.3077| = 3.728432e-05\n\nBisection method\n   1    1.500000\n   2    1.250000\n   3    1.375000\n   4    1.312500\n   5    1.281250\n   6    1.296875\n   7    1.304688\n   8    1.308594\n   9    1.306641\n  10    1.307617\n  11    1.308105\n  12    1.307861\n  13    1.307739\n  14    1.307678\nBisection: x = 1.307648, steps = 14\n    F(x) = -8.676419e-06, |x - 1.3077| = 5.229492e-05")

#par[Приближения всех методов сведены в #box[таблицу 1]. Для метода половинного деления указана середина c#sub[k] отрезка на шаге k.]

#tbl("Таблица 1 – Последовательные приближения к корню", (1fr, 2fr, 2fr, 2.4fr), ([Шаг], [Метод итераций $x_n$], [Метод Ньютона $x_n$], [Метод половинного деления $c_k$]), ([1], [1,381630], [1,385828], [1,500000], [2], [1,337776], [1,309636], [1,250000], [3], [1,320186], [1,307664], [1,375000], [4], [1,312915], [1,307663], [1,312500], [5], [1,309874], [–], [1,281250], [6], [1,308595], [–], [1,296875], [7], [1,308056], [–], [1,304688], [8], [1,307829], [–], [1,308594], [9], [1,307733], [–], [1,306641], [10], [–], [–], [1,307617], [11], [–], [–], [1,308105], [12], [–], [–], [1,307861], [13], [–], [–], [1,307739], [14], [–], [–], [1,307678],))

#par[Работа метода итераций показана на #box[рисунке 23]. Приближения образуют «лестницу» между графиком y = φ(x) и прямой y = x. Наклон φ(x) у корня около 0,42, поэтому каждый шаг уменьшает погрешность примерно в 2,4 раза и ступени быстро становятся мелкими. Справа показан увеличенный фрагмент у корня.]

#report-figure("img/plot_iterations.svg", 100%, "23", "Метод итераций: x = 2 − sin(1/x), x₀ = 1,5")

#par[На #box[рисунке 24] показаны касательные метода Ньютона. Из точки x#sub[0] = 2 касательная пересекает ось абсцисс в x#sub[1] ≈ 1,386, следующая – в x#sub[2] ≈ 1,3096. Так как функция выпукла вниз (F″ > 0), все приближения подходят к корню справа. Третья касательная на графике уже неотличима от кривой.]

#report-figure("img/plot_newton.svg", 100%, "24", "Метод Ньютона: касательные к графику F(x), x₀ = 2")

#par[Метод половинного деления показан на #box[рисунке 25]. Вверху – первые четыре середины c#sub[k] на графике F(x), внизу – отрезки [a#sub[k]; b#sub[k]] после каждого шага. Каждый отрезок вдвое короче предыдущего и содержит корень.]

#report-figure("img/plot_bisection.svg", 100%, "25", "Метод половинного деления: середины и отрезки, содержащие корень")

#par[На #box[рисунке 26] сравнивается скорость сходимости: погрешность |x#sub[n] − x\*| в логарифмическом масштабе в зависимости от номера шага. Здесь x\* ≈ 1,3076627 – корень, найденный с точностью машинного числа. У метода итераций и метода половинного деления погрешность убывает в среднем в постоянное число раз за шаг (линейная сходимость, прямая на графике), у метода Ньютона число верных знаков на каждом шаге примерно удваивается (квадратичная сходимость). Погрешность метода половинного деления убывает неравномерно, потому что середина отрезка может случайно оказаться ближе к корню или дальше от него.]

#report-figure("img/plot_convergence.svg", 100%, "26", "Сходимость трёх методов")

#par[Итоги сведены в #box[таблицу 2].]

#tbl("Таблица 2 – Сравнение методов при ε = 0,0001", (2.6fr, 1.5fr, 1fr, 1.6fr, 1.6fr), ([Метод], [Найденный корень], [Число шагов], [$F(x)$], [$|x - "1,3077"|$]), (
  [Метод итераций (вариант 25)], [1,307733], [9], [$"4,04" dot 10^(-5)$], [$"3,3" dot 10^(-5)$],
  [Метод Ньютона], [1,307663], [4], [$"3,85" dot 10^(-13)$], [$"3,7" dot 10^(-5)$],
  [Метод половинного деления], [1,307648], [14], [$-"8,68" dot 10^(-6)$], [$"5,2" dot 10^(-5)$],
))

#par[Все три метода нашли корень, совпадающий с точным значением 1,3077 в пределах заданной точности: отличие не превышает 6·10#super[−5]. Само значение 1,3077 округлено до четырёх знаков, поэтому разница 3,7·10#super[−5] у метода Ньютона, у которого невязка F(x) ≈ 4·10#super[−13], объясняется именно округлением точного значения.]

#gost-h(1, "3", (text: "Выводы", body: [Выводы]), newpage: true)

#par[Реализованы функция с параметрами по умолчанию, функция с переменным числом параметров, три перегруженные функции удаления элемента по ключу и заменяющий их шаблон, инстанцированный для char, int и double. Все способы вызова проверены.]

#par[Уравнение x − 2 + sin(1/x) = 0 решено методом итераций, функция φ(x) передана в функцию решения через указатель. Найден корень 1,307733 за 9 шагов, что совпадает с точным значением 1,3077. Для сравнения тем же способом передачи функции уравнение решено методами Ньютона (4 шага) и половинного деления (14 шагов). Метод Ньютона сходится быстрее всех, но требует производной и правильного выбора начального приближения. Метод половинного деления самый медленный, но надёжный: ему достаточно непрерывности функции и смены знака на концах отрезка. Метод итераций занимает промежуточное положение, его скорость определяется величиной |φ′(x)| у корня.]

#gost-struct("СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ", toc: true)

#par[#"1. Викентьева, О. Л. Программирование на языке С++ : лабораторный практикум для студентов специальности АСУ / О. Л. Викентьева, О. А. Полякова. – Пермь : ПГТУ, 2003. – Текст : непосредственный."]

#par[#"2. ГОСТ 19.701-90 (ИСО 5807-85). Единая система программной документации. Схемы алгоритмов, программ, данных и систем. Обозначения условные и правила выполнения : издание официальное : дата введения 1992-01-01. – Москва : Стандартинформ, 2010. – 23 с."]
