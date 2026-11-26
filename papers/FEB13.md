```
                Further thoughts on the ETC parser.

                By

                Stephen Whitehill
                and
                Stephen Willson

                Copyright (c) 1980
```

When parsing natural language, it is necessary to use some amount of world
knowledge to resolve the ambiguity in a sentence. Suppose a parser were given
these two sentences as follows:

```
        John broke the pot.
        John smoked the pot.
```

NOTE: This sentences were taken from the CA tech report.\
The word "pot" has two meanings. It can be a drug or a cooking utensil. The
ETC system has it has been constructed to date would produce two meanings for
each of those sentences, one of which would be wrong. For the first sentence
one meaning would be that john broke a cooking utensil, the other would be
that John broke some grass. The second meaning really isn't one, because it's
nonsense. This is not the correct way a parser should work.

To decide which meaning should be generated, we hypothesize that knowledge of
the attributes associated with each meaning of "pot" and knowledge of what
objects can be broken would allow the system to resolve the ambiguity. (Note
that we refer to the ambiguity that the system sees, and not any ambiguity a
person might see.)

We also hypothesize that the task of categorizing objects must be undertaken
with great care. This hypothesis was suggested by the failure of the McEli
system to adequately allow definitions to capture the meaning of a sentence
without incredible detail being required for each definition.

It seems that a proper scheme for abstracting qualities of objects is
necessary. We guess that the game "Twenty Questions" would provide clues on
what information is used to disambiguate between objects. As you know, in
"Twenty Questions" a player asks a series of questions of another person. He
uses the answers he gets to help him figure out what object or person or
whatever that the other person is thinking about. Since our system is supposed
to model human thinking style, we figure that the questions used in a "Twenty
Questions" game would suggest the type of information necessary to
disambiguate objects.

What follows is a list of the questions that we think a person might ask in
such a game:

Is it bigger that a breadbox?

Is it a person?

Is it an animal?

Is it mineral?

Is it alive?

Is it male?

Does it live on land?

Does it live in the sea?

Is it a gas?

Is it a liquid?\
Perhaps these questions are sufficiently useful that by coding into an object
definition the properties above and by also coding into slots the necessary
qualities of an object the proper parse can be generated. Note that the above
questions can be arranged in a tree structure such that the questions about a
person's gender need only be checked if it is true that the object is a
person.

The real issue once a person is willing to agree that a classification scheme
is necessary is exactly how that classification scheme should work and what
classes of objects it should contain. More thinking needs to be done in this
area. Our simple proposal above is based on about 10 minutes discussion of the
problem.

Notice that in this paper we have not yet discussed the need for classifying
actions. This is not an oversight on our part. We merely plan to postpone that
discussion until we know more about the seemingly more concrete world of
objects.

We have been asked to comment on the differences between two types of control
structures. The first type is one where multiple meanings of a sentence are
kept around until enough information exists to disambiguate them. The second
is to pick a prefered meaning and use it until it becomes clear that it is
incorrect and then backup and look for a more correct meaning, namely one that
works with the new information. We claim that this is a non-issue AT THE
PRESENT TIME. Our reason is the following: Despite which control structure is
used, the issue of deciding which meaning to use (either during the
backtracking stage or during the ambiguity resolving stage) is the one that
needs to be solved first. That is the issue we begin to address in this paper,
and that issue is of more theoretical interest than a coding trick.

Concerning one question that arises a great deal, namely, that there are lots
of ways of classifying objects, and it would be easy to get carried away with
the different classes of objects, we hypothesize that there are no more than
44 different classes of objects. Since there are as yet in our parser only 11
types of actions, and each action usually has four different types of slots,
it seems that perhaps at most there should be 11\*4 or 44 types of objects
that can correctly fill those slots. It is probable that many types of slots
can be filled with the same type of information as another slot, in which case
redundant cases should lower the number of types of objects to a managable
level.
