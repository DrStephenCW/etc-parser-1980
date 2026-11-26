```
                Object Specification and
                Representation in an
                Understander

                By
                Stephen Willson

                Copyright (c) March 1980
```

Suppose an understander is given these two sentences:

```
        Mary bought some kleenex.
        Mary started to fly.
```

A natural question arises, "Why did Mary get the kleenex?", but there is no
natural answer. Suppose instead an understander were given these two
sentences:

```
        Mary bought some wings.
        Mary started to fly.
```

If asked the same question, "Why did Mary get the wings?", a much more natural
answer is "because she wanted to fly." It is true that from these two examples
we could fall into the trap of generalizing prematurely and decide that no
matter what Mary buys, she will have done so in order to allow her to fly.
However, a much more impressive system would reject the first story as
bizzare, because kleenex and flying are not related.

Let's look at another example story:

```
        Mary bought some cat food.
        She drank it.
```

Here it would seem possible that Mary is going to drink the cat food even
though an understander would know that people shouldn't eat cat food and
certainly cannot drink it. It is possible to force an interpretation of the
story, namely that there must be something about the cat food that allows Mary
to drink it. The important idea to notice here is that the interpretation of
the story is forced. A less discriminating understander would accept easily
that Mary drank the cat food if it couldn't recognize that this was wrong.

How about this story:

```
        Mary bought some cat food and some whiskey.
        Mary drank it.
```

In this story the understander has no choice but to discriminate between the
natures of the two types of objects. Whiskey is for drinking and it is obvious
that Mary drank the whiskey and not the cat food.

The question to be answered is this: Since it seems that a lot of information
about the natures of physical objects must be encoded into an understander,
what then is the best way of organizing and summarizing this data so that the
information stored is retrievable in the most useful manner?

One technique we could use would be to store everything we could think of
about an object on the property list for the token that represents that
object. For example, the property list for whiskey might contain the following
information:

```
        Whiskey:
        Liquid T
        Comes-in-a-bottle T
        Bought-at-a-liquor-store T
        Causes-people-to-get-drunk-when-ingested T
```

and so on ad nauseum. Perhaps there is a way in which we can restrict the
information we must necessarily store under the property list for whiskey. One
way we can do this task is to notice what information is available elsewhere
in an understander such that the information known about whiskey must not be
duplicated.

Here is another story:

```
        Mary was on a desert island.
        Mary wanted to be rescued.
        Mary had some whiskey.
```

From the information in this story we can guess that Mary might use the bottle
the whiskey is in to store a message that she will throw into the ocean hoping
that someone will read the message and come rescue her. Are we able to infer
all this information just because the story mentioned some whiskey? Of course
not! Actually, to be morooned on a desert island is a very "scripty"
situation, and it is common for a person to throw a bottle into the ocean in
hopes of being rescued.

What information do we need to store under whiskey in this case? Only that it
comes in a bottle.

How about this story:

```
        John couldn't find the tickets.
        He remembered that his coat pocket had a hole in it.
```

The understander should be able to realize that the tickets were in John's
coat pocket. (We will ignore the fact about the hole in the pocket for now.)
This story and the one immediately above seem unrelated, but they are similar
in that to understand both stories it is necessary to understand only one type
of information, namely the location of an object no explicitly stated. In the
former sentence the understander needs to know the location the whiskey (which
is stereo-typically in a bottle) and in the latter the understander needs to
infer that the tickets were in John's coat pocket.

In both stories there is a lot of "scripty" information. In the second story
it is obviously part of a script about John going to a play or about to take a
trip or whatever. The script (or script fragment) can be infered "bottom-up"
style from the fact that John has some tickets. The fact that Mary might use
to bottle to be rescued can be infered "top-down" from the desert island
script.

Notice that to understand both examples only requires the use of "scripty"
information. The fact that one story causes a script scene to be invoked while
the other fills a slot in an already invoked scene is important.

Let's look now at the information we might store under whiskey:

```
        Loc(whiskey) = bottle
        If object in ingest, then invoke drunk script.
```

Here is the information we might store under tickets:

```
        If object in ptrans, then invoke
                      go to show script
                   or go on trip script.
        If object in atrans, then invoke scalping script.
        If object in attend, then invoke found-them script
                                      or find-seats script.
        (and so on)
```

The first entry under whiskey has the stereo-typical information that it is
stored in a bottle. The second entry suggests that if the actor is ingesting
the whiskey then the understander should consider the getting drunk script.
The entries under tickets suggest that if tickets are mentioned then the
script we are concerned with depends on the use of the tickets in some action.
If John looks at the tickets it is probably either to read them to find whats
seats they are for, or perhaps to see what show there are for if we know that
John doesn't own the tickets. If they are the object in an atrans, then John
is probably buying or selling them, and if they are the object in a ptrans
(perhaps indirectly because they are LOCATED(with John) and John is ptransing
himself), then we can infer that John is going to go to a show or take a trip.
Notice that these are pre-compiled facts about tickets, and that the types of
inferences being made are of the "bottom-up" variety.

This suggests that an implementation scheme similar to that in Arthur could
help an understander determine how objets are being refered to and what roles
they fill in a story.

The top-down information and the bottom-up information can be matched
according to rules similar to the ones in Arthur. When the information doesn't
match, then other rules can specify how an interpretation can be forced, also
al a Arthur.

Let's see how this might work for the nonsense example that opened this paper:

```
        Mary bought some kleenex.
        Mary started to fly.
```

The default scripts that go with kleenex can be obtained quickly because it
fills the object slot in an atrans. That information might look like:

```
        If object in atrans, then invoke buying stuff for
                the house script.
        (other cases...)
```

If the "Mary started to fly." sentence is translated to the following Cd:

```
        (ptrans (actor Mary) (object Mary) (from ground) (to air))
```

According to the rules in Arthur, the LOCATION-INDICES(TO SLOT) will cause the
information stored about an object going into the air to be retrieved. That
information (which would apply to birds as well as Mary) might look like this:

```
        If "air" is the to slot in a ptrans, then
                        invoke the flying through the air script.
```

The understander can immediately see that these two scripty situations don't
match up in any way. It would then be up to the understander to force an
interpretation or to say something like "What a stupid story!"
