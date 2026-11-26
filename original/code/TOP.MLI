%---------------------------------------------------------------   
|                     EEEEE TTTTT  CCCC                         |
|                     E       T   C                             |
|                     EEE     T   C                             |
|                     E       T   C                             |
|                     EEEEE   T    CCCC O                       |
|                                                               |
|                     English To   Cd                           |
|                                                               |
|                            By                                 |
|                     Stephen Whitehill                         |
|                            and                                |
|                      Stephen Willson                          |
|                                                               |
|                     Copyright (c) 1980                        |
 ---------------------------------------------------------------%
     
EXPR TOP();                     % loop which reads and parses sentences %
  BEGIN NEW SENTENCE,L;% lastsent remembers last sentence typed %
  LOOP;
    PROMPT(33);                 % use '!' as prompt %
    MSG(T);                     % Carriage return line feed %
    SENTENCE _ LINEREAD(NIL);   % input sentence to process %
    L _ SENTENCE[1];            % check if a list was entered: %
    IF CONSP(L) THEN            % if list then eval it and return to top level %
      PRINT(EVAL(L))            % This allows us to execute Lisp commands %
    ELSE IF NUMBERP(L) THEN     % If a number is entered, then use it %
      GABBY _ L                 % to set amount of debugging info printed %
    ELSE 
        BEGIN   
        IF SENTENCE = '(!) THEN    % If we input '!' then we get the last sent %
            SENTENCE _ LASTSENT    % (great for debugging) %
            ALSO MSG(E(PRINL(SENTENCE)),T) % print it out again for reference %
        ELSE LASTSENT _ SENTENCE;  % otherwise record sentence for later %
        ETC(SENTENCE);          % call the parser on this sentence %
        END;
    MSG(T);
    GO LOOP;                    % repeat %
  END;                              

EXPR ETC(SENTENCE);             % parse one sentence %
    BEGIN
    CDLIST _ NIL;         % concept list is empty %
    FOR NEW WORD IN SENTENCE DO:% process one word at a time %
        BEGIN NEW DEF;
        IF GABBY GE 1 THEN MSG(T,T,"Processing ",WORD,T);    % for debugging %
        DEF _ GETD(WORD);       % get word definition %
    %   IF NULL DEF THEN  %     % if not found call MORPH (remove endings) %
            BEGIN NEW M;
            M _ MORPH(WORD);    % MORPH returns <root,usage> %
            IF GABBY GE 1 & WORD NEQ M[1] THEN 
                MSG("Replacing ",WORD," with ",M[1]," (",M[2],")",T);
            WORD _ M[1];
          IF M[2] NEQUAL 'ROOT THEN
            DEF _ DEF @ GETD(WORD);   % look up def. of found root word %
            END;                 
        IF DEF THEN             % if by now we have a def. %
            BEGIN NEW TEMP;
            IF NULL CDLIST THEN 
                CDLIST _ FOR NEW D IN DEF COLLECT       
                           ( IF D THEN <<D>> )        
            ELSE BEGIN
                 TEMP _ FOR NEW C IN CDLIST COLLECT
                              FOR NEW D IN DEF COLLECT
                                   IF D THEN 
                                       MUSTINTEG(D CONS C)  
                                   ELSE <C>;
                 IF NULL TEMP THEN
                     BEGIN
                     IF GABBY GE 2 THEN 
                         MSG("All integrates failed. Restoring stack",T);
                     CDLIST _ FOR NEW C IN CDLIST COLLECT
                                  FOR NEW D IN DEF COLLECT
                                      IF D THEN 
                                          <D CONS C> 
                                      ELSE <C>
                     END
                 ELSE CDLIST _ TEMP;
                 RETURN CDLIST;
                 END;
            IF GABBY GE 1 THEN
                PRINTCDLIST(CDLIST,10);          % more debugging information %
            END;
       END;
   IF GABBY GE 1 THEN MSG(T,T,"Applying BEST",T);  
   CDLIST _ BEST(CDLIST);               % choose best parse %
   SUMMARY(CDLIST);     % Print summary in all languages in LANGLIST %
   END;
%--------------------------------------------------------
EXPR BEST(CDL);      
  BEGIN NEW CLEANLIST;
  CLEANLIST _ FOR NEW STACK IN CDL COLLECT
                 CHECK(STACK);
  CDL _ CLEANLIST | CDL;
  CLEANLIST _ FOR NEW STACK IN CDL COLLECT
                 IF ~HASVARS(STACK) THEN <STACK>;
  RETURN CLEANLIST | CDL;
  END;
--------------------------------------------------------%
EXPR HASVARS(X); 
    SOME('HASVARAUX, FLATTEN(X));

EXPR HASVARAUX(X);
    NUMBERP(X) | CAR(EXPLODE(X))='?$ | X='DO;

EXPR CHECK(STACK);      % REMOVE BIZZARE PARSES %
  BEGIN NEW FLAG;
  FOR NEW MEANING IN STACK DO 
      FLAG _ FLAG | (ATOM MEANING)
                  | (CONSP MEANING[1])
                  | (MEANING[1] MEMQ 
                           '(PP AMBIG DO TO FROM OBJECT ACTOR));
  IF ~FLAG THEN RETURN <STACK>;
  END;

EXPR PRINTCDLIST(CDL,COL);                     % pretty print concept list %
    BEGIN
    MSG(T,T(COL),"CDLIST",T);
    FOR NEW I IN CDL DO:             % for each stack %
        BEGIN
        MSG(T(COL),"------",T);         % print some spacing identification %
        PRINTSTACK(I,COL);
        END;
    END;

EXPR PRINTSTACK(STACK,COL);
    FOR NEW J IN STACK DO:
        MSG(E(SPRINT(STRIPLANG(J),COL)));        % and print the stack %

EXPR STRIPLANG(CD);     % take language slots out before printing cd %
    IF ATOM CD THEN CD
    ELSE IF MEMQ(CD[1],ALLLANGS) THEN NIL
    ELSE FOR NEW I IN CD COLLECT
            IF I _ STRIPLANG(I) THEN 
                <I>;
