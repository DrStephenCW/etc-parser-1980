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
  BEGIN NEW LASTSENT,SENTENCE,L;% lastsent remembers last sentence typed %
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
        END;
    MSG(T);
    GO LOOP;                    % repeat %
  END;                              

EXPR ETC(SENTENCE);             % parse one sentence %
    BEGIN
    CDLIST _ NIL;               % concept list is empty %
    FOR NEW WORD IN SENTENCE DO:% process one word at a time %
        BEGIN NEW DEF;
        IF GABBY THEN MSG(T,T,"Processing ",WORD,T);    % for debugging %
        DEF _ GETD(WORD);       % get word definition %
        IF NULL DEF THEN        % if not found call MORPH (remove endings) %
            BEGIN M;
            M _ MORPH(WORD);    % MORPH returns <root,usage> %
            IF GABBY & WORD NEQ M[1] THEN 
                MSG("Replacing ",WORD," with ",M[1]," (",M[2],")",T);
            WORD _ M[1];
            DEF _ GETD(WORD);   % look up def. of found root word %
            END;                 
        IF DEF THEN             % if by now we have a def. %
            BEGIN
            CDLIST _ DEF CONS CDLIST;    % put def. on list %     
            CDLIST _ TRANSFORM(CDLIST); % transform list to be more meaningful%
            IF GABBY THEN
                PRINTCDLIST();          % more debugging information %
            END;
       END;
   IF GABBY THEN MSG(T,"Applying BEST",T);
   CDLIST _ BEST(CDLIST);               % choose best parse %
   PRINTCDLIST();
   END;

EXPR BEST(CDLIST);                      % choose best parse %
    FOR NEW I IN CDLIST COLLECT
       <FOR NEW J IN I COLLECT          % by removing ambig clauses %
            IF J[1] NEQUAL 'AMBIG THEN <J>>;

EXPR PRINTCDLIST();                     % pretty print concept list %
    BEGIN
    MSG(T,"CDLIST",T);
    FOR NEW I IN CDLIST DO:
        BEGIN
        MSG("------",T);
        FOR NEW J IN I DO
            MSG(E(SPRINT(J)),T);         
        END;
    END;

EXPR TRANSFORM(CDL);            % returns a brand new cdlist %
    BEGIN NEW RESULTS, R1, R2, CD3, CD1;
    CD1 _ CDL[1,1];
    CD3 _ CDL[3,1];
    IF ISPP(CD1) & VARIABLE(CD1[2]) THEN
        BEGIN
        FOR NEW DEFLIST IN CDR CDL DO
            FOR NEW DEF IN DEFLIST DO
                R1 _ MATCHPP(CD1[3],DEF)
            UNTIL R1
        UNTIL R1;
        R1 _ <IF R1 THEN <'PP, R1>
           ELSE <'PP, CD1[3]>>;
      END;
    IF R1 THEN RETURN TRANSFORM(R1 CONS CDR CDL);
    IF CDDR CDL & ISPP(CD3)   
       & SOME('ISACT,CDL[1]) & SOME('ISACT,CDL[2]) THEN
        BEGIN    
        R1 _ FOR NEW CD1 IN CDL[1] COLLECT
                IF ISACT(CD1) THEN
                    INTEGRATE(CD1,CD3);
        R2 _ FOR NEW CD2 IN CDL[2] COLLECT
                IF ISACT(CD2) THEN
                    INTEGRATE(CD3,CD2);
        END;
    IF R1 & R2 THEN
        MSG("Relative Clause",T) 
        ALSO RETURN(R1 CONS R2 CONS CDDDR CDL);
    IF CDR CDL THEN         % if only one item, no work %
        BEGIN
        RESULTS _ FOR NEW I IN CDL[1] COLLECT   % Merge top two lists %
                      (FOR NEW J IN CDL[2] COLLECT      % into one %
                           INTEGRATE(I,J));     
        IF RESULTS THEN 
            BEGIN
            CDL _ RESULTS CONS CDDR CDL;
            IF GABBY THEN 
                IF CDR CDL THEN     % If recursive call does something %
                    MSG(T,"Results:",T,E(SPRINT(RESULTS)),T);  % do this %
            CDL _ TRANSFORM(CDL) 
            END
        END;
    RETURN CDL;
END;


EXPR INTEG(CD1,CD2);
% Ambiguous case %
    IF CD1[1] = 'AMBIG THEN
        IF CD2[1] = 'AMBIG THEN
            MSG(T,"Two ambigs",T)
        ELSE     
            MSG(T,"CD1 is ambig",T)
    ELSE IF CD2[1] = 'AMBIG THEN
        AMBIGINT(CD1,CD2) 
ELSE
% Slot case %
    IF ISSLOT(CD1) THEN
        BEGIN NEW R;
        IF ~VARIABLE(CD1[2]) THEN
            IF VARIABLE(R _ FINDROLE(CD1[1],CD2)) THEN
                RETURN SUBST(CD1[2],R,CD2);
        END
    ELSE IF ISSLOT(CD2) THEN
        BEGIN
        IF ISPP(CD1) & ~VARIABLE(CD1[2]) THEN
            RETURN <CD2[1],CD1[2]> 
        END 
