local ls = require("luasnip")
local fmta = require("luasnip.extras.fmt").fmta

return {
  ls.snippet(
    {
      trig = "article",
      name = "Scientific article",
      dscr = "Create a minimal LaTeX article with common scientific packages",
    },
    fmta(
      [[
\documentclass[11pt,a4paper]{article}

\usepackage{amsmath,amssymb,bm}
\usepackage{graphicx}
\usepackage{booktabs}
\usepackage{hyperref}

\title{<>}
\author{<>}
\date{\today}

\begin{document}

\maketitle

<>

\end{document}
]],
      {
        ls.insert_node(1, "Title"),
        ls.insert_node(2, "Author"),
        ls.insert_node(0),
      }
    )
  ),
}
