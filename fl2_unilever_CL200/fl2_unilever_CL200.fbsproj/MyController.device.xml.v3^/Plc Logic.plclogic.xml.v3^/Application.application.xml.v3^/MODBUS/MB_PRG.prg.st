__METADATA__
{
  "v3Meta": {
    "objectGuid": "f32608e9-fe0c-4a23-8e19-a14c5f195fa8",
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
PROGRAM MB_PRG
(*
	Purpose     : Computes power-on, door, run and stop status bits for the HMI Modbus interface from E-stop, guard and machine states.
	Called from : POU_Slow
*)
VAR
	TON_PwrON: TON;
	
	TON_PwrWaterfallON: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
machine.io.in.PowerOn:= machine.io.in.Estop_OK AND machine.io.in.Guard_OK;

xMB_PWR:= machine.io.in.PowerOn;
TON_PwrON(IN:= machine.io.in.PowerOn, PT:= T#2S, Q=> xMB_PWR, ET=> );
xMB_PWR_Zx:= xMB_PWR;

(* ###################################################################################################################### *)
machine.io.in.CS40_FronDoorL:= TRUE;
machine.io.in.CS40_FronDoorR:= TRUE;
machine.io.in.CS40_RearDoorL:= TRUE;
machine.io.in.CS40_PlatineDoor:= TRUE;

(* ###################################################################################################################### *)
machine.io.out.MainSavetyValve:= machine.io.in.PowerOn;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMB_DOOR_DIS:= g_b_Flag_Door_DIS;

xMB_DOOR1:= g_b_Flag_Door_DIS OR (machine.io.in.CS40_FronDoorL AND machine.io.in.CS40_FronDoorR);
xMB_DOOR2:= g_b_Flag_Door_DIS OR (machine.io.in.CS40_PlatineDoor);
xMB_DOOR1_Zx:= g_b_Flag_Door_DIS OR (machine.io.in.CS40_RearDoorL);
xMB_DOOR2_Zx:= TRUE;
xMB_DOOR3_Zx:= TRUE;
xMB_DOOR4_Zx:= TRUE;
xMB_DOOR5_Zx:= TRUE;
xMB_DOOR6_Zx:= TRUE;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMB_OpWait:= (NOT xMB_Queue);

xMB_RUN:= machine.state.active OR machine.packML_u2.state.workState.execute OR ETH_FL2ToFL1_State.workState.execute;
xMB_RUN_Zx:= machine.state.active;

xMB_AIR_ON:= TRUE;
xMB_FLEX_ON:= TRUE;

xMB_STAT_BREAK_PAX:= TRUE;

xMB_STOP:= machine.state.stoping;
xMB_STOP_Zx:= xMB_STOP;
(* ###################################################################################################################### *)




(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
