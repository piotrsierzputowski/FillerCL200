__METADATA__
{
  "v3Meta": {
    "objectGuid": "920ec517-97d2-4ce1-8150-b7d0e1cd7d82",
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
PROGRAM worker_Filler_PackML_U2
(*
	Purpose     : Runs the filler PackML state machine: config, mode selection, station control and full/simple state control.
	Called from : POU_Main
*)
VAR
	R_TRIG_UnitModeChangeRequest : R_TRIG;
	R_TRIG_CmdChangeRequest : R_TRIG;	
	R_TRIG_HMIManualMode : R_TRIG;
	F_TRIG_HMIManualMode : F_TRIG;
	distep_PackMLState	: DINT := 0;	
	F_TRIG_Init			: F_TRIG;

	distep_CheckFillerMode	: DINT:= 0;
	oldFillerMode		: WORD;
	actFillerMode		: WORD;

	// abort sources, diagnostics
	iCntAbort1	: INT;	// no safety power
	iCntAbort2	: INT;	// initialisation lost
	iCntAbort3	: INT;	// E-stop
	iCntAbort4	: INT;	// alarm
	iCntAbort5	: INT;	// filler mode change
END_VAR
__IMPLEMENTATION__
xMB_PackMLmodeState := machine.packML_u2.visu.wUnitouchModeState;

worker_station.stPackMLState ();

config();
modeSelection();

worker_Filler_packTagStCtrl();
worker_Filler_PML_station_ctrl();

machine.packML_u2.drive(
	enable := TRUE,
	config := machine.packML_u2.config,
	state => machine.packML_u2.state,
	visu := machine.packML_u2.visu
);

IF machine.packML_u2.config.packMLType = PACKML_SIMPLE THEN
	controlStateSimpleVer();
ELSIF machine.packML_u2.config.packMLType = PACKML_FULL THEN
	controlStateFullVer();
END_IF
