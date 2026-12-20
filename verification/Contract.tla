---- MODULE Contract ----
\* sync: f64fc9b1e40028f3e5b130823eb06d35ca4ecba5
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@f64fc9b
\* anchor accepted: verification/model.k:5@f64fc9b
\* anchor post: verification/model.k:5@f64fc9b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {10,13,16,19,22,25,28,31,34}
Observed == {10,13,16,19,22,25,28,31,34}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@f64fc9b
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
