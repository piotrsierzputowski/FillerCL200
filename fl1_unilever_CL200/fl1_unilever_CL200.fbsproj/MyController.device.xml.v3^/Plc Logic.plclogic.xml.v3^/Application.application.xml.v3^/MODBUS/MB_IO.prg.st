__METADATA__
{
  "v3Meta": {
    "objectGuid": "0f186480-8a7e-473b-a55d-20aa2e5a3c1e",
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
PROGRAM MB_IO
(*
	Purpose     : Packs filler digital inputs (tray, nozzle barrier, doors, tank level sensors, centring) into Modbus words for the HMI.
	Called from : POU_Slow
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)

wMB_IN0.0:= machine.io.in.TrayInSens;
wMB_IN0.1:= machine.io.in.NozzleBarrier;
wMB_IN0.2:= FALSE;
wMB_IN0.3:= FALSE;
wMB_IN0.4:= machine.io.in.LastPackageSens;
wMB_IN0.5:= machine.io.in.DosingSepSens;
wMB_IN0.6:= machine.io.in.OvrSensor;
wMB_IN0.7:= FALSE;
wMB_IN0.8:= FALSE;
wMB_IN0.9:= FALSE;
wMB_IN0.10:= machine.io.in.SepBbeltSens;
wMB_IN0.11:= machine.io.in.PaxOvrSens;
wMB_IN0.12:= machine.io.in.CS40_FronDoorL;
wMB_IN0.13:= machine.io.in.CS40_FronDoorR;
wMB_IN0.14:= FALSE;
wMB_IN0.15:= machine.io.in.CS40_PlatineDoor;


wMB_IN1.0:= machine.io.in.DrySensor;
wMB_IN1.1:= machine.io.in.TankMinSens;
wMB_IN1.2:= machine.io.in.TankMaxSens;
wMB_IN1.3:= machine.io.in.TankOverflowSens;
wMB_IN1.4:= FALSE;
wMB_IN1.5:= FALSE;
wMB_IN1.6:= FALSE;
wMB_IN1.7:= machine.io.in.CentrCloseSensor;

wMB_IN1.15:= xMB_EZ_Cyl_LidInsert1;


(* ######################################################################################################### *)
