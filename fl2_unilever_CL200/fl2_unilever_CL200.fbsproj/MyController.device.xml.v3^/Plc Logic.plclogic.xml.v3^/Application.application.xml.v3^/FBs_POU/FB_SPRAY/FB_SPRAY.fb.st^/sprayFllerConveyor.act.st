__METADATA__
{
  "v3Meta": {
    "objectGuid": "92f365ba-f9f4-4530-9e7d-a90acb35877c",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ################################################################################################################################ *)
//  1s  on  3s off
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FillerConveyor OF

(* ################################################# *)
0:
IF xActiveSpray AND enable  THEN
	distep_FillerConveyor:= 10;
END_IF

(* ################################################# *)
10:
IF fillerConveyor THEN
	distep_FillerConveyor:= 20;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerConveyor:= 100;	
END_IF

(* ################################################# *)
20:
fillerConveyorSpray.fastStart();
IF fillerConveyorSpray.state.out THEN
	distep_FillerConveyor:= 30;
ELSIF (NOT fillerConveyor) THEN
	distep_FillerConveyor:= 100;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerConveyor:= 100;	
END_IF

(* ################################################# *)
30:
fillerConveyorSpray.stop ();
IF (NOT fillerConveyorSpray.state.out) THEN
	distep_FillerConveyor:= 40;
ELSIF (NOT fillerConveyor) THEN
	distep_FillerConveyor:= 100;	
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerConveyor:= 100;	
END_IF

(* ################################################# *)
40:
TON_DelayFillerSpray(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayFillerSpray.Q) THEN
	distep_FillerConveyor:= 50;	
END_IF

(* ################################################# *)
50:
TON_DelayFillerSpray(IN:= TRUE, PT:= timDelayFillerConveyorSpray, Q=> , ET=> );
IF TON_DelayFillerSpray.Q THEN
	distep_FillerConveyor:= 60;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerConveyor:= 100;	
END_IF

(* ################################################# *)
60:
distep_FillerConveyor:= 0;


(* ################################################# *)
100:
fillerConveyorSpray.fastStop ();
distep_FillerConveyor:= 0;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
