
EXPR MAPSLOTS (F, CD); 
   IF ATOM CD THEN APPLY?# (F, <CD>)
   ELSE CD[1]
	CONS ( FOR NEW I IN CDR CD COLLECT 
                  <<I[1], MAPSLOTS (F, I[2])>>);
