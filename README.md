# nwafu-slides

西北农林科技大学（NWAFU）非官方 [Touying](https://github.com/touying-typ/touying) 幻灯片主题，视觉风格参照 [SCU-Beamer-Theme](https://github.com/FvNCCR228/SCU-Beamer-Theme)，16:9，中英文界面可切换。

本项目与西北农林科技大学没有隶属关系，不代表学校。

## 使用

```sh
typst init @preview/nwafu-slides:0.1.0
```

或在已有文档中导入：

```typst
#import "@preview/nwafu-slides:0.1.0": *

#show: nwafu-theme.with(
  config-info(
    title: [标题],
    subtitle: [副标题],
    author: [作者],
    institution: [西北农林科技大学],
    date: datetime.today(),
  ),
)

#title-slide()

= 章节
== 小节
=== 页面标题

正文内容
```

标题层级固定为三级：`=` 章节（出现在页眉导航，不单独成页），`==` 小节（自动生成一页目录），`===` 一页幻灯片。完整的演示文档见 `template/main.typ`。

需要 Typst 0.15.0 或更新版本，依赖 `@preview/touying:0.8.0`。

## 字体

Typst 包不能自带字体。主题使用下列字体，缺失时 Typst 会回退到其他字体，页面外观会与设计不符：

| 用途 | 字体 |
|---|---|
| 西文 | Roboto |
| 中文 | Noto Sans CJK SC |
| 等宽 | Ubuntu Mono |
| 公式 | Latin Modern Math |
| 楷体（强调） | LXGW WenKai |
| 封面校训 | Zhi Mang Xing |
| 图标 | Font Awesome 5 Free Solid、Font Awesome 5 Brands |

用 `nwafu-theme` 的 `fonts:` 参数可以覆盖前六项。

## 主要参数

`nwafu-theme` 的参数与取值：

| 参数 | 取值 | 默认 |
|---|---|---|
| `lang` | `"zh"`、`"en"` | `"zh"` |
| `palette` | `"green"`、`"gold"` 或包含全部颜色角色的字典 | `"green"` |
| `block-display` | `"colorful"`、`"followtheme"`、`"allgrey"` | `"colorful"` |
| `miniframes` | `"follow"`、`"separate"`、`"none"` | `"follow"` |
| `navigation` | `"1-2-3"` 的子集或 `"none"` | `"1-2-3"` |
| `background` | `"full"`、`"lite"`、`"none"` | `"full"` |
| `outline-columns` | `1`、`2` | `2` |
| `landmark` | `landmark("sanhao")`、`none` 或任意 `image(..)` | `landmark("sanhao")` |
| `motto` | 内容 | `[诚朴勇毅]` |
| `footer-logo`、`title-logo` | `image(..)` 或 `none` | 校名标识 |

另有定理类环境（`theorem`、`definition`、`lemma` 等）、`code-block`、`box-green-gold`、`box-gold-leaf`、`subfigures`、`goto`、`goback`、`mail`、`footcite-full` 和字号表 `sizes`。用法见 `template/main.typ`。

## 开发

仓库提供 Nix devShell，固定了 Typst、字体和其他工具的版本：

```sh
nix develop
just          # 列出所有命令
just build    # 编译 template/main.typ
just check    # 格式检查、模板和保真度测试（CI 运行的内容）
```

## 许可与来源

本包由多种许可的文件组成，不同文件适用不同条款：

| 文件 | 许可 |
|---|---|
| 除下列文件外的所有文件（`src/`、`lib.typ`、`template/` 等） | [MIT](LICENSE) |
| `assets/landmarks/sanhao.png`（三号教学楼线稿） | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)，署名见 [`assets/landmarks/CREDITS.md`](assets/landmarks/CREDITS.md) |
| `assets/emblem.svg`、`assets/emblem-watermark.svg`、`assets/logo-name.svg`、`assets/name-cn-white.svg`（校徽与校名标识） | 不适用 MIT。这些是西北农林科技大学的标识，版权归学校所有，仅作裁剪和改色，使用须遵守学校对标识的规定，来源见[学校标志页](https://www.nwafu.edu.cn/xxgk/xxbz/xh/index.htm) |

页面几何和配色参照 [SCU-Beamer-Theme](https://github.com/FvNCCR228/SCU-Beamer-Theme)（LPPL 1.3c）。
