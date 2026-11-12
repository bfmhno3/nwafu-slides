// Page-for-page port of SCU-Beamer-Theme main.tex (45 pages) for fidelity comparison.
// SCU text is kept verbatim; only the logos, landmark and motto are the NWAFU defaults.
#import "../../lib.typ": *
#import "../../src/colors.typ": make-palette

// SCU JXred colors.
#let scured = cmyk(12%, 92%, 95%, 20%)
#let scugrey = cmyk(47%, 37%, 37%, 0%)
#let scublue = cmyk(100%, 60%, 0%, 15%)
#let scugreen = cmyk(100%, 0%, 90%, 15%)
#let scuyellow = cmyk(0%, 40%, 100%, 15%)

#show: nwafu-theme.with(
  config-info(
    title: [四川大学虚拟偶像研究],
    subtitle: [Beamer模板使用答辩],
    author: [马老卷#super[1] 马小卷#super[2]],
    institution: [
      #super[1] 混元形翼太极门 #mail("MaLJFake@taichi.hunyuan")
      #v(-6pt)
      #super[2] ~Management Science, Business School, Sichuan University \
      #mail("MaXJFake@scu.edu.cn")
    ],
    short-title: [四川大学虚拟偶像研究 | Beamer模板使用答辩],
    short-author: [我不卷, 你才卷],
    date: [2026年6月24日],
  ),
  palette: make-palette(scured, scublue, scugreen, scuyellow, grey: scugrey),
  background-stops: (
    (rgb("#FDEEEF"), 0%),
    (rgb("#F5F3F6"), 50%),
    (rgb("#ECF8FA"), 100%),
  ),
  fonts: (cjk: "Noto Sans CJK JP"),
  code-theme: read("scu.tmTheme", encoding: none),
)

#set math.equation(numbering: "(1)")
#show figure.where(kind: table): set figure.caption(position: top)

#let url(u) = link(u, text(fill: scublue, u))
#let hl(u, body) = link(u, text(fill: scublue, body))
#let cmd(s) = raw("\\" + s)
#let marg(s) = raw("{⟨" + s + "⟩}")
#let LaTeX = text(
  font: "New Computer Modern",
  size: 0.76em,
)[L#h(-0.35em)#text(size: 0.7em, baseline: -0.25em)[A]#h(-0.15em)T#h(-0.1em)#text(baseline: 0.2em)[E]#h(-0.1em)X]
#let dd = math.upright("d")
#let bi(x) = math.bold(math.italic(x))

// Beamer `columns`: fixed fractions of the text width, free space between.
#let columns-of(..cols) = {
  let ws = cols.pos().map(c => c.at(0))
  grid(columns: ws, column-gutter: 1fr, align: top, ..cols
      .pos()
      .map(c => c.at(1)))
}

// Pause icons drawn in vector form: two rounded bars each.
#let stop-icon(c, w) = box(width: w, height: w, {
  let bw = w * 0.3
  place(left + horizon, dx: w * 0.12, rect(
    width: bw,
    height: w * 0.7,
    radius: bw * 0.3,
    fill: c,
  ))
  place(right + horizon, dx: -w * 0.12, rect(
    width: bw,
    height: w * 0.7,
    radius: bw * 0.3,
    fill: c,
  ))
})
#let stop-bk(w) = stop-icon(black, w)
#let stop-rd(w) = stop-icon(cmyk(0%, 100%, 60%, 10%), w)
#let stop-gn(w) = stop-icon(rgb("#CCFF33"), w)

#title-slide()

= 引言
== 研究现状
=== 关于本模板
- 创建初衷:
  - 编者本人对 #LaTeX 稍有涉足, 这也是编者的首个Beamer模板, 模板创建源于本学院李璐老师提出的PPT修改意见;
  - 项目也源于制作者本人的兴趣, 但本人对 #LaTeX 的了解仍处在较浅层次, 故编写的模板可能会存在不兼容、编译后版式错位等现象;
- 项目地址:
  - 使用前请前往下列地址中查看模板版本!
  - #fa-brand(github, size: sizes.normalsize) #h(0.5em) #url(
      "https://github.com/FvNCCR228/SCU-Beamer-Theme",
    )
  - Gitee: #url("https://gitee.com/NCCR/SCU_Beamer_Slide-demo")
