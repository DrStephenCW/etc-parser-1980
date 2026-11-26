~---------------------------------------------------------------~
~                 Word definitions for ETC                      ~
~---------------------------------------------------------------~  
(DW ADDRESS [PP ADDRESS])
(DA ADDRESS     (ENGLISH "THE ADDRESS") 
                (FRENCH "L'ADDRESS"))

(DW AT (PREP $AT))

(DW BALL [PP BALL])
(DA BALL (ENGLISH "THE BALL") (FRENCH "LE BALL"))

(IRREG (BE PRES) IS AM ARE)
(IRREG (BE PAST) WAS WERE BEEN)
(DW BE [DO (ACTOR $BY) (OBJECT -1)] 
~      [ISA (ACTOR -1) (OBJECT 1) 
~           (ENGLISH (ACTOR "IS" OBJECT))]  
        )

(DW BILL [PP BILL])
(DA BILL (GENDER MALE) (ENGLISH "BILL") (FRENCH "GUILLOME"))

(DW BLOCK
        [PP BLOCK]
~       [UNENABLE (PREVENTED [PTRANS (ACTOR 1)
~                                    (OBJECT 1)
~                                    (TO (LOC X))
~                                    (FROM (LOC Y))])
~                 (PREVENTEDBY [PTRANS (ACTOR -1)
~                                      (OBJECT -1)
~                                      (TO (LOC Z)])
~              BETWEEN(X,Y,Z)
~                 ]
~       [DO (TO (ONE-BLOCK-AWAY))] 
        )

(DW BOOK
        [PP BOOK]
~       [-RESERVED-]
~       [-ARRESTED-] 
                    )
(DA BOOK (ENGLISH "THE BOOK") (FRENCH "LE LIVRE"))

(DW BY (PREP $BY))
~      (INST [DO]))
                    )

(IRREG (EAT PAST) ATE EATEN)
(DW EAT [INGEST (ACTOR -1)
                (OBJECT 1)
                (FRENCH (ACTOR "A MANGE" OBJECT))
                (ENGLISH (ACTOR "ATE" OBJECT))])

(DW FLY [PP FLY])
(DA FLY (ENGLISH "THE FLY") (FRENCH "LA MOUCHE"))

(DW FOR (PREP $FOR))

(DW FROM [PREP $FROM])

(IRREG (GET PAST) GOT GOTTEN)
(DW GET
        [ATRANS (ACTOR -1)
                (OBJECT 1)
                (TO -1)
                (FROM $FROM)
                (FRENCH (ACTOR "A RECU" OBJECT "DE" FROM))
                (ENGLISH (ACTOR "GOT" OBJECT "FROM" FROM))] 
        [DO (ACTOR $BY) (OBJECT -1)]      ~PASSIVE
        [CAUSED (ACTOR -1)
                (EFFECT [DO (ACTOR 1)])
                (ENGLISH (EFFECT "BECAUSE OF" ACTOR))
                (FRENCH (EFFECT "AU CAUSE DE" ACTOR))])


(IRREG (GIVE PAST) GAVE GIVEN)
(DW GIVE               
        [ATRANS (ACTOR -1)
                (OBJECT 1)
                (TO $TO)
                (FROM -1)
                (FRENCH (ACTOR "A DONNE" OBJECT "A" TO))
                (ENGLISH (ACTOR "GAVE" OBJECT "TO" TO))]
        [DO (ACTOR -1)
            (OBJECT 1)] )

(IRREG (HAVE PRES) HAS)
(IRREG (HAVE PAST) HAD)
(DW HAVE [DO (TENSE PERFECT)] 
         [POSSESS (ACTOR -1) 
                  (OBJECT 1) 
                  (FRENCH (ACTOR "AVAIT" OBJECT))
                  (ENGLISH (ACTOR "POSSESSED" OBJECT))])
                                         
(DW HE [PP -1 HE])
(DA HE (GENDER MALE))

