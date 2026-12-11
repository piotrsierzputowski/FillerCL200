__METADATA__
{
  "v3Meta": {
    "objectGuid": "a31f107e-693b-4898-a97a-bb94fa606618",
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
PROGRAM worker_tank_pressure
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.tankPressure.param.rMaxPressure:= 5;


IF (NOT xMB_AutoCleaning) AND (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_PressureTankAutoClean) AND (NOT xMB_NozzlesAutoClean) AND 
	(NOT xMB_BlowingAutoClean) AND NOT (xMB_OilFlush)  AND NOT(machine.tankEmpting.state.running) AND NOT(machine.connectionCleaning.state.running) AND NOT(machine.tankCleaning.state.running) AND
	NOT(machine.nozzlesCleaning.state.running) AND NOT(machine.nozzlesBlowing.state.running) AND NOT (machine.oilFlushing.state.runing)
THEN
	machine.tankPressure.param.rSetPressure:= WORD_TO_REAL (wMB_SetPointPressureMeasureBuffertank)/100;	
ELSE
	//machine.tankPressure.param.rSetPressure:= WORD_TO_REAL (wMB_CleanSetPointPressureMeasureBuffertank)/100;
	IF xMB_BlowingAutoClean OR machine.nozzlesBlowing.state.running  THEN
		machine.tankPressure.param.rSetPressure:= WORD_TO_REAL (wMB_BlowingPointPressureMeasureBuffertank)/100;	
	END_IF
	IF xMB_EmptyingTankAutoClean OR machine.tankEmpting.state.running THEN
		machine.tankPressure.param.rSetPressure:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank)/100;
	END_IF
(*	IF xMB_InLoopTankCleaning THEN
		machine.tankPressure.param.rSetPressure:= 0.2;
	END_IF *)
	IF xMB_NozzlesAutoClean (*OR  xMB_AutoCleaning*) OR xMB_ConnectionTankAutoClean OR xMB_RefillingTank OR xMB_PressureTankAutoClean OR 
		machine.connectionCleaning.state.running OR machine.tankCleaning.state.running  OR machine.nozzlesCleaning.state.running	
	THEN
		machine.tankPressure.param.rSetPressure:= WORD_TO_REAL (wMB_CleanSetPointPressureMeasureBuffertank)/100;
	END_IF 
	IF  xMB_OilFlush OR machine.oilFlushing.state.runing THEN
		IF machine.nozzlesBlowing.state.running THEN
			machine.tankPressure.param.rSetPressure:= 0.8;
		ELSE
			machine.tankPressure.param.rSetPressure:= WORD_TO_REAL (wMB_OilFlushingSetPointPressureMeasureBuffertank)/100;
		END_IF
	END_IF
END_IF

//machine.tankPressure.param.rSetPressureClean:= WORD_TO_REAL (wMB_CleanSetPointPressureMeasureBuffertank)/100;
machine.tankPressure.param.rPressureToleranceForWork 	:= WORD_TO_REAL (wMB_PressureTolerance)/100;
machine.tankPressure.param.rPressureHysteresisLowForUp 	:= WORD_TO_REAL (wMB_PressureMeasureBuffertank_Hist_Low)/100;
machine.tankPressure.param.rPressureHysteresisHighForUp := WORD_TO_REAL (wMB_PressureMeasureBuffertank_Hist_High)/100;
machine.tankPressure.param.timAirFeedingValveOpen 		:= WORD_TO_TIME (wMB_TimeON_AirpressureFeedingBuffertank_S)*10;
machine.tankPressure.param.timAirFeedingValveClose 		:= WORD_TO_TIME (wMB_TimeOFF_AirpressureFeedingBuffertank_S)*10;
machine.tankPressure.param.rSafetyValue					:= 0.1;			

machine.tankPressure.drive(	
	//rPressureValue:= (0.0123 * rPressureMeasureBuffertank_mA)/100,
	rPressureValue:= rPressureMeasureBuffertank_Bar/100,
	enable:= machine.state.emergencyDelayed,
	param:= machine.tankPressure.param, 
	state=> machine.tankPressure.state);

xOut_AirpressureFeedingBuffertank:= machine.tankPressure.state.xPressureIncreaseValve OR (machine.state.manualMode AND xMan_AirpressureFeedingBuffertank AND machine.tankPressure.state.safety);
iAdjValvePressureControl:= machine.tankPressure.state.iAdjValvePressureRelease;
//xOut_M_AirReleaseValve				:= machine.tankPressure.state.iAdjValvePressureRelease;

(* ###################################################################################################################### *)




(*
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
//;iOffset_AdjValvePressureControlBuffertank:= 7500;//22500;//7500;
machine.pressureTankAir.param.iOffset_AdjValvePressureControl:= 7500;
//iMax_AdjValvePressureControlBuffertank:=30000;//15000;// 32000;//11000;//30000;
//iMin_AdjValvePressureControlBuffertank:= 0;// 4000;
machine.pressureTankAir.param.iMin_AdjValvePressureControl:= 30000;
machine.pressureTankAir.param.iMax_AdjValvePressureControl:= 0;

machine.pressureTankAir.param.rCleaningSetPointPressure		:= WORD_TO_REAL (wMB_CleanSetPointPressureMeasureBuffertank); 
machine.pressureTankAir.param.rEmtyingSetPointPressure		:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank);
machine.pressureTankAir.param.rBlowingSetPointPressure		:= WORD_TO_REAL (wMB_BlowingPointPressureMeasureBuffertank);
machine.pressureTankAir.param.rFillingSetPointPressure		:= WORD_TO_REAL (wMB_SetPointPressureMeasureBuffertank)

machine.pressureTankAir.param.rHist_Low						:= WORD_TO_REAL (wMB_PressureMeasureBuffertank_Hist_Low);				
machine.pressureTankAir.param.rHist_High					:= WORD_TO_REAL (wMB_PressureMeasureBuffertank_Hist_High); 					
machine.pressureTankAir.param.timeAirFeedingOn				:= WORD_TO_REAL (wMB_TimeON_AirpressureFeedingBuffertank_S);
machine.pressureTankAir.param.timeAirFeedingOff				:= WORD_TO_REAL (wMB_TimeOFF_AirpressureFeedingBuffertank_S);

machine.pressureTankAir.drive(
	enable:= machine.state.emergencyDelayed, 
	rActPressure:= rPressureMeasureBuffertank_Bar, 
	enableUpPressure:= (NOT tankEmpting.state.drain) OR xMB_NozzlesAutoClean OR xMB_EmptyingTankAutoClean;,
	enableDownPressure:= ((NOT productFeedingValve.state.out) AND (NOT tankEmpting.state.drain)) OR xMB_NozzlesAutoClean OR xMB_EmptyingTankAutoClean, 
	xAlarm:= machine.state.globalAlarm, 
	xFilling:= , 
	xCleaning:= xMB_NozzlesAutoClean, 
	xEmptying:= xMB_EmptyingTankAutoClean, 
	param:= machine.pressureTankAir.param, 
	state=> machine.pressureTankAir.state);
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)





