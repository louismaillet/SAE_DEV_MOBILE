succ(0, 1). 
succ(1, 2). 
succ(2, 3). 
succ(3, 4).
succ(4, 5).
succ(5, 6).
succ(6, 7).
succ(7, 8).
succ(8, 9). 
succ(9, 10).
succ(10, 11).
succ(11, 12).
succ(12, 13). 
succ(13, 14). 
succ(14, 15).
succ(15, 16). 
succ(16, 17). 
succ(17, 18). 
succ(18, 19). 
succ(19, 20).
succ(20, 21).
succ(21, 22). 
succ(22, 23). 
plusPetit(A, B) :- succ(A, B).
plusPetit(A, Z) :- succ(A, B), plusPetit(B, Z).

vol(paris, madrid, 8, 10).
vol(madrid, lisbonne, 12, 14).
vol(lisbonne, rio, 18, 22).
vol(marseille, lille,8,15).
vol(lille,lisbonne,16,17).

-- tout les vols
trajet(V1, V2, HD, HA) :- vol(V1, V2, HD, HA).
trajet(V1, V3, HD_Init, HA_Final) :- 
    trajet(V1, V2, HD_Init, HA_Escale),
    vol(V2, V3, HD_Suivant, HA_Final),
    plusPetit(HA_Escale, HD_Suivant).


trajet(V_depart, V_arrivee, H_dep, H_arr)


-- vol impair : on regarde d'abord les vols pairs, puis tous les vols et on enlève les vols pairs ce qui donne les vols impaire

trajet_vol_impair(V1, V2, HD, HA) :- vol(V1, V2, HD, HA).

trajet_vol_pair(V1, V3, HD_I, HA_F) :- 
    trajet_vol_impair(V1, V2, HD_I, HA_E),
    vol(V2, V3, HD_S, HA_F),
    plusPetit(HA_E, HD_S).

trajet_vol_impair(V1, V3, HD_I, HA_F) :- 
    trajet_vol_pair(V1, V2, HD_I, HA_E),
    vol(V2, V3, HD_S, HA_F),
    plusPetit(HA_E, HD_S).

trajet_vol_impair(V_depart, V_arrivee, H_dep, H_arr)