(DW HER [PP -1 HER])
(DA HER (GENDER FEMALE))

(DW HIM [PP -1 HIM])
(DA HIM (GENDER MALE))

(DW HIT 
        [PP HIT]
        [PTRANS (ACTOR -1)
                (OBJECT 1)
                (TO $TO)
                (FROM -1)
                (INST [PROPEL (ACTOR -1)
                              (OBJECT 1)
                              (TO $TO)])
                (FRENCH (ACTOR "A FRAPPE" OBJECT "A" TO))
                (ENGLISH (ACTOR "MOVED" OBJECT "TO" TO "BY HITTING IT"))]
~       [CAUSED (OBJECT 1)
~               (ACTOR -1)
~               (EFFECT [STATECHANGE 
~                                    (STATE MENTAL)
~                                    (OLDSTATE X)
~                                    (NEWSTATE >10)]) 
~               (CAUSEDBY [DRUGGING])
~               (FRENCH (ACTOR "A FAIT DROGUER" OBJECT))
~               (ENGLISH (ACTOR "CAUSED" OBJECT "TO GET HIGH ON DRUGS"))]
        [PROPEL (ACTOR -1)
                (OBJECT (FIST -1))
                (TO 1)  
                (FRENCH (ACTOR "A FRAPPE" TO))
                (ENGLISH ("THE FIST OF" ACTOR "SMASHED INTO" TO))])
(DA HIT (ENGLISH "SOME DRUGS") (FRENCH "DES DROGUES"))

(DW IT [PP -1 IT])
(DA IT (GENDER NIL))

(DW JOHN [PP JOHN])            
(DA JOHN (GENDER MALE) (ENGLISH "JOHN") (FRENCH "JEAN"))

(DW KICK
        [PTRANS (ACTOR -1)
                (OBJECT 1)
                (TO $TO)
                (FROM -1)
                (INST [MOVEB (ACTOR -1)
                             (OBJECT (FOOT -1))
                             (TO 1)])
                (FRENCH (ACTOR "A DONNE" OBJECT "A" TO "PAR UN COUP DE PIED"))
                (ENGLISH (ACTOR "KICKED" OBJECT "TO" TO))]      
        [CAUSED (OBJECT 1)
                (EFFECT [STATECHANGE 
                                     (STATE JOY) 
                                     (OLDSTATE X)
                                     (NEWSTATE >X)]) 
                (CAUSEDBY [DO])
                (FRENCH (CAUSEDBY
                          "ET" OBJECT "S'AMUSAIT"))
                (ENGLISH (CAUSEDBY 
                          "AND THAT WAS FUN FOR" OBJECT))]
        [CAUSED (OBJECT 1)
                (EFFECT [STATECHANGE 
                                     (STATE JOY) 
                                     (OLDSTATE X)
                                     (NEWSTATE >X)]) 
                (CAUSEDBY -1)
                (FRENCH (CAUSEDBY
                          "A RENDU" OBJECT "HEUREUX"))
                (ENGLISH (CAUSEDBY 
                          "MADE" OBJECT "HAPPY"))]
        [MOVEB  (ACTOR -1)
                (OBJECT (FOOT -1))
                (TO 1)
                (FRENCH (ACTOR "A DONNE UN COUP DE PIED A" TO))
                (ENGLISH ("THE FOOT OF" ACTOR "STRUCK" TO))])

(DW KISS
         [PP KISS]
         [MOVEB (ACTOR -1)
                (OBJECT (LIPS -1))
                (TO 1)
                (FRENCH (ACTOR "A EMBRASSE" TO))
                (ENGLISH  (ACTOR "KISSED" TO))])
(DA KISS (ENGLISH "SOME CHOCOLATE") 
         (FRENCH "DU CHOCOLATE"))

(DW LION [PP LION])
(DA LION (ENGLISH "THE LION") (FRENCH "LE LION"))

