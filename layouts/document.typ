#import "@preview/itemize:0.2.0" as el
#import "@preview/i-figured:0.2.4" as i-figured
#import "../utils/typography.typ": fonts, size, rhythm
#import "../utils/metadata.typ": get
#import "../utils/heading.typ": current-heading, heading-numbering, heading-text
#import "../utils/text.typ": cjk-fake-bold

// 竖向版式按学校 Word 示例换算（在《写作参考示例》PDF 上实测基线位置）。
// Word 上边距 2.54cm（72pt），正文固定行距 20 磅、基线在行顶下 16pt，续页首行基线为 88.08pt；
// Typst 的行框顶在基线上 0.7em（小四 8.4pt），所以版心上边距取 88.08 - 8.4 = 79.68pt。
// 这样续页首行、页首自然分页的节标题都与 Word 同位，每页同样排 34 行；目录、参考文献等
// 跨页内容的续页也从同一位置开始。页眉线保持在 71.72pt（示例为 71.28pt）。
#let page-top-margin = 79.68pt
#let header-rule-y = 71.72pt

// 标题单倍行距时落在 15.6pt 的文档网格上，每行占两格 31.2pt。Typst 中用固定的
// top-edge / bottom-edge 复现这个行框：基线以下统一 9.68pt，基线以上各级不同。
// 页首章标题：Word 在手动分页后保留段前 24 磅，基线位于 117.14pt（Arial 的 ABSTRACT 为 117.60pt）。
#let title-box = (
  bottom: 9.68pt,
  top: 31.2pt - 9.68pt,                                  // 章标题行框高 31.2pt，多行时行距同 Word
  inset: 117.14pt - page-top-margin - (31.2pt - 9.68pt), // 版心顶到章标题行框顶
)

// 页码（指南：宋体五号居中）基线与示例正文页相同，在页面顶边下 797.28pt：Word 页脚距边界 1.5cm，
// 基线在其上方一个西文下伸处。Typst 页脚行框顶在基线上 0.7em，由此反推页脚下沉量（约 20.04pt）。
#let page-number-descent = 797.28pt - (297mm - 2.54cm) - 0.7 * size.wu

#let page-style(numbering: none, header: current-heading(), header-font: fonts.song, top-margin: page-top-margin, header-ascent: auto, footer-descent: page-number-descent, body) = {
  let header-ascent = if header-ascent == auto { top-margin - header-rule-y } else { header-ascent }
  set page(
    paper: "a4",
    margin: (
      top: top-margin,
      bottom: 2.54cm,
      left: 3.17cm,
      right: 3.17cm,
    ),
    header-ascent: header-ascent,
    footer-descent: footer-descent,
    header: if header == none {
      none
    } else {
      block(width: 100%)[
        #align(center, text(font: header-font, size: size.wu)[#header])
        #v(-6.8pt)
        #line(length: 100%, stroke: 0.5pt)
      ]
    },
    footer: if numbering == none {
      none
    } else {
      align(center, text(font: fonts.song, size: size.wu)[
        #context counter(page).display(numbering)
      ])
    },
  )

  body
}

