# The ETC Parser

<p align="center">By<br>
Stephen Whitehill<br>
and<br>
Stephen Willson</p>

<p align="center">Copyright (c) 1980</p>

This paper describes the parser ETC, an English to Conceptual Dependancy
translater. ETC differed from other parsers previously written in very
substantial ways. For instance, the ETC parser did not have rules associated
with individual words as such parsers as ELI, MCELI, and CA did. Rather,
templates representing the information conveyed by each word were identified
with that word. Rules were encoded into the parser which described how these
templates could be combined. These templates were nothing more than Conceptual
Dependancy (Cd) frameworks. As examples, notice the definitions below:

```
(dw kiss                ~"dw" means "define word"
        [pp kiss]
        [moveb (actor -1)
               (object (lips -1))
               (to 1)])
(dw kick
        [ptrans (actor -1)
                (object 2)
                (to 1)
                (from -1)
                (inst [moveb (actor -1)
                             (object (foot -1))
                             (to 2)]]
        [caused (effect [statechange
                        (state joy)
                        (object 1)
                        (oldstate X)
                        (newstate >X)])
                (causedby [do])]
        [moveb (actor -1)
               (object (foot -1))
               (to 1)])
```

The definitions associated with each word represented the differing "senses" a
word could have. The word "kiss" could be either a chocolate candy or an
action. The word "kick" could mean, in one sense, a person's foot hitting
another object, could be an INSTrument in a Physical-TRANSfer (PTRANS), or
could have yet another sense, that of being mentally kicked, as in this
example sentence: "John kissing Mary gave John a kick".

Our goal was to write a parser that "understood" the process of contructing a
more meaningful Cd from other less meaningful Cd's. We believed that this
ability would make our parser more easily extensible than those found in other
Natural Language parsers.

Previous work on parsers (namely ELI, MCELI, and CA) had focused on the need
for the parser to have certain expectations about how words could interact.
Our parser had rules which defined how different MEANINGS could interact. In
ELI and MCELI, word definitions had programs associated with them that created
expectations that were then satisfied by later word definitions. This proved
to be insufficiently flexible, and as a result the CA parser was written. This
parser had the ability to work both ways as far as expectations were
concerned, that is to say, CA word definitions had programs associated with
them that attempted to reduce the ambiguity caused by the differing senses of
a word by setting up expectations that could be satisfied by a word definition
already encountered, or by some word yet to have been seen in the sentence.

Our system had no rules associated with words concerning what type or class of
words were expected to be seen in the sentence in the future. Rather, our
parser had high level rules that described how Cd constructs could be
integrated together in meaningful ways. Given the sentence, "John gave Mary a
kiss", our system first obtained from the dictionary definitions for each word
the following list of Cd expressions:

```
        John:  [pp john]
        gave:  [atrans (actor -1)
                        (object 2)
                        (to 1)
                        (from -1)]
                [do     (-1 -1) (1 1)]
        Mary:   [pp mary]
        kiss:   [pp chocolate]
                [moveb (actor -1) (object (lips -1)) (to 1)]
```

Our system combined the Cd's above into the following:

```
                (atrans (actor john)
                        (object kiss)
                        (from john)
                        (to mary))
        and
                (moveb   (actor john)
                         (object (lips john)
                         (to mary)).
```

Notice that our system found both meanings of the sentence, namely that John
gave Mary a chocolate and that John kissed Mary.

Because our parser worked with meanings and not words, it had no trouble
parsing the following two sentences identically:

John told Mary that Sam gave Susan the book.\
and\
Sam gave Susan the book, John told Mary.

Our system used no syntactic information from the sentence except word order.
Because the meaning of each clause above can only be integrated with the other
in only one meaningful way, the fact that one clause preceded the other was
not important.

It should be pointed out that nothing in our technique required that
Conceptual Dependency be the knowledge representation. Our parser did not use
the fact that there are eleven primitives, nor does it use that fact that
certain slots could be filled only by certain types of objects (i.e., animate,
body part). The only distinction made was between objects and actions. Any
knowledge representation with any number of primitives could have served as
the output of this parser.

The difficulty in programming the parser was in determining exactly how the
different parts of a Cd could interact. It was easy to say "Well, these two
Cd's obviously go together like THIS", but it was much more difficult to
explain that to the computer. After much analysis we classified as many of the
cases that were possible as we could and then wrote a LISP program to handle
these.

An explanation of these rules begins with an explanation of the different
types of Cd fragments that the parser can encounter. These are summarized in
the table below along with the abbreviation used to refer to each.

```
Cd fragment example             Name

[pp x]                          Picture producer

[atrans (actor -1)              Action
        (object 2)
        (to 1)
        (from -1)]

[do]                            Undefined action

[mtrans (actor -1)              Nested undefined action
        (object [do])
        (from -1)
        (to 1)]

[to 1]                          Partial Cd
```

The above types of Cd parts could interact in many ways. Our main routine
INTEGRATE took as arguments two of these and attempted to integrate them
together. Before explaining that, an explanation of how definitions were
remembered is in order.

