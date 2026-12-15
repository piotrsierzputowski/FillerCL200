__METADATA__
{
  "v3Meta": {
    "objectGuid": "e1cdadb2-aa7f-4195-8240-26a4abba9399",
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
PROGRAM WORK_ERR
(*
	Purpose     : Stops machine operation after an error: clears outputs, active/manual modes, initialization, cleaning and venting flags.
	Called from : DRV_RESET, DRV_STOP_ALL, FB_Init_Sercos_PLC, MOTIONS_INIT, MOTIONS_MAIN_MFILL, SR_Main, WORK_ALL,
	              WORK_ALL_TANK, WORK_TANK_AUTO, WORK_TST_DOSING, worker_Filler_PML_station_ctrl,
	              worker_Filler_packTagStCtrl, worker_Rotator_packTagStCtrl, worker_nozzles_venting, worker_printf,
	              worker_rotatorCamera
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###############################################*)
xOut_FlexStart			:= FALSE;
xOut_FlexFastStart		:= FALSE;

xOut_Work				:= FALSE;
machine.state.active	:= FALSE;

(* ###############################################*)
(* ############################################### *)
(* ############################################################################################################## *)
(* ###############################################*)
machine.state.manualMode	:= FALSE;
(* ###############################################*)
CLR_INIT ();

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###############################################*)
distep_Work_MAN_INIT		:= E_ManInitStep.IDLE;
(* ###############################################*)

(* ############################################################################################################## *)
(* ###############################################*)
(* ###############################################*)
xMBRun_Cleaning			:= FALSE;
xMBStop_Cleaning		:= FALSE;
xMB_Cleaning			:= FALSE;
xZnCleaning				:= FALSE;
machine.inputValve.fastStop ();
xMBRun_Vent				:= FALSE;
xMBStop_Vent				:= FALSE;
xMB_Vent_Start			:= FALSE;
xMB_Vent_Stop			:= FALSE;
xZnVenting				:= FALSE;

(* ############################################################################################################## *)
(* ############################################################################################################## *)

