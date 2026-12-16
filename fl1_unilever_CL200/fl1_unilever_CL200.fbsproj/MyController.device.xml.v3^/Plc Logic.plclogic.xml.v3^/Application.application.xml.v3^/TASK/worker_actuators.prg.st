__METADATA__
{
  "v3Meta": {
    "objectGuid": "875037a4-d440-4549-a195-2d6763b04e64",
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
PROGRAM worker_actuators
(*
	Purpose     : FIL-03: tray, centring device and input valve actuators with sensor monitoring and their outputs;
	              runs in task Faster right after worker_filler, so commands and end-position checks are not delayed by MAST (15 ms).
	Called from : POU_Faster
*)
VAR
END_VAR

__IMPLEMENTATION__
(* ############################################################################################################## *)
(* Tray *)
machine.tray.param.initActive	:= FALSE;
machine.tray.param.timStart		:= 0.0;
machine.tray.param.timStop		:= 0.0;
machine.tray.param.speed		:= 0.0;
machine.tray.param.maxTimeIn	:= 3.0;
machine.tray.param.maxTimeOut	:= 3.0;
machine.tray.param.ctrl			:= TRUE;
machine.tray.sens.disable		:= FALSE;
machine.tray.sens.in			:= FALSE;

machine.tray(
		sens:= machine.tray.sens, 
		active:= machine.state.active OR  machine.state.startDosing,
		inEndSensor:= machine.io.in.TrayInSens,	
		outEndSensor:= TRUE, 
		param:= machine.tray.param, 
		state=> );
		

(* ############################################################################################################## *)
(* Center *)
machine.center.param.initActive		:= FALSE;
machine.center.param.timStart		:= WORD_TO_REAL (wMB_CentringStartDelay) /100;
machine.center.param.timStop		:= 0.0;
machine.center.param.speed			:= 0.0;
machine.center.param.maxTimeIn		:= 3.0;
machine.center.param.maxTimeOut		:= 3.0;
machine.center.param.ctrl			:= xMBPar_CheckCentrClose;
machine.center.sens.disable			:= FALSE;
machine.center.sens.in				:= FALSE;

machine.center(
		sens:= machine.center.sens, 
		active:= machine.state.active OR  machine.state.startDosing, 
		inEndSensor:= machine.io.in.CentrOpenSensor,	
		outEndSensor:= machine.io.in.CentrCloseSensor, 
		param:= machine.center.param, 
		state=> );

IF machine.center.state.inErr THEN
	xMBErr_CenterDeviceOpenSensor:= TRUE;
	
END_IF
IF machine.center.state.outErr THEN
	xMBErr_CenterDeviceCloseSensor:= TRUE;
	
END_IF

(* ############################################################################################################## *)
(* Input valve *)
machine.inputValve.param.initActive		:= FALSE;
machine.inputValve.param.timStart		:= 0.0;
machine.inputValve.param.timStop		:= 0.0;
machine.inputValve.param.speed			:= 0.0;
machine.inputValve.param.ctrl			:= TRUE;
machine.inputValve.sens.disable			:= FALSE;
machine.inputValve.sens.in				:= FALSE;
		
machine.inputValve(
	sens:= machine.inputValve.sens, 
	active:= machine.state.active OR xMB_FillerTestCycleRunning OR machine.state.manualMode, 
	inEndSensor:= TRUE, 
	outEndSensor:= TRUE, 
	param:= machine.inputValve.param, 
	state=> );		

machine.io.out.PumpInput:= machine.inputValve.state.out;

(* ############################################################################################################## *)
(* Outputs: from FL2 when FL2 produces, otherwise from the actuators above *)
IF machine.param.fl2_production THEN
	machine.io.out.CentringDevice:= ETH_FL2ToFL1_Center;
	machine.io.out.Tray:= ETH_FL2ToFL1_Tray;
ELSE
	machine.io.out.CentringDevice:= machine.center.state.out;
	machine.io.out.Tray:= machine.tray.state.out;
END_IF
(* ############################################################################################################## *)
