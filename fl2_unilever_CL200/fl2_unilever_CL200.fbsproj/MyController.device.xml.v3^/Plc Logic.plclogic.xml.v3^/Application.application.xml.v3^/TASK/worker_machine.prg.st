__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a797ddd-ed24-4dc8-9c52-41d98f48fd59",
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
PROGRAM worker_machine
(*
	Purpose     : Updates filler machine state from safety, PackML and alarm signals and calls safety, unlock and stacklight logic.
	Called from : POU_Main
*)
VAR
	xAirOK: BOOL;
	a1: BOOL;
	a2: BOOL;
	x1: BOOL;
	z2: BOOL;
	x3: REAL;
	x4: BOOL;
	x5: BOOL;
	xTstWdg: BOOL;
	x6: BOOL;
	iPaxDistance: INT;
	iPaxDistance1: INT;
	
	R_TRIG_AutoAlrRst: R_TRIG;
	R_TRIG_RstAutoInit: R_TRIG;
	xRstPressTrig: BOOL;
	TON_RstAutoInit: TON;
	
	R_TRIG_RstSafetyValve : R_TRIG;
	distep_SafetyON: DINT := 0;
	TON_ClrAlrAfterPwrOn: TON;
	
	xTrigFormatChangeAfterComplete	: BOOL;
	TON_FormatChgAfterComplete		: TON;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
worker_line_config ();
config ();

