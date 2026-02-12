// Величина абзацного отступа
#let indent_value = 2em
// Убрать абзацный отступ по требованию
#let noindent = h(-indent_value)
// Межстрочный интервал
#let spacing = 1.15em
// Размер шрифта
#let fontsize = 14pt


#let labreport(
  theme: [],
  author: [],
  group: [],
  teacher: [],
  doc
) = {
  set text(
    font: "STIX Two Text",
    lang: "ru",
    size: fontsize,
  )

  set page(
    paper: "a4",
    margin: (
      left: 2.5cm,
      right: 1cm,
      rest: 1.5cm
    ),
    footer: context {
      let page_num = counter(page).get().first()
      if page_num == 1 {
        align(center)[Москва, #datetime.today().year()]
      } else {
        align(center)[#counter(page).display("1")]
      }
    }
  )

  place(
    top + center,
    float: true,
    scope: "parent",
    {
      grid(
        columns: (1fr, 4fr),
        align: (center, center),
        [#image("лого.png", width: 67%)],
        text(size: 12pt)[
          \
          *Федеральное государственное автономное образовательное учреждение высшего образования «Московский государственный технический университет имени Н.Э. Баумана \
          (национальный исследовательский университет)»*
        ],
      )

      v(2cm)
      align(left)[
        #upper([Факультет])
        "Специальное машиностроение" \
        
        #upper([Кафедра])
        "Ракетные и импульсные системы"
      ]
      
      v(3cm)
      
      text(size: 16pt, tracking: 2pt)[
        #align(center)[#upper[
          *Отчёт по лабораторной работе*
        ] \
        #smallcaps()[*на тему:*]
      ]]

      v(2em)
      par(justify: false)[#text(size: 16pt)[
        «#smallcaps(theme)»
      ]]

      v(3cm)
      grid(
        columns: (8.5cm,3cm,21cm-8.5cm-3cm-2.5cm-1cm),
        align: (left, center, left),
        row-gutter: 3em,
        column-gutter: 0.5em,
        [Выполнил студент группы #upper(group)],[\_\_\_\_\_\_\_\_\_\_\_\_\_],[#author],
        [Преподаватель:],[\_\_\_\_\_\_\_\_\_\_\_\_\_],[#teacher],
        [Оценка: \_\_\_\_\_\_\_\_\_\_\_\_\_]
      )
    }
  )

  
  pagebreak()


  // Списки
  // - нумерованные
  set enum(
    numbering: "1.",
    indent: indent_value,
    body-indent: 1em
  )
  // - маркированные
  set list(
    indent: indent_value,
    body-indent: 1em,
  )

  // Настройка абзацев
  set par(
    first-line-indent: (amount: indent_value, all: true),
    justify: true,
    leading: spacing,
    spacing: spacing,
  )

  // Заголовки
  show heading: set text(size: fontsize)
  show heading: set align(center)
  show heading: set par(justify: false)
  show heading: set block(above: 1.5em, below: 1.15em)
  
  // Формат ссылок на формулы, рисунки, таблицы
  show ref: it => {
    let el = it.element
    if el == none { return it }
    
    if el.func() == figure {
      let loc = el.location()
      // Выбираем счетчик в зависимости от типа фигуры
      let kind = el.kind
      let nums = counter(figure.where(kind: kind)).at(loc)
      
      return link(loc, numbering(el.numbering, ..nums))
    }
    
    // Ссылки на уравнения
    if el.func() == math.equation {
      let loc = el.location()
      return link(loc, numbering(el.numbering, ..counter(math.equation).at(loc)))
    }
    
    it
  }

  // Рисунки (figure)
  show figure: set block(
    above: spacing + 0.5em, 
    below: spacing + 0.5em
  )
  // Настройка подписи для таблиц
  show figure.where(kind: table): set figure.caption(position: top)
  // Единый стиль оформления подписи рисунков и таблиц
  show figure.caption: it => {
    if it.kind == table {
      // Стиль для ТАБЛИЦ: Номер справа курсивом, текст по центру
      grid(
        columns: (1fr),
        row-gutter: 0.5em,
        align(right)[_#it.supplement #context it.counter.display(it.numbering)_],
        align(center)[#it.body]
      )
    } else {
      // Стиль для РИСУНКОВ (по умолчанию): снизу по центру
      set align(center)
      block[
        *#it.supplement #context it.counter.display(it.numbering)*. #it.body
      ]
    }
  }

  // Математика
  // Шрифт
  show math.equation: set text(font: "STIX Two Math")
  // Межстрочные интервалы
  show math.equation: set block(
    above: spacing + 0.35em,
    below: spacing + 0.35em
  )
  // Замена десятичного разделителя: "." → ","
  show math.equation: it => {
    show regex("\d+\.\d+"): it => {
      show ".": {","+h(0pt)}
      it
    }
    it
  }
  // Прямое начертание для греческих символов
  show math.equation: it => {
    show regex("[\u{0370}-\u{03FF}]"): math.upright
    it
  }

  // Цвет гиперссылок
  // show link: set text(fill: black)
  
  doc
}
