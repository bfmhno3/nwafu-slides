#import "../lib.typ": *

#show: nwafu-theme.with(
  config-info(
    title: [西北农林科技大学 Typst 演示模板],
    subtitle: [Touying 主题使用说明],
    author: [张三#super[1] #mail("zhangsan@example.com") 李四#super[2] #mail("lisi@example.com")],
    institution: [
      #super[1] 西北农林科技大学 信息工程学院 \
      #super[2] 西北农林科技大学 理学院
    ],
    short-title: [NWAFU Typst 模板],
    short-author: [张三 · 李四],
    date: datetime(year: 2025, month: 6, day: 1),
  ),
)

#title-slide()

= 引言

== 研究背景

=== 研究现状

- 幻灯片制作需求
  #pause
  - 毕业答辩与课题汇报
  - 学术会议报告
  #pause
- 排版工具比较
  #pause
  - Word 与 PowerPoint：上手快，版式难统一
  - LaTeX Beamer：质量高，学习成本大
  - Typst：语法简洁，编译迅速
  #pause
- 本模板的目标
  #pause
  - 提供统一的校园视觉风格
  - 保持源码简洁易改

=== 本模板的特点

#slide(subtitle: [带副标题的页面])[
  + 绿色与金色两套配色，可自定义
  + 顶部章节导航与小圆点进度
  + 底部进度条与页码
  #pause
  + 定理、代码、彩色盒子等常用环境
  + 中英文界面切换：`lang: "zh"` 或 `"en"`
]

== 使用方法

=== 快速开始

在文档开头导入主题并应用：

#code-block(title: [最小示例])[
  ```typst
  #import "@preview/nwafu-slides:0.1.0": *
  #show: nwafu-theme.with(config-info(
    title: [标题], author: [作者],
  ))
  #title-slide()
  = 章节
  == 小节
  === 页面标题
  正文内容
  ```
]

=== 封面建筑插图

封面右下角的建筑线稿通过 `landmark` 参数更换：

#code-block(title: [选择插图])[
  ```typst
  #show: nwafu-theme.with(
    landmark: landmark("sanhao"), // 或 `none`,或任意 `image(..)`
    config-info(title: [标题]),
  )
  ```
]

#align(center, landmark("sanhao", height: 78pt))

=== 字号与颜色

#grid(
  columns: (1fr, 1fr),
  gutter: 8pt,
  [
    字号表（`sizes`）：
    #set text(size: sizes.footnotesize)
    #scale(80%, origin: top + left, reflow: true, table(
      columns: (auto, auto, auto),
      inset: 1.5pt,
      stroke: 0.4pt + nwafu-grey,
      ..for (name, size) in sizes {
        (raw(name), text(size: size)[西农 NWAFU], [#size])
      },
    ))
  ],
  [
    主题颜色：
    #set text(size: sizes.footnotesize)
    #grid(
      columns: 1,
      row-gutter: 3pt,
      ..(
        ("nwafu-green", nwafu-green),
        ("nwafu-leaf", nwafu-leaf),
        ("nwafu-gold", nwafu-gold),
        ("nwafu-blue", nwafu-blue),
        ("nwafu-grey", nwafu-grey),
      ).map(((n, c)) => grid(
        columns: (auto, 1fr),
        column-gutter: 4pt,
        box(width: 14pt, height: 8pt, fill: c), raw(n),
      ))
    )
  ],
)

== 本文结构

=== 本文结构 <outline-frame>

本文分为四个部分：

- 研究分析：数学环境、代码与图表
- 总结与思考：结论与展望
- 参考文献
- 致谢，附录 A 与 B

跳转示例：#goto(<thanks-frame>, [到致谢]) #h(1em) 跳回时使用 `goback`。

= 研究分析

== 数学环境

=== 定理、公理与引理

#theorem(title: [勾股定理])[
  直角三角形两直角边平方和等于斜边平方：$a^2 + b^2 = c^2$。
] <thm-pyth>

#axiom[过两点有且仅有一条直线。] <ax-line>

#lemma(title: [引理示例])[
  设 $f$ 在 $[a, b]$ 上连续，则 $f$ 在该区间上有界。
] <lem-bound>

#corollary[由 @thm-pyth 可得，单位圆上的点满足 $x^2 + y^2 = 1$。]

=== 定义与相关环境

#definition(title: [函数的极限])[
  若对任意 $epsilon > 0$ 存在 $delta > 0$，使得 $0 < |x - a| < delta$ 时 $|f(x) - L| < epsilon$，则称 $lim_(x -> a) f(x) = L$。
] <def-limit>

#property[极限若存在则唯一。]

#proposition[收敛数列必有界，参见 @lem-bound。]

=== 例、注与算法

#example(title: [求导])[
  $ dif / (dif x) x^n = n x^(n - 1) $
] <exa-diff>

#remark[@def-limit 与 @exa-diff 均出自微积分基础。]

#algorithm(title: [二分查找])[
  每次取区间中点，与目标值比较，将区间缩小一半，直至找到目标。
]

#proof[
  由 @ax-line，两点确定直线，结论得证。
]

=== 结论、条件与假设

#conclusion[在上述假设下，模型对试验田数据的拟合度较高。]

#condition(title: [样本条件])[样本相互独立且同分布。] <cond-iid>

#assumption[误差项服从正态分布，且满足 @cond-iid。]

