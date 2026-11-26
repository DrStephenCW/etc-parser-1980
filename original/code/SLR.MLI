EXPR PTAB(STATE,SYMB);
    CADR ASSOC(SYMB, CADR ASSOC(STATE,TABLE));

NTERMS _ '(E F T);
TERMS _ '(I ?+ ?* ?< ?> ?$);
 
TABLE _ '((0 [(I (S 5)) (?< (S 4)) (E 1) (T 2) (F 3)])
          (1 [(?+ (S 6)) (?$ ACC)])
          (2 [(?+ (R 2)) (?* (S 7)) (?> (R 2)) (?$ (R 2))])  
          (3 [(?+ (R 4)) (?* (R 4)) (?> (R 4)) (?$ (R 4))])
          (4 [(I (S 5)) (?< (S 4)) (E 8) (T 2) (F 3)])
          (5 [(?+ (R 6)) (?* (R 6)) (?> (R 6)) (?$ (R 6))])  
          (6 [(I (S 5)) (?< (S 4)) (T 9) (F 3)])
          (7 [(I (S 5)) (?< (S 4)) (F 10)])
          (8 [(?+ (S 6)) (?> (S 11))])
          (9 [(?+ (R 1)) (?* (S 7)) (?> (R 1)) (?$ (R 1))])  
          (10 [(?+ (R 3)) (?* (R 3)) (?> (R 3)) (?$ (R 3))])  
          (11 [(?+ (R 5)) (?* (R 5)) (?> (R 5)) (?$ (R 5))]) );

GRAMM _ '((E E ?+ T)(E T)(T T ?* F)(T F)(F ?< E ?>)(F I));

GABBY _ T;

EXPR TOP();                                                                     
    BEGIN NEW X;
    PROMPT(33);
L;  MSG(T);
    X _ CAR(LINEREAD());
    SLR(EXPLODE X);
    MSG(T);
    GO L;
    END;

EXPR SLR(INPUT);
    BEGIN NEW X,Y;
    INPUT _ INPUT @ '(?$);
    STACK _ '(0);
L;  X _ PTAB(STACK[1],INPUT[1]);
    IF GABBY THEN MSG(E(PRINL(REVERSE(STACK))),T(60-2*LENGTH(INPUT)),
                      E(PRINL(INPUT)),T(62));
    IF NULL X THEN
       RETURN MSG("ERROR: UNEXPECTED SYMBOL: ",INPUT[1],T);
    IF X = 'ACC THEN RETURN 'ACCEPT
    ELSE IF X[1] = 'S THEN      % SHIFT %
        BEGIN
        IF GABBY THEN MSG("SHIFT ",X[2],T);
        Y_ POP(INPUT);  
        PUSH(STACK,Y);
        PUSH(STACK,X[2]);
        END 
    ELSE
        BEGIN
        Y _ GRAMM[X[2]];
        MSG(Y[1]," -> ",E(PRINL(CDR Y)),T);
        FOR NEW I _ 1 TO (2*(LENGTH(Y)-1)) DO
            POP(STACK);
        PUSH(STACK,Y[1]);
        PUSH(STACK,PTAB(STACK[2],STACK[1]));
        END;
    GO L;
    END;

EXPR CLOSURE(PRO);
    BEGIN NEW X,Y,P;
    X _ PRO;
L;  IF NULL X THEN RETURN PRO;
    P _ X[1]; X _ CDR X;
    IF P[2,P[1]] MEMQ NTERMS THEN
        BEGIN     
        Y _ FINDPROD(P[2,P[1]]);
        Y _ FOR NEW I IN Y COLLECT
                IF ~MEMBER(I,PRO) THEN
                    <I>;
        X _ X @ Y;
        PRO _ PRO @ Y;
        END;
    GO L;
    END;

EXPR FINDPROD(NT);
   FOR NEW I IN GRAMM COLLECT
        IF I[1]=NT THEN
            <<2,I>>;

EXPR SIMPGOTO(S,X); 
    FOR NEW P IN S COLLECT
        IF P[2,P[1]]=X THEN
            <(P[1]+1) CONS CDR P>;
