__METADATA__
{
  "v3Meta": {
    "objectGuid": "1c2c9301-a0a3-496d-a2ce-15d0b534dd5a",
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
PROGRAM MOTIONS_JOG
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
rNozzle_SpeedManual:= 50;
(* ############################################################################################################################### *)
machine.Jog_N1.autorisation:= (NOT machine.state.nozzleSealingCleanValve);
machine.Jog_N1 (b_Cw:= xNozzle_Man_Cw, b_Ccw:= xNozzle_Man_Ccw, lr_Vel:= rNozzle_SpeedManual/4,	
				lr_Acc:= rACC_Up_Nozzle, lr_Dcc:= rDCC_Up_Nozzle, en_limit:= FALSE, ifAxisDevice:= N1_Axis);

machine.Jog_C1.autorisation:= TRUE;
machine.Jog_C1 (b_Cw:= xCw_Centr, b_Ccw:= xCcw_Centr, lr_Vel:= rNozzle_SpeedManual/4,	
				lr_Acc:= rACC_Up_C12, lr_Dcc:= rDCC_Up_C12, en_limit:= TRUE, ifAxisDevice:= C1_Axis);

machine.Jog_P1.autorisation:= TRUE;
machine.Jog_P1 (b_Cw:= xCw_Push, b_Ccw:= xCcw_Push, lr_Vel:= rNozzle_SpeedManual/4,	
				lr_Acc:= 10000, lr_Dcc:= 100000, en_limit:= TRUE, ifAxisDevice:= P1_Axis);
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
