EXPR GROUPNOUN(CD1,CD2);
    <'PP, IFLIST(CD2[2]) @ IFLIST(CD1[2])>;

EXPR IFLIST(X);
    IF ATOM X THEN <X> ELSE X;

EXPR ISPREP(CD);
    CONSP(CD) & CD[1]='PREP;

EXPR FINDPREP(PREP,CD);
    PREP INP CD;

EXPR ISPP(CD);      % returns t if cd is a pp %
    CONSP(CD) & CD[1] = 'PP;

EXPR ISACT(CD);  % returns t if cd is an action %
    CONSP(CD) & ~ISPP(CD) & ~ISPREP(CD);       

EXPR REPLOBJ(PP,CD);
    IF 1 INP CD THEN
        BEGIN NEW R;
        FOR NEW P IN '(?$TO ?$FOR) DO:
            IF P INP CD THEN
                R _ <<SUBST(PP,P,CD)>>
        UNTIL R;
        RETURN <<SUBST(PP,1,CD)>> @ R;
        END;

EXPR REPLOBJ2(PP,CD);    % replaces pp into positive numbered variable %
    IF 0 INP CD THEN
        SUBST(PP,0,CD)
    ELSE IF 1 INP CD THEN
        SUBST(PP,1,CD)
    ELSE IF 2 INP CD THEN
        SUBST(PP,2,CD);

EXPR REPLSUBJ(PP,CD);   % same as above for actions %
    IF -1 INP CD THEN
        SUBST(PP,-1,CD);

EXPR ISDO(CD);  % returns t if cd is an undefined action %
    CONSP(CD) & CD[1] = 'DO;

EXPR HASDO(CD); % returns t if cd has an NESTED undefined action %
    ~ISDO(CD) & CONSP(CD) & 'DO INP CD;

EXPR NODO(CD);  % ISACT but not IS or HAS do %
   ISACT(CD) & ~INP('DO,CD);

EXPR DEEPDO(X,Y);       % integrates a cd into a nested undefined action %
  IF ISDO(X)            % simple case of no nesting %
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
    NEWODO _ WODO;
    X _ FINDROLE ('ACTOR, WDO); % first save actor from undefined action %
    IF X AND NOT VARIABLE (X)           % VAR ? % 
      THEN NEWODO _ REPLSUBJ(X, NEWODO);
    X _ FINDROLE ('OBJECT, WDO);        % then save object %
    IF X AND NOT VARIABLE (X)           % VAR ? %
      THEN NEWODO _ REPLOBJ2(X,NEWODO);
    RETURN NEWODO | WDO;               % and return the new structure %
  END;

EXPR FINDROLE( R, CD);          % find filler for given slot %
  ASSOC( R, CDR CD )[2];

EXPR VARIABLE(X);               % is filler a variable? %
  NUMBERP(X) % | CAR EXPLODE(X) = '?$ % ;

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