(DW LOOK
        [MTRANS (ACTOR -1)
                (OBJECT $AT)
                (FRENCH (ACTOR "A REGARDE" OBJECT))
                (ENGLISH (ACTOR "LOOKED AT" OBJECT))]
        [MTRANS (ACTOR -1)
                (OBJECT $FOR)
                (FRENCH (ACTOR "A CHERCHE" OBJECT))
                (ENGLISH (ACTOR "LOOKED FOR" OBJECT))]
        [APPEARS (ACTOR -1)
                 (STATE 1)
                (FRENCH (ACTOR "A PERCU" STATE))
                (ENGLISH (ACTOR "APPEARED" STATE))])

(DW MAGAZINE [PP MAGAZINE])
(DA MAGAZINE    (ENGLISH "THE MAGAZINE") 
                (FRENCH "LE JOURNAL"))
                
(DW MARY [PP MARY])
(DA MARY (GENDER FEMALE) (ENGLISH "MARY") (FRENCH "MARIE"))

(DW ON [PREP $ON] 
~       [PHYSCONT (TOP -1)(BOTTOM 1)])
)

(DW ORDER
        [MTRANS (ACTOR -1)
                (OBJECT [ATRANS (ACTOR $FROM)
                                (OBJECT 1)
                                (TO -1)])
                (TO $FROM)
                (ENGLISH (ACTOR "ORDERED" (OBJECT OBJECT) 
                                "FOR" (OBJECT TO)
                                "FROM" TO))
                (FRENCH (ACTOR "A DEMANDE" (OBJECT OBJECT)
                                "POUR" (OBJECT TO)
                                "DE" TO))
                ]
        [MTRANS (ACTOR -1)
                (OBJECT [ATRANS (ACTOR $FROM) 
                                (OBJECT 1)
                                (TO $FOR)])
                (TO $FROM)
                (ENGLISH (ACTOR "ORDERED" (OBJECT OBJECT) 
                                "FOR" (OBJECT TO)
                                "FROM" TO))
                (FRENCH (ACTOR "A DEMANDE" (OBJECT OBJECT)
                                "POUR" (OBJECT TO)
                                "DE" TO))
                ]
        [MTRANS (ACTOR -1)
                (OBJECT [DO (ACTOR 1)])
                (TO 1) 
                (ENGLISH (ACTOR "TOLD" TO "THAT" OBJECT))
                (FRENCH (ACTOR "A DIT A" TO "QUE" OBJECT))]
]

(DW PICK   ~ UP
        [PTRANS (ACTOR -1)
                (OBJECT 1)
                (TO -1)   
                (ENGLISH (ACTOR "PICKED UP" OBJECT))
                (FRENCH (ACTOR "A PRIS" OBJECT))])

(DW SAW [PP SAW])
(DA SAW (ENGLISH "THE SAW") (FRENCH "LA SCIE"))

(IRREG (SAY PAST) SAID)
(DW SAY 
        [MTRANS (ACTOR -1)  
                (OBJECT [DO (ACTOR 1)])
                (TO $TO)
                (FROM -1)
                (FRENCH (ACTOR "A DIT A" TO "QUE" OBJECT))
                (ENGLISH (ACTOR "SAID TO" TO "THAT" OBJECT))])

(IRREG (SEE PAST) SAW SEEN)
(DW SEE [MTRANS (ACTOR -1)             ~ saw something
                (OBJECT 1)
                (TO (CP -1))
                (INST [ATTEND (ACTOR -1) 
                              (OBJECT (EYES -1)) 
                              (TO 1)]) 
                (FRENCH (ACTOR "A VU" OBJECT))
                (ENGLISH (ACTOR "SAW" OBJECT))]    
        [MTRANS (ACTOR -1)             ~ saw something happen
                (OBJECT [DO (ACTOR 1)])
                (INST [ATTEND (ACTOR -1) 
                              (OBJECT (EYES -1))])
                (FRENCH (ACTOR "A VU QUE" OBJECT))
                (ENGLISH (ACTOR "SAW THAT" OBJECT))])  

