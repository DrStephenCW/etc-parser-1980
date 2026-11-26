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
      GABBY _ (L NEQ 0)         % to set amount of debugging info printed %
    ELSE 
        BEGIN   
        IF SENTENCE = '(!) THEN    % If we input '!' then we get the last sent %
            SENTENCE _ LASTSENT    % (great for debugging) %
            ALSO MSG(E(PRINL(SENTENCE)),T) % print it out again for reference %
        ELSE LASTSENT _ SENTENCE;  % otherwise record sentence for later %
        ETC(SENTENCE);          % call the parser on this sentence %
        GABBY _ NIL;
        END;
    MSG(T);
    GO LOOP;                    % repeat %
  END;                              

EXPR ETC(SENTENCE);             % parse one sentence %
    BEGIN
    CDLIST _ NIL;         % concept list is empty %
    FOR NEW WORD IN SENTENCE DO:% process one word at a time %
        BEGIN NEW DEF;
        IF GABBY THEN MSG(T,T,"Processing ",WORD,T);    % for debugging %
        DEF _ GETD(WORD);       % get word definition %
    %   IF NULL DEF THEN  %     % if not found call MORPH (remove endings) %
            BEGIN NEW M;
            M _ MORPH(WORD);    % MORPH returns <root,usage> %
            IF GABBY & WORD NEQ M[1] THEN 
                MSG("Replacing ",WORD," with ",M[1]," (",M[2],")",T);
            WORD _ M[1];
          IF M[2] NEQUAL 'ROOT THEN
            DEF _ DEF @ GETD(WORD);   % look up def. of found root word %
            END;                 
        IF DEF THEN             % if by now we have a def. %
            BEGIN NEW TEMP;
            IF NULL CDLIST THEN CDLIST _ FOR NEW D IN DEF COLLECT <<D>> 
            ELSE BEGIN
                 TEMP _ FOR NEW C IN CDLIST COLLECT
                              FOR NEW D IN DEF COLLECT
                                   IF D THEN 
                                       INTASTACK(D CONS C)  
                                   ELSE <C>;
                 IF NULL TEMP THEN
                     CDLIST _ FOR NEW C IN CDLIST COLLECT
                                  FOR NEW D IN DEF COLLECT
                                      IF D THEN 
                                          <D CONS C> 
                                      ELSE <C>
                 ELSE CDLIST _ TEMP;
                 RETURN CDLIST;
                 END;
            IF GABBY THEN
                PRINTCDLIST(CDLIST,10);          % more debugging information %
            END;
       END;
   IF GABBY THEN MSG(T,T,"Applying BEST",T);  
   CDLIST _ BEST(CDLIST);               % choose best parse %
   SUMMARY(CDLIST);     % Print summary in all languages in LANGLIST %
   IF INFERFLAG THEN
       BEGIN
       MSG(T,"Inferring.",T,T);
       CDLIST _
         FOR NEW I IN CDLIST COLLECT
          <SUPERKNOW(I)>;       % collect new stack with inferences %
       SUMMARY(CDLIST);
       END;
   END;

EXPR BEST(CDL);      % THROWS OUT MEANINGLESS STRUCTURES %
  BEGIN NEW CLEANLIST;
  CLEANLIST _ FOR NEW STACK IN CDL COLLECT
                 CHECK(STACK);
  CDL _ CLEANLIST | CDL;
  CLEANLIST _ FOR NEW STACK IN CDL COLLECT
                 IF ~HASVARS(STACK) THEN <STACK>;
  RETURN CLEANLIST | CDL;
  END;

EXPR HASVARS(X); SOME( '(LAMBDA (Y) (OR (NUMBERP Y) (EQ Y 'DO))),
                       FLATTEN(X));

