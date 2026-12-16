__METADATA__
{
  "v3Meta": {
    "objectGuid": "7b3f5be1-afa1-454d-85ac-d8d204dc377a",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_POS_CORRECTION
VAR_INPUT
	nozzleOpenTimeActual		: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
	param				: POS_CORRECTION_PARAM;
	ProductionMode		: BOOL;
END_VAR
VAR_IN_OUT
	SetPositionAll		: BOOL;
	vBurkPos			: ARRAY[1..MAX_NR_NOZZLES] OF FB_POS_VALVE;
	Correction			: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
END_VAR

VAR
	diff							: REAL;
	step							: REAL;	// correction change for one nozzle in one cycle (1000 = 100 % opening)
	idx								: UINT;
	targetTime						: REAL;
	xStartCorrection				: BOOL;
	xClearCorrection				: BOOL;
	
	TON_SetPositionAll				: TON;
END_VAR
__IMPLEMENTATION__
targetTime := param.dosingTime;

(************************************************************************)
(************************************************************************)
IF xStartCorrection THEN
	xStartCorrection:=FALSE;	

	FOR idx := 1 TO MAX_NR_NOZZLES DO
		diff:=nozzleOpenTimeActual[idx]-targetTime;
		IF diff > param.deadband/1000 OR diff < -param.deadband/1000 THEN
			// the same value is limited and added: max. +/-50 per cycle in production, +/-100 otherwise
			IF ProductionMode THEN
				step:= LIMIT(-50.0, param.positionChangeProduction * diff, 50.0);
			ELSE
				step:= LIMIT(-100.0, param.positionChange * diff, 100.0);
			END_IF
			Correction[idx]:= Correction[idx] + step;

			IF (Correction[idx] > param.maxCorr) THEN
				Correction[idx]:= param.maxCorr;
			END_IF
			IF (Correction[idx] < param.minCorr) THEN
				Correction[idx]:= param.minCorr;
			END_IF
		END_IF	
	END_FOR
	SetPositionAll := TRUE;
END_IF

TON_SetPositionAll(IN:= SetPositionAll, PT:= T#1S, Q=> , ET=> );
IF TON_SetPositionAll.Q THEN
	SetPositionAll:= FALSE;	
END_IF

(************************************************************************)
(************************************************************************)
IF xClearCorrection THEN
	xClearCorrection:=FALSE;
	FOR idx :=1 TO MAX_NR_NOZZLES DO
		Correction[idx]:=0;
	END_FOR
END_IF
