__METADATA__
{
  "v3Meta": {
    "objectGuid": "263796ec-5dfc-4361-b93c-ee6681b1b4bb",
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
PROGRAM worker_drives
VAR
	rPerformancePlatine:  REAL;
	F_TRIG_PlatineSep: F_TRIG;
	
	performancePlatineOutSep: PERFORMANCE_STATE;
	
	wPlatinePerformance: WORD;
	
	

END_VAR

__IMPLEMENTATION__
(* ############################################################################################################## *)
IF machine.param.fl2_production THEN
	xOut_CentringDevice:= ETH_FL2ToFL1_Center;
	xOut_Tray:= ETH_FL2ToFL1_Tray;
ELSE
	xOut_CentringDevice:= machine.center.state.out;
	xOut_Tray:= machine.tray.state.out;
END_IF


(* ############################################################################################################## *)
//worker_feeder ();
worker_mcMode ();

worker_pump ();


worker_flow_mfill ();
worker_RotatorPump ();


(* ############################################################################################################## *)
(* ############################################################################################################## *)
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
		inEndSensor:= xIn_TrayInSens,	
		outEndSensor:= TRUE, 
		param:= machine.tray.param, 
		state=> );
		
//xOut_Tray:= machine.tray.state.out;

(* ############################################################################################################## *)
(* Center *)
machine.center.param.initActive		:= FALSE;
machine.center.param.timStart		:= WORD_TO_REAL (wMB_OpoznienieStartuCentr) /100;
machine.center.param.timStop		:= 0.0;
machine.center.param.speed			:= 0.0;
machine.center.param.maxTimeIn		:= 3.0;
machine.center.param.maxTimeOut		:= 3.0;
machine.center.param.ctrl			:= xMBPar_KontrCentrClose;//TRUE;
machine.center.sens.disable			:= FALSE;
machine.center.sens.in				:= FALSE;

machine.center(
		sens:= machine.center.sens, 
		active:= machine.state.active OR  machine.state.startDosing, 
		inEndSensor:= xIn_CentrOpenSensor,	
		outEndSensor:= xIn_CentrCloseSensor, 
		param:= machine.center.param, 
		state=> );

//xOut_CentringDevice:= machine.center.state.out;

IF machine.center.state.inErr THEN
	xMBErr_CenterDeviceOpenSensor:= TRUE;
	//machine.center.init ();
	
END_IF
IF machine.center.state.outErr THEN
	xMBErr_CenterDeviceCloseSensor:= TRUE;
	//machine.center.init ();
	
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