EXPR CHECK(STACK);      % REMOVE BIZZARE PARSES %
  BEGIN NEW FLAG;
  FOR NEW MEANING IN STACK DO 
      FLAG _ FLAG | (ATOM MEANING)
                  | (CONSP MEANING[1])
                  | (MEANING[1] MEMQ 
                           '(PP AMBIG DO TO FROM OBJECT ACTOR));
  IF ~FLAG THEN RETURN <STACK>;
  END;

EXPR INTASTACK(L);
    BEGIN NEW Q;
    RETURN
        IF Q _ INTEGRATE(L) THEN
            INTASTACK2(Q[1]) CONS CDR Q;
    END;

EXPR INTASTACK2(L);
    BEGIN NEW Q;
    DO BEGIN
       Q _ L;
       L _ CAR INTEGRATE(L);
       END
    UNTIL L=Q | NULL L;
    RETURN Q;           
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

EXPR INTEGRATE(L);              % integrates concepts on a stack %
BEGIN NEW CD1,CD2,CD3,RESULT,Z1,Z2;
    IF NULL CDR L THEN RETURN NIL;
    CD1 _ L[1];                 % short hand variables for convenience %
    CD2 _ L[2];
    CD3 _ L[3];
% pronoun case %
    IF ISPP(CD1) & VARIABLE(CD1[2]) THEN   % If tos is undefined pp %
      RETURN
        BEGIN NEW R,S;
          FOR NEW DEF IN CDR L DO
            R _ MATCHPP(CD1[3], DEF)        % then search for def in past cd %
          UNTIL R;
          S _ IF R THEN <'PP, R> ELSE L[1]; 
          RETURN <S CONS CDR L>;       % Replace tos %
        END;                                           
% noun group case %
    IF ISPP(CD1) & ISPP(CD2) & ISPP(CD3) THEN
        RETURN <<GROUPNOUN(CD1,CD2) @ CDDR L>>;
    IF ISPP(CD1) & ISPP(CD2) THEN
        RETURN <L, <GROUPNOUN(CD1,CD2) @ CDDR L>>;
% relative clause case %
    IF CDDR L & ISPP(CD3) & ISACT(CD1) & ISACT(CD2) THEN
       RETURN               % place the pp in the subject slot for the %
        BEGIN NEW X,Y;  % top cd and the object slot for the next cd %
        RETURN IF  (X _ REPLSUBJ(CD3[2],CD1))
                 & (Y _ REPLOBJ(CD3[2],CD2)) THEN  % WATCH OUT FOR AMBIG !! %
                             <(X CONS Y CONS CDDDR L)>;
        END;
% pronoun case %
    IF ISPP(CD1) & VARIABLE(CD1[2]) THEN   % If tos is undefined pp %
      RETURN
        BEGIN NEW R,S;
          FOR NEW DEF IN CDR L DO
            R _ MATCHPP(CD1[3], DEF)        % then search for def in past cd %
          UNTIL R;
          S _ IF R THEN <'PP, R> ELSE L[1]; 
          RETURN <S CONS CDR L>;       % Replace tos %
        END;                                           
% Filled slot case %
    IF ISSLOT(CD1)      % If top element is a slot %
      THEN 
%-----------------------------------------------%
        BEGIN  % kludge to eliminate ambigs for now %
        IF CD1[1] = 'TO & VARIABLE(Z1 _ FINDROLE('OBJECT,CD2)) THEN
            BEGIN
                Z2 _ FINDROLE('TO,CD2);
                CD2 _ SUBST(3,Z2,CD2);
                CD2 _ SUBST(Z2,Z1,CD2);
            END
        END
      ALSO
%-----------------------------------------------%
        RETURN
          IF ~VARIABLE(CD1[2]) % and the slot is filled %
           & (RESULT _ GETROLEVAR(CD1[1],CD2)) % the slot in the cd isn't %
              THEN <<SUBST(CD1[2],RESULT,CD2)>>;    % put slot in cd %
% Unfilled slot case %
    IF ISSLOT(CD2)      % if the second element is a slot %
      THEN RETURN
        IF VARIABLE(CD2[2]) % and it isn't filled %
         & ISPP(CD1)        % and the top of the stack is a pp %
         & ~VARIABLE(CD1[2]) % and it isn't variable %
            THEN RETURN
              BEGIN NEW XLIST;
              XLIST _ <CD2[1], CD1[2]>; % make a list like (PP MARY) %
              RETURN INTEGRATE(XLIST CONS CDDR L);  % and integrate it %
              END;
RETURN
% PP case %
    IF ISPP(CD1) THEN               
        IF ISPP(CD2) THEN NIL          % Two objects, do nothing %
        ELSE 
            RETURN (IF RESULT _ REPLOBJ(CD1[2],CD2) THEN
                        <RESULT CONS CDDR L> )
%-----------------------------------------------%
%         BEGIN %
%           RESULT _ REPLOBJ(CD1[2], CD2); %    % possible ambigflag %
%           IF NULL RESULT THEN RETURN NIL; %
%           IF RESULT[1] = 'AMBIGFLAG THEN %
%              RETURN <RESULT[2] CONS CDDR L, RESULT[3] CONS CDDR L> %
%           ELSE %
%             RETURN <RESULT CONS CDDR L {, L}>; %
%         END %
%-----------------------------------------------%
    ELSE IF ISPP(CD2) THEN
          IF RESULT _ REPLSUBJ(CD2[2],CD1)    % Replace object in CD1 %
            THEN <RESULT CONS CDDR L>
          ELSE NIL
ELSE
% Undefined actions of differing sorts case %
    IF ISDO(CD1) THEN
        IF ISDO(CD2) THEN
            NIL                         % undefined - undefined %
        ELSE IF HASDO(CD2) THEN
          IF CD1 NEQUAL '(DO) THEN
            IF RESULT _ DEEPDO(CD2,CD1) 
                THEN <RESULT CONS CDDR L>    % undefined - nested undefined %
            ELSE NIL
          ELSE NIL
        ELSE
            NIL                         % undefined - defined %
    ELSE IF HASDO(CD1) THEN
        IF ISDO(CD2) THEN
            IF RESULT _ DEEPDO(CD2,CD1) 
                THEN <RESULT CONS CDDR L>    % nested undefined - undefined %
            ELSE NIL
        ELSE IF HASDO(CD2) THEN         
            IF RESULT _ DEEPDO(CD2,CD1) 
                THEN <RESULT CONS CDDR L>    % nested undefined - nested undef %
            ELSE NIL
        ELSE
            IF RESULT _ DEEPDO(CD1,CD2) 
                THEN <RESULT CONS CDDR L>    % nested undefined - defined %
            ELSE NIL
    ELSE
        IF ISDO(CD2) THEN
            RETURN (IF RESULT _ DOSUB(CD2,CD1) THEN
                        <RESULT CONS CDDR L> )
%-----------------------------------------------
            BEGIN
            RESULT _ DOSUB(CD2,CD1);
            IF NULL RESULT THEN RETURN NIL;
            IF RESULT[1] = 'AMBIGFLAG THEN
                RETURN <RESULT[2] CONS CDDR L, RESULT[3] CONS CDDR L>
            ELSE
                RETURN <RESULT CONS CDDR L>    %% defined - undefined %%
            END
------------------------------------------------%
        ELSE IF HASDO(CD2) THEN
            IF RESULT _ DEEPDO(CD2,CD1) 
                THEN <RESULT CONS CDDR L>    % defined - nested undefined %
            ELSE NIL
        ELSE
            NIL;                        % defined - defined %
    END;

EXPR GROUPNOUN(CD1,CD2);
    <'PP, READLIST(EXPLODE(CD2[2]) @ '(-) @ EXPLODE(CD1[2]))>;