#box-green-gold(title: [提示], lower: [`lower` 区域可放补充说明。])[
  彩色盒子 `box-green-gold` 适合突出要点。
]

== 公式与代码

=== 数学公式

行内公式 $E = m c^2$，以及带编号的行间公式：

$ integral_0^infinity e^(-x^2) dif x = sqrt(pi) / 2 $

$
  sum_(k=1)^n k = (n (n + 1)) / 2, quad
  mat(a, b; c, d) vec(x, y) = vec(a x + b y, c x + d y)
$

=== 源代码

#code-block(title: [C 语言])[
  ```c
  #include <stdio.h>
  int main(void) {
    printf("Hello, NWAFU!\n");
    return 0;
  }
  ```
]

#code-block(title: [Python])[
  ```python
  def fib(n):
      a, b = 0, 1
      for _ in range(n):
          a, b = b, a + b
      return a
  ```
]

=== 代码分步显示

#code-block(title: [Python 与 C 对照])[
  ```python
  total = sum(range(10))
  ```
]
#pause
#box-gold-leaf(title: [说明])[
  `#pause` 之后的内容在下一子页出现，前面的内容保持可见。
]

== 图表与排版

=== 图与子图

#figure(
  grid(
    columns: 3,
    column-gutter: 10pt,
    circle(radius: 14pt, fill: nwafu-green),
    rect(width: 28pt, height: 28pt, fill: nwafu-gold, radius: 3pt),
    polygon(
      fill: nwafu-leaf,
      (0pt, 28pt),
      (28pt, 28pt),
      (14pt, 0pt),
    ),
  ),
  caption: [简单几何图形],
)

#subfigures(
  caption: [两组示意图],
  columns: 2,
  (circle(radius: 12pt, stroke: 1.5pt + nwafu-green), [圆]),
  (rect(width: 24pt, height: 24pt, stroke: 1.5pt + nwafu-gold), [方]),
)

=== 三栏布局

#slide(composer: (1fr, 1fr, 1fr))[
  *第一栏*

  #circle(radius: 16pt, fill: nwafu-green)

  左侧内容。
][
  #pause
  *第二栏*

  #rect(width: 32pt, height: 32pt, fill: nwafu-gold)

  中间内容。
][
  #pause
  *第三栏*

  #circle(radius: 16pt, fill: nwafu-blue)

  右侧内容。
]

== 色板

=== 主题色调色板

#let swatch-pcts = range(10, 0, step: -1).map(i => i * 10%)
#let swatch-colors = (
  ("green", nwafu-green),
  ("leaf", nwafu-leaf),
  ("gold", nwafu-gold),
  ("blue", nwafu-blue),
  ("grey", nwafu-grey),
)
#[
  #set text(size: sizes.scriptsize)
  #table(
    columns: (auto,) + (1fr,) * 10,
    inset: (x: 2pt, y: 4pt),
    stroke: none,
    align: center + horizon,
    [],
    ..swatch-pcts.map(p => box(height: 22pt, align(bottom, rotate(
      -70deg,
      origin: left + bottom,
      reflow: false,
    )[#p]))),
    ..for (n, c) in swatch-colors {
      (
        align(right, raw(n)),
        ..swatch-pcts.map(p => rect(
          width: 100%,
          height: 14pt,
          fill: if p == 100% { c } else { tint(c, p) },
          stroke: 0.3pt + nwafu-grey,
        )),
      )
    },
  )
]

= 总结与思考

== 总结

=== 主要结论

- 模板复现了 SCU Beamer 的版式
  #pause
  - 页眉、页脚、进度条
  - 定理与代码环境
- 用 Typst 编写
  #pause
  - 编译速度快
  - 语法比 LaTeX 简洁
#pause

#alert[注意：]本模板为非官方作品，校徽与校名仅供示例。

== 展望

=== 后续工作

+ 增加更多配色方案
+ 补充英文模板
+ 欢迎在仓库中提交 Issue 与 PR

#only("2-")[#v(4pt) 使用 `#only` 与 `#uncover` 可以控制内容何时出现。]
#uncover("3-")[第三页才出现的内容。]

= 参考文献

== 文献

=== 引用与脚注

文献引用可用 @zhang2021soil 与 @li2020crop。#footnote[脚注示例：普通脚注。]

完整文献脚注：Typst 的排版思想可参见 Knuth 的著作#footcite-full(<knuth1984texbook>)。

=== 参考文献列表

#bibliography("refs.bib", full: true)

= 致谢

== 致谢

=== 致谢 <thanks-frame>

感谢学院与导师的指导，感谢 Typst 与 Touying 社区。

#goback(<outline-frame>, [回到结构页])

#slide(title: none)[
  #align(center)[
    #text(size: sizes.Huge, weight: "bold", fill: nwafu-green)[谢谢！]

    #text(size: sizes.large)[欢迎批评指正]
  ]
]

#show: appendix

= 附录 A

== 补充材料

=== 附录 A：补充公式

$ nabla times bold(E) = - (partial bold(B)) / (partial t) $

#theorem[附录中的定理编号独立计数。]

= 附录 B

== 补充数据

=== 附录 B：数据表

#align(center)[
  #table(
    columns: 3,
    inset: 4pt,
    stroke: 0.4pt + nwafu-grey,
    [编号], [名称], [数值],
    [1], [样本 A], [3.14],
    [2], [样本 B], [2.72],
  )
]
