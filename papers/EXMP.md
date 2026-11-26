```
    This paper explains how the ETC parser uses explicit
ambiguity to parser these 3 different sentences
     john gave mary a book
     john gave mary a beating
     john gave mary to the king
ETC maintains a list with a small number of stacks on it.
These are the rules which are applied to a stack.
     1. if stack[1]=pp & stack[2]=action then
            replace smallest positive slot in action with pp value
     2. if stack[1]=action & stack[2]=pp then
            replace largest negative slot in action with pp value
     3. if stack[1]=action & stack[2]=do then
            put actor of do into largest negative slot
            put object of do into smallest positive slot
     4. if stack[1]=prep & stack[2]=action then
            if prep is in action then wait
     5. if stack[1]=pp & stack[2]=prep & stack[3]=action then
            replace prep in action with pp
Here is how a parse of "john gave mary..." would proceed.

processing john
   (PP JOHN)

processing gave
   (PP JOHN)                        (PP JOHN)
   (ATRANS                          (DO (ACTOR -1)
     (ACTOR -1)                         (OBJECT 1))
     (OBJECT 1)                           |
     (TO $TO))                            |
       |                                  |
       |2                                 |2
       V                                  V
   (ATRANS                          (DO (ACTOR JOHN)
     (ACTOR JOHN)                       (OBJECT 1))
     (OBJECT 1)
     (TO $TO))

processing mary
   (PP MARY)                        (PP MARY)
   (ATRANS                          (DO (ACTOR JOHN)
     (ACTOR JOHN)                       (OBJECT 1))
     (OBJECT 1)                           |
     (TO $TO))                            |
       |      \ 1                         |
       |1       \                         |1
       V         _\|                      V
   (ATRANS          (ATRANS         (DO (ACTOR JOHN)
     (ACTOR JOHN)     (ACTOR JOHN)      (OBJECT MARY))
     (OBJECT MARY)    (OBJECT 1)
     (TO $TO))        (TO MARY))
The ATRANS is split into two paths because the verb has
two object cases indicated by a 1 (direct object) and a
dative preposition (to or for).  This is a feature of
English, not of the word give (other words like this:
send, bring, order, teach, sell, tell ...)
At this point we have three stacks.
Now suppose the rest of the sentence is "... a book"

processing book
   (PP BOOK)        (PP BOOK)       (PP BOOK)
   (ATRANS          (ATRANS         (DO (ACTOR JOHN)
     (ACTOR JOHN)     (ACTOR JOHN)      (OBJECT MARY))
     (OBJECT MARY)    (OBJECT 1)          |
     (TO $TO))        (TO MARY))          |
       |                |                 |
       |0               |1                |0
       V                V                 V
      NIL           (ATRANS              NIL
                      (ACTOR JOHN)
                      (OBJECT BOOK)
                      (TO MARY))

If the rest of the sentence is "... to the king":

processing to
   (PREP $TO)       (PREP $TO)      (PREP $TO)
   (ATRANS          (ATRANS         (DO (ACTOR JOHN)
     (ACTOR JOHN)     (ACTOR JOHN)      (OBJECT MARY))
     (OBJECT MARY)    (OBJECT 1)          |
     (TO $TO))        (TO MARY))          |
       |                |                 |
       |4               |0                |0
       V                V                 V
   (PREP $TO)          NIL               NIL
   (ATRANS
     (ACTOR JOHN)
     (OBJECT MARY)
     (TO $TO))
processing king
   (PP KING)
   (PREP $TO)
   (ATRANS
     (ACTOR JOHN)
     (OBJECT MARY)
     (TO $TO))
       |
       |5
       V
   (ATRANS
     (ACTOR JOHN)
     (OBJECT MARY)
     (TO KING))

If the rest of the sentence is "... a beating":

processing beating
   (PROPEL          (PROPEL         (PROPEL
     (ACTOR -1)       (ACTOR -1)       (ACTOR -1)
     (TO 1))          (TO 1))          (TO 1))
   (ATRANS          (ATRANS         (DO (ACTOR JOHN)
     (ACTOR JOHN)     (ACTOR JOHN)      (OBJECT MARY))
     (OBJECT MARY)    (OBJECT 1)          |
     (TO $TO))        (TO MARY))          |
       |                |                 |
       |0               |0                |3
       V                V                 V
      NIL              NIL          (PROPEL
                                       (ACTOR JOHN)
                                       (TO MARY))
```
