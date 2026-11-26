The Control Structure of the Parser

The processing of different ambiguities of a sentence can be viewed as
independent processes running in parallel. Initially, no processes are
running. The first word is read and its definitions (senses) are looked up. If
there are n different definitions then n processes are started up. Associated
with each process is a concept stack consisting of actions and objects. In
this case each processors' stack would contain one element (object or action)
corresponding to a given sense of the first word. Each of these n processes
then examines the next input word. If this word has m definitions it is
possible that each of the n running processes can creat m new ones thus giving
a total of n\*m processes. However if a given sense of a word does not fit
into a given process's concept stack then that process is terminated.

There is some global analysis of the independent processor's activities. When
all processes terminate because the definitions of a word do not fit into any
concept stack in an apparently meaningful way, the global analyser restores
all the processes just terminated and allows each process to continue with a
new word.

Each process must decide whether to continue by seeing how the current word
sense fits into the top of its concept stack. If the word does not fit in in a
meaningful way the process should be terminated. There is an important
tradeoff here; if we are very strict about how concepts integrate into the
stack (we terminate processes easily) we may terminate the process which was
headed towards the correct analysis of the input sentence. On the other hand,
if we are too lenient (we don't terminate processes easily) the number of
processes soon becomes unmanagably large. This is where the global analysis is
useful. It allows us to be strict about what stacks warrant further study. But
if we are too strict and we stop all processes, the global analyser restarts
them all and allows them to read a new word.

Integration of a Word Sense into a Concept Stack

The Integrate program determines if a process's stack is worthy of further
study by trying to integrate the current word sense into the top of the
concept stack (the cumilative meaning of the sentence so far). For example if
the concept stack is an action and the current word sense is a
picture-producer (a pp is noun like 'book' but not 'hope') then the pp is
assumed to be the object of the action. Conversely, if the concept stack is a
pp and the current word sense is an action, the pp is assumed to be the
subject of the action. In both cases, the concept stacks are modified
resulting in a stack whose top element is a more completely filled action. If
this sort of integration is achieved te process has earned the right to
continue.

Then the integrater tries additional integrations on the top of the stack
attempting to integrate the top elements into a single element until this can
be done no more. These integrations are optional and can be unsuccessful
without effecting the future of the process.

Components of the Parser

The parser consists of three components:

```
     1) The main program or driver.
        This component looks up word definitions,
        creats new processes, and does global analysis
        of the processes' progress.  It is word
        independent and language independent

     2) The integrater.
        This component is used by each process to see
        if its stack is meaningful enough to warrant
        further processing.  It is dependent on the language
        begin parsed but does not know about
        individual word definitions.

     3) The word definitions
        Our goal was to make these as simple as
        possible.  They consist of one or more
        Cd templates (action or object).  Unlike ELI or CA,
        they contain NO expectations or tests.
        The integrater handles these.
```