- 联系方式:
  - 制作者: lr.wu.interact\@outlook.com

=== 使用注意
#slide(subtitle: [雪豹闭嘴])[
  - #LaTeX 编辑器:
    - 本地: TeX Live (推荐#hl("https://mirrors.tuna.tsinghua.edu.cn/CTAN/systems/texlive/Images/")[清华大学开源软件镜像站]安装最新版)配合TeXstudio或VS Code使用. TeX Live安装时间极长, 请各位做好心理准备. 此外Apple设备IDE平台建议知乎;
    - 在线: Overleaf平台, TeXPage平台.
  #uncover("2-")[
    - #LaTeX 相关插件:
      - 表格转换: Excel2LaTeX~(#hl("https://www.ctan.org/tex-archive/support/excel2latex/")[CTAN Excel2LaTeX]);
      - 在线公式: #hl("https://www.latexlive.com/")[LaTeX公式编辑器], #hl("https://mathpix.com/")[Mathpix]~\&~#hl("https://mathf.itewqq.cn/")[图片在线转LaTeX].
  ]
  #uncover("3-")[
    #set text(fill: scured)
    - !! 编译相关:
      - #alert[!! 请使用UTF-8格式, 设置XeLaTeX和Biber进行编译];
      - 在线编辑请上传整个工作文件夹, 否则会出现严重错误(Bug遍地飞);
      - !! 对 #LaTeX 不熟悉的情况下, 请勿轻易改动".sty"文件(宏包文件)中代码, 也可按照文件中注释进行实验性修改(注意保留备份).
  ]
  #uncover("4-")[
    #set text(fill: scured)
    - 建议使用Adobe Acrobat作为PDF浏览器(Ctrl+L全屏食用效果良好).
  ]
]

= 研究分析
== 字体, 图与代码
=== 字号
#columns-of(
  (
    66%,
    [
      #{
        {
          table(
            columns: 2,
            align: (right, left),
            stroke: (x, y) => if x == 0 { (right: 0.4pt) },
            inset: (x: 4pt, y: 0.5pt),
            [#alert[命令]~#cmd("cmd")], [#alert[效果]],
            cmd("Huge"), text(size: sizes.Huge)[Fu-Gui老王],
            cmd("huge"), text(size: sizes.huge)[Fu-Gui老王],
            cmd("LARGE"), text(size: sizes.LARGE)[Fu-Gui老王],
            cmd("Large"), text(size: sizes.Large)[Fu-Gui老王],
            cmd("large"), text(size: sizes.large)[Fu-Gui老王],
            cmd("normalsize"),
            [#text(size: sizes.normalsize)[#alert[Fu-Gui老王]] (Default)],

            cmd("small"), text(size: sizes.small)[Fu-Gui老王],
            cmd("footnotesize"), text(size: sizes.footnotesize)[Fu-Gui老王],
            cmd("scriptsize"), text(size: sizes.scriptsize)[Fu-Gui老王],
            cmd("tiny"), text(size: sizes.tiny)[Fu-Gui老王],
          )
        }
      }
    ],
  ),
  (
    25%,
    [
      Beamer全局默认字号为 #alert[normalsize], 一般情况不必修改默认字号. #v(1.5em)
      *掌门大课堂*~字号局部调整建议使用左侧中 #cmd("footnotesize") 到 #cmd("Large") 间的字号. #v(1.5em)

      老王, 形翼门自称超级英雄第二, 道上人称Fu-Gui叔, 其特异能力是形态的缩放.
    ],
  ),
)

