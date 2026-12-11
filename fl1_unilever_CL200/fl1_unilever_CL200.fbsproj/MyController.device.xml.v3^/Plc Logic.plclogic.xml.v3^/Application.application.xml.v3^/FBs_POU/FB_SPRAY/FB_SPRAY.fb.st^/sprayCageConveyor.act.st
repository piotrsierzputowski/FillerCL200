__METADATA__
{
  "v3Meta": {
    "objectGuid": "99d3d91b-2d50-4990-97d0-452c0f546a32",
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
//  co 3 cykl
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_CageConveyor OF

(* ################################################# *)
0:
IF xActiveSpray AND enable  THEN
	distep_CageConveyor:= 10;
END_IF

(* ################################################# *)
10:
IF cageConveyor THEN
	distep_CageConveyor:= 20;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CageConveyor:= 500;	
END_IF

(* ################################################# *)
20:
cageConveyorSpray.start();
IF cageConveyorSpray.state.out THEN
	distep_CageConveyor:= 30;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CageConveyor:= 500;	
END_IF

(* ################################################# *)
30:
IF (NOT cageConveyor) THEN
	distep_CageConveyor:= 40;	
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CageConveyor:= 500;	
END_IF

(* ################################################# *)
40:
cageConveyorSpray.stop();
IF (NOT cageConveyorSpray.state.out) THEN
	distep_CageConveyor:= 50;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CageConveyor:= 500;	
END_IF

(* ################################################# *)
50:
iCageMoveCounter:= 0;
distep_CageConveyor:= 100;

(* ################################################# *)
100:
IF cageConveyor THEN
	iCageMoveCounter:= iCageMoveCounter + 1;
	distep_CageConveyor:= 110;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CageConveyor:= 500;	
END_IF

(* ################################################# *)
110:
IF (NOT cageConveyor) THEN
	distep_CageConveyor:= 120;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_CageConveyor:= 500;	
END_IF

(* ################################################# *)
120:
IF (iCageMoveCounter >= param.cageSprayEveryCycle) THEN
	distep_CageConveyor:= 0;	
ELSE
	distep_CageConveyor:= 100;
END_IF


(* ################################################# *)
500:
cageConveyorSpray.fastStop ();
distep_CageConveyor:= 0;


END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)


