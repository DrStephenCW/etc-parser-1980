EXPR SUMMARY(CDLIST,LANG);           % PRINT SUMMARY OF WHOLE LIST %
  BEGIN NEW STACK,CD;
    MSG(T,"Summary:",T);
    FOR NEW STACK IN CDLIST DO:
        BEGIN
        MSG("----------");
        FOR NEW LANG IN LANGLIST DO:
          BEGIN
          MSG("------",T);
          IF LANG = 'CD THEN PRINTSTACK(REVERSE STACK,2) ALSO MSG(T)
          ELSE FOR NEW CD IN REVERSE STACK DO:
            MSG(E(GEN(CD,LANG)),T);
          END;
        END;
  END;

EXPR GEN(CD,LANG);           % GENERATE PSEUDO LANGUAGE FROM CONCEPTUALIZATION %
    BEGIN NEW OUTLINE;
        OUTLINE _ GETLANG(CD,LANG); % FIND THE LANGUAGE FRAME WORK %
        IF OUTLINE THEN
          FOR NEW ITEM IN OUTLINE DO:
          BEGIN
              IF STRINGP ITEM THEN MSG(1,E(PRINC(ITEM)))
              ELSE
                BEGIN NEW X;
                IF ATOM ITEM THEN
                    X _ FINDROLE(ITEM,CD) 
                ELSE                            % i.e. (OBJECT ACTOR) %
                    BEGIN
                    X _ CD;
                    FOR NEW SLOT IN ITEM DO:
                        X _ FINDROLE(SLOT,X);
                    END;
                IF ATOM X THEN 
                    IF VARIABLE(X) | CAR EXPLODE X = '?$ | NULL X THEN 
                        MSG(1,X) 
                    ELSE PRINTWORD(LANG,X)
                ELSE IF ATOM X[2] & X[2] THEN        % NOUN GROUP %
                    FOR NEW I IN X DO
                        PRINTWORD(LANG,I)
                ELSE GEN(X,LANG);
                END;
          END;
     END;

EXPR GETLANG(CD,LANG);    % FIND ENGLISH SLOT %
    FOR NEW SLOT IN CDR CD DO 
        IF CONSP(SLOT) & (SLOT[1] = LANG) THEN RETURN SLOT[2];

EXPR PRINTWORD(LANG,WORD);
 MSG(1,E(PRINC(FINDATT(GETATT(WORD),LANG)))); 