#let tongji-thesis(info: (:), body) = {
  set document(title: get(info, "title"), author: get(info, "author"))
  set text(
    font: fonts.song + fonts.en,
    size: size.xiaosi,
    lang: "zh",
    region: "cn",
    top-edge: 0.7em,
    bottom-edge: -0.3em,
  )
  set par(
    justify: true,
    first-line-indent: rhythm.body-indent,
    leading: rhythm.body-leading,
    spacing: rhythm.body-spacing,
  )
  set heading(numbering: heading-numbering)
  // 加粗：中文字体没有粗体字重，strong 与 weight: "bold" 中的中文改用描边伪粗体（见 utils/text.typ）。
  show strong: cjk-fake-bold
  show text.where(weight: "bold"): cjk-fake-bold
  show: el.default-enum-list
  show heading: i-figured.reset-counters
  // 图、表、公式按“章号.序号”编号，与同济写作参考示例一致（图3.2、式（3.2））；
  // 附录标题不编号，附录内改用附录字母（表D.1），不沿用最后一章的章号。
  let _number-prefix(loc) = {
    let appendix-number = counter("appendix").at(loc).at(0, default: 0)
    if appendix-number > 0 {
      numbering("A", appendix-number)
    } else {
      str(counter(heading).at(loc).at(0, default: 0))
    }
  }
  let _item-numbering(loc, wrap: n => n) = {
    let prefix = _number-prefix(loc)
    (..nums) => wrap(prefix + "." + str(nums.pos().last()))
  }
  show math.equation.where(block: true): it => i-figured.show-equation(
    it,
    numbering: _item-numbering(it.location(), wrap: n => "(" + n + ")"),
  )
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure(gap: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))

  let _auto-figure-kind(kind) = type(kind) == str and kind.starts-with("i-figured-")
  let _figure-kind-name(kind) = if type(kind) == str { kind } else { repr(kind) }
  let _caption-before = 6pt
  let _caption-after = 12pt

  show figure: it => {
    if _auto-figure-kind(it.kind) {
      it
    } else {
      let kind-name = _figure-kind-name(it.kind)
      block(
        width: 100%,
        above: rhythm.body-spacing + if kind-name == "table" { _caption-before } else { 0pt },
        below: rhythm.body-spacing + if kind-name == "table" { 0pt } else { _caption-after },
      )[
        #i-figured.show-figure(it, numbering: _item-numbering(it.location()))
      ]
    }
  }

  let _figure-reference-text(it) = context {
    let element = it.element
    if element == none or type(element) != content {
      it
    } else if element.func() == heading and element.level == 1 {
      let target-label = str(it.target)
      let ref-text = if target-label.starts-with("app:") {
        let nums = counter("appendix").at(element.location())
        let appendix_number = nums.at(0, default: 0)
        [附录#numbering("A", appendix_number)]
      } else {
        let nums = counter(heading).at(element.location())
        let chapter_number = nums.at(0, default: 0)
        [第 #str(chapter_number) 章]
      }
      link(element.location())[#text(font: fonts.song + fonts.en, size: size.xiaosi)[#ref-text]]
    } else if element.func() != figure {
      it
    } else {
      let kind-name = _figure-kind-name(element.kind)
      let supplement = if kind-name == "image" {
        [图]
      } else if kind-name == "table" {
        [表]
      } else {
        none
      }
      if supplement == none {
        it
      } else {
        let figured-kind = "i-figured-" + repr(element.kind)
        let figure-numbers = counter(figure.where(kind: figured-kind)).at(element.location())
        // The counter value at the original figure location is the value
        // before i-figured steps the rewritten figure counter.
        let item_number = figure-numbers.at(0, default: 0) + 1
        let ref_number = _number-prefix(element.location()) + "." + str(item_number)
        text(font: fonts.song + fonts.en, size: size.xiaosi)[#supplement #ref_number]
      }
    }
  }

  show ref: _figure-reference-text

  show figure.caption: it => {
    set par(first-line-indent: rhythm.no-indent, leading: rhythm.single-leading, spacing: rhythm.no-spacing)
    align(center)[#text(font: fonts.song + fonts.en, size: size.wu)[#it]]
  }

  // 节标题的段前/段后由 Word 示例换算而来（基线到基线实测）：章标题→正文 44.08pt、章标题→一级节标题
  // 55.20pt、正文→一级节标题 49.12pt、一级节标题→正文 32.08pt、一级节标题→二级节标题 42.70pt、
  // 二级节标题→正文 37.44pt、正文→二级节标题 36.62pt；页首自然分页时一级、二级节标题基线为
  // 93.12pt、92.62pt。Typst 中段落与标题块之间只取标题块自身的 above/below，相邻两个标题块取
  // 二者较大值，页首的 above 自动失效（与 Word 自然分页后段前不生效一致）。
  let heading-spacing = (
    level-1-after: 26pt,
    level-2-top: 93.12pt - page-top-margin,
    level-2-before: 32.08pt,
    level-2-after: 14pt,
    level-3-top: 92.62pt - page-top-margin,
    level-3-before: 20.08pt,
    level-3-after: 19.36pt,
  )
  let heading-par = (top) => (
    first-line-indent: rhythm.no-indent,
    leading: 31.2pt - top - title-box.bottom,
    spacing: rhythm.no-spacing,
    justify: false,
  )

  show heading.where(level: 1): it => {
    // The custom level-1 renderer below consumes the original heading, so the
    // earlier generic `show heading: i-figured.reset-counters` rule does not
    // reliably run for chapter headings. Reset i-figured counters explicitly
    // here to keep figure/table/equation numbering chapter-local.
    i-figured.reset-counters(it, return-orig-heading: false)
    // 一级标题（各章、摘要、目录、参考文献、附录、致谢等）总在新页页首：黑体三号加粗居中，
    // 加粗由全局伪粗体规则完成（标题默认粗体，中文描边 0.44pt，与示例一致）。
    block(above: 0pt, below: heading-spacing.level-1-after, inset: (top: title-box.inset), breakable: false, width: 100%)[
      #set text(top-edge: title-box.top, bottom-edge: -title-box.bottom)
      #set par(..heading-par(title-box.top))
      #align(center)[
        #text(font: fonts.hei-cn, size: size.san)[
          #heading-text(it)
        ]
      ]
    ]
  }

  show heading.where(level: 2): it => {
    // 一级节标题：黑体小三，不加粗。
    block(above: heading-spacing.level-2-before, below: heading-spacing.level-2-after, breakable: false, width: 100%)[
      #set text(top-edge: heading-spacing.level-2-top, bottom-edge: -title-box.bottom, weight: "regular")
      #set par(..heading-par(heading-spacing.level-2-top))
      #text(font: fonts.hei-cn, size: size.xiaosan)[#heading-text(it)]
    ]
  }

  show heading.where(level: 3): it => {
    // 二级节标题：黑体四号，不加粗。
    block(above: heading-spacing.level-3-before, below: heading-spacing.level-3-after, breakable: false, width: 100%)[
      #set text(top-edge: heading-spacing.level-3-top, bottom-edge: -title-box.bottom, weight: "regular")
      #set par(..heading-par(heading-spacing.level-3-top))
      #text(font: fonts.hei-cn, size: size.si)[#heading-text(it)]
    ]
  }

  show heading.where(level: 4): it => {
    // 四级标题为小四宋体加粗（与正文同字号），其上下段落间隔与正文段间距一致（8pt）。
    block(above: rhythm.body-spacing, below: rhythm.body-spacing, breakable: false, width: 100%)[
      #set par(first-line-indent: rhythm.no-indent, leading: rhythm.heading-leading, spacing: rhythm.no-spacing, justify: false)
      #text(font: fonts.song, size: size.xiaosi, weight: "bold")[#heading-text(it)]
    ]
  }

  show table.cell: set text(size: size.wu)

  // 三线表格式：顶线1pt，表头下0.5pt，底线1pt
  set table(
    stroke: (_, y) => (
      top: if y == 0 { 1pt } else if y == 1 { 0.5pt } else { 0pt },
      bottom: if y == 0 { 0.5pt } else { 1pt },
    ),
  )

  body
}
