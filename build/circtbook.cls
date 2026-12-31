% Page design for the CIRCT books. Needs XeLaTeX and the Source fonts that come with TeX Live.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{circtbook}[2026/12/30 CIRCT engineering books]
\LoadClass[10pt,twoside,openany]{book}
\RequirePackage[paperwidth=7.25in,paperheight=9.38in,top=.82in,bottom=.8in,inner=.9in,outer=.78in,headsep=18pt]{geometry}
\RequirePackage{fontspec}
\RequirePackage{sourceserifpro}
\RequirePackage[semibold]{sourcesanspro}
\RequirePackage[scale=.87]{sourcecodepro}
\RequirePackage[english]{babel}
\RequirePackage{microtype,xcolor,graphicx,float,caption,array,booktabs,longtable,multicol,enumitem,needspace,etoolbox}
\RequirePackage{titlesec,titletoc,fancyhdr,listings,fancyvrb,fvextra,imakeidx,tikz}
\RequirePackage[most]{tcolorbox}
\RequirePackage[hidelinks,bookmarksnumbered]{hyperref}
\linespread{1.08}
\setlength{\parindent}{1.3em}
\setlength{\emergencystretch}{2em}
\raggedbottom
\frenchspacing

% --- small things used in the text
\newcommand{\code}[1]{{\ttfamily #1}}
\pdfstringdefDisableCommands{\let\code\@firstofone}
\newcommand{\sans}{\sffamily}

% --- headings
\newcommand{\chaplabel}{\large\sans\bfseries\color{black!65}\chaptertitlename\ \thechapter}
\titleformat{\chapter}[display]{\sans\bfseries\raggedright}{\chaplabel}{3pt}{\fontsize{21}{25}\selectfont}
\titlespacing*{\chapter}{0pt}{40pt}{20pt}
\titleformat{\section}{\sans\bfseries\fontsize{13}{16}\selectfont\raggedright}{\thesection}{.7em}{}
\titlespacing*{\section}{0pt}{17pt plus 3pt}{5pt}
\titleclass{\part}{top}
\titleformat{name=\chapter,numberless}[display]{\sans\bfseries\raggedright}{}{0pt}{\fontsize{21}{25}\selectfont}
\titlespacing*{name=\chapter,numberless}{0pt}{12pt}{14pt}
\titleformat{\part}[display]{\sans\bfseries\raggedright}{\large\color{black!65}Part \thepart}{4pt}{\fontsize{24}{28}\selectfont}
\titlespacing*{\part}{0pt}{130pt}{16pt}
\setcounter{secnumdepth}{1}
\setcounter{tocdepth}{0}
\titlecontents{part}[0pt]{\addvspace{5pt}\sans\bfseries}{Part \thecontentslabel. }{}{}
\titlecontents{chapter}[2em]{\sans}{\contentslabel{2em}}{\hspace*{-2em}}{\titlerule*[.6em]{.}\contentspage}
\pagestyle{fancy}
\fancyhf{}
\renewcommand{\headrulewidth}{0pt}
\newcommand{\booktitle}{}
\fancyhead[LE]{\small\sans\thepage\quad\booktitle}
\fancyhead[RO]{\small\sans\nouppercase{\leftmark}\quad\thepage}
\renewcommand{\chaptermark}[1]{\markboth{#1}{}}
\fancypagestyle{plain}{\fancyhf{}\fancyfoot[C]{\small\sans\thepage}}
\setlength{\headheight}{14pt}

% --- figures and tables
\captionsetup{font={small,sf},labelfont=bf,labelsep=quad}
\captionsetup[table]{justification=raggedright,singlelinecheck=false,skip=4pt}
\newenvironment{booktable}{\sans\small\renewcommand{\arraystretch}{1.12}\setlength{\tabcolsep}{5pt}}{}
\newcolumntype{P}[1]{>{\raggedright\arraybackslash}p{#1}}
\setlength{\LTleft}{0pt}
\definecolor{ink}{HTML}{1B1B1B}
\definecolor{register}{HTML}{DFE6F2}
\definecolor{memory}{HTML}{F3F1EC}
\tikzset{every picture/.style={line cap=butt,line join=miter,color=ink},
  lab/.style={anchor=base,inner sep=0pt,outer sep=0pt},
  lab l/.style={anchor=base west,inner sep=0pt,outer sep=0pt},
  lab r/.style={anchor=base east,inner sep=0pt,outer sep=0pt}}

% --- program listings: \listing{label}{caption}{file}{first}{last}, printed from the file itself
\lstset{language=Ruby,basicstyle=\ttfamily\fontsize{8.6}{10.5}\selectfont,columns=fullflexible,keepspaces=true,
  keywordstyle=\bfseries,commentstyle=\itshape\color{black!65},stringstyle=\color{black!80},showstringspaces=false,
  numbers=left,numberstyle=\ttfamily\fontsize{7.5}{10}\selectfont\color{black!40},numbersep=8pt,xleftmargin=22pt,
  breaklines=true,breakindent=14pt,aboveskip=2pt,belowskip=2pt,morekeywords={require_relative,input,output,wire,instance,port,parameter,behavior,sequential,raise}}
% programs in assembly language: only the comments are marked
\newcommand{\assembly}{\lstset{language={},morecomment=[l]{;}}}
\newcommand{\riscv}{\lstset{language={},morecomment=[l]{\#}}}
\newcommand{\inC}{\lstset{language=C}}
\newcounter{listing}[chapter]
\renewcommand{\thelisting}{\thechapter.\arabic{listing}}
\newcommand{\listinghead}[2]{\par\addvspace{9pt}\noindent\rule{\linewidth}{.7pt}\par\nobreak\vskip2pt
  \noindent{\sans\small #1\hfill\footnotesize\code{#2}}\par\nobreak\vskip1pt\noindent{\color{black!35}\rule{\linewidth}{.3pt}}\par\nobreak}
\newcommand{\listingfoot}{\nobreak\vskip-2pt\noindent\rule{\linewidth}{.7pt}\par\addvspace{8pt}}
\newcommand{\roomfor}[2]{\begingroup\count@=#2\advance\count@ by-#1\advance\count@ by7
  \ifnum\count@>34\count@=8\fi\if@nobreak\else\Needspace{\count@\baselineskip}\fi\endgroup}
\newcommand{\listing}[5]{\roomfor{#4}{#5}\refstepcounter{listing}\label{#1}%
  \listinghead{\textbf{Listing \thelisting}\quad #2}{\filename{#3}}%
  \lstinputlisting[firstline=#4,lastline=#5,firstnumber=#4]{#3}\listingfoot}
% the same without a number, for answers and small pieces
\newcommand{\piece}[3]{\roomfor{#2}{#3}\listinghead{\strut}{\filename{#1}}%
  \lstinputlisting[firstline=#2,lastline=#3,firstnumber=#2]{#1}\listingfoot}
% \library... : lines quoted from the circt library, kept in the folder library/
\newcommand{\librarylisting}[5]{\roomfor{1}{#5}\refstepcounter{listing}\label{#1}%
  \listinghead{\textbf{Listing \thelisting}\quad #2}{\detokenize{#3}}%
  \lstinputlisting[firstnumber=#4]{library/#3}\listingfoot}
\newcommand{\filename}[1]{\filename@parse{#1}\detokenize\expandafter{\filename@base}.\filename@ext}
\DefineVerbatimEnvironment{terminal}{Verbatim}{fontsize=\fontsize{9}{11}\selectfont,xleftmargin=1.4em,breaklines,samepage=false}

% --- examples, notes and exercises
\tcbset{boxset/.style={before={\par\addvspace{11pt}\noindent},after={\par\addvspace{11pt}}}}
\newcounter{example}[chapter]
\renewcommand{\theexample}{\thechapter.\arabic{example}}
\newenvironment{example}[1]{\refstepcounter{example}\begin{tcolorbox}[enhanced,breakable,colback=memory,boxrule=0pt,frame hidden,sharp corners,
  boxset,parbox=false]\noindent{\sans\bfseries\small Example \theexample\quad #1}\par\smallskip\noindent\ignorespaces}{\end{tcolorbox}}
\newenvironment{note}[1]{\begin{tcolorbox}[enhanced,breakable,colback=white,frame hidden,boxrule=0pt,borderline west={2pt}{0pt}{black!40},sharp corners,
  left=8pt,right=0pt,top=0pt,bottom=0pt,boxset,parbox=false]\small\noindent{\sans\bfseries #1}\par\smallskip\noindent\ignorespaces}{\end{tcolorbox}}
\newcounter{exercise}[chapter]
\renewcommand{\theexercise}{\thechapter.\arabic{exercise}}
\newcommand{\exlevel}[1]{\par\if@nobreak\else\needspace{4\baselineskip}\fi\addvspace{8pt}\noindent\textit{#1}\par\nobreak\addvspace{4pt}}
\newenvironment{exercise}{\par\addvspace{4pt}\refstepcounter{exercise}\begin{list}{}{\leftmargin=27pt\labelwidth=27pt\labelsep=0pt\topsep=0pt\partopsep=0pt\parsep=3pt\itemsep=0pt\itemindent=0pt
  \renewcommand{\makelabel}[1]{\sans\bfseries\small ##1\hfil}}\item[\theexercise]\ignorespaces}{\end{list}}
\setlist{topsep=5pt,itemsep=2pt,parsep=1pt}

% --- the first pages
\newcommand{\bookfront}[3]{% volume number, title, subtitle
  \renewcommand{\booktitle}{#2}\hypersetup{pdftitle={#2},pdfauthor={CIRCT project}}%
  \pagestyle{empty}\IfFileExists{cover.png}{\begin{tikzpicture}[remember picture,overlay]\node[inner sep=0pt] at (current page.center)
    {\includegraphics[width=\paperwidth,height=\paperheight]{cover.png}};\end{tikzpicture}\clearpage\mbox{}\clearpage}{}%
  \vspace*{1.2in}{\sans\raggedright\parindent=0pt{\bfseries\color{black!70}Hardware Systems with circt-rb\enspace·\enspace Volume #1\par}\vskip40pt
  {\fontsize{27}{31}\selectfont\bfseries #2\par}\vskip10pt{\fontsize{13}{18}\selectfont\parbox{4.6in}{\raggedright #3}\par}}\clearpage}
\newenvironment{colophon}{\vspace*{\fill}\footnotesize\raggedright\parindent=0pt\parskip=5pt}{\par\clearpage\pagestyle{fancy}}
