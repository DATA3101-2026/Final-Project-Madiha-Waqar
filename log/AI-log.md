# AI-log

2026-10-28

# Instructions

Remember to use this to log your project process every time you use AI. Each time you add a row, commit it, with relevant notes about updating the log. This allows me to be able to see how you worked through problems if using LLMs.
| Date | Stage | Tool | What I asked | What I did with it |
|---|---|---|---|---|
| 9th November | Stage 2 | Claude | How to fix the rows not displaying? | I followed its suggestion to use `skip = 9` in `read_csv()`, which skips the introductory information and empty lines so R starts reading from the actual column headings. |
| 28th November | Stage 3 | Claude | I asked Claude to help me write the cleaning code function so I can apply that to all provinces instead of writing for each one. I also decided to only extract the 10 basket items instead of cleaning all 106 products, and asked Claude how to do that. I also explained what data I wanted to analyse and what graphs I needed (for example, wages vs grocery prices since COVID). | Claude first wrote a script, which I chose not to use. Instead it explained each function as I wrote the code. I asked it to help me with correcting the wage file using provincial government websites, and matching wages to months. I picked the 10 grocery items, typed, ran and checked all the code in RStudio, wrote the comments, and chose which graphs I wanted. |