# The ETC Parser

<p align="center">By<br>
Stephen Whitehill<br>
and<br>
Stephen Willson</p>

<p align="center">Copyright (c) 1980</p>

This paper describes the parser ETC, an English to Conceptual Dependancy
translater. ETC differs from other parsers previously written in very
substantial ways. For instance, the ETC parser does not have rules associated
with individual words as such parsers as ELI, MCELI, and CA do. Rather,
templates representing the information conveyed by each word are identified
with that word. Rules are encoded into the parser which describe how these
templates can be combined. These templates are nothing more than Conceptual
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

The definitions associated with each word represent the differing "senses" a
word can have. The word "kiss" can be either a chocolate candy or an action.
The word "kick" can mean, in one sense, a person's foot hitting another
object, can be an INSTrument in a Physical-TRANSfer (PTRANS), or can have yet
another sense, that of being mentally kicked, as in this example sentence:
"John kissing Mary gave John a kick".

Our goal is to write a parser that "understands" the process of contructing a
more meaningful Cd from other less meaningful Cd's. We believe that this
ability will make our parser more easily extensible than other Natural
Language parsers.

Previous work on parsers (namely ELI, MCELI, and CA) has focused on the need
for the parser to have certain expectations about how words could interact.
Our parser has rules which defined how different MEANINGS can interact. In ELI
and MCELI, word definitions had programs associated with them that created
expectations that were then satisfied by later word definitions. This proved
to be insufficiently flexible, and as a result the CA parser was written. This
parser had the ability to work both ways as far as expectations were
concerned, that is to say, CA word definitions had programs associated with
them that attempted to reduce the ambiguity caused by the differing senses of
a word by setting up expectations that could be satisfied by a word definition
already encountered, or by some word yet to have been seen in the sentence.

Our system has no rules associated with words concerning what type or class of
words are expected to be seen in the sentence in the future. Rather, our
parser has high level rules that described how Cd constructs can be integrated
together in meaningful ways. Given the sentence, "John gave Mary a kiss", our
system first obtains from the dictionary definitions for each word the
following list of Cd expressions:

```
        John:  [pp john]
        gave:  [atrans (actor -1)
                        (object 1)
                        (to $to)
                        (from -1)]
                [do     (-1 -1) (1 1)]
        Mary:   [pp mary]
        kiss:   [pp chocolate]
                [moveb (actor -1) (object (lips -1)) (to 1)]
```

Our system combines the Cd's above into the following:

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

Notice that our system finds both meanings of the sentence, namely that John
gave Mary a chocolate and that John kissed Mary.

Because our parser works with meanings and not words, it has no trouble
parsing the following two sentences identically:

John told Mary that Sam gave Susan the book.\
and\
Sam gave Susan the book, John told Mary.

Our system uses no syntactic information from the sentence except word order.
Because the meaning of each clause above can only be integrated with the other
in only one meaningful way, the fact that one clause preceded the other was
not important.

It should be pointed out that nothing in our technique requires that
Conceptual Dependency be the knowledge representation. Our parser does not use
the fact that there are eleven primitives, nor does it use that fact that
certain slots can be filled only by certain types of objects (i.e., animate,
body part). The only distinction made is between objects and actions. Any
knowledge representation with any number of primitives could serve as the
output of this parser.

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

[moveb  (actor -1)              Action
        (object (lips -1))
        (to 1)]

[do]                            Undefined action

[mtrans (actor -1)              Nested undefined action
        (object [do])
        (from -1)
        (to 1)]

[to 1]                          Partial Cd
```

The following table summarizes how our parser combinsd the top two lists of
the stack. Note that each list contains from one to n definitions, and that
all possible combinations of these are considered. If the top list contains n
definitions and the next list down contains m definitions, then at most n\*m
integrations can occur. Since this process only is applied to the top two
lists of the stack and since each list of definitions for a word typically
contains only one to three elements, no problem of combinatorial explosion
occurs.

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
