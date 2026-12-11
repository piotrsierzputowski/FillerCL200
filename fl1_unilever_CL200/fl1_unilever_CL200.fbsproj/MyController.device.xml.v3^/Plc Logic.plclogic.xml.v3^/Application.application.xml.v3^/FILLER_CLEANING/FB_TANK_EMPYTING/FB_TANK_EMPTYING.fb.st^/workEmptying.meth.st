__METADATA__
{
  "v3Meta": {
    "objectGuid": "7cd60f53-defe-48df-9c4a-8c342157316c",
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
METHOD workEmptying
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_TankEmptying OF

(* ################################################# *)
0:
IF xTankStartEmptying  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	distep_FB_TankEmptying:= 5;
END_IF

(* ################################################# *)
5:
//CIP_output.CIP_ready:=TRUE;
CIP_output.CIP_return_pump_cmd:=TRUE;
CIP_output.CIP_purge_request:=TRUE;
IF CIP_input.CIP_Route_ok (*AND CIP_input.CIP_Ready*) AND CIP_input.CIP_Purge_ready THEN
	distep_FB_TankEmptying:= 10;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
10:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_TankEmptying:= 20;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
20:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_TankEmptying:= 30;

(* ################################################# *)
30:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_TankEmptying:= 100;
ELSIF (NOT xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 5000;
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
60:
IF (param.timeDrainingByDrain > 0) THEN
	distep_FB_TankEmptying:= 100;
ELSE
	IF param.timeTankEmptying > 0 THEN
		distep_FB_TankEmptying:= 200;
	ELSE
		distep_FB_TankEmptying:= 300;
	END_IF
END_IF 

(* ################################################################### *)
// draining by drain
(* ################################################# *)
100:
vN_ManifoldValve.fastStop();
vA_MainInletValve.fastStart ();
vF_TankDrainValve.fastStart ();

IF vF_TankDrainValve.state.outOk AND vA_MainInletValve.state.outOK THEN
	distep_FB_TankEmptying:= 110;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF

(* ################################################# *)
110:
TON_DrainingByDrain(IN:= FALSE, PT:= );
IF (NOT TON_DrainingByDrain.Q) THEN
	distep_FB_TankEmptying:= 120;	
END_IF

(* ################################################# *)
120:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
END_IF
distep_FB_TankEmptying:= 130;

(* ################################################# *)
130:
TON_DrainingByDrain(IN:= CIP_input.CIP_Purge_ready, PT:= timDrainingByDrain);

IF (*xTankEmpty AND*) TON_DrainingByDrain.Q THEN
	distep_FB_TankEmptying:= 200;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF

(* ################################################################### *)
// draining tank
(* ################################################# *)
200:
vA_MainInletValve.fastStop ();

IF vA_MainInletValve.state.inOK THEN
	distep_FB_TankEmptying:= 210;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF

(* ################################################# *)
210:
TON_EmptyingTank(IN:= FALSE, PT:= );
IF (NOT TON_EmptyingTank.Q) THEN
	distep_FB_TankEmptying:= 220;	
END_IF

(* ################################################# *)
220:
TON_EmptyingTank(IN:= FALSE, PT:= timTankEmpting);
IF NOT(TON_EmptyingTank.Q) THEN
	distep_FB_TankEmptying:= 230;	
END_IF

(* ################################################# *)
230:
TON_EmptyingTank(IN:= xTankEmpty AND CIP_input.CIP_Purge_ready, PT:= timTankEmpting);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:= FALSE, PT:= timTankEmpting);
	distep_FB_TankEmptying:= 300;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF

(* ################################################################### *)
// draining by Nozzle 
(* ################################################# *)
300:
TON_DrainingByNozzle(IN:= FALSE, PT:= );
IF (NOT TON_DrainingByNozzle.Q) THEN
	distep_FB_TankEmptying:= 310;	
END_IF

(* ################################################# *)
310:
vF_TankDrainValve.fastStop();
vO_ManifoldValve.fastStart();
vP_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();
vN_ManifoldValve.fastStart();
vJ1_colectorDrainValve.fastStart ();
vJ2_colectorDrainValve.fastStart ();

IF vF_TankDrainValve.state.inOK AND vJ1_colectorDrainValve.state.outOk AND vJ2_colectorDrainValve.state.outOk AND vN_ManifoldValve.state.outOK THEN
	distep_FB_TankEmptying:= 320;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF

(* ################################################# *)
320:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;	
END_FOR
xAllNozzleOpen:= nozzles[1].opened AND nozzles[2].opened AND nozzles[3].opened AND nozzles[4].opened AND
					nozzles[5].opened AND nozzles[6].opened AND nozzles[7].opened AND nozzles[8].opened AND
				nozzles[9].opened AND nozzles[10].opened AND nozzles[11].opened AND nozzles[12].opened AND
					nozzles[13].opened AND nozzles[14].opened AND nozzles[15].opened AND nozzles[16].opened AND
				nozzles[17].opened AND nozzles[18].opened AND nozzles[19].opened AND nozzles[20].opened AND
					nozzles[21].opened AND nozzles[22].opened AND nozzles[23].opened AND nozzles[24].opened AND
				nozzles[25].opened AND nozzles[26].opened AND nozzles[27].opened AND nozzles[28].opened AND
					nozzles[29].opened AND nozzles[30].opened AND nozzles[31].opened AND nozzles[32].opened;
IF xAllNozzleOpen THEN
	distep_FB_TankEmptying:= 330;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF
				
(* ################################################# *)
330:
IF CIP_input.CIP_Purge_ready THEN
	FOR idx:= 1 TO iNrNozzlesInMachine DO
		nozzles[idx].open:= TRUE;
		nozzles[idx].close:= FALSE;	
	END_FOR
ELSE
	FOR idx:= 1 TO iNrNozzlesInMachine DO
		nozzles[idx].open:= FALSE;
		nozzles[idx].close:= TRUE;	
	END_FOR
END_IF

TON_DrainingByNozzle(IN:= CIP_input.CIP_Purge_ready, PT:= timDrainingByNozzle);
IF TON_DrainingByNozzle.Q THEN
	distep_FB_TankEmptying:= 340;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= 1000;
END_IF

(* ################################################# *)
340:
distep_FB_TankEmptying:= 500;

(* ################################################# *)
500:
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_TankEmptying:= 510;

(* ################################################# *)
510:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_TankEmptying:= 520;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
520:
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= 530;	
END_IF

(* ################################################# *)
530:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= 540;	
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
540:
CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
//CIP_output.CIP_ready:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= 550;	
END_IF

(* ################################################# *)
550:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= 560;	
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
560:
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= 570;	
END_IF

(* ################################################# *)
570:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= 1000;
ELSIF (NOT draingValveOpen) THEN
	distep_FB_TankEmptying:= 540;	
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################################### *)
(* ################################################# *)
1000:
vA_MainInletValve.fastStop ();
vD_tankDirectInput.fastStop ();
vF_TankDrainValve.fastStop ();
vE_inletDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vJ1_colectorDrainValve.fastStop ();
vJ2_colectorDrainValve.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();

tankPressure.drive.stop();
tankPressure.drive.releasePressure();

CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
//CIP_output.CIP_ready:=FALSE;
CIP_output.CIP_purge_request:=FALSE;

distep_FB_TankEmptying:= 1010;

(* ################################################# *)
1010:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankEmptying:= 1020;

(* ################################################# *)
1020:
CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= 1030;	
END_IF

(* ################################################# *)
1030:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= 1040;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= 1040;		
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= 5000;	
END_IF

(* ################################################# *)
1040:
state.done:= TRUE;
state.running:= FALSE;
xTankStartEmptying:= FALSE;
distep_FB_TankEmptying:= 0;

(* ################################################# *)
5000:
state.done:= TRUE;
state.running:= FALSE;
xTankStartEmptying:= FALSE;
distep_FB_TankEmptying:= 1000;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
