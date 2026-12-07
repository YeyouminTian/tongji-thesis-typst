#import "typography.typ": fonts, size

#let spread-label(label) = {
  let chars = str(label).clusters()
  let label-body = if chars.len() <= 4 {
    // Spread characters across a fixed 6em width using inline `h(1fr)` gaps.
    // Trim the text bottom edge to its baseline so the surrounding box aligns
    // with the trailing colon and value instead of riding on font descenders.
    box(width: 6em)[
      #for (index, char) in chars.enumerate() {
        if index > 0 { h(1fr) }
        text(font: fonts.fang, size: size.san, bottom-edge: "baseline")[#char]
      }
    ]
  } else {
    text(font: fonts.fang, size: size.san)[#label]
  }

  [#label-body#text(font: fonts.fang, size: size.san)[：]]
}

// 中文伪粗体：宋体、黑体、仿宋、隶书等中文字体没有粗体字重，而 Typst 不像 Word 那样
// 自动合成粗体，所以 `*加粗*`、`#strong[...]`、`text(weight: "bold")` 中的中文原样输出。
// 这里改用 Word 同款描边伪粗体：参考示例 PDF 中加粗中文的描边宽度实测为 字号/50 + 0.12pt
// （小四号 12pt → 0.36pt）。中文字符统一按常规字重再描边，避免本机装有带粗体的字体
// （如思源宋体）时实体粗体再叠描边而过粗；已有描边的文字（章标题、封面等）保持原样。
#let fake-bold-stroke = 0.02em + 0.12pt
#let fake-bold-pattern = regex(
  "[\p{Han}\u{3000}-\u{303F}\u{FF00}-\u{FFEF}\u{00B7}\u{2013}\u{2014}\u{2018}\u{2019}\u{201C}\u{201D}\u{2026}]+",
)

#let cjk-fake-bold(body) = {
  show fake-bold-pattern: run => context {
    if text.stroke == none {
      text(weight: "regular", stroke: fake-bold-stroke + text.fill, run)
    } else {
      run
    }
  }
  body
}

#let cover-strong(font, size, body) = {
  text(font: font, size: size, weight: "bold", fill: black, stroke: 0.8pt + black)[#body]
}

#let vertical-text(value, font: fonts.fang, size: size.si, weight: "bold") = {
  let chars = str(value).clusters()
  grid(
    columns: (1em,),
    row-gutter: 2pt,
    align: center,
    ..chars.map(char => text(font: font, size: size, weight: weight)[#char])
  )
}
