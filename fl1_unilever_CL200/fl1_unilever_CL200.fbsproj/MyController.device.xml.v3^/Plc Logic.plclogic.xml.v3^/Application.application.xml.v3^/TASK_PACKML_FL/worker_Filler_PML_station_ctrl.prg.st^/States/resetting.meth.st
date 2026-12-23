__METADATA__
{
  "v3Meta": {
    "objectGuid": "f61926e3-70f4-4b41-8c70-91f0fe4a6296",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD resetting : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Resetting OF 

	0:		
		IF stationPML.resettingRequest THEN
			clearPMLStatus ();
			CLR_INIT ();
			AlarmAutoClear ();
			stationPML.distep_Resetting := 100;
		END_IF
		
	100:		
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF machine.param.fl1_production AND machine.param.fl2_production THEN
			xMBErr_WorkModeSetFault:= TRUE;	
			stationPML.distep_Resetting := 5000;
		ELSE
			IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Resetting := 200;
		END_IF
		END_IF
		
	200:
		stationPML.timeout(IN:=TRUE, PT:=T#10S);
		IF machine.airPressure.xAirPressureOK THEN
			stationPML.distep_Resetting := 210;
		ELSIF stationPML.timeout.Q THEN
			xMBErr_AirPressure:= TRUE;	
			stationPML.distep_Resetting := 5000;
		END_IF 	
		
	210:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Resetting := 500;
		END_IF
		
		
	500:
		IF (NOT machine.state.active) THEN
			// FIL-72: initialization already running: wait for its end, otherwise clear the old status and start it
			IF machine.state.initializationRunning THEN
				stationPML.distep_Resetting := 520;
			ELSE
				machine.state.initializationStatus:= FALSE;
				machine.cmd.init:= TRUE;
				stationPML.distep_Resetting := 510;
			END_IF
		ELSE
			stationPML.distep_Resetting := 5000;
		END_IF
		
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		
	510:
		stationPML.timeout(IN:=TRUE, PT:=T#10S);
		IF machine.state.initializationRunning THEN
			stationPML.distep_Resetting := 520;	
		ELSIF stationPML.timeout.Q THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		
	520:
		IF machine.state.initializationStatus THEN
			stationPML.distep_Resetting := 600;
		END_IF	
		IF (NOT machine.state.initializationRunning) AND (NOT machine.state.initializationStatus) THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
	
	
	600:
		stationPML.timeout(IN:= FALSE, PT:= , Q=> , ET=> );
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Resetting := 610;	
		END_IF
		
	610:
		FOR inx:= 1 TO MAX_NR_NOZZLES DO
			IF machine.packML_u2.state.workMode.cleaning THEN
				machine.vBurkPos[inx].openValve();
				wMB_BurkertAllActPos:=1000;
			ELSE 
				wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
				machine.vBurkPos[inx].setPosition ();	
			END_IF		
		END_FOR
		stationPML.distep_Resetting := 620;	

	620:
		stationPML.timeout(IN:= TRUE, PT:= T#10S, Q=> , ET=> );

		IF machine.vBurkPos[1].state.posOk AND machine.vBurkPos[2].state.posOk AND machine.vBurkPos[3].state.posOk AND machine.vBurkPos[4].state.posOk AND
			 machine.vBurkPos[5].state.posOk AND machine.vBurkPos[6].state.posOk AND machine.vBurkPos[7].state.posOk AND machine.vBurkPos[8].state.posOk AND
			  machine.vBurkPos[9].state.posOk AND machine.vBurkPos[10].state.posOk AND machine.vBurkPos[11].state.posOk AND machine.vBurkPos[12].state.posOk AND
			   machine.vBurkPos[13].state.posOk AND machine.vBurkPos[14].state.posOk AND machine.vBurkPos[15].state.posOk AND machine.vBurkPos[16].state.posOk AND
			machine.vBurkPos[17].state.posOk AND machine.vBurkPos[18].state.posOk AND machine.vBurkPos[19].state.posOk AND machine.vBurkPos[20].state.posOk AND
			 machine.vBurkPos[21].state.posOk AND machine.vBurkPos[22].state.posOk AND machine.vBurkPos[23].state.posOk AND machine.vBurkPos[24].state.posOk AND
			  machine.vBurkPos[25].state.posOk AND machine.vBurkPos[26].state.posOk AND machine.vBurkPos[27].state.posOk AND machine.vBurkPos[28].state.posOk AND
			   machine.vBurkPos[29].state.posOk AND machine.vBurkPos[30].state.posOk AND machine.vBurkPos[31].state.posOk AND machine.vBurkPos[32].state.posOk THEN
			stationPML.distep_Resetting := 630;	
		ELSIF stationPML.timeout.Q THEN
			xMBErr_BurkerInitFault:= TRUE;
			stationPML.distep_Resetting := 5000;
		ELSIF machine.state.globalAlarm THEN
			stationPML.distep_Resetting := 5000;
		ELSIF (NOT machine.safetyStatus.fillerRDY) OR ETH_PDPToFl1_SafetyOff THEN
			stationPML.distep_Resetting := 5000;
		END_IF 
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		
	630:
		stationPML.distep_Resetting := 1000;

	
	
	1000:
		stationPML.resettingDone := TRUE;
		stationPML.distep_Resetting := 0;

	5000:
		machine.cmd.init:= FALSE;
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.resettingDone := FALSE;
		stationPML.resettingError := TRUE;
		stationPML.distep_Resetting := 0;
		
END_CASE
