__METADATA__
{
  "v3Meta": {
    "objectGuid": "fd1b49c6-7054-40b6-84f3-b33040b782ea",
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
PROGRAM VALVE_OFF
(*
	Purpose     : Switches off buffer tank air pressure feeds and closes all tank inlet, drain, cleaning, spray ball and manifold valves.
	Called from : AlarmsFiller_400004, AlarmsFiller_400009, DRV_RESET, DRV_STOP_ALL, FB_ACTUATOR, FB_Init_Sercos_PLC,
	              FB_NOZZLE_POS_CLEAN, FB_POS_VALVE, MAN_AX_NOZZLES, MAN_AX_PUSH_POS, MAN_INIT, MAN_TANK_CLEAN,
	              MAN_TEST_FILLER, MAN_WORK_MFILL, MB_REFRESH_Tank, MB_SendAlarm, MB_StateTank, MOTIONS_DRIVES,
	              MOTIONS_INIT, MOTIONS_MAIN_MFILL, MOTIONS_PWR, MOTIONS_ROTATOR1, MOTIONS_ROTATOR2, MOTIONS_ROTATOR3,
	              MOTIONS_ROTATOR4, MOTIONS_ROTATORS, POU_Main, POU_Tank_Main, SR_Main, WORK_ALL, WORK_ALL_TANK,
	              WORK_AUTO_FILLER_TEST, WORK_CTRL_ESTOP, WORK_CTRL_LEVEL, WORK_TANK_AUTO, WORK_TANK_DRIVES,
	              WORK_TST_DOSING, work_ethIP_mc_in, work_ethIP_mc_out, worker_Filler_PML_station_ctrl,
	              worker_Filler_PackML_U2, worker_Filler_packTagStCtrl, worker_MES_Sim, worker_PackOS,
	              worker_Rotator_PML_station_ctrl, worker_Rotator_PackML_U2, worker_Rotator_packTagStCtrl,
	              worker_alrArray, worker_autoVenting, worker_container, worker_festo_in, worker_festo_out,
	              worker_filler, worker_flowmeter, worker_machine, worker_mc_filler, worker_modbusMaster,
	              worker_nozzle_for_clean, worker_nozzles_venting, worker_positioner_valves, worker_printf,
	              worker_production, worker_pse_motors, worker_pse_rotator, worker_rotatorCamera,
	              worker_rotatorStation1, worker_rotatorStation2, worker_safety_hmi, worker_tank_emptying,
	              worker_tank_oilFlush
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* DM72F0 *)
(* ###################################################################################################################### *)
(* DM72F1 *)
xOut_AirpressureFeedingBuffertank:= FALSE;
machine.tankPressure.drive.manualPressureFeedOff();
(* ###################################################################################################################### *)
(* DO12TE *)
machine.tankVolume.drive.closeInputValve ();
machine.vF_TankDrainValve.fastStop ();
machine.vK_cleaningValve.fastStop ();
machine.vH_sprayBollsValve.fastStop ();
xOut_AirpressureFeedingWaterpump:= FALSE;

machine.vN_ManifoldValve.fastStop();
machine.vA_MainInletValve.fastStop();
machine.vD_inletDrainValve.fastStop();
machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
(* ###################################################################################################################### *)
(* TM5C12D8_1 *)

(* ###################################################################################################################### *)
(* TM5C12D8_2 *)

(* ###################################################################################################################### *)
(* TM5C12D8_3 *)


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
	
