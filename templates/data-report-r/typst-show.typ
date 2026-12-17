#show: doc => article(
  $if(title)$
    title: [$title$],
  $endif$
  $if(subtitle)$
    subtitle: [$subtitle$],
  $endif$
  $if(by-author)$
    author: [$for(by-author)$$it.name.literal$$sep$, $endfor$],
  $endif$
  $if(affiliation)$
    affiliation: [$affiliation$],
  $endif$
  $if(date)$
    date: [$date$],
  $endif$
  $if(lang)$
    lang: "$lang$",
  $endif$
  $if(logo)$
    logo: "$logo$",
  $endif$
  $if(paper)$
    paper: "$paper$",
  $endif$
  $if(fontsize)$
    fontsize: $fontsize$,
  $endif$
  $if(mainfont)$
    mainfont: "$mainfont$",
  $endif$
  $if(headingfont)$
    headingfont: "$headingfont$",
  $endif$
  $if(primary-color)$
    primary-color: "$primary-color$",
  $endif$
  $if(accent-color)$
    accent-color: "$accent-color$",
  $endif$
  $if(line-color)$
    line-color: "$line-color$",
  $endif$
  $if(uppercase-title)$
    uppercase-title: $uppercase-title$,
  $endif$
  doc,
)
