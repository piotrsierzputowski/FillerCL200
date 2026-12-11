__METADATA__
{
  "v3Meta": {
    "objectGuid": "4161371e-d3cd-42de-a2ac-28a8c4f74200",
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
	AvgFlowSpeed		: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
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
	diff_procentage					: REAL;
	idx								: UINT;
	targetFlow						: REAL;
	xStartCorrection				: BOOL;
	xClearCorrection				: BOOL;
	
	TON_SetPositionAll				: TON;
	
	
END_VAR
__IMPLEMENTATION__
IF param.dosingTime <>0 THEN
	targetFlow := param.dose/param.dosingTime;
ELSE
	targetFlow := param.dose/5.0;
END_IF

(************************************************************************)
(************************************************************************)
IF xStartCorrection THEN
	xStartCorrection:=FALSE;	

	FOR idx := 1 TO MAX_NR_NOZZLES DO
		
		IF AvgFlowSpeed[idx] > targetFlow + param.deadband OR AvgFlowSpeed[idx] < targetFlow - param.deadband THEN
			diff:=targetFlow-AvgFlowSpeed[idx];
			IF AvgFlowSpeed[idx] > 0 THEN
				diff_procentage:= 1;//(targetFlow / AvgFlowSpeed[idx]) * 2;	
			ELSE
				diff_procentage:= 1;
			END_IF
		
			IF ProductionMode THEN
				IF (param.positionChangeProduction/100 * diff * diff_procentage) > 100 THEN
					Correction[idx]:= Correction[idx]+100;
				ELSIF (param.positionChangeProduction/100 * diff * diff_procentage) < -100 THEN
					Correction[idx]:= Correction[idx]-100;
				ELSE
					Correction[idx]:= Correction[idx]+ (param.positionChangeProduction/100 * diff * diff_procentage);
				END_IF
			ELSE
				IF (param.positionChange/100 * diff * diff_procentage) > 100 THEN
					Correction[idx]:= Correction[idx]+100;
				ELSIF (param.positionChange/100 * diff * diff_procentage) < -100 THEN
					Correction[idx]:= Correction[idx]-100;
				ELSE
					Correction[idx]:= Correction[idx]+ (param.positionChange/100 * diff * diff_procentage);
				END_IF
			END_IF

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
