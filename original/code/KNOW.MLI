EXPR SUPERKNOW(STACK);
    BEGIN NEW LN;       % Calls inferencer on parts of a stack %
    LN _ LENGTH(STACK);
    RETURN REVERSE      % This mess calls elements (1), then (2,(1)) %
       FOR NEW I _ LN TO 1 BY -1 COLLECT        % then (3,(2,1)) etc %
           <KNOW(STACK[I],SUFLIST(STACK,I))>;
    END;

EXPR KNOW(CD,STACK);    % contains inference rules %
    BEGIN NEW R;
    AUX1(CD);
% Sample sentence: Mary picked up the magazine.  Inference: She picked it %
% up with her hand. %
    IF ACT = 'PTRANS &  % if the action is a ptrans and no instrument %
       ATR &            % is specified then assume the guy used his hand %
       ATR = DST &
       OBJ &
       NULL NST     
    THEN NST _ '(MOVEB (ACTOR ATR) 
                         (OBJECT (HAND ATR))   
                         (TO OBJ))  
    ELSE
% Sample sentence:  Mary swatted the fly.  Inference:  She swatted it with %
% what? %
    IF ACT = 'PROPEL &  % if the act is a propel and no object is %
       NULL OBJ &       % specified then look back to infer what it is %
       DST  
    THEN OBJ _ INFER('IT,STACK) % find object suitable for swatting a fly %
    ;
    RETURN AUX2();
    END;

EXPR INFER(PRON,STACK); % Given a set of attributes look back for an %
    BEGIN NEW R;        % object that fits that description %
    FOR NEW I IN STACK DO
        R _ MATCHPP(PRON,I)     % by matching the attributes %
    UNTIL R;
    RETURN R;
    END;

EXPR AUX1(CD);
    BEGIN       % short-hand code to dig roles out of a cd for easy reference %
    ACT _ CD[1];
    ATR _ FINDROLE('ACTOR,CD);
    OBJ _ FINDROLE('OBJECT,CD);
    DST _ FINDROLE('TO,CD);
    SRC _ FINDROLE('FROM,CD);
    NST _ FINDROLE('INST,CD);
    ENG _ FINDROLE('ENGLISH,CD);
    FRE _ FINDROLE('FRENCH,CD);
    END;  

EXPR AUX2(CD);  % this function builds a new cd that contains any %
    BEGIN NEW Q;        % inferred information %
    Q _ '(ATR OBJ DST SRC NST ENG FRE); 
    CD _ ACT CONS
        FOR NEW I IN Q        
        FOR NEW J IN '(ACTOR OBJECT TO FROM INST ENGLISH FRENCH) COLLECT
            IF EVAL(I) THEN <<J,EVAL I>>;
    FOR NEW I IN Q DO:  % Substitute in values %       
        CD _ SUBST(EVAL I,I,CD);
    RETURN CD;
    END;
