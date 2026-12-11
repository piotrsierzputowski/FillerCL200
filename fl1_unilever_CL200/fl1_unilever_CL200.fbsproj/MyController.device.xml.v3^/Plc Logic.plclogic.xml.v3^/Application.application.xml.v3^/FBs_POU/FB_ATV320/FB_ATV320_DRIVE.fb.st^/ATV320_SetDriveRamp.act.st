__METADATA__
{
  "v3Meta": {
    "objectGuid": "2ead283f-a1b1-4b5d-baba-558cda9da34c",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
RETURN;
END_IF

fbSetDriveRamp(
	Execute:=,
	Acceleration := diAcc,
	Deceleration := diDec,
	Axis := i_ifAxis,
	Busy =>,
	Done =>,
	Error =>,
	ErrorID =>,
); 

CASE diStepAccDcc OF
	
(* ################################ *)
0:
IF (i_stParam.acc <> rAccOld) OR (i_stParam.dcc <> rDecOld) THEN
	diStepAccDcc:= 10;	
ELSIF xInitAccDcc THEN
	diStepAccDcc:= 10;
END_IF

(* ################################ *)
10:
fbSetDriveRamp.Execute:= FALSE;
IF wDriveStatusWord.1 AND q_stState.pwrStatus THEN
	diStepAccDcc:= 20;	
ELSE
	diStepAccDcc:= 0;
END_IF

(* ################################ *)
20:
diAcc := REAL_TO_DINT(i_stParam.acc * 10.0);
diDec := REAL_TO_DINT(i_stParam.dcc* 10.0); 
diStepAccDcc:= 30;

(* ################################ *)
30:
fbSetDriveRamp.Execute:= TRUE;
IF fbSetDriveRamp.Done OR fbSetDriveRamp.Error THEN
	fbSetDriveRamp.Execute:= FALSE;
	diStepAccDcc:= 40;	
ELSIF (NOT wDriveStatusWord.1) OR (NOT q_stState.pwrStatus) THEN
	fbSetDriveRamp.Execute:= FALSE;
	diStepAccDcc:= 0;
END_IF

(* ################################ *)
40:
rAccOld := i_stParam.acc; 
rDecOld := i_stParam.dcc; 
xInitAccDcc := FALSE;
diStepAccDcc:= 0;

END_CASE

