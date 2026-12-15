__METADATA__
{
  "v3Meta": {
    "objectGuid": "280d0911-bdac-48c0-bfc4-641f9fa7850b",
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
PROGRAM Rotator_ClrAlarmAuto
(*
	Purpose     : Clears rotator alarm flags and Modbus error words on reset key, PackML clearing or resetting.
	Called from : ALARMS_Rotator, AlarmsFiller_400004, DRV_RESET, FB_ACTUATOR, MAN_AX_NOZZLES, MAN_AX_PUSH_POS,
	              MAN_INIT, MAN_TANK_CLEAN, MAN_WORK_MFILL, MB_SendAlarm, MOTIONS_DRIVES, MOTIONS_INIT, MOTIONS_PWR,
	              MOTIONS_ROTATORS, POU_Main, POU_Tank_Main, WORK_CTRL_ESTOP, WORK_CTRL_LEVEL, WORK_TANK_AUTO,
	              WORK_TANK_DRIVES, WORK_TST_DOSING, work_ethIP_mc_in, work_ethIP_mc_out,
	              worker_Filler_PML_station_ctrl, worker_Filler_PackML_U2, worker_MES_Sim, worker_PackOS,
	              worker_Rotator_PML_station_ctrl, worker_Rotator_PackML_U2, worker_alrArray, worker_autoVenting,
	              worker_cip_param, worker_container, worker_festo_in, worker_festo_out, worker_filler,
	              worker_flowmeter, worker_machine, worker_modbusMaster, worker_nozzle_for_clean,
	              worker_nozzles_venting, worker_positioner_valves, worker_production, worker_rotatorStation1,
	              worker_rotatorStation2, worker_safety_hmi, worker_tank_oilFlush
*)
VAR
	a_Z2: INT;
	a_MFill: INT;
	R_TRIG_ErrRst: R_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
R_TRIG_ErrRst(CLK:= xIn_KeyReset, Q=> );

(* ###################################################################################################################### *)
IF R_TRIG_ErrRst.Q OR rotatorMachine.rotator_packML_u2.state.workState.clearing OR rotatorMachine.rotator_packML_u2.state.workState.resetting THEN
	wMBErrRot0:= wMBErrRot1 AND ( 2#0000_0000_0000_0001);
	wMBErrRot1:= wMBErrRot1 AND ( 2#0000_0000_0000_0000);
	ACT_CLR_ERR_ROT ();
END_IF;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
