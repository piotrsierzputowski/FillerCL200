__METADATA__
{
  "v3Meta": {
    "objectGuid": "bc0da6a3-eced-43e5-b9c9-06d722895fe2",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(*
// Update the state of the Sercos in variables used in POUs of device modules
GVL.diSercosStat := SERCOSIII.State;

// Indicates if Sercos is running (phase 4: cyclic operation)
IF GVL.diSercosStat = 4 THEN
	GVL.xSercosStat := TRUE;
ELSE
	GVL.xSercosStat := FALSE;
END_IF

// Indicates if the Sercos ring is closed
IF SercosIII.Topology = 4 THEN
	GVL.xSercosRingOk := TRUE;
ELSE
	GVL.xSercosRingOk := FALSE;
END_IF

diSercosStat_Z21:=  Z21_Axis.bCommunication OR (NOT machine.config.capper1En);
diSercosStat_Z22:=  Z22_Axis.bCommunication OR (NOT machine.config.capper2En);
diSercosStat_Z23:=  Z23_Axis.bCommunication OR (NOT machine.config.capper3En);
diSercosStat_Z24:=  Z24_Axis.bCommunication OR (NOT machine.config.capper4En);
diSercosStat_Z25:=  Z25_Axis.bCommunication OR (NOT machine.config.capper5En);
diSercosStat_Z26:=  Z26_Axis.bCommunication OR (NOT machine.config.capper6En);
diSercosStat_Z27:=  Z27_Axis.bCommunication OR (NOT machine.config.capper7En);
diSercosStat_Z28:=  Z28_Axis.bCommunication OR (NOT machine.config.capper8En);

diSercosStat_C1	:=  C1_Axis.bCommunication OR (NOT machine.config.centerEn);
diSercosStat_P1	:=  Push_Axis.bCommunication OR (NOT machine.config.pusherEn);
diSercosStat_Y1	:= 	Y1_Axis.bCommunication;
*)

// Update the state of the Sercos in variables used in POUs of device modules
GVL.diSercosStat := SercosMaster.SercosPhaseChanger.ActualState;

// Indicates if Sercos is running (phase 4: cyclic operation)
IF GVL.diSercosStat = 4 THEN
	GVL.xSercosStat := TRUE;
ELSE
	GVL.xSercosStat := FALSE;
END_IF