ELSE                    
% PP case %
    IF ISPP(CD1) THEN               
        IF ISPP(CD2) THEN NIL          % Two objects, do nothing %
        ELSE REPLOBJ(CD1[2],CD2)        % Replace object in CD2 %
    ELSE IF ISPP(CD2) THEN
        REPLSUBJ(CD2[2],CD1)            % Replace object in CD1 %
ELSE
% DO case %
    IF ISDO(CD1) THEN
        IF ISDO(CD2) THEN
            NIL                         % IS-IS %       
        ELSE IF HASDO(CD2) THEN
            DEEPDO(CD2,CD1)             % IS-HAS %      
        ELSE
            NIL                         % IS-NO %       
    ELSE IF HASDO(CD1) THEN
        IF ISDO(CD2) THEN
            DEEPDO(CD2,CD1)             % HAS-IS %      
        ELSE IF HASDO(CD2) THEN
            DEEPDO(CD2,CD1)             % HAS-HAS %     
        ELSE
            DEEPDO(CD1,CD2)             % HAS-NO %      
    ELSE
        IF ISDO(CD2) THEN
            DOSUB(CD2,CD1)              % NO-IS %       
        ELSE IF HASDO(CD2) THEN
            DEEPDO(CD2,CD1)             % NO-HAS %      
        ELSE
            NIL;                        % NO-NO %

EXPR AMBIGINT(CD,AMB);
    BEGIN NEW X1,X2,R;
    X1 _ INTEG(CD,AMB[2]);
    X2 _ INTEG(CD,AMB[3]);
    R _ IF X1 THEN
          IF X2 THEN
            DISAMBIG(<'AMBIG, X1, X2>)
          ELSE X1
        ELSE X2;
    RETURN R;
    END;

EXPR DISAMBIG(X);
    IF ~MEMLIST(1,X[2]) & ~MEMLIST(2,X[2]) THEN
        X[2]
    ELSE IF ~MEMLIST(1,X[3]) & ~MEMLIST(2,X[3]) THEN
        X[3]
    ELSE X;

EXPR INTEGRATE(CD1, CD2);       % integrate all the information on a stack %
    BEGIN NEW Q; 
    Q_INTEG(CD1,CD2);           % same as integrate but used by ambig %
    RETURN IF Q THEN <Q>;       % instead of intastack %
    END;

EXPR ISSLOT(CD); CD[1] MEMQ '(TO FROM INST ACTOR OBJECT);

EXPR ISPP(CD); CD[1] = 'PP;

EXPR ISACT(CD); ~ISPP(CD) & ~ISSLOT(CD);
           
EXPR MEMLIST(X,CD);
    X MEMQ FLATTEN(CD);

EXPR REPLOBJ(PP,CD);
    IF 1 MEMLIST CD THEN
        IF 2 MEMLIST CD THEN
            <'AMBIG,SUBST(PP,1,CD),SUBST(PP,2,CD)>
        ELSE SUBST(PP,1,CD)
    ELSE IF 2 MEMLIST CD THEN
        SUBST(PP,2,CD);

EXPR REPLSUBJ(PP,CD);
    IF -1 MEMLIST CD THEN
        SUBST(PP,-1,CD)
    ELSE IF -2 MEMLIST CD THEN
        SUBST(PP,-2,CD);

EXPR ISDO(CD);
  CD[1] = 'DO;

EXPR HASDO(CD);
  'DO MEMQ FLATTEN CD;

EXPR DEEPDO(X,Y);
  IF X[1] = 'DO  
    THEN DOSUB(X,Y)
  ELSE X[1] CONS                            
       FOR NEW E IN CDR X COLLECT
          <DEEPAUX(E,Y)>;

EXPR DEEPAUX(X,Y);
  IF ATOM X[2] 
    THEN X
    ELSE <X[1], DEEPDO(X[2],Y)>;

EXPR DOSUB(WDO, WODO);
  BEGIN NEW X, NEWODO;
    NEWODO _ WODO;
    X _ FINDROLE ('ACTOR, WDO);
    IF X AND NOT VARIABLE (X) 
      THEN NEWODO _ REPLSUBJ(X, NEWODO);
    X _ FINDROLE ('OBJECT, WDO);
    IF X AND NOT VARIABLE (X) 
      THEN NEWODO _ REPLOBJ(X,NEWODO);
    RETURN NEWODO;
  END;

EXPR FINDROLE( R, CD);          % find filler for given slot %
  ASSOC( R, CDR CD )[2];

EXPR VARIABLE(X);               % is filler a variable? %
  NUMBERP(X);

FEXPR DW(L);                    % used to define words %
  BEGIN
    PUT(L[1],CDR L,'DEFINITION);
    RETURN L[1];
  END; 

FEXPR DS(L);
  BEGIN
    PUT(L[1],GETD(L[2]),'DEFINITION);
    PUT(L[1],GETATT(L[2]),'ATTRIBUTES);
  END;

EXPR GETD(W);                   % get a word def %
  GET(W,'DEFINITION);
 
EXPR PRETTYDEF();               % make PrettyPrinter print defs. %
    BEGIN
    PRETTYPROPS _ 'ATTRIBUTES CONS 'DEFINITION CONS PRETTYPROPS;
    RETURN(ASCII(0));
    END;
