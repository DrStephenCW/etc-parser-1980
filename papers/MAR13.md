# Making Inferences

<p align="center">from Partial CD's<br>
by<br>
Steve Whitehill<br>
and<br>
Steve Willson</p>

Most inferencers take complete CD's as input. If we were going to add a parser
to these systems we would probably parse a sentence, make inferences on the
result of the parse and repeat the process on the next sentence. If we wanted
to get fancier we would use the inferences make in one sentence to guide the
parsing of the next sentence. The best system would be to do inferencing as we
parse each word. This leads to the question; how do we make inferences from
partial CD's?

We assume that halfway thru a sentence we would be able to make half of the
inferences. However the table on page 48 of the ARTHUR report shows that the
important rolefiller slots are object or to slots. The actor, which nornally
appears in the surface sentence as the subject, is not considered important.
Thus the part of the sentence usually read first is the least important part
for inference making. We can't make nearly as many inferences from:

```
        John picked up ...
```

as from

```
        John picked up a magazine.
```

All we can tell from the first sentence is that perhaps he is doing a DCONT.
We can't make any specific inferences from this sentence. From the second one,
however, we can make very specific inferences (e.g. READ).

```
        Inferences occur at the end of the Sentence
        Word                    Inference

        John                    ---
        went to                 DPROX
        a restaurant            Eat, Social

        John                    ---
        picked up               DCONT
        a magazine              Read, DKNOW

        John                    ---
        bought                  DCONT
        a gun                   Threaten, Kill,

        John                    ---
        asked Mary              DKNOW
        for a favor             Bargain
```

Sometimes noticing a particular script applies can make parsing the rest of
the sentence easier. For example:

```
        At the restaurant, Bill ordered drumsticks.
```

The fact that the restaurant script includes the ordering of food helps in the
selection of the appropriate meaning of 'drumstick'. If the entire sentence
has to be parsed before inferencing we wouldn't know which meanings to pick.

The statement of goals or of new inference rules is usually a separate
sentence. Making inferences halfway thru sentences of this type would probably
not be very enlightening because we really don't know what to expect. When we
see:

```
        John wanted . . .
```

we know we have a goal but the interesting information (what goal) has yet to
be discovered. If a sentence started with "usually ..." it might be a new
inference rule but we don't know what the new rule is yet.

As Thomas Edison once said, "No experiments are ever wasted. They can always
show how a thing can't be done."
