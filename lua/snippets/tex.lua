local ls = require("luasnip")
local fmta = require("luasnip.extras.fmt").fmta
local i = ls.insert_node
local s = ls.snippet

return {
  s(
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
  s(
    {
      trig = "leq",
      name = "Labeled equation",
      dscr = "Equation environment with an eq: label",
    },
    fmta(
      [[
\begin{equation}
    <>
\label{eq:<>}
\end{equation}
]],
      {
        i(1),
        i(2, "label"),
      }
    )
  ),
  s(
    {
      trig = "boxalign",
      name = "Boxed aligned equations",
      dscr = "A boxed aligned block inside a numbered equation",
    },
    fmta(
      [[
\begin{equation}
\boxed{
\begin{aligned}
    <>
\end{aligned}}
\label{eq:<>}
\end{equation}
]],
      {
        i(1),
        i(2, "label"),
      }
    )
  ),
  s(
    {
      trig = "mat4",
      name = "Four-row column vector",
      dscr = "A four-row bmatrix column vector",
    },
    fmta(
      [[
\begin{bmatrix}
<>\\
<>\\
<>\\
<>
\end{bmatrix}
]],
      {
        i(1, "x_1"),
        i(2, "x_2"),
        i(3, "x_3"),
        i(4, "x_4"),
      }
    )
  ),
  s(
    {
      trig = "figimg",
      name = "Image figure",
      dscr = "A labeled figure containing includegraphics",
    },
    fmta(
      [[
\begin{figure}[htbp]
    \centering
    \includegraphics[width=<>]
      {<>}
    \caption{<>}
    \label{fig:<>}
\end{figure}
]],
      {
        i(1, "0.9\\textwidth"),
        i(2, "path/to/image.pdf"),
        i(3, "Caption."),
        i(4, "label"),
      }
    )
  ),
  s(
    {
      trig = "figinput",
      name = "TikZ input figure",
      dscr = "A labeled figure that resizes an input TikZ file",
    },
    fmta(
      [[
\begin{figure}[htbp]
    \centering
    \resizebox{<>}{!}{%
      \input{<>}}
    \caption{<>}
    \label{fig:<>}
\end{figure}
]],
      {
        i(1, "0.88\\textwidth"),
        i(2, "path/to/figure.tex"),
        i(3, "Caption."),
        i(4, "label"),
      }
    )
  ),
  s(
    {
      trig = "lstmat",
      name = "MATLAB listing",
      dscr = "A MATLAB lstlisting with caption and label",
    },
    fmta(
      [[
\begin{lstlisting}[
  style=matlab,
  caption={<>},
  label={lst:<>}
]
<>
\end{lstlisting}
]],
      {
        i(1, "Caption."),
        i(2, "label"),
        i(3),
      }
    )
  ),
  s(
    {
      trig = "pcite",
      name = "Biblatex citation",
      dscr = "Insert a biblatex parencite command",
    },
    fmta([[\parencite{<>}]], { i(1, "citation-key") })
  ),
  s(
    {
      trig = "pcitep",
      name = "Biblatex citation with page",
      dscr = "Insert a Ukrainian page locator with parencite",
    },
    fmta([[\parencite[с.~<>]{<>}]], {
      i(1, "1"),
      i(2, "citation-key"),
    })
  ),
  s(
    {
      trig = "eqr",
      name = "Equation reference",
      dscr = "Reference an eq: label",
    },
    fmta([[\eqref{eq:<>}]], { i(1, "label") })
  ),
  s(
    {
      trig = "figr",
      name = "Ukrainian figure reference",
      dscr = "Insert рис. followed by a fig: reference",
    },
    fmta([[рис.~\ref{fig:<>}]], { i(1, "label") })
  ),
  s(
    {
      trig = "texpath",
      name = "TeX path",
      dscr = "Insert a path command for a source or model file",
    },
    fmta([[\path{<>}]], { i(1, "path/to/file") })
  ),
  s(
    {
      trig = "modelcmp",
      name = "Model graph comparison",
      dscr = "Call the ModelGraphComparison macro used by the 6DOF report",
    },
    fmta(
      [[
\ModelGraphComparison
  {<>}{<>}
  {<>}
  {<>}
]],
      {
        i(1, "scenario"),
        i(2, "figure-name"),
        i(3, "Scenario caption"),
        i(4, "quantity"),
      }
    )
  ),
}
