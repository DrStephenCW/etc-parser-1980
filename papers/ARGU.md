# The Role of Inference in Parsing

<p align="center">by Steve Whitehill</p>

The purpose of this paper is to define the limits of parsing in natural
language. The line between inferencing and parsing is very fuzzy. Reports on
inferencing programs often talk of not having a front-end parser. It is also
reasonable to talk of a parser which does not do inferencing. The ultimate
goal is to have a parser-inferencer unit which analyzes on all levels as it
reads words. But it is interesting to study how much parsing can be done
without any inferencing.

When parsing a sentence, one needs only to make those inferences necessary to
understand what is explicitly stated in the sentence. Consider the sentence:

```
     Mary picked up a magazine and she swatted a fly
```

Thes CD's capture all of the information explicitly stated in the sentence:

```
    CD1: (grasp mary magazine)
    CD2: (propel mary ____ fly)
```

Any inferences that can be made from the original sentence can be made from
thes CD's. It is not the job of a parser to infer:

```
    (1): the object of CD2 was the magazine
    (2): that CD1 enabled CD2
```

The parser doesn't need to make these inferences because they are not
explicit. It would make inference (1) from:

```
    Mary picked up a magazine and she swatted a fly WITH IT.
```

and would infer (2) (but not 1) from:

```
    Mary picked up a magazine IN ORDER to swat a fly.
```

Until we reach the ultimate goal of a unified parser-inferencer it is
important to realize that the inferencer will be able to make better
inferences than the parser.

```
                Attributes of objects
```

Most of the recent syntactic parsers (ELI,CA) have attached attributes to
objects to help guide the parser. Given the sentence:

```
        John took the train to New York
```

Eli would store an expectation for a vehicle when the word 'took' was seen.
When 'train' was encountered it was found to have the attribute of being a
vehicle. The resulting CD would be:

```
        (ptrans (actor john)
                (object john)
                (to ny)
                (inst $vehicle:train))
```

Notice it is necessary to attach a vehicle attribute to every vehicle word in
the language. Now consider:

```
        John took the toy train to New York
```

This should result in:

```
        (ptrans (actor john)
                (object toy-train)
                (to ny))
```

In order for ELI to parser this correctly it needed a rule saying that a toy
cannot be a vehicle so that the expectation of a vehicle which 'took' created
would not be satisfied and the more common meaning of take was used.

Once we start attaching attributes to nouns we complicate the parser
tremendously. The number of attributes at the level of specificity of
'vehicle' is enormous. Further, we must encode each attribute into each
action-expection packet and must decide how attributes relate to one another.
We are once again losing sight of the goal of parsing; to decide what that
which is explicitly stated in the sentence can mean. If we decide that the
sentence above can be either of the two types described we should simply say
so. We can then eliminate the mazes of attributes necessary to decide (still
perhaps incorrectly) on the correct meaning of the sentence.

This does not mean that we want to go back to completely syntactic parsers.
Those parsers failed as much because of the artificiality of syntax as because
of a lack of world knowledge. There is a large class of sentences of the form:

```
        John gave mary a beating
```

which can not be parsed syntacticly, but which can be parsed in the absence of
world knowledge.