EXPR GETROLEVAR(ROLE,CD);
  BEGIN NEW X;
  X _ FLATTEN CD;
  DO
    X _ MEMQ(ROLE,CDR X) 
  UNTIL NULL X | VARIABLE(X[2]);
  IF X THEN RETURN X[2];
  END;

EXPR ISSLOT(CD); % returns slot name is cd is a slot filler %
        CD[1] MEMQ '(TO FROM INST ACTOR OBJECT);

EXPR ISPP(CD); IF CONSP(CD) THEN CD[1] = 'PP;     % returns t if cd is a pp %

EXPR ISACT(CD); ~ISPP(CD) & ~ISSLOT(CD) & CD; % returns t if cd is an action %
           
EXPR MEMLIST(X,CD);     % checks if x is a in cd somewhere %
    X MEMQ FLATTEN(CD);

EXPR REPLOBJ(PP,CD);    % replaces pp into positive numbered variable %
    IF 1 MEMLIST CD THEN
        SUBST(PP,1,CD)         % but no ambiguous case (yet) %
    ELSE IF 2 MEMLIST CD THEN
        SUBST(PP,2,CD);
%---------------------------------------%
%   IF 1 MEMLIST CD THEN %      % check for a 1 %
%       IF 2 MEMLIST CD THEN %  % or a 2 %
%           <'AMBIGFLAG,SUBST(PP,1,CD),SUBST(PP,2,CD)>  %   % both => ambig case %
%       ELSE SUBST(PP,1,CD) %   % otherwise do 1 case %
%   ELSE IF 2 MEMLIST CD THEN % % or 2 case %
%       SUBST(PP,2,CD);         %
%---------------------------------------%

