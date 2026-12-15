__METADATA__
{
  "v3Meta": {
    "objectGuid": "0ccb2ae8-a967-44ea-aa9b-08acdd523df3",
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
PROGRAM CLR_INIT
(*
	Purpose     : Clears init/venting command bits, initialization status, manual mode and nozzle-collision flag.
	Called from : DRV_STOP_ALL, FB_ACTUATOR, FB_NOZZLE_POS_CLEAN, FB_POS_VALVE, MAN_AX_NOZZLES, MAN_INIT,
	              MAN_WORK_MFILL, MOTIONS_INIT, MOTIONS_MAIN_P1, MOTIONS_ROTATOR1, MOTIONS_ROTATOR2, MOTIONS_ROTATOR3,
	              MOTIONS_ROTATOR4, WORK_ALL, WORK_AUTO_FILLER_TEST, WORK_CLR, WORK_ERR, simModePackML,
	              worker_Filler_PML_station_ctrl, worker_Filler_packTagStCtrl, worker_PackOS,
	              worker_Rotator_PML_station_ctrl, worker_Rotator_packTagStCtrl, worker_flowmeter,
	              worker_nozzle_for_clean, worker_nozzles_venting, worker_pse_motors, worker_pse_rotator,
	              worker_safety_hmi
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)
xMBStop_Init			:= FALSE;
xMBRun_Init				:= FALSE;

xMBStop_INIT			:= FALSE;
xMB_INIT_Start			:= FALSE;
xMB_INIT_Stop			:= FALSE;
xMBRun_INIT				:= FALSE;


xMBStop_Vent				:= FALSE;
xMB_Vent_Stop			:= FALSE;
xMB_Vent_Start			:= FALSE;

machine.state.initializationStatus:= FALSE;
machine.state.manualMode:= FALSE;

xMB_NozzleColision			:= FALSE;
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)




