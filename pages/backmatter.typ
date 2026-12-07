#import "../vendor/gb7714-bilingual/lib.typ": gb7714-bibliography
#import "../layouts/document.typ": page-style
#import "../utils/typography.typ": fonts, size, rhythm
#import "../utils/heading.typ": appendix-supplement, heading-number-gap

#let references(items: (), bib: none, full: false) = {
  page-style(numbering: "1", header: [参考文献])[
    #heading(numbering: none, outlined: true)[参考文献]
    // 五号 16 磅行距的首条比正文首行靠上（示例中标题基线到首条基线 41.02pt）。
    #v(-2.01pt)
    #set text(font: fonts.song + fonts.en, size: size.wu)
    #set par(
      first-line-indent: rhythm.no-indent,
      hanging-indent: 2em,
      leading: rhythm.compact-leading,
      spacing: rhythm.compact-leading,
    )
    #set block(above: 0pt, below: 0pt, spacing: rhythm.compact-leading)
    #if bib != none {
      block(width: 100%, above: 0pt, below: 0pt, breakable: true)[
        #gb7714-bibliography(title: none, full: full)
      ]
    } else {
      for (index, item) in items.enumerate() {
        item.at("label")
        h(0.8em)
        item.at("body")
        if index + 1 < items.len() {
          parbreak()
        }
      }
    }
  ]
}

#let appendix(title, body, label: none) = {
  pagebreak()
  counter("appendix").step()
  let appendix-title = context {
    let nums = counter("appendix").get()
    let appendix-number = nums.at(0, default: 0)
    [附录#numbering("A", appendix-number)#heading-number-gap#title]
  }
  let appendix-heading = heading(numbering: none, supplement: appendix-supplement, outlined: true)[#title]
  page-style(numbering: "1", header: appendix-title)[
    #appendix-heading#if label != none { label }
    #body
  ]
}

#let acknowledgements(body) = {
  pagebreak()
  page-style(numbering: "1", header: [致谢])[
    #heading(numbering: none, outlined: true)[致谢]
    #set text(font: fonts.fang, size: size.xiaosi)
    #set par(
      first-line-indent: rhythm.body-indent,
      leading: rhythm.body-leading,
      spacing: rhythm.body-spacing,
      justify: true,
    )
    #body
  ]
}

#let cv-and-publications(body) = {
  pagebreak()
  page-style(numbering: "1", header: [个人简历、在读期间发表的学术成果])[
    #heading(numbering: none, outlined: true)[个人简历、在读期间发表的学术成果]
    #v(-2.01pt) // 五号 16 磅行距内容，同参考文献
    #set text(font: fonts.song + fonts.en, size: size.wu)
    #set par(
      first-line-indent: rhythm.no-indent,
      leading: rhythm.compact-leading,
      spacing: rhythm.compact-spacing,
      justify: true,
    )
    #body
  ]
}
