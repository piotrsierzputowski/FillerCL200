__METADATA__
{
  "v3Meta": {
    "objectGuid": "7d00b6ac-776d-4da4-9880-396051d7b83f",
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
METHOD starting
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Starting OF 

	0:		
		IF stationPML.startingRequest THEN
			clearPMLStatus ();
			IF machine.packML_u2.state.workMode.cleaning OR machine.packML_u2.state.workMode.venting THEN
				stationPML.distep_Starting := 2000;
			ELSE
				stationPML.distep_Starting := 5;	
			END_IF
		END_IF
		
	5:
		IF machine.state.traplockStatus THEN
			stationPML.distep_Starting := 10;	
		ELSE
			machine.state.hmiReset:= TRUE;
			stationPML.distep_Starting := 5000;
		END_IF
	
	10: 
		IF (NOT uns_blockTag) THEN
			stationPML.distep_Starting := 100;
		ELSE
			xMB_UNS_Block:= TRUE;
			stationPML.distep_Starting := 5000;
		END_IF
		
	100:
			stationPML.distep_Starting := 500;
		(*
		IF machine.param.fl1_production AND machine.param.fl2_production THEN
			xMBErr_WorkModeSetFault:= TRUE;	
			stationPML.distep_Starting := 5000;
		ELSE
			stationPML.distep_Starting := 500;
		END_IF
		*)
		
	500:	
		IF machine.state.finishProduction THEN
			machine.state.finishProduction:= FALSE;
			machine.state.cycleCountAfterStart:= 0;
			machine.state.iCntPushAfterStartProduction:= 0;
		END_IF
		machine.state.transparentMode:= FALSE;
		machine.state.firstCycle:= TRUE;
		machine.state.endProductionTankCancel:= FALSE;
		machine.state.active:= TRUE;
		IF machine.packML_u2.state.workMode.auto THEN
			g_b_StartTankWithMFill:= TRUE;
		END_IF
		machine.state.stoping:= FALSE;
		stationPML.distep_Starting := 1000;
		IF stateChangeAborted THEN
			stationPML.distep_Starting := 5000;
		END_IF
		
	1000:
		machine.preformanceFiller.main.clear ();
		IF xMBParam_CleaningParamLatch THEN
			worker_cip_param ();
		END_IF
		stationPML.startingDone := TRUE;
		stationPML.distep_Starting := 0;
		IF stateChangeAborted THEN
			stationPML.distep_Starting := 5000;
		END_IF

	2000:
		// cleaning or venting mode
		stationPML.startingError:= FALSE;
		stationPML.startingDone := TRUE;
		stationPML.distep_Starting := 0;
		IF stateChangeAborted THEN
			stationPML.distep_Starting := 5000;
		END_IF


	5000:
		machine.state.transparentMode:= FALSE;
		machine.state.firstCycle:= FALSE;
		machine.state.endProductionTankCancel:= FALSE;
		machine.state.active:= FALSE;
		g_b_StartTankWithMFill:= FALSE;
		machine.state.stoping:= FALSE;
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.startingDone := FALSE;
		stationPML.startingError := TRUE;
		stationPML.distep_Starting := 0;
		
END_CASE
