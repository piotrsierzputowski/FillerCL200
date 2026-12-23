__METADATA__
{
  "v3Meta": {
    "objectGuid": "b741f9bb-fd7e-495c-b992-39e0ff10563c",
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
	Purpose     : FIL-03: tray and centring device actuators with sensor monitoring and their outputs;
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
		inEndSensor:= machine.io.in.TrayInSens OR (NOT machine.config.trayCheckEn),	
		outEndSensor:= TRUE, 
		param:= machine.tray.param, 
		state=> );
		
// FL2 has no physical tray: machine.tray.state.out goes to FL1 as ETH_FL2ToFL1_Tray (worker_mc_filler), FIL-59

(* ############################################################################################################## *)
(* Center *)
machine.center.param.initActive		:= FALSE;
machine.center.param.timStart		:= WORD_TO_REAL (wMB_CentringStartDelay) /100;
machine.center.param.timStop		:= 0.0;
machine.center.param.speed			:= 0.0;
machine.center.param.maxTimeIn		:= 3.0;
machine.center.param.maxTimeOut		:= 3.0;
machine.center.param.ctrl			:= TRUE;
machine.center.sens.disable			:= FALSE;
machine.center.sens.in				:= FALSE;

// FIL-30a (FL1 = FL2): open sensor always checked, close sensor only with xMBPar_CheckCentrClose;
// both skipped when FL2 does not produce (then FL1 drives the outputs and checks the sensors)
machine.center(
		sens:= machine.center.sens, 
		active:= machine.state.active OR  machine.state.startDosing, 
		inEndSensor:= machine.io.in.CentrOpenSensor OR (NOT machine.param.fl2_production),	
		outEndSensor:= machine.io.in.CentrCloseSensor OR (NOT xMBPar_CheckCentrClose) OR (NOT machine.param.fl2_production), 
		param:= machine.center.param, 
		state=> );

// FL2 has no physical centring device: machine.center.state.out goes to FL1 as ETH_FL2ToFL1_Center (worker_mc_filler), FIL-59

IF machine.center.state.inErr THEN
	xMBErr_CenterDeviceOpenSensor:= TRUE;
END_IF
IF machine.center.state.outErr THEN
	xMBErr_CenterDeviceCloseSensor:= TRUE;
END_IF

(* ############################################################################################################## *)
