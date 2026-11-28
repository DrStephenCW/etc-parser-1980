# Notes on our parser, ETC.

<p align="center">By<br>
Stephen Whitehill<br>
Stephen Willson</p>

<p align="center">Copyright (c) 1980</p>

Words are read from left to right. As each word is seen, a list of the
possible definitions associated with each word is pushed on a stack (called
CDLIST in our code).

If the stack contains more than one list of definitions, an attempt is made to
integrate the top two lists of definitions together. If one list of
definitions is of size n and the other is of size m, then at most n\*m
integrations can occur. If and only if at least one integration takes place,
then the list of any new merged definitions (conceptualizations) replaces the
top two lists on the stack. If no integrations succeed, then the stack is
unaltered and processing continues with the next word. If an integration
succeeded, further attempts are made to integrate the new top list on the
stack and the second to the top list. This continues until either there is
only one list on the stack, or the integration process fails.

Each definition is a list of CD templates with numbers filling the unknown
slots. These numbers indicate the order in which objects fill the template in
the absence of contrary information, e.g., prepositions or passive voice.

The integration process is the heart of our system and the most complicated
part. There are many different ways CD's can be integrated together, however,
not all of these are meaningful. We have divided the cases according the
following scheme. Each CD can be either a picture-producer (PP), an undefined
action (DO), a defined action containing an undefined action (HASDO), or a
defined action (NODO). The following table shows how these different cases are
handled.

```
TOS  TOS-1              Action taken
---  -----              ------ -----
PP - Action             Replace lowest available positive slot
                         in action with PP

Action - PP             Replace highest available negative slot
                         in action with PP

PP - PP                 Take no action

Action - Action
===============

DO - DO                 Take no action

DO - HASDO              Take information from DO and integrate
                         into the undefined action in the HASDO

DO - NODO               Take no action

HASDO - DO              Take information from the HASDO and
                          integrate into the DO

HASDO - HASDO
```

---

*Note (2026): the file ends here, with the HASDO - HASDO row left blank. It
is an unfinished draft, like [PAPER1](PAPER1.md). The finished version is
[The ETC Parser](PAPER3.md) (4 Feb 1980), whose table gives that row as
"Nested undefined action / Same: integrate cd2 into cd1".*