(DW SHE [PP -1 SHE])
(DA SHE (GENDER FEMALE))

(DW STEAK [PP STEAK])
(DA STEAK (ENGLISH "THE STEAK") (FRENCH "LE BIFTECK"))

(DW SUSAN [PP SUSAN])
(DA SUSAN (GENDER FEMALE) (ENGLISH "SUSAN") (FRENCH "SUZANNE"))

(DW SWAT 
        [PROPEL (ACTOR -1)
                (TO 1)   
                (ENGLISH (ACTOR "HIT" TO "WITH" OBJECT))
                (FRENCH (ACTOR "A FRAPPE" TO "AVEC" OBJECT))] )


(IRREG (TELL PAST) TOLD)
(DW TELL
        [MTRANS (ACTOR -1)              ~ COMMAND - john told mary to love him
                (OBJECT [DO (ACTOR 1)])
                (TO 1)
                (FROM -1)
                (FRENCH (ACTOR "A DIT A" TO "QUE" OBJECT))
                (ENGLISH (ACTOR "TOLD" TO "THAT" OBJECT))] 
        [MTRANS (ACTOR -1)              ~ FACT - john told mary he loved her
                (OBJECT [DO])
                (TO 1)
                (FROM -1)
                (FRENCH (ACTOR "A DIT A" TO "QUE" OBJECT))
                (ENGLISH (ACTOR "TOLD" TO "THAT" OBJECT))])

(DW TIRED (PP TIRED))
(DA TIRED (ENGLISH "TIRED") (FRENCH "FATIGUE"))

(DW TO (PREP $TO) 
       [DO])      

(DW WALK
        [PTRANS (ACTOR -1)      ~ John walked
                (OBJECT -1)
                (FRENCH (ACTOR "A MARCHE"))
                (ENGLISH (ACTOR "EASED ON DOWN THE ROAD"))]
        [PTRANS (ACTOR -1)      ~ John walked the dog
                (OBJECT 1)
~               DISTANCE
                (FRENCH (ACTOR "A MARCHE" OBJECT))
                (ENGLISH (ACTOR "EASED" OBJECT "ON DOWN THE ROAD"))])

(DW WANT 
        [DESIRE (ACTOR -1)              ~ John wanted the book
                (OBJECT 1) 
                (ENGLISH (ACTOR "WANTED" OBJECT))
                (FRENCH (ACTOR "VOULAIT" OBJECT))]
        [DESIRE (ACTOR -1)              ~ John wanted to eat a kiss
                (OBJECT [DO (ACTOR -1)])
                (ENGLISH (ACTOR "WANTED THAT" OBJECT))
                (FRENCH (ACTOR "VOULAIT QUE" OBJECT))]
        [DESIRE (ACTOR -1)              ~ John wanted Mary to kiss him
                (OBJECT [DO (ACTOR 1)])
                (ENGLISH (ACTOR "WANTED THAT" OBJECT))
                (FRENCH (ACTOR "VOULAIT QUE" OBJECT))] )

(IRREG (WRITE PAST) WROTE WRITTEN)
(DW WRITE
        [MTRANS (ACTOR -1)
                (OBJECT LETTER)
                (TO 1)
                (FROM -1)
                (FRENCH (ACTOR "A ECRIT UNE LETTRE A" TO))
                (ENGLISH (ACTOR "WROTE A LETTER TO" TO))]
        [MTRANS (ACTOR -1)
                (OBJECT [DO])
                (TO 1)
                (FROM -1)
                (FRENCH (ACTOR "A ECRIT A" TO "QUE" OBJECT))
                (ENGLISH (ACTOR "WROTE TO" TO "THAT" OBJECT))]
	[MTRANS (ACTOR -1)
                (OBJECT 1)  
                (TO $TO)
		(FROM -1)
                (FRENCH (ACTOR "A ECRIT" OBJECT "A" TO))
                (ENGLISH (ACTOR "WROTE" OBJECT "TO" TO))])
