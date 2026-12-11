__METADATA__
{
  "v3Meta": {
    "objectGuid": "b6343cbe-e860-4a49-96eb-dbfd34bedbeb",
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
PROGRAM worker_pump
VAR
	xTank_LowlevelSens: BOOL;
	xTank_MinlevelSens: BOOL;
	xTank_MaxlevelSens: BOOL;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
xIn_InputValveOpen			:= TRUE;
xIn_InputValveClose			:= TRUE;
//xIn_ExtPumpValveOpen		:= TRUE;
xIn_ExtPumpValveClose		:= TRUE;

(* ############################################################################################################## *)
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

xOut_PumpInput:= machine.inputValve.state.out;

(* ############################################################################################################## *)


(* ############################################################################################################## *)
machine.pumpDryControl.param.pumpSafety:= FALSE;
machine.pumpDryControl.param.pumpError:= xMBPar_Suchobieg_Err;
machine.pumpDryControl.param.tDrySensorCleanON	:= WORD_TO_REAL (wMB_CzasKontrSuchobieguOFF) / 10;
machine.pumpDryControl.param.tDrySensorCleanOFF	:= WORD_TO_REAL (wMB_CzasKontrSuchobieguON) / 10;
machine.pumpDryControl.param.tDrySensorWorkON	:= WORD_TO_REAL (wMB_CzasKontrSuchobieguOFF) / 10;
machine.pumpDryControl.param.tDrySensorWorkOFF	:= WORD_TO_REAL (wMB_CzasKontrSuchobieguON) / 10;

//xIn_DrySensor:= xIn_TankMinSens;
xIn_DrySensor:= TRUE;

machine.pumpDryControl.drive (
	xDrySensor:= xIn_DrySensor, 
	xWorkState:= machine.state.active, 
	xCleanState:= xZnCleaning OR xZnVenting, 
	xDosingModeON:= xMBPar_DosingON, 
	xPumpFlowNC:= FALSE,// (NOT xIn_FlowNC_1), 
	xPumpFlowWC:= FALSE,//(NOT xIn_FlowWC_1), 
	param:= machine.pumpDryControl.param, 
	state=> machine.pumpDryControl.state);

IF machine.pumpDryControl.state.errNoLiguid THEN
	xMBErr_Brak_Plynu:= TRUE;
	machine.pumpDryControl.drive.clearErr ();		
END_IF
	
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* TankBuffer *)
machine.TankBuffer.param.extPumpON		:= xMB_ExtPompa_ON;
machine.TankBuffer.param.maxTimeWork	:= wMB_MaxTimeExtPumpWork;
machine.TankBuffer.param.workMode		:= xMBPar_PumpCzPozMinMaxON;

machine.TankBuffer.param.timSensDownON	:= wMB_CzasCzPozMinON;
machine.TankBuffer.param.timSensDownOFF	:= wMB_CzasCzPozMinOFF;
machine.TankBuffer.param.timSensUpON	:= wMB_CzasCzPozMaxON;
machine.TankBuffer.param.timSensUpOFF	:= wMB_CzasCzPozMaxOFF;
machine.TankBuffer.param.timSensLowON	:= 150;
machine.TankBuffer.param.timSensLowOFF	:= 150;
machine.TankBuffer.param.timSensOvrON	:= 10;
machine.TankBuffer.param.timSensOvrOFF	:= 10;


IF (rVolumeMeasureBuffertank_L <  rSetPointMIN_STOP_VolumeMeasureBuffertank) THEN
	xTank_LowlevelSens:= FALSE;
ELSE
	xTank_LowlevelSens:= TRUE;
END_IF

IF (rVolumeMeasureBuffertank_L <  rSetPointMIN_VolumeMeasureBuffertank) THEN
	xTank_MinlevelSens:= FALSE;
ELSE
	xTank_MinlevelSens:= TRUE;
END_IF

IF (rVolumeMeasureBuffertank_L <  rSetPointMAX_VolumeMeasureBuffertank) THEN
	xTank_MaxlevelSens:= FALSE;
ELSE
	xTank_MaxlevelSens:= TRUE;
END_IF

machine.TankBuffer.drive(
	//xLowLevelSensor:= (NOT QUE_Zn_LowTankLevel_IN), 
	//xDownSensor:= (NOT xIn_TankOverflowSens), 
	//xUpSensor:= (NOT  xIn_TankOverflowSens), 
	xLowLevelSensor:= ( xTank_LowlevelSens), 
	xDownSensor:= ( xTank_MinlevelSens), 
	xUpSensor:=  ( xTank_MaxlevelSens), 
	xOvrSensor:= TRUE, 
	xValveOpenSens:= xIn_ExtPumpValveOpen, 
	xValveCloseSens:= TRUE, 
	xError:= xMBErr_AWARIA, 
	param:= machine.TankBuffer.param, 
	state=> machine.TankBuffer.state);

(*machine.TankBuffer.drive(
	xLowLevelSensor:= xIn_TankMinSens, 
	xDownSensor:= xIn_TankMaxSens, 
	xUpSensor:= (NOT xIn_TankOverflowSens), 
	xOvrSensor:= TRUE, 
	xValveOpenSens:= xIn_ExtPumpValveOpen, 
	xValveCloseSens:= TRUE, 
	xError:= xMBErr_AWARIA OR xMBErr_AWARIA_Z1x, 
	param:= machine.TankBuffer.param, 
	state=> machine.TankBuffer.state);*)

	
xOut_ExtPump_Valve:= machine.TankBuffer.state.outValvePump;
//xOut_ExternalPump:= machine.TankBuffer.state.outPump;	
	
IF machine.TankBuffer.state.errMaxTimePump THEN
	//xMBErr_ExternalPump:= TRUE;
	machine.TankBuffer.drive.clearError ();	
END_IF



(* ############################################################################################################## *)
(* ############################################################################################################## *)

wMB_vacumPumpRotator_THR_12 := REAL_TO_WORD(rotatorMachine.rotator12VacumPump.state.THR);
wMB_vacumPumpRotator_THR_34 := REAL_TO_WORD(rotatorMachine.rotator34VacumPump.state.THR);

	
