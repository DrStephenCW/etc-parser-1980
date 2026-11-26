<p align="right">Stephen Whitehill<br>
Stephen Willson<br>
ICS 260 WQ 80</p>

Here is a dsklog of one of the sentences are parser can parse as a
demonstration of pronoun resolution:

```
MARY GAVE JOHN THE BALL AND SHE HIT IT TO HIM

Summary:
----------------
 (ATRANS (ACTOR MARY) (OBJECT BALL) (TO JOHN) (FROM MARY))
 (PTRANS (ACTOR MARY)
         (OBJECT BALL)
         (TO JOHN)
         (FROM MARY)
         (INST (PROPEL (ACTOR MARY) (OBJECT BALL) (TO JOHN))))
------
 MARY GAVE THE BALL TO JOHN
 MARY MOVED THE BALL TO JOHN BY HITTING IT
------
 MARIE A DONNE LE BALL A JEAN
 MARIE A FRAPPE LE BALL A JEAN
```

The parser already could parse the first clause with no trouble, as we
reported to you earlier. The word "she" is filled in with more interesting
information by looking back at the Cd for the already parsed phrase and
noticing what females are mentioned in that Cd. We take the first one we find
and use it. The same is done for "it" and for "he". The way the system knows
the difference between a male and a female and an it is by looking at the
attributes associated with the different words. Currently the only attribute
that we have is gender (male female or nil), however, we are currently
discussing the problem of generalizing how attribute analysis should be done
and what attributes are important, and also the relationships between unfilled
slots and their attributes and the attributes of the slot fillers. We came up
with scheme by generalizing the technique we already use for filling unfilled
slots or actions. This is that scheme generalized for unfilled object or
"pp's". We do not pretend to suppose that our system is very complete.

Here is a demonstation of our system parsing a sentence with a relative clause
in it:

```
THE BOOK MARY SAW WAS GIVEN TO SUSAN

Summary:
----------------
 (MTRANS (ACTOR MARY)
         (OBJECT BOOK)
         (TO (CP MARY))
         (INST (ATTEND (ACTOR MARY) (OBJECT (EYES MARY)) (TO BOOK))))
 (ATRANS (ACTOR -1) (OBJECT BOOK) (TO SUSAN) (FROM -1))
------
 MARY SAW THE BOOK
 SOMEONE GAVE THE BOOK TO SUSAN
------
 MARIE A VU LE LIVRE
 QUELQU'UN A DONNE LE LIVRE A SUZANNE
```

This was done by noticing that the following information appears on the
evaluation stack:

```
        [atrans ...]
        [mtrans (actor Mary)
                ...]
        [pp book]
```

We place the book into the object slot for the mtrans and the book also gets
placed in the actor slot for the atrans. When we start handling noun groups we
will be able to determine that "The book Mary" is not a noun group because of
the way the information is ordered. However, this is NOT to suggest that we
handle noun groups or that we have formed a new theory for handling same, but
simply that the current scheme is not in conflict with that goal.

Here is a demonstratin of our system's ability to deal with multiple meanings
of a word, in this instance "got".

```
JOHN GOT A BOOK FROM MARY

Summary:
----------------
 (ATRANS (ACTOR JOHN) (OBJECT BOOK) (TO JOHN) (FROM MARY))
------
 JOHN GOT THE BOOK FROM MARY
------
 JEAN A RECU LE LIVRE DE MARIE


JOHN GOT MARY TO KISS HIM

Summary:
----------------
 (CAUSED (ACTOR JOHN)
         (EFFECT (MOVEB (ACTOR MARY) (OBJECT (LIPS MARY)) (TO JOHN))))
------
 MARY KISSED JOHN BECAUSE OF JOHN
------
 MARIE A EMBRASSE JEAN AU CAUSE DE JEAN


JOHN GOT KISSED BY MARY

Summary:
----------------
 (MOVEB (ACTOR MARY) (OBJECT (LIPS MARY)) (TO JOHN))
------
 MARY KISSED JOHN
------
 MARIE A EMBRASSE JEAN
```

The first example uses the meaning "to receive" as the sense for the word
"get". The second uses the meaning "to make or cause". The third uses the
meaning "to be or become".

Here is a sentence that our system parses in two ways:

```
JOHN GAVE MARY A KISS

Summary:
----------------
 (ATRANS (ACTOR JOHN) (OBJECT KISS) (TO MARY) (FROM JOHN))
------
 JOHN GAVE CHOCOLATE TO MARY
------
 JEAN A DONNE DU CHOCOLATE A MARIE
----------------
 (MOVEB (ACTOR JOHN) (OBJECT (LIPS JOHN)) (TO MARY))
------
 JOHN KISSED MARY
------
 JEAN A EMBRASSE MARIE
```

This next example shows our prize sentence. Notice that the second clause
allows are system to eliminate the incorrect meaning from the first clause
(see above). This is done mostly by the pronoun "it", which must refer to an
object whose gender is nil.

```
JOHN GAVE MARY A KISS AND SHE ATE IT

Summary:
----------------
 (ATRANS (ACTOR JOHN) (OBJECT KISS) (TO MARY) (FROM JOHN))
 (INGEST (ACTOR MARY) (OBJECT KISS))
------
 JOHN GAVE CHOCOLATE TO MARY
 MARY ATE CHOCOLATE
------
 JEAN A DONNE DU CHOCOLATE A MARIE
 MARIE A MANGE DU CHOCOLATE
```

We would like to take this opportunity to point out that the English and the
French generated above are merely for debugging and display purposes. Also, we
have attached some listings of our code and some more examples with our system
in "gabby" mode, so that you can easily trace the decisions it makes. Notice
that there are enough rules for eliminating inconsistent relationships between
Cd's to prevent our system from becoming combinatorially explosive. Please
feel free to ask us questions about the system.

We haven't had enough time to create 10 pairs of sentences, but "John gave
Mary a kiss and she ate it" is a fair test, though we wish we could have done
more.