=== 颜色
#let swatch(c) = box(fill: c, width: 1em, height: 1em)
#let color-row(name, label, c) = (
  [#text(font: "Ubuntu Mono", name)#h(1.5em)],
  [#text(fill: c, label)#h(1.5em)],
  swatch(c),
  ..range(1, 10).map(i => swatch(tint(c, i * 10%))),
)
#columns-of(
  (
    54%,
    [
      *掌门大课堂* #v(0.5em)
      定义新颜色: #cmd("definecolor")#marg("name")#marg("model")#marg("spec") #v(0.35em)
      基于已有颜色创建别名或混合颜色: \
      #cmd("colorlet")#marg("name")#marg("existing") #v(0.35em)
      使用颜色着色文字: #cmd("textcolor")#marg("color")#marg("text") #v(0.35em)
      使用颜色着色文字: #cmd("color")#marg("color") #raw("⟨text⟩") #v(0.35em)
      使用颜色着色背景: #cmd("colorbox")#marg("color")#marg("text") #v(0.35em)
      使用颜色着色并加边框: \
      #cmd("fcolorbox")#marg("framecolor")#marg("backgroundcolor")#marg("text")
    ],
  ),
  (
    43%,
    {
      set text(size: sizes.tiny)
      set par(leading: 0.65em)
      align(right, grid(
        columns: 12,
        inset: 0pt,
        align: (right, right) + (left,) * 10,
        row-gutter: 0.35em,
        [], [],
        ..(
          "100%",
          "10%",
          "20%",
          "30%",
          "40%",
          "50%",
          "60%",
          "70%",
          "80%",
          "90%",
        ).map(t => rotate(
          -70deg,
          origin: bottom + left,
          reflow: true,
          raw(t),
        )),
        ..color-row("scured", "锦绣红", scured),
        ..color-row("scugrey", "优雅灰", scugrey),
        ..color-row("scublue", "宝石蓝", scublue),
        ..color-row("scugreen", "荷叶绿", scugreen),
        ..color-row("scuyellow", "银杏黄", scuyellow),
      ))
      v(0.25em)
      set text(size: sizes.scriptsize)
      [本模板依据四川大学 VIS 手册定义了 #text(fill: scured, raw("scured")) #text(fill: scugrey, raw("scugrey")) #text(fill: scublue, raw("scublue")) #text(fill: scugreen, raw("scugreen")) #text(fill: scuyellow, raw("scuyellow")) 5个颜色系列, 添加后缀 #raw("10")--#raw("90") , 如 #text(fill: tint(scured, 70%), raw("scured70")) #text(fill: tint(scublue, 80%), raw("scublue80")) 为各系列浅色变体.]
    },
  ),
)

=== 图
#columns-of(
  (
    45%,
    [
      #structure[图]
      #figure(stop-bk(34pt), caption: [黑色的暂停], supplement: [Figure])
      #figure(
        [#stop-bk(34pt)#h(1.5em)#stop-bk(34pt)],
        caption: [两个黑色的暂停],
        supplement: [Figure],
      )
    ],
  ),
  (
    45%,
    [
      #structure[子图]
      #subfigures(
        caption: [掌门常用的暂停],
        (stop-rd(30pt), [白天的暂停]),
        (stop-gn(30pt), [晚上的暂停]),
      )
      #structure[并列小图]
      #grid(
        columns: (1fr, 1fr),
        column-gutter: 8pt,
        align: top,
        figure(stop-rd(30pt), caption: [老王的暂停], supplement: [Figure]),
        figure(stop-gn(30pt), caption: [富贵的暂停], supplement: [Figure]),
      )
    ],
  ),
)

== 代码环境
=== 代码环境演示
#uncover("2")[
  #code-block(title: [A welcome program.])[
    ```c
    #include <iostream>
    int main()
    {
    	std::cout << "Hello World！" << std::endl;
    	std::cin.get();
    }
    ```
  ]
]
#uncover("1")[
  #code-block(title: [A welcome program.])[
    ```c
    #include <stidio.h>
    int main()
    {
    	printf("Hello World！");
    	return 0;
    }
    ```
  ]
]

== 数学, 这小节很长很长
=== 数学环境 I
#slide(align: top)[
  #v(27.78pt)
  // SCU: the display equation sits 11.8 pt lower than Typst's default spacing.
  #show math.equation.where(block: true): set block(above: 14.4pt)
  #theorem(title: [切比雪夫大数率])[
    对独立随机变量序列$\{X_k\}$, 若$E(X_k)$, $D(X_k)$都存在, $k=1,2,dots.c$, 且有常数$C$, 使得$D(X_k)<=C$, $k=1,2,dots.c$, 则有
    $
      display(1/n) sum_(k=1)^n X_k - display(1/n) sum_(k=1)^n E(X_k) arrow.r.long.squiggly^P 0
    $
  ]
  #proof[请读者自证.]
]

