__METADATA__
{
  "v3Meta": {
    "objectGuid": "60761d56-0cc0-4c4b-935f-00d573632036",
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
CASE distep_CapperConveyor OF

(* ################################################# *)
0:
IF xActiveSpray AND enable  THEN
	distep_CapperConveyor:= 10;
END_IF

(* ################################################# *)
10:
IF capperConveyor THEN
	distep_CapperConveyor:= 20;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CapperConveyor:= 100;	
END_IF

(* ################################################# *)
20:
capperConveyorSpray.start();
IF capperConveyorSpray.state.out THEN
	distep_CapperConveyor:= 30;
ELSIF (NOT capperConveyor) THEN
	distep_CapperConveyor:= 100;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CapperConveyor:= 100;	
END_IF

(* ################################################# *)
30:
capperConveyorSpray.stop ();
IF (NOT capperConveyorSpray.state.out) THEN
	distep_CapperConveyor:= 40;
ELSIF (NOT capperConveyor) THEN
	distep_CapperConveyor:= 100;	
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CapperConveyor:= 100;	
END_IF

(* ################################################# *)
40:
TON_DelayCapperSpray(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCapperSpray.Q) THEN
	distep_CapperConveyor:= 50;	
END_IF

(* ################################################# *)
50:
TON_DelayCapperSpray(IN:= TRUE, PT:= timDelayCapperConveyorSpray, Q=> , ET=> );
IF TON_DelayCapperSpray.Q THEN
	distep_CapperConveyor:= 60;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CapperConveyor:= 100;	
END_IF

(* ################################################# *)
60:
distep_CapperConveyor:= 0;

(* ################################################# *)
100:
fillerConveyorSpray.fastStop ();
distep_CapperConveyor:= 0;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
