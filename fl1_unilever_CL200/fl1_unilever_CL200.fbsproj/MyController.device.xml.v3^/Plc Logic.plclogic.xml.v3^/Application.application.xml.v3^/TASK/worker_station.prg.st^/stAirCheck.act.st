__METADATA__
{
  "v3Meta": {
    "objectGuid": "52d8f06c-b5c0-4bfe-84e1-d358073a7083",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Main, tank and nozzle break air valves and pressures of both fillers
machine.mainAirValveCheck(
	safetyStatus:= machine.state.mainAirValve_fl,
	valveV1:=machine.state.mainAirValve_fl,
	valveV2:= machine.state.mainAirValve_fl,
	sensorS1:= machine.io.in.MainValveConfirm1,
	sensorS2:= machine.io.in.MainValveConfirm2,
	mainValveOK=> ,
	mainValveErr=> );

IF machine.mainAirValveCheck.mainValveErr AND (NOT machine.state.globalAlarm) THEN
	IF machine.config.airCheckEn AND machine.safetyStatus.fillerRDY AND machine.state.mainAirValve_fl THEN
		xMBErr_MainAirValveFault:= TRUE;
	END_IF
	machine.mainAirValveCheck.clrErr ();
END_IF

machine.tankFL1_airPressure(
	digitalMode:= TRUE,
	xAirSensor:= machine.io.in.TankFL1AirPressure OR (NOT machine.config.airCheckEn),
	wAirPressureAn:= machine.io.in.Pressure,
	wPressureMin:= wMB_AirPressureMin,
	wPressuerMax:= wMB_AirPressureMax,
	xMainValve:= machine.safetyStatus.fillerRDY AND machine.state.mainAirValve_fl,
	xRun:=  TRUE,
	wAirPressure=> ,
	xAirPressureOK=> ,
	xAirError=> );

IF (machine.state.active OR machine.state.initializationRunning) AND machine.tankFL1_airPressure.xAirError AND (NOT machine.state.globalAlarm) THEN
	IF  machine.io.in.Estop_OK AND machine.io.in.Guard_OK THEN
		xMBErr_TankFL1_AirPressure:= TRUE;
	END_IF
	machine.tankFL1_airPressure.clrError ();
END_IF

machine.tankFL1AirValveCheck(
	safetyStatus:= machine.state.mainAirValve_tank1,
	valveV1:= machine.state.mainAirValve_tank1,
	valveV2:= machine.state.mainAirValve_tank1,
	sensorS1:= machine.io.in.Tank1ValveConfirm1,
	sensorS2:= machine.io.in.Tank1ValveConfirm2,
	mainValveOK=> ,
	mainValveErr=> );

IF machine.tankFL1AirValveCheck.mainValveErr AND (NOT machine.state.globalAlarm) THEN
	IF machine.config.airCheckEn THEN
		xMBErr_TankFL1AirValveFault:= TRUE;
	END_IF
	machine.tankFL1AirValveCheck.clrErr ();
END_IF

machine.tankFL2_airPressure(
	digitalMode:= TRUE,
	xAirSensor:= machine.io.in.TankFL2AirPressure OR (NOT machine.config.airCheckEn),
	wAirPressureAn:= machine.io.in.Pressure,
	wPressureMin:= wMB_AirPressureMin,
	wPressuerMax:= wMB_AirPressureMax,
	xMainValve:= machine.safetyStatus.fillerRDY AND machine.state.mainAirValve_fl,
	xRun:=  TRUE,
	wAirPressure=> ,
	xAirPressureOK=> ,
	xAirError=> );

IF (machine.state.active OR machine.state.initializationRunning) AND machine.tankFL2_airPressure.xAirError AND (NOT machine.state.globalAlarm) THEN
	IF  machine.io.in.Estop_OK AND machine.io.in.Guard_OK THEN
		xMBErr_TankFL2_AirPressure:= TRUE;
	END_IF
	machine.tankFL2_airPressure.clrError ();
END_IF

machine.tankFL2AirValveCheck(
	safetyStatus:= machine.state.mainAirValve_tank2,
	valveV1:=  machine.state.mainAirValve_tank2,
	valveV2:= machine.state.mainAirValve_tank2,
	sensorS1:= machine.io.in.Tank2ValveConfirm1,
	sensorS2:= machine.io.in.Tank2ValveConfirm2,
	mainValveOK=> ,
	mainValveErr=> );

IF machine.tankFL2AirValveCheck.mainValveErr AND (NOT machine.state.globalAlarm) THEN
	IF machine.config.airCheckEn THEN
		xMBErr_TankFL2AirValveFault:= TRUE;
	END_IF
	machine.tankFL2AirValveCheck.clrErr ();
END_IF

machine.nozzleBreakFL1_airPressure(
	digitalMode:= TRUE,
	xAirSensor:= machine.io.in.NozzleBreakFL1AirPressure OR (NOT machine.config.airCheckEn),
	wAirPressureAn:= machine.io.in.Pressure,
	wPressureMin:= wMB_AirPressureMin,
	wPressuerMax:= wMB_AirPressureMax,
	xMainValve:= machine.io.in.Estop_OK AND machine.io.in.Guard_OK,
	xRun:=  TRUE,
	wAirPressure=> ,
	xAirPressureOK=> ,
	xAirError=> );

IF (machine.state.active OR machine.state.initializationRunning) AND machine.nozzleBreakFL1_airPressure.xAirError AND (NOT machine.state.globalAlarm) THEN
	IF  machine.io.in.Estop_OK AND machine.io.in.Guard_OK THEN
		xMBErr_BreakValveAirPressureFL1:= TRUE;
	END_IF
	machine.nozzleBreakFL1_airPressure.clrError ();
END_IF

machine.nozzleBreakFL2_airPressure(
	digitalMode:= TRUE,
	xAirSensor:= machine.io.in.NozzleBreakFL2AirPressure OR (NOT machine.config.airCheckEn),
	wAirPressureAn:= machine.io.in.Pressure,
	wPressureMin:= wMB_AirPressureMin,
	wPressuerMax:= wMB_AirPressureMax,
	xMainValve:= machine.io.in.Estop_OK AND machine.io.in.Guard_OK,
	xRun:=  TRUE,
	wAirPressure=> ,
	xAirPressureOK=> ,
	xAirError=> );

IF (machine.state.active OR machine.state.initializationRunning) AND machine.nozzleBreakFL2_airPressure.xAirError AND (NOT machine.state.globalAlarm) THEN
	IF  machine.io.in.Estop_OK AND machine.io.in.Guard_OK THEN
		xMBErr_BreakValveAirPressureFL2:= TRUE;
	END_IF
	machine.nozzleBreakFL2_airPressure.clrError ();
END_IF
