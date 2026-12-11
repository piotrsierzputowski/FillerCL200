__METADATA__
{
  "v3Meta": {
    "objectGuid": "d462a1e2-7dd6-4d51-8ba0-3e55a9c2a835",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

R_TRIG_StartDosing(CLK:= fillerMachine.dosingModule.drive.flowDosing , Q=> );
IF R_TRIG_StartDosing.Q THEN
	xCntRst:= TRUE;	
END_IF
TON_ClrCntRst(IN:= xCntRst, PT:= T#100MS, Q=> , ET=> );
IF TON_ClrCntRst.Q THEN
	xCntRst:= FALSE;	
END_IF
xCntEnable:= TRUE;

(* ###################################################################################################################### *)
IF xCntRstAll THEN
	xCntRstAll := FALSE;
	FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
		fillerMachine.nozzleDosing[idxNozzle].drive.cntReset();
	END_FOR
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
