EXPR POSSESS(X);
  BEGIN NEW L,W1;    
    POSS _ NIL;
    LOOP;                   
    IF NULL X THEN RETURN L;
    W_X[1]; X_CDR X;                   
    IF W1_APOS(W) THEN POSS_<'POSS,<'ACTOR,W1>,<'OBJECT,X[1]>> CONS POSS
               ALSO W_X[1] ALSO X_CDR X;
    L_L @ <W>;
    GO LOOP;
  END;

EXPR APOS(X);
  BEGIN NEW Z;
    Z _ EXPLODE (X);
    IF CAR LAST Z = 'S 
      THEN 
        IF CAR NTH(Z,LENGTH(Z)-1) = '?'
          THEN RETURN READLIST(PRELIST(Z,LENGTH(Z)-2))
  END;
