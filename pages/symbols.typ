#import "../layouts/document.typ": page-style
#import "../utils/typography.typ": fonts, size, rhythm

#let symbols(entries: (), body: none) = {
  page-style(numbering: "I", header: [符号说明])[
    #heading(numbering: none, outlined: false)[符号说明]
    // 标题段后 18 磅：五号说明文字的首行与参考文献首条同位；直接接表格时表格上沿距标题网格行 18 磅。
    #v(if body != none { -2.01pt } else { -7.62pt })
    #set text(font: fonts.song + fonts.en, size: size.wu)
    #set par(
      first-line-indent: rhythm.no-indent,
      leading: rhythm.compact-leading,
      spacing: rhythm.compact-spacing,
      justify: true,
    )
    #if body != none {
      body
      parbreak()
    }
    #if entries.len() > 0 {
      table(
        columns: (auto, 1fr),
        column-gutter: 2em,
        align: left + top,
        stroke: none,
        inset: (x: 0pt, y: 6pt),
        table.header(
          [#text(font: fonts.hei)[符号]],
          [#text(font: fonts.hei)[说明]],
        ),
        ..entries.map(e => (e.at(0), e.at(1))).flatten()
      )
    }
    #pagebreak()
  ]
}
