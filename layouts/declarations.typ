#import "document.typ": page-style
#import "../utils/typography.typ": fonts, size, rhythm
#import "../utils/metadata.typ": get

#let statement-title(title) = {
  block(width: 100%, above: 0pt, below: 16pt, breakable: false)[
    #set par(first-line-indent: rhythm.no-indent, leading: rhythm.single-leading, spacing: rhythm.no-spacing)
    #align(center)[
      #text(font: fonts.hei, size: size.xiaoer, weight: "bold")[#title]
    ]
  ]
}

#let statement-body(body) = {
  set text(font: fonts.song + fonts.en, size: size.si)
  set par(
    first-line-indent: rhythm.body-indent,
    leading: rhythm.statement-leading,
    spacing: rhythm.statement-spacing,
    justify: true,
  )
  body
}

#let declaration-title(title) = {
  block(width: 100%, above: 0pt, below: 0pt, inset: (top: 90pt - 72pt - 0.7 * size.xiaoer), breakable: false)[
    #set par(first-line-indent: rhythm.no-indent, leading: rhythm.single-leading, spacing: rhythm.no-spacing, justify: false)
    #align(center)[
      #text(font: fonts.hei, size: size.xiaoer, weight: "bold")[#title]
    ]
  ]
}

#let declaration-body(leading: rhythm.declaration-leading, body) = {
  set text(font: fonts.song + fonts.en, size: size.si)
  set par(
    first-line-indent: rhythm.body-indent,
    leading: leading,
    spacing: rhythm.no-spacing,
    justify: true,
  )
  body
}

#let signature-blank(width: 4em) = {
  box(width: width, height: 0.85em, baseline: -0.08em, stroke: (bottom: 0.6pt + black))[]
}

// 原创性声明与版权使用授权书同页排版。竖向位置按《写作参考示例》第 22 页实测的基线间距复现，
// 不再用弹性空白：标题黑体小二加粗；原创性声明正文行距 25.44pt，授权书正文与选项行距 27.24pt；
// 签名、日期的缩进与“年 月 日”之间的空格同示例。题目较长时与 Word 一样会把签名区挤到下一页。
#let declaration-statements(info) = {
  // 小四号正文行框：基线上 0.7em、基线下 0.3em；v() 只需补足两行行框之间的空白。
  let gap(baseline-delta, above: size.si, below: size.si) = v(baseline-delta - 0.3 * above - 0.7 * below)
  let label(body) = text(font: fonts.song, size: size.si, weight: "bold", body)
  let date-row(gaps) = label[日期：#h(gaps.at(0))年#h(gaps.at(1))月#h(gaps.at(2))日]
  // 方框用宋体字形（Times New Roman 里的“□”明显偏小）。
  let box-mark = text(font: fonts.song.slice(1))[□]

  pagebreak()
  page-style(numbering: "1", header: none, top-margin: 2.54cm)[
    #set text(font: fonts.song + fonts.en, size: size.si)
    #set par(first-line-indent: rhythm.no-indent, spacing: rhythm.no-spacing, justify: false)

    #declaration-title[同济大学学位论文原创性声明]
    #gap(39.84pt, above: size.xiaoer)
    #declaration-body(leading: 25.44pt - size.si)[本人郑重声明：所呈交的学位论文《#get(info, "title")》，是本人在导师指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或者没有公开发表的作品的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。]
    #gap(33.16pt)
    #h(9em)#label[学位论文作者签名：]
    #gap(29.28pt)
    #h(15em)#date-row((2.5em, 2.5em, 2.5em))

    // 示例用一行小号连字符作分隔线，基线比日期行低 22.28pt。
    #v(22.28pt - 0.3 * size.si - 2pt)
    #line(length: 100%, stroke: (thickness: 0.35pt, dash: (2.4pt, 1.1pt)))
    #v(399.84pt - 366.96pt + 2pt - 0.7 * size.xiaoer)

    #declaration-title[同济大学学位论文版权使用授权书]
    #gap(39.6pt, above: size.xiaoer)
    #declaration-body(leading: 27.24pt - size.si)[本人完全了解同济大学关于收集、保存、使用学位论文的规定，同意如下各项内容：按照学校要求提交学位论文的印刷本和电子版；学校有权保存论文的印刷本和电子版，并采用影印、缩印、扫描、数字化或其它手段保存论文；学校有权提供目录检索以及提供本论文全文或部分的阅览服务；学校有权按有关规定向国家有关部门或机构送交论文的复印件和电子版；允许论文被查阅和借阅。学校有权将本论文的全部或部分内容授权编入有关数据库出版传播。]
    #gap(34.84pt)
    #block(width: 100%, above: 0pt, below: 0pt)[
      #set par(leading: 27.24pt - size.si)
      #h(2em)#label[本学位论文属于（在以下方框内打“√”）：]\
      #h(2em)#label[#box-mark 保密，在#box(width: 2.5em, stroke: (bottom: 0.5pt))年解密后适用本授权书。]\
      #h(2em)#label[#box-mark 不保密。]
    ]
    #gap(42.96pt)
    #grid(
      columns: (17em, 1fr),
      row-gutter: 30.48pt - size.si,
      label[学位论文作者签名：], label[指导教师签名：],
      date-row((2.5em, 2em, 2em)), date-row((2.5em, 2em, 2em)),
    )
  ]
}

