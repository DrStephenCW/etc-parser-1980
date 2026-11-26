EXPR MUSTINTEG(L);      % Integrate. fail if nil returned %
    BEGIN NEW RES;
    INDLEV _ 12;
    IF GABBY GE 2 THEN
        BEGIN
        MSG(T(INDLEV),"Mandatory Integration",T);
        MSG(T(INDLEV),"Input Stack:",T);
        PRINTSTACK(L,INDLEV+3);
        MSG(T);
        END;
    RES _ INTEGRATE(L);
    IF GABBY GE 2 THEN
        BEGIN
        MSG(T(INDLEV),"Output Stack(s):",T);
        IF NULL RES THEN
            MSG(T(INDLEV+3),"None",T)
        ELSE FOR NEW S IN RES DO
            BEGIN
            PRINTSTACK(S,INDLEV+3);
            MSG(T,T);
            END;
        END;
    RETURN RES;
    END;

EXPR MAYINTEG(L);       % Integrate. Return stack is nil returned %
    BEGIN NEW RES;
    INDLEV _ INDLEV+6;
    IF GABBY GE 2 THEN
        BEGIN
        MSG(T(INDLEV),"Optional Integration",T);
        MSG(T(INDLEV),"Input Stack:",T);
        PRINTSTACK(L,INDLEV+3);
        MSG(T);
        END;
    RES _ INTEGRATE(L);
    IF GABBY GE 2 THEN
        BEGIN
        MSG(T(INDLEV),"Output Stack(s):",T);
        IF NULL RES THEN
            MSG(T(INDLEV+3),"No Change",T)
        ELSE FOR NEW S IN RES DO
            BEGIN
            PRINTSTACK(S,INDLEV+3);
            MSG(T,T);
            END;
        END;
    INDLEV _ INDLEV - 6;
    RETURN RES | <L>;
    END;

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
          RETURN MAYINTEG(S CONS CDR L);       % Replace tos %
        END;                                           
% noun group case %
%   IF ISPP(CD1) & ISPP(CD2) & ISPP(CD3) THEN           %
%       RETURN <GROUPNOUN(CD1,CD2) CONS CDDR L>;        %
%   IF ISPP(CD1) & ISPP(CD2) THEN                       %
%       RETURN <GROUPNOUN(CD1,CD2) CONS CDDR L, L >;    %
% relative clause case %
    IF ISPP(CD3) & ISACT(CD1) & ISACT(CD2) THEN
       RETURN               % place the pp in the subject slot for the %
        BEGIN NEW X,Y;  % top cd and the object slot for the next cd %
        RETURN IF  (X _ REPLSUBJ(CD3[2],CD1))
                 & (Y _ REPLOBJ(CD3[2],CD2)) THEN  % WATCH OUT FOR AMBIG !! %
                        MAYINTEG(X CONS Y CONS CDDDR L);
        END;
% Preposition case %
%---------------------------------------------------------------% 
%   IF ISPREP(CD1) & ISACT(CD2) & FINDPREP(CD1[2],CD2) THEN     %
%       RETURN MAYINTEG(SUBST(0,CD1[2],CD2) CONS CDDR L);       %
%---------------------------------------------------------------%
    IF ISPREP(CD1) & ISACT(CD2) & FINDPREP(CD1[2],CD2) THEN                     
        RETURN <L>;                                      
    IF ISPP(CD1) & ISPREP(CD2) & ISACT(CD3)              
       & FINDPREP(CD2[2],CD3) THEN                               
        RETURN MAYINTEG(SUBST(CD1[2],CD2[2],CD3) CONS CDDDR L);   
% PP case %
    IF ISPP(CD1) & ISACT(CD2) THEN
        IF Z1 _ REPLOBJ(CD1[2],CD2) THEN 
            RETURN Z1 @ CDDR L;         % MAYINTEG ? %
%-------RETURN IFCONS(REPLOBJ(CD1[2],CD2),CDDR L);--% % AMBIGUATE ? %
    IF ISPP(CD2) & ISACT(CD1) THEN
        RETURN IFCONS(REPLSUBJ(CD2[2],CD1),CDDR L);
% Undefined actions of differing sorts case %
    IF ISDO(CD1) & HASDO(CD2) THEN            % & CD1 NEQUAL '(DO) %
        RETURN IFCONS(DEEPDO(CD2,CD1),CDDR L);
    IF HASDO(CD1) & ISDO(CD2) THEN
        RETURN IFCONS(DEEPDO(CD2,CD1),CDDR L);
    IF HASDO(CD1) & HASDO(CD2) THEN
        RETURN IFCONS(DEEPDO(CD2,CD1),CDDR L);
    IF HASDO(CD1) & NODO(CD2) THEN
        RETURN IFCONS(DEEPDO(CD1,CD2),CDDR L);
    IF NODO(CD1) & ISDO(CD2) THEN
        RETURN IFCONS(DOSUB(CD2,CD1),CDDR L);
    IF NODO(CD1) & HASDO(CD2) THEN
        RETURN IFCONS(DEEPDO(CD2,CD1),CDDR L);
    END;

EXPR IFCONS(X,L);
    IF X THEN MAYINTEG(X CONS L);