=== 数学环境 II
#example(title: [形翼门的规模])[
  本门昨天去了80个人打水, 今天去了79个人打水, 本门的规模有多大?
]
#algorithm(title: [怎么写Beamer模板])[
  #set text(size: sizes.small)
  #grid(
    columns: (auto, 1fr),
    column-gutter: 4pt,
    row-gutter: 0.5em,
    [*Require:*], [一点点 #LaTeX 知识, 不要太信任百度],
    [*Ensure:*], [不知道怎么搞],
    [#text(size: sizes.tiny)[1:]], [问门主, 肯定不知道],
    [#text(size: sizes.tiny)[2:]], [问初号, 当然不知道],
    [#text(size: sizes.tiny)[3:]], [问小初, 还是不知道],
    [#text(size: sizes.tiny)[4:]], [*return* 算了, 不问了, 都是不知道],
  )
]

=== 数学环境 III
#definition(title: [马老卷])[
  是形翼门的打砸工, 直系上峰是马凡王, 入门改姓马, 自称老卷, 实则不卷.
]
#axiom(title: [皮亚诺公理])[略.]
#property(title: [刚体的性质])[
  刚体是个理想模型. 虽然理想但是还是那么难整, 进动和章动就不会了.
]

=== 数学环境 IV
#proposition(title: [不确定性原理])[
  粒子的位置与动量不可同时被确定, 位置的不确定性与动量的不确定性遵守不等式
  $ Delta x Delta p >= display(h / (4 pi)) $
  其中$h$为普朗克常数.
]
#lemma(title: [卷王森林法则])[源自未知高校学生, 此处略.]
#corollary(title: [狼人杀的重要性])[
  编者实习时听公司导师说面试有可能是趣味性游戏, 狼人杀感觉很符合, 所以玩狼人杀吧.
] <coro-langren>

=== 数学环境 V
#remark[@coro-langren 见上页, 只是推论, 编者瞎说的.]
#condition(title: [面试狼人杀的条件])[
  @coro-langren 见前页, 此推论有条件, 即真有公司面试用狼人杀.
]
#conclusion(title: [爱废话的编者])[由上述可知: 编者爱废话.]
#assumption(title: [编者不会废话])[
  我们可以假设编者不会废话, 假设成立, 编者当然不会废话.
] <assu-bianzhe>

=== 数学公式 I
麦克斯韦分布函数$f(v) = display(dd N / (N dd v)) = 4 pi (display(mu / (2 pi k T)))^(3\/2) v^2 "exp"(-display(mu v^2 / (2 k T)))$. #v(0.5em)
最概然速率
#math.equation(
  block: true,
  numbering: none,
  $ v_p = sqrt(display((2 k T) / mu)) = sqrt(display((2 R T) / M)) $,
)
其中$R$是气体常数, $M = N_A mu$是物质的摩尔质量. #v(0.5em)
#math.equation(
  block: true,
  numbering: none,
  $
    macron(v) = integral_0^infinity v f(v) dd v = sqrt(display((8 k T) / (pi mu))) = sqrt(display((8 R T) / (pi M)))
  $,
)
方均根速率
$
  v_(r m s) = (integral_0^infinity v^2 f(v) dd v)^(1\/2) = sqrt(display((3 k T) / mu)) = sqrt(display((3 R T) / M))
$

=== 数学公式 II
$bb(R) italic(R) cal(R) scr(R) frak(R) sans(R) sans(italic(R)) bold(sans(R)) bold(upright(R)) bi(R) bold(cal(R)) bold(scr(R)) bold(frak(R)) bold(sans(upright(R))) bold(sans(italic(R)))$ #v(
  0.5em,
)
多行公式
$
  A = lim_(n arrow.r infinity) Delta x (a^2 + (a^2 + 2 a Delta x + (Delta x)^2) \
    &+ (a^2 + 2 dot.c 2 a Delta x + 2^2 (Delta x)^2) \
    &+ (a^2 + 2 dot.c 3 a Delta x + 3^2 (Delta x)^2) \
    &+ dots \
    &+ (a^2 + 2 dot.c (n-1) a Delta x + (n-1)^2 (Delta x)^2)) \
  &= 1/3 (b^3 - a^3)