#let originality-statement(info) = {
  pagebreak()
  page-style(numbering: "1", header: none, top-margin: 2.54cm)[
    #statement-title[同济大学学位论文原创性声明]
    #statement-body[
      本人郑重声明：所呈交的学位论文《#get(info, "title")》，是本人在导师指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或者没有公开发表的作品的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。
    ]

    #v(1.2cm)
    #set par(first-line-indent: rhythm.no-indent, leading: rhythm.statement-leading, spacing: rhythm.no-spacing)
    #align(right)[#text(font: fonts.song, size: size.si, weight: "bold")[学位论文作者签名：#h(6em)]]
    #v(0.4cm)
    #align(right)[#text(font: fonts.song, size: size.si, weight: "bold")[日期：#h(2em)年#h(2em)月#h(2em)日]]
  ]
}

#let copyright-authorization() = {
  pagebreak()
  page-style(numbering: "1", header: none, top-margin: 2.54cm)[
    #statement-title[同济大学学位论文版权使用授权书]
    #statement-body[
      本人完全了解同济大学关于收集、保存、使用学位论文的规定，同意如下各项内容：按照学校要求提交学位论文的印刷本和电子版；学校有权保存论文的印刷本和电子版，并采用影印、缩印、扫描、数字化或其它手段保存论文；学校有权提供目录检索以及提供本论文全文或部分的阅览服务；学校有权按有关规定向国家有关部门或机构送交论文的复印件和电子版；允许论文被查阅和借阅。学校有权将本论文的全部或部分内容授权编入有关数据库出版传播。

      #text(weight: "bold")[#h(2em)本学位论文属于（在以下方框内打“√”）：]

      #text(weight: "bold")[#h(2em)□ 保密，在#underline(offset: 2pt)[#h(4em)]年解密后适用本授权书。]

      #text(weight: "bold")[#h(2em)□ 不保密。]
    ]

    #v(1.1cm)
    #set par(first-line-indent: rhythm.no-indent, leading: rhythm.statement-leading, spacing: rhythm.no-spacing, justify: false)
    #grid(
      columns: (1fr, 1fr),
      rows: auto,
      column-gutter: 3em,
      row-gutter: 0.45cm,
      text(font: fonts.song, size: size.si, weight: "bold")[学位论文作者签名：],
      text(font: fonts.song, size: size.si, weight: "bold")[指导教师签名：],
      text(font: fonts.song, size: size.si, weight: "bold")[日期：#h(2em)年#h(2em)月#h(2em)日],
      text(font: fonts.song, size: size.si, weight: "bold")[日期：#h(2em)年#h(2em)月#h(2em)日],
    )
  ]
}
