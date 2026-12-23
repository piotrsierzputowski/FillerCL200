__METADATA__
{
  "v3Meta": {
    "objectGuid": "7996e841-aff2-427c-a791-81d221b3f3a3",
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
PROGRAM worker_Rotator_PackML_U2
(*
	Purpose     : Configures and runs the rotator PackML unit, selects producing mode and aborts on alarm, safety or e-stop.
	Called from : worker_station
*)
VAR
	distep_PackMLState	: DINT := 0;	
	F_TRIG_Init			: F_TRIG;

	distep_CheckFillerMode	: DINT:= 0;
	oldFillerMode		: WORD;
	actFillerMode		: WORD;
	
	iCnrAbortR1			: INT;
	iCnrAbortR2			: INT;
	
END_VAR
__IMPLEMENTATION__
xMB_RotatorPackMLmodeState := rotatorMachine.rotator_packML_u2.visu.wUnitouchModeState;

config();
modeSelection();

worker_Rotator_packTagStCtrl();
worker_Rotator_PML_station_ctrl();

rotatorMachine.rotator_packML_u2.drive(
	enable := TRUE,
	config := rotatorMachine.rotator_packML_u2.config,
	state => rotatorMachine.rotator_packML_u2.state,
	visu := rotatorMachine.rotator_packML_u2.visu
);

IF rotatorMachine.rotator_packML_u2.config.packMLType = PACKML_SIMPLE THEN
	controlStateSimpleVer();
ELSIF rotatorMachine.rotator_packML_u2.config.packMLType = PACKML_FULL THEN
	controlStateFullVer();
END_IF
