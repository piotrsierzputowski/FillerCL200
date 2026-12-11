__METADATA__
{
  "v3Meta": {
    "objectGuid": "e0f1f59d-2822-4551-ba3d-9a960ecf072e",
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
IF  xClrCorDosing THEN
	FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
		fillerMachine.nozzleDosing[idxNozzle].drive.clr_correction();
	END_FOR
	machine.CorrectPositions.ClearCorrection();
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].setPosition();	
	END_FOR
	xMB_VentingRequest:= TRUE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
