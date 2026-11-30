\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{tp}[2021-12-04 tp class model ]
% Version avec correction : \def\avecCorrection{} avant le chargement de la classe
\ifdefined\avecCorrection
  \LoadClass[addpoints,answers]{exam}
\else
  \LoadClass[addpoints]{exam}
\fi

\usepackage{amsmath}
\usepackage{amsthm}
\usepackage{amsfonts}
\usepackage{amssymb}
\usepackage{mathrsfs}
\usepackage{fancybox}
\usepackage{listings}
%\usepackage{xcolor}
\usepackage[svgnames]{xcolor}
\usepackage[most]{tcolorbox}
\usepackage{blindtext}
\usepackage{hyperref}
\usepackage{graphicx} 
\usepackage{caption}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% custom box
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\newtcolorbox{boxwithtitle}[2][]{%
 attach boxed title to top center
		 = {yshift=-8pt},
 colback         = gray!8!white,
 colframe        = black,
 coltext         = black,
 fonttitle       = \bfseries,
 colbacktitle    = black,
 coltitle        = white,
 title           = #2,#1,
 enhanced,
}




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% listings configuration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\lstdefinestyle{default}{
}

\lstdefinestyle{code}{
    belowcaptionskip=1\baselineskip,
    breaklines=true,
    frame=none,
    numbers=none,
    basicstyle=\footnotesize\ttfamily,
    keywordstyle=\bfseries\color{green!40!black},
    commentstyle=\itshape\color{purple!40!black},
    identifierstyle=\color{blue},
    backgroundcolor=\color{gray!10!white},
}


\lstnewenvironment{python}
  {\lstset{style=code,language=python}}
  {}

\lstnewenvironment{pythonb}
  {\lstset{style=default,language=python}}
  {}

\newcommand{\bash}[1]{\lstinline[style=code,language=bash]{\$> #1}}
\newcommand{\bashb}[1]{\lstinline[style=default,language=bash]{\$> #1}}
\newcommand{\codeline}[1]{\lstinline[style=code,language=bash]{#1}}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Nouvelles commandes
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\newcommand{\indication}[1]{\begin{tcolorbox}[arc=1ex, colback=Seashell, colframe=Seashell, left=3pt, right=3pt, top=3pt, bottom=2pt]
   \underline{indication:} \vspace{0.3cm} #1
\end{tcolorbox}

}


%% \union - Example: \union{j \in J}{A_j}                            
\newcommand{\union}[2]{\underset{#1}\bigcup #2}                      
                                                                     
%% \inter - like \union, but with \bigcap                            
\newcommand{\inter}[2]{\underset{#1}\bigcap #2} 

\renewcommand{\qedsymbol}{$\blacksquare$}
\newcommand{\titreTP}[1]{\newcommand{\@titreTP}{#1}}
\newcommand{\DatePublication}[1]{\newcommand{\@DatePublication}{#1}}
\newcommand{\ModuleName}[1]{\newcommand{\@ModuleName}{#1}}
\newcommand{\authorTP}[1]{\newcommand{\@authorTP}{#1}}
\newcommand{\styleCode}[1]{\newcommand{\@styleCode}{#1}}


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Parametres 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%ovalbox parameters
\cornersize {2}
\setlength{\fboxsep }{2.5mm }
\setlength{\fboxrule }{1mm }



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Mise en forme
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\title{\ovalbox{TP - \textbf{ \@titreTP}}}
%\firstpageheader{\@ModuleName}{\@titreTP}{\@DatePublication}
\runningheader{\@ModuleName}{\@titreTP}{\@DatePublication}
%\firstpagefooter{\@authorTP}{}{Page \thepage\ of \numpages}
\runningfooter{\@authorTP}{}{Page \thepage\ of \numpages}
\runningfootrule


%\lstset{style=code}

