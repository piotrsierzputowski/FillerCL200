__METADATA__
{
  "v3Meta": {
    "objectGuid": "a2507799-5c96-40ee-9a0b-fb27892692f6",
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
PROGRAM MAN_BITS
(*
	Purpose     : Maps HMI tank option, manual and buffer-valve Modbus words to individual run/stop command bits (pumps, valves, pressure).
	Called from : POU_Tank_Manual
*)
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ######################################################################################### *)
xMBRun_TankVolumeMin_LevelMin	:= wMBRun_TankOptions.1;


xMBStop_TankPressure_OFF		:= wMBStop_TankOptions.2;
xMBStop_FF_DrainValveBuffertank	:= wMBStop_TankOptions.3;
xMBStop_FF_ProductFeedingBuffertank		:= wMBStop_TankOptions.4;
xMBStop_FF_U_V5_AirpressureFeedingBuffertank	:= wMBStop_TankOptions.5;

(* ###################################################################################################################### *)
(* ######################################################################################### *)
xMBRun_ReleaseHypoPump:= wMBRun_TankManual.6;
xMBRun_ReleaseFillonlyPump_AL25MG09:= wMBRun_TankManual.7;
xMBRun_PumpSlow:= wMBRun_TankManual.8;
xMBRun_PumpFast:= wMBRun_TankManual.9;

(* ######################################################################################### *)
xMBStop_ReleaseHypoPump:= wMBStop_TankManual.6;
xMBStop_ReleaseFillonlyPump:= wMBStop_TankManual.7;
xMBStop_PumpSlow:= wMBStop_TankManual.8;
xMBStop_PumpFast:= wMBStop_TankManual.9;

(* ###################################################################################################################### *)
(* ######################################################################################### *)
xMBRun_RinsewaterPressureControlBuffertank:= wMBRun_BufferValves.3;
xMBRun_PressureReliefValvePump:= wMBRun_BufferValves.4;

xMBRun_ProductPumpMinor:= wMBRun_BufferValves.6;

(* ###################################################################################################################### *)
(* ######################################################################################### *)
xMBStop_RinsewaterPressureControlBuffertank:= wMBStop_BufferValves.3;
xMBStop_PressureReliefValvePump:= wMBStop_BufferValves.4;

xMBStop_ProductPumpMinor:= wMBStop_BufferValves.6;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
