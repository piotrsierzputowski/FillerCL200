__METADATA__
{
  "v3Meta": {
    "objectGuid": "e33333a1-46f1-4e97-aceb-d758efdb824b",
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
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FillerPlate OF

(* ################################################# *)
0:
IF xActiveSpray AND enable  THEN
	distep_FillerPlate:= 10;
END_IF

(* ################################################# *)
10:
IF pusher THEN
	distep_FillerPlate:= 20;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerPlate:= 500;	
END_IF

(* ################################################# *)
20:
fillerPlateSpray.fastStart();
IF fillerPlateSpray.state.out THEN
	distep_FillerPlate:= 30;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerPlate:= 500;	
END_IF

(* ################################################# *)
30:
IF (NOT pusher) THEN
	distep_FillerPlate:= 40;	
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerPlate:= 500;	
END_IF

(* ################################################# *)
40:
fillerPlateSpray.stop();
IF (NOT fillerPlateSpray.state.out) THEN
	distep_FillerPlate:= 50;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerPlate:= 500;	
END_IF

(* ################################################# *)
50:
iPushCounter:= 0;
distep_FillerPlate:= 100;

(* ################################################# *)
100:
IF pusher THEN
	iPushCounter:= iPushCounter + 1;
	distep_FillerPlate:= 110;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerPlate:= 500;	
END_IF

(* ################################################# *)
110:
IF (NOT pusher) THEN
	distep_FillerPlate:= 120;
ELSIF (NOT xActiveSpray) OR (NOT enable) THEN
	distep_FillerPlate:= 500;	
END_IF

(* ################################################# *)
120:
IF (iPushCounter >= param.pushSprayEveryCycle) THEN
	distep_FillerPlate:= 0;	
ELSE
	distep_FillerPlate:= 100;
END_IF


(* ################################################# *)
500:
fillerPlateSpray.fastStop ();
distep_FillerPlate:= 0;


END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

