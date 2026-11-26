EXPR BEST(L);
    BEGIN
    L _ TAG(L);
    L _ SORT(L,'STACKCOMPARE,T);
    L _ FINDBEST(L);
    RETURN UNTAG(L);
    END;

EXPR TAG(L);           % Put tag on stack for sorting %
    FOR NEW STACK IN L COLLECT
        <COUNT(STACK) CONS STACK>;

EXPR UNTAG(L);
    FOR NEW STACK IN L COLLECT
        <CDR STACK>;

EXPR FINDBEST(L);
    FOR NEW STACK IN L COLLECT
        IF STACK[1] = L[1,1] THEN <STACK>;

EXPR STACKCOMPARE(X,Y);
    X[1] LE Y[1];

EXPR COUNT(CD);        % SLOTS + 2*DOS + LENGTH %
    BEGIN NEW ALREADY,N;
    N _ 0;
    CD _ FLATTEN(CD);
    FOR NEW I IN CD DO
        IF NUMBERP(I) | CAR(EXPLODE(I))='?$ THEN
           (IF ~MEMQ(I,ALREADY) THEN N _ N + 1 
                                ALSO PUSH(ALREADY,I))
        ELSE IF I = 'DO THEN
           N_N+2;
    RETURN N+LENGTH(STACK);
    END;
 
%--------COULD REPLACE EVERYTHING BUT COUNT--------------
EXPR BEST(L);
    BEGIN NEW RES,MIN;
    RES_NIL; MIN_1000;
    FOR NEW STACK IN L DO:
        BEGIN NEW C;
        C _ COUNT(L);
        IF C LT MIN THEN
            RES_NIL ALSO MIN_C;
        IF C = MIN THEN
            RES _ L CONS RES;
        END;
    RETURN RES;
--------------------------------------------------------%
