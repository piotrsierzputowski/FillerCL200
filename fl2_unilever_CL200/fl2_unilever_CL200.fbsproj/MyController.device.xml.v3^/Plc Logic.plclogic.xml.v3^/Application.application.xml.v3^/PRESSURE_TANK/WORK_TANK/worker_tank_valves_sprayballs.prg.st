__METADATA__
{
  "v3Meta": {
    "objectGuid": "6715eb88-814e-4e9e-ad82-84a727d58647",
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
PROGRAM worker_tank_valves_sprayballs
(*
	Purpose     : Controls sprayball valves H and I and CIP valve T with end-position monitoring and open/close error alarms.
	Called from : POU_Tank_Main
*)
VAR
	R_TRIG_CIPValveO: R_TRIG;
	R_TRIG_CIPValveC: R_TRIG;

	R_TRIG_SprayballValveH_O: R_TRIG;
	R_TRIG_SprayballValveH_C: R_TRIG;

	R_TRIG_SprayballValveI_O: R_TRIG;
	R_TRIG_SprayballValveI_C: R_TRIG;

END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vH_sprayBollsValve.param.initActive			:= FALSE;
machine.vH_sprayBollsValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vH_sprayBollsValve.param.maxTimeIn			:= 4.0;
machine.vH_sprayBollsValve.param.maxTimeOut			:= 4.0;
machine.vH_sprayBollsValve.param.timStart			:= 0.0;
machine.vH_sprayBollsValve.param.timStop			:= 0.0;

machine.vH_sprayBollsValve.param.speed				:= 0.0;
machine.vH_sprayBollsValve.sens.disable				:= FALSE;
machine.vH_sprayBollsValve.sens.in					:= FALSE;

machine.vH_sprayBollsValve(
	sens:= machine.vH_sprayBollsValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.H_SprayballValveClose,
	outEndSensor:= machine.io.in.H_SprayballValveOpen, 
	param:= machine.vH_sprayBollsValve.param, 
	state=> );
	
machine.io.out.H_SprayballValve:= machine.vH_sprayBollsValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_SprayballValveH_O(CLK:= machine.vH_sprayBollsValve.state.outErr, Q=> );	IF R_TRIG_SprayballValveH_O.Q THEN	xTank_MBErr_CollectorDrainValve_H_O:= TRUE;	END_IF
	R_TRIG_SprayballValveH_C(CLK:= machine.vH_sprayBollsValve.state.inErr, Q=> );	IF R_TRIG_SprayballValveH_C.Q THEN	xTank_MBErr_CollectorDrainValve_H_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vI_sprayBollsValve.param.initActive			:= FALSE;
machine.vI_sprayBollsValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vI_sprayBollsValve.param.maxTimeIn			:= 4.0;
machine.vI_sprayBollsValve.param.maxTimeOut			:= 4.0;
machine.vI_sprayBollsValve.param.timStart			:= 0.0;
machine.vI_sprayBollsValve.param.timStop			:= 0.0;

machine.vI_sprayBollsValve.param.speed				:= 0.0;
machine.vI_sprayBollsValve.sens.disable				:= FALSE;
machine.vI_sprayBollsValve.sens.in					:= FALSE;

machine.vI_sprayBollsValve(
	sens:= machine.vI_sprayBollsValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.I_SprayballValveClose,
	outEndSensor:= machine.io.in.I_SprayballValveOpen, 
	param:= machine.vI_sprayBollsValve.param, 
	state=> );
	
machine.io.out.I_SprayballValve:= machine.vI_sprayBollsValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_SprayballValveI_O(CLK:= machine.vI_sprayBollsValve.state.outErr, Q=> );	IF R_TRIG_SprayballValveI_O.Q THEN	xTank_MBErr_CollectorDrainValve_I_O:= TRUE;	END_IF
	R_TRIG_SprayballValveI_C(CLK:= machine.vI_sprayBollsValve.state.inErr, Q=> );	IF R_TRIG_SprayballValveI_C.Q THEN	xTank_MBErr_CollectorDrainValve_I_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vT_CIPValve.param.initActive			:= FALSE;
machine.vT_CIPValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vT_CIPValve.param.maxTimeIn				:= 4.0;
machine.vT_CIPValve.param.maxTimeOut			:= 4.0;
machine.vT_CIPValve.param.timStart				:= 0.0;
machine.vT_CIPValve.param.timStop				:= 0.0;

machine.vT_CIPValve.param.speed					:= 0.0;
machine.vT_CIPValve.sens.disable				:= FALSE;
machine.vT_CIPValve.sens.in						:= FALSE;

machine.vT_CIPValve(
	sens:= machine.vT_CIPValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.T_CIP_ValveClose OR (NOT machine.config.enableValveT),
	outEndSensor:= machine.io.in.T_CIP_ValveOpen OR (NOT machine.config.enableValveT), 
	param:= machine.vT_CIPValve.param, 
	state=> );
	
machine.io.out.T_CIP_Valve:= machine.vT_CIPValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_CIPValveO(CLK:= machine.vT_CIPValve.state.outErr, Q=> );	IF R_TRIG_CIPValveO.Q THEN	xTank_MBErr_CIPValve_T_O:= TRUE;	END_IF
	R_TRIG_CIPValveC(CLK:= machine.vT_CIPValve.state.inErr, Q=> );	IF R_TRIG_CIPValveC.Q THEN	xTank_MBErr_CIPValve_T_C:= TRUE;	END_IF
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