(* ############################################################################################################## *)
machine.safetyStatus:= ETH_PDPToFl2_safetyStatus;
machine.safetyStatus.estopStatus:= ETH_PDPToFl2_safetyStatus.estopStatus;

machine.io.in.Estop_OK:= machine.safetyStatus.estopComplete OR machine.config.safetySim;
machine.io.in.Guard_OK:= (machine.safetyStatus.fillerRDY ) OR machine.config.safetySim;

worker_safety ();
worker_safety_hmi ();
worker_unlock ();

(* ############################################################################################################## *)
machine.state.ventilationRun:= TRUE;



(* ############################################################################################################## *)
(* ############################################################################################################## *)

(* ############################################################################################################## *)
machine.state.emergencyDelayed		:= xMB_PWR OR machine.config.safetySim;
machine.state.globalAlarm			:= xMBErr_FAULT OR xTank_MBErr_FAULT;
machine.state.alarmStopNextMachine	:= xMBErr_BadPosPaxFeeder OR xMBErr_AxisPaxFeeder OR xMMErr_OverloadPaxFeeder OR xMBErr_OutSensPaxFeeder;
machine.state.ready					:= machine.state.initializationStatus;

machine.param.paxCountInCycle		:= xMB_CageConveyorPaxCount;

(* ############################################################################################################## *)
machine.conveyorSpeed		:= 130.0;	// input conveyor speed [m/min], fixed (no HMI register)
machine.conveyorSpeed_m_s	:= machine.conveyorSpeed / 60.0;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF (NOT machine.state.active) AND machine.MCpackMLState.complete AND (NOT machine.state.stoping) AND (NOT machine.state.initializationRunning) THEN
	xTrigFormatChangeAfterComplete:= TRUE;
END_IF

TON_FormatChgAfterComplete(IN:= xTrigFormatChangeAfterComplete, PT:= T#2S, Q=> , ET=> );
IF TON_FormatChgAfterComplete.Q AND xTrigFormatChangeAfterComplete THEN
	xTrigFormatChangeAfterComplete:= FALSE;
	IF machine.param.fl2_production THEN
		machine.state.nozzleMoveToOutside:= TRUE;
	END_IF
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
/// Auto alarm reset 
IF machine.state.emergencyDelayed AND machine.state.globalAlarm THEN
	R_TRIG_AutoAlrRst(CLK:= machine.io.in.KeyReset, Q=> );
	IF R_TRIG_AutoAlrRst.Q THEN
		AlarmAutoClear ();	
	END_IF
END_IF

(* ############################################################################################################## *)
/// Auto init 
IF machine.state.emergencyDelayed AND (NOT machine.state.initializationStatus) AND (NOT machine.cmd.init) THEN
	R_TRIG_RstAutoInit(CLK:= machine.io.in.KeyReset, Q=> );
	IF R_TRIG_RstAutoInit.Q THEN
		xRstPressTrig:= TRUE;
	END_IF
	IF (NOT machine.io.in.KeyReset) THEN
		xRstPressTrig:= FALSE;	
	END_IF
	TON_RstAutoInit(IN:= machine.io.in.KeyReset, PT:= T#2S, Q=> , ET=> );
	IF TON_RstAutoInit.Q AND xRstPressTrig THEN
		machine.cmd.init:= TRUE; 	
	END_IF
END_IF

(* ############################################################################################################## *)
IF (NOT machine.state.emergencyDelayed) THEN
	machine.state.transparentMode:=	FALSE;
	machine.state.paxChangingMode:= FALSE;	
END_IF


(* ############################################################################################################## *)
machine.utilSafety(
	xExMode:= FALSE,
	xUnlockStopMode:= TRUE,
	xLockHighSignal:= FALSE, 
	xReset:= machine.io.in.KeyReset OR ETH_Cap1ToFl.keyReset, 
	xEstopOK:= machine.io.in.Estop_OK, 
	xGuardOK:= machine.io.in.Guard_OK, 
	xSafetyExOK:= TRUE, 
	xExternalEstop1:= ETH_Cap1ToFl.estopStatus,
	xExternalEstop2:= TRUE, 
	xExternalEstop3:= TRUE, 
	xExternalEstop4:= TRUE, 
	xUnlock:= machine.io.in.UnlockDoor, 
	xActive:= machine.state.active,
	xPressureOK:= machine.airPressure.xAirPressureOK,
	xOutReset=> machine.io.out.SafetyReset, 
	xOutResetEx=> machine.io.out.SafetyExReset, 
	xOutLedRst=> machine.io.out.SafetyLED, 
	xOutSafetyDown=> machine.io.out.ExtEstop, 
	xOutUnlock=> machine.io.out.Latch,
	xOutStopPulse=> xGlobalSTOP,
	xOutStoping=> , 
	xOutRstValve=> machine.io.out.ResetSafetyValve);	
	

IF machine.io.in.Estop_OK AND machine.io.in.Guard_OK AND (NOT machine.airPressure.xAirPressureOK) THEN
	R_TRIG_RstSafetyValve(CLK:= machine.io.in.KeyReset , Q=> );
	IF R_TRIG_RstSafetyValve.Q THEN
		machine.utilSafety.resetValve ();	
	END_IF
END_IF	
	

IF machine.io.in.KeyReset AND (NOT machine.io.in.Estop_OK) THEN
	xMB_InitDrives:= FALSE;
	IF machine.io.in.EstopSwitch1 THEN		xMB_EstopSwitch1:= TRUE;	ELSE	xMB_EstopSwitch1:= FALSE;	END_IF
	IF machine.io.in.EstopSwitch2 THEN		xMB_EstopSwitch2:= TRUE;	ELSE	xMB_EstopSwitch2:= FALSE;	END_IF
	IF machine.io.in.EstopSwitch3 THEN		xMB_EstopSwitch3:= TRUE; 	ELSE	xMB_EstopSwitch3:= FALSE;	END_IF
	IF machine.io.in.EstopSwitch4 THEN		xMB_EstopSwitch4:= TRUE;	ELSE	xMB_EstopSwitch4:= FALSE;	END_IF
END_IF
IF machine.io.in.Estop_OK THEN
	xMB_ESTOP_NotReleased:= FALSE;
	xMB_EstopSwitch1:= FALSE;
	xMB_EstopSwitch2:= FALSE;
	xMB_EstopSwitch3:= FALSE;
	xMB_EstopSwitch4:= FALSE;
END_IF	

IF machine.io.in.KeyReset AND machine.io.in.Estop_OK AND (NOT machine.io.in.Guard_OK) THEN
	xMB_InitDrives:= FALSE;
	IF machine.io.in.FrontDoor1 	THEN 	xMB_FrontDoor1:= TRUE; 		ELSE 	xMB_FrontDoor1:= FALSE; 	END_IF
	IF machine.io.in.FrontDoor2 	THEN 	xMB_FrontDoor2:= TRUE;		ELSE 	xMB_FrontDoor2:= FALSE; 	END_IF
	IF machine.io.in.FrontDoor3	THEN 	xMB_FrontDoor3:= TRUE;		ELSE 	xMB_FrontDoor3:= FALSE; 	END_IF
	IF machine.io.in.RearDoor1 	THEN 	xMB_RearDoor1:= TRUE;		ELSE 	xMB_RearDoor1:= FALSE; 		END_IF
	IF machine.io.in.RearDoor2 	THEN 	xMB_RearDoor2:= TRUE;		ELSE 	xMB_RearDoor2:= FALSE; 		END_IF
	IF machine.io.in.RearDoor3 	THEN 	xMB_RearDoor3:= TRUE;		ELSE 	xMB_RearDoor3:= FALSE; 		END_IF
END_IF

IF machine.io.in.Guard_OK THEN
	xMB_GUARD_Opened:= FALSE;
	xMB_FrontDoor1:= FALSE;
	xMB_FrontDoor2:= FALSE;
	xMB_FrontDoor3:= FALSE;
	xMB_RearDoor1:= FALSE;
	xMB_RearDoor2:= FALSE;
	xMB_RearDoor3:= FALSE;	
END_IF



(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.io.in.MainValveAirPressureSensor:= ETH_FL1ToFL2_xIn_MainValveAirPressureSensor;

machine.airPressure(
	digitalMode:= TRUE,
	xAirSensor:= machine.io.in.MainValveAirPressureSensor OR (NOT machine.config.airCheckEn) OR (NOT machine.safetyStatus.fillerRDY) OR (NOT machine.state.mainAirValve_fl),
	wAirPressureAn:= machine.io.in.Pressure, 
	wPressureMin:= wMB_AirPressureMin, 
	wPressuerMax:= wMB_AirPressureMax,
	xMainValve:= machine.safetyStatus.fillerRDY AND machine.state.mainAirValve_fl,
	xRun:=  TRUE, 
	wAirPressure=> wMB_AirPressure,
	xAirPressureOK=> xAirOK, 
	xAirError=> );
	
IF (machine.state.active OR machine.state.initializationRunning) AND machine.airPressure.xAirError AND (NOT machine.state.globalAlarm) THEN
	IF machine.safetyStatus.fillerRDY AND machine.state.mainAirValve_fl THEN
		xMBErr_AirPressure:= TRUE;	
	END_IF
	machine.airPressure.clrError ();
END_IF	


(* ######################################################################################################################### *)
(* ######################################################################################################################### *)
CASE distep_SafetyON OF
	
(* ############################ *)
0:
IF machine.safetyStatus.estopComplete AND machine.safetyStatus.doorsComplete THEN
	distep_SafetyON:= 10;	
END_IF

10:
TON_ClrAlrAfterPwrOn(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_ClrAlrAfterPwrOn.Q) THEN
	distep_SafetyON:= 20;	
END_IF

20:
AlarmAutoClear ();

TON_ClrAlrAfterPwrOn(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_ClrAlrAfterPwrOn.Q THEN
	distep_SafetyON:= 30;
ELSIF (NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.doorsComplete) THEN
	distep_SafetyON:= 30;
END_IF

30:
IF (NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.doorsComplete) THEN
	distep_SafetyON:= 30;
END_IF

END_CASE
(* ######################################################################################################################### *)
(* ######################################################################################################################### *)





(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
	machine.lamp.green(
		blink:= machine.state.active AND (NOT machine.state.globalAlarm) AND (xMB_FirstCycle OR xMB_FirstPush OR  
					((NOT machine.tankVolume.state.tankLowLevel) AND xMBPar_DosingON)),
		const:= machine.state.active  AND (NOT machine.state.globalAlarm) AND (NOT xMB_FirstCycle) AND (NOT xMB_FirstPush) AND
					(machine.tankVolume.state.tankLowLevel OR (NOT xMBPar_DosingON)),
		timOn:= 0.3, 
		timOff:= 0.6, 
		out=> machine.io.out.LampGreen);
	
	machine.lamp.blue(
		blink:= FALSE, 
		const:= FALSE, 
		timOn:= 0.3, 
		timOff:= 0.6, 
		out=> machine.io.out.LampBlue);
	
		
		
	machine.lamp.red(
		blink:= machine.state.globalAlarm, 
		const:= FALSE, 
		timOn:= 0.3, 
		timOff:= 0.6, 
		out=> machine.io.out.LampRed);
		
	machine.lamp.white(
		blink:= FALSE,
		const:= (NOT machine.state.active) AND (NOT machine.state.globalAlarm),
		timOn:= 0.3, 
		timOff:= 0.6, 
		out=> machine.io.out.LampWhite);

// FIL-30a: MC not running -> filler Suspended, as in FL1
machine.state.suspendCondition:= ((NOT ETH_PackMLToFl_MCpackMLState.execute) AND (NOT ETH_PackMLToFl_MCpackMLState.completing) AND (NOT ETH_PackMLToFl_MCpackMLState.stopping));
(* ############################################################################################################## *)
(* ############################################################################################################## *)


