FEXPR IRREG(L);
    FOR NEW I IN CDR L DO:
        PUT(I,L[1],'IRREG);

EXPR WORDP(V); IF GET(V,'DEFINITION) THEN V;

EXPR MORPH(V);          % RETURN A LIST <ROOT,USAGE> %
    BEGIN NEW X,L,Y,USAGE;
    IF X_GET(V,'IRREG) THEN    
        RETURN X;   
    X_EXPLODE V;
    L_LENGTH X;
    IF X[L]='S THEN
        BEGIN
        (Y _ WORDP READLIST PRELIST(X,L-1))
        | (IF X[L-1]='E THEN Y _ WORDP READLIST PRELIST(X,L-2))
        | (IF X[L-2]='I & X[L-1]='E THEN
            Y _ WORDP READLIST (PRELIST(X,L-3) @ '(Y)));
        IF Y THEN USAGE _ 'PRESENT
        END
    ELSE IF SUFLIST(X,L-2)='(E D) THEN
        BEGIN
        (Y _ WORDP READLIST PRELIST(X,L - 1))
        | (Y _ WORDP READLIST PRELIST(X,L- 2))
        | (IF X[L-2]='I & X[L-1]='E THEN
                Y _ WORDP READLIST(PRELIST(X,L-3) @ '(Y)))
        | (IF X[L-3]=X[L-2] THEN Y _ WORDP READLIST PRELIST(X,L-3));
        IF Y THEN USAGE _ 'PAST
        END
    ELSE IF SUFLIST(X,L-3)='(I N G) THEN
        BEGIN
        (Y _ WORDP READLIST(PRELIST(X,L-3) @ '(E)))
        | (Y _ WORDP READLIST PRELIST(X,L-3))
        | (IF X[L-3]='Y THEN Y _ WORDP READLIST (PRELIST(X,L-4) @ '(I E)))
        | (IF X[L-4]=X[L-3] THEN Y _ WORDP READLIST PRELIST(X,L-4));
        IF Y THEN USAGE _ 'PROGRESSIVE
        END;
   RETURN IF Y THEN <Y,USAGE> ELSE <V,'ROOT>
   END;
