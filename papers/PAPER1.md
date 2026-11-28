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
part. There are six cases. The first case is if the top two definitions both
represent objects. In this case, no integration is possible.

If the definition from the top element of the stack is an object and the
definition from the second element is an action, the object is substituted for
the lowest valued slot in the action (usually the subject).

If the definition from the top element of the stack is an object and the
definition from the second element of the stack is an action, the object is
substituted for the lowest available slot other than slot 1 (usually one of
the objects).

The fourth and fifth cases are similar. If either of the top two elements
contains an undefined action (but both don't) then an attempt is made to
integrate the defined action into the undefined one retaining as much
information as possible from both CD's. (Looking at the example output for the
sentence "John giving Mary a kiss gave John a kick" on the last couple of
pages of our examples would be instructive.)

The sixth and most difficult case occurs when both lists contain undefined
action slots. This case is divided into

---

*Note (2026): the file ends here, in mid-sentence. It is the same on all
three tape save sets that hold it (2,664 bytes each time), so this is how it
was left in 1980, not damage to the tape. The revised draft,
[PAPER2](PAPER2.md), stops at the same point. The finished version is
[The ETC Parser](PAPER3.md) (4 Feb 1980), which covers all the cases in one
table. The case this draft was about to describe, two undefined actions, is
"Nested undefined action / Same: integrate cd2 into cd1" there.*