$

=== 数学公式 III
质能方程
// amsmath `align` numbers every row except the `\notag` one; Typst numbers a block once, so the counter is advanced by hand.
$
          E = m & c^2       &               & E = m c^2 \
  E = #h(0.6em) & m c^2     &             E & = m c^2 \
              E & = m c^2   & E = #h(0.6em) & m c^2 \
                & E = m c^2 &         E = m & c^2
$
#counter(math.equation).update(n => n + 2)
?
$
  dd / (dd t) bi(f) &= (dd f_x) / (dd t) bi(hat(i)) + (dd bi(hat(i))) / (dd t) f_x + (dd f_y) / (dd t) bi(hat(j)) + (dd bi(hat(j))) / (dd t) f_y + (dd f_z) / (dd t) bi(hat(k)) + (dd bi(hat(k))) / (dd t) f_z \
  &= (dd f_x) / (dd t) bi(hat(i)) + (dd f_y) / (dd t) bi(hat(j)) + (dd f_z) / (dd t) bi(hat(k)) + [bold(Omega) times (f_x bi(hat(i)) + f_y bi(hat(j)) + f_z bi(hat(k)))] \
  &= ((dd bi(f)) / (dd t))_r + bold(Omega) times bi(f)(t)
$

=== 数学公式 IV
!
$
  cases(
    delim: "{",
    integral.cont_l bi(H) dot.c dd bi(l) = integral.double_S bi(J) dot.c dd bi(S) + integral.double_S (partial bi(D)) / (partial t) dot.c dd bi(S),
    integral.cont_l bi(E) dot.c dd bi(l) = - integral.double_S (partial bi(B)) / (partial t) dot.c dd bi(S),
    integral.cont_S bi(B) dot.c dd bi(S) = 0,
    integral.cont_S bi(D) dot.c dd bi(S) = integral.triple_V rho dd V,
  )
$

= 总结与思考
== 页面相关
=== 分栏 <fra-fenlan>
#v(0.5em)
#columns-of(
  (
    35%,
    [
      这里是栏一
      #align(center)[
        #image("../../assets/logo-name.svg", width: 80%)
        四川大学校徽及校名 #v(0.5em)
        #image("../../assets/emblem.svg", width: 40%)
        四川大学飞扬俱乐部
      ]
    ],
  ),
  (
    40%,
    uncover("2-")[
      这里是栏二
      #v(0.5em)
      - 无序列表环境示例
        + 有序列表环境示例
        + 有序列表环境示例
        + 有序列表环境示例
      - 无序列表环境示例
      - 无序列表环境示例
    ],
  ),
  (
    25%,
    uncover("3-")[
      这里是栏三
      #v(0.5em)
      四川大学校训 \
      #v(1em)
      海纳百川 \
      #v(0.25em)
      有容乃大
    ],
  ),
)

== 引用
=== 交叉引用
在Beamer中应避免过多的交叉引用, 此处编者给出了常用的引用命令及其示例.
#figure(
  {
    set text(size: sizes.small)
    table(
      columns: 3,
      inset: (x: 5pt, y: 2.5pt),
      align: (left, center, left),
      stroke: none,
      table.hline(stroke: 0.8pt),
      [命令], [显示项], [示例],
      table.hline(stroke: 0.4pt),
      raw("\\ref{<label>}"), [序号], ref(<assu-bianzhe>, supplement: none),
      raw("\\ref*{<label>}"), [序号], ref(<assu-bianzhe>, supplement: none),
      raw("\\nameref{<label>}"), [标题], [编者不会废话],
      raw("\\vref{<label>}"),
      [标题页码],
      context [节 1 见第 #counter(page).at(<fra-fenlan>).first() 页],
      raw("\\pageref{<label>}"),
      [页码],
      context [#counter(page).at(<assu-bianzhe>).first()],
      raw("\\vpageref{<label>}"),
      [页码],
      context [见第 #counter(page).at(<assu-bianzhe>).first() 页],
      raw("\\cref{<label>}"), [标题], ref(<assu-bianzhe>),
      raw("\\crefrange{<label>}"), [范围], [??--??],
      table.hline(stroke: 0.8pt),
    )
  },
  caption: [交叉引用命令表],
  kind: table,
  supplement: [Table],
)

=== 参考文献相关
#slide(repeat: 2, self => {
  let (only, uncover, alert) = utils.methods(self)
  // Beamer `[<+-| alert@+>]`: item N is revealed and alerted on subslide N.
  [
    - #only(1)[#alert[脚注]]#only(2)[脚注]#footnote[这是方法一.];
    - #uncover(
        "2-",
      )[#only(1)[脚注]#only(2)[#alert[脚注]]#footnote[这是方法二.].]
    虚拟偶像单篇@__2020-1, 多篇@__2016@m_possibilities_2018;
    - 虚拟偶像#footcite-full(<_ugc_2018>).
    - 虚拟偶像#footcite-full(<__2018>).
  ]
})