Words were read in the usual left to right fashion. As each word was read, a
list of the definitions associated with that word were pushed on a stack. If
the stack had only one list on it, then processing stopped for that word. If
the stack had more than one list on it, then a routine TRANSFORM was called
with the top two lists on stack as parameters which in turn called INTEGRATE
on all the possible combinations of the definitions from each list. TRANSFORM
collected those results. If no integrations succeeded, TRANSFORM was finished
and processing continued with the next word. If and only if at least one
integration returned an integrated meaning then the top two lists were removed
and the integrated result list put onto the stack. TRANSFORM then called
itself recursively to attempt to integrate the new meaning with the next
meaning on the stack.

Our implementation scheme was probably not the best. It is not unreasonable to
guess that a more likely scheme would involve integrating some small number of
lists (greater than two) from the top of the stack together into a meaningful
Cd. The number of ways say, seven Cd expressions could be combined, is quite
large, but not prohibitively so, especially compared to the number of ways
that the 300,000 words of the English language can be combined. Our parser
represented a research tool, not a complete parser, and we felt the
performance of it was sufficient to warrant a closer look at the possiblities
our technique offers.

The following table summarizes how our parser combined the top two lists of
the stack. Note that each list contained from one to n definitions, and that
all possible combinations of these were considered. If the top list contained
n definitions and the next list down contained m definitions, then at most
n\*m integrations could occur. Since this process only was applied to the top
two lists of the stack and since each list of definitions for a word typically
contained only one to three elements, no problem of combinatorial explosion
occurred.

```
Stack elements:
Top (cd1)         Next to top  (cd2)      Action taken
---               -----------             ------------

Picture producer  Same                  None -- (noun groups
                                        are not handled yet)

Picture producer  Some other Cd         Integrate pp into
                                        cd2 as negative
                                        number  (See below
                                        about pp's)

Some other Cd     Picture producer      Integrate pp into
                                        cd1 as positive
                                        number (See below
                                        about pp's)

Undefined action  Same                  None

Undefined action  Nested undefined      Integrate cd2 into
                  action                cd1

Undefined action  Action                None

Nested undefined  Undefined action      Integrate cd2 into
action                                  cd1

Nested undefined  Same                  Integrate cd2 into
action                                  cd1

Nested undefined  Action                Integrate cd1 into
action                                  cd2

Action            Undefined action      Integrate cd2 into
                                        cd1

Action            Nested undefined      Integrate cd2 into
                  action                cd1

Action            Action                None
```

Consider the following two sentences:

John gave Mary the book\
and\
John gave the book to Mary.

One of the Cd structures associated with the word "give" had the meaning of an
ATRANS as follows:

```
        [atrans (actor -1)
                (object 2)
                (to 1)
                (from -1)]
```

The numbers in the slots had meaning beyond differentiating the slots. The two
\-1's indicated that the "actor" and the "from" slot were the same pp and they
also indicated to the integration routine that these slots should be filled
with the first pp found which preceded the atrans conceptualization. The 1 in
the "to" slot indicated that the "to" slot should be filled with the first pp
following the atrans conceptualization. The 2 in the "object" slot indicated
that the "object" slot should be filled with the second pp found following the
atrans conceptualization. This slot filling ordering corresponds to the first
sentence above.

When processing the second sentence, our parser would normally place the book
in the "to" slot which would be incorrect. Since we had no way of knowing
ahead of time not to do that, and that the "to" slot would be filled later,
our parser generated both possiblities and created the following list:

```
        (ambig  [atrans (actor -1)
                        (object 2)
                        (to Mary)
                        (from -1)]
                [atrans (actor -1)
                        (object Mary)
                        (to 1)
                        (from -1)])
```

This list indicates that the parser did not know which slot to fill first, so
it filled both of them seperately and then later decided which meaning was
correct. The way this was done was by filling the lowest numbered slot first
and putting this at the start of the list and then filling the higher numbered
slot(s) next and saving them in order. If another pp is found then both
conceptualizations will be completely filled. In the case of a tie like this
the first conceptualization on the list is considered the winner.

If, on the other hand, the word "to" is seen, then the following "partial Cd"
is pushed on the CDLIST stack:

```
        [to 1]
```

The parser waited until this partial Cd was filled before attempting to
integrate it into an action Cd. Once filled by the first following
picture-producer the partial Cd got integrated into the "to" slot of the
unfilled ambig list. In the sentence above this would have resulted in the
second definition becoming filled while the first definition would still have
an unfilled "object" slot. The parser would choose the second definition over
the first because it captured more information from the sentence, that is,
there were no unfilled slots in the second definition.

To summarize, the parser used the ordering of the slots to handle cases that
were not explicitly handled by the partial Cd's. If a partial Cd succeeded in
filling a slot, then that meaning was considered more reliable and the other
meaning was removed from the list. Note that if there was only one slot that
could be filled by the pp then that meaning was used and this process was not
necessary. This was the case for most verbs.
