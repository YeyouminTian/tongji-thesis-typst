#import "../layouts/document.typ": page-style, title-box, page-top-margin
#import "../utils/typography.typ": fonts, size, rhythm
#import "../utils/metadata.typ": joined
#import "../utils/heading.typ": heading-text

#let abstract-cn(keywords: (), body) = {
  page-style(numbering: "I", header: [摘要])[
    #heading(numbering: none, outlined: false)[摘要]
    #set par(
      justify: true,
      first-line-indent: rhythm.body-indent,
      leading: rhythm.body-leading,
      spacing: rhythm.body-spacing,
    )
    #block(width: 100%)[#body]
    #parbreak()
    #set par(first-line-indent: rhythm.body-indent, leading: rhythm.body-leading, spacing: rhythm.no-spacing)
    #v(20pt, weak: false) // 关键词与正文之间空一行（20pt行高），对齐学校写作示例
    #text(font: fonts.song, size: size.xiaosi, weight: "bold")[关键词]#text(font: fonts.song, size: size.xiaosi)[：]
    #text(font: fonts.song, size: size.xiaosi)[#joined(keywords)]
    #pagebreak()
  ]
}

#let abstract-en(keywords: (), body) = {
  // 示例中英文摘要页的页眉只有 Times New Roman，Word 排出的页眉比中文页矮：页眉线中心在 70.20pt
  // （中文页 71.64pt），页眉文字基线 66.72pt，距页眉线 3.48pt（中文页眉为 4.35pt，故行框底收进 0.87pt）。
  let header-rule = 70.2pt
  page-style(
    numbering: "I",
    header: text(bottom-edge: -0.3em + 0.87pt)[Abstract],
    header-font: fonts.en,
    header-ascent: page-top-margin - header-rule,
  )[
    // Arial 标题在 Word 网格中的基线比黑体低 0.46pt（示例 117.60pt），行框总高仍为 31.2pt。
    #show heading.where(level: 1): it => {
      let top = title-box.top + 0.46pt
      block(above: 0pt, below: 26pt, inset: (top: title-box.inset), breakable: false, width: 100%)[
        #set text(top-edge: top, bottom-edge: -(31.2pt - top))
        #set par(first-line-indent: rhythm.no-indent, leading: 0pt, spacing: rhythm.no-spacing, justify: false)
        #align(center)[
          #text(font: fonts.arial, size: size.san, weight: "bold", cjk-latin-spacing: none)[
            #heading-text(it)
          ]
        ]
      ]
    }
    #heading(numbering: none, outlined: false)[ABSTRACT]
    #set text(font: fonts.en, size: size.xiaosi, lang: "en")
    #set par(
      first-line-indent: rhythm.body-indent,
      leading: rhythm.body-leading,
      spacing: rhythm.body-spacing,
      justify: true,
    )
    #body
    #parbreak()
    #v(20pt, weak: false) // 关键词与正文之间空一行（20pt行高），对齐学校写作示例
    #text(font: fonts.en, size: size.xiaosi, weight: "bold")[Key Words: ]
    #text(font: fonts.en, size: size.xiaosi)[#joined(keywords, sep: ", ")]
    #pagebreak()
  ]
}