= 参考文献
== 参考文献
=== 文献目录 I
// SCU's `allowframebreaks` splits the 17 entries over three pages ([1]-[9], [10]-[16], [17]).
// Typst cannot break a frame and numbers every extra `bibliography` continuing from the previous one.
// So the real bibliography is clipped to its first nine entries here, and pages II and III list
// the remaining entries by hand with `cite(form: "full")` in the same order.
#let bib-rest(keys) = {
  set text(size: sizes.footnotesize)
  set par(hanging-indent: 28pt)
  for k in keys {
    par(cite(k, form: "full"))
  }
}
#box(width: 100%, height: 172pt, clip: true, place(top + left, bibliography(
  "ref.bib",
  full: true,
)))

=== 文献目录 II
// Hidden cites reproduce the order of SCU's `\nocite{*}` list ([6]-[9] are the uncited entries that come first in ref.bib).
#hide[#cite(<__2021>) #cite(<__2020>) #cite(<__2020-2>) #cite(<__2020-3>)]
#bib-rest((
  <__2019>,
  <__2019-1>,
  <piotr_dialogujac_2017>,
  <group_blackmagic_2014>,
  <__2009>,
  <black_digital_2006>,
  <k_dangers_2018>,
))

=== 文献目录 III
#bib-rest((<k_dangers_2018-1>,))

= 致谢
== 致谢
=== 致谢
#align(center)[
  本模板参考了Beamer, Tcolorbox等手册, 感谢宏包原作者及维护者 #v(0.5em)
  本模板参考了知乎, Stack Overflow等平台回答, 感谢相关问题解答者 #v(0.5em)
  本模板使用了开源字体——楷体: 霞鹜文楷(Github #hl("https://github.com/lxgw/LxgwWenKai/")[LxgwWenKai] 项目), 黑体: Source Han Sans (Github #hl("https://github.com/adobe-fonts/source-han-sans/")[source-han-sans] 项目), 感谢字体设计师设计的优秀字体 #v(0.5em)
  本模板参考了中国科学技术大学Beamer模板(Github #hl("https://github.com/ysx2000/USTCBeamerSX/")[USTCBeamerSX] 项目), 感谢原作者提供部分设计思路 #v(0.5em)
  本模板参考了清华大学Beamer模板(Github #hl("https://github.com/tuna/THU-Beamer-Theme/")[THU-Beamer-Theme] 项目), 中国科学技术大学Beamer模板(Github #hl("https://github.com/ustctug/ustcbeamer/")[ustcbeamer] 项目), 感谢原作者设计的优秀模板 #v(0.5em)

  若在使用过程中发现些许Bug, 感谢诸位理解, 在此也希望诸位能先行尝试多次编译 #v(0.5em)
  万分感谢诸位批评指正, 感谢诸位对模板及对制作者的支持!
]

#slide(title: none)[
  #align(center, text(size: sizes.Huge)[谢谢])
]

#show: appendix
= 附录A
== A那你
=== beamer宏包 <frame-abc>
测试

=== beamer宏包包 <frame-adc>
测试

= 附录B
== B那你
=== beamer宏包 <frame-abd>
测试

=== beamer宏包包 <frame-add>
测试