EXPR REPLSUBJ(PP,CD);   % same as above for actions %
    IF -1 MEMLIST CD THEN
        SUBST(PP,-1,CD)         % but no ambiguous case (yet) %
    ELSE IF -2 MEMLIST CD THEN
        SUBST(PP,-2,CD);

EXPR ISDO(CD);  % returns t if cd is an undefined action %
  CD[1] = 'DO;

EXPR HASDO(CD); % returns t if cd has an undefined action (maybe nested) %
  'DO MEMQ FLATTEN CD;

EXPR DEEPDO(X,Y);       % integrates a cd into a nested undefined action %
  IF X[1] = 'DO         % simple case of no nesting %
    THEN DOSUB(X,Y)
  ELSE X[1] CONS        % otherwise check all the slots of the cd for %
       FOR NEW E IN CDR X COLLECT       % an undefined action %
          <DEEPAUX(E,Y)>;       % and collect the results %

EXPR DEEPAUX(X,Y);      % assists the above function by checking %
  IF ATOM X | ATOM X[2]    % for atoms -- clever recursion Whitehill style %
    THEN X
    ELSE <X[1], DEEPDO(X[2],Y)>;

EXPR DOSUB(WDO, WODO);  % removes interesting information from an undefined %
  BEGIN NEW X, NEWODO;  % action then integrates it into the defined action %
 %  IF NULL WODO THEN RETURN WDO; %
    NEWODO _ WODO;
    X _ FINDROLE ('ACTOR, WDO); % first save actor from undefined action %
    IF X AND NOT VARIABLE (X) 
      THEN NEWODO _ REPLSUBJ(X, NEWODO);
    X _ FINDROLE ('OBJECT, WDO);        % then save object %
    IF X AND NOT VARIABLE (X) 
      THEN NEWODO _ REPLOBJ(X,NEWODO);
    RETURN NEWODO;      % and return the new structure %
  END;

EXPR FINDROLE( R, CD);          % find filler for given slot %
  ASSOC( R, CDR CD )[2];

EXPR VARIABLE(X);               % is filler a variable? %
  NUMBERP(X);

FEXPR DW(L);                    % used to define words %
  BEGIN
    PUT(L[1],CDR L,'DEFINITION);% puts it on the property list %
    RETURN L[1];        % and then only print the name of the word %
  END; 

FEXPR DS(L);            % short way of defining synonyms %
  BEGIN
    PUT(L[1],GETD(L[2]),'DEFINITION);   % copy over definition property %
    PUT(L[1],GETATT(L[2]),'ATTRIBUTES); % and also attributes of word %
  END;

EXPR GETD(W);                   % get a word def %
  GET(W,'DEFINITION);
 
EXPR PRETTYDEF();               % make PrettyPrinter print defs. %
    BEGIN
    PRETTYPROPS _ '(ATTRIBUTES DEFINITION IRREG) @  PRETTYPROPS;
    RETURN(ASCII(0));
    END;
