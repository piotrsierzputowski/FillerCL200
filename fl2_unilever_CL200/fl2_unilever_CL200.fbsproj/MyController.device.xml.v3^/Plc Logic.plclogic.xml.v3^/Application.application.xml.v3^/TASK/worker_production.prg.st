__METADATA__
{
  "v3Meta": {
    "objectGuid": "b534fa66-f7a7-4c91-a70c-db5519379b1a",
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
PROGRAM worker_production
VAR
	R_TRIG_StartProduction			: R_TRIG;
	distep_CheckStartProduction		: DINT:= 0;
	
	
	R_TRIG_FinishProduction			: R_TRIG;
	distep_CheckFinishProduction	: DINT:= 0;
 
	TON_PulseStopExt				: TON;
	xExtStop						: BOOL;
	
	xNewOrder: BOOL;
	R_TRIG_StartProductionPO		: R_TRIG;
	
	distep_StartProduction			: DINT:= 0;
	distep_CheckEndBatch			: DINT:= 0;
	rNeededLiquid					: REAL;
	
	distep_CheckAddCounter			: DINT:= 0;
	TON_AddProductToPaxFeeder: TON;
	TON_TrigEndBatchA10: TON;
	
	R_TRIG_PigStart					: R_TRIG;
	TON_CompletingRequest			: TON;
	
	distep_EndPig					: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
R_TRIG_StartProduction(CLK:= machine.state.initializationStatus, Q=> );
IF R_TRIG_StartProduction.Q AND (NOT xNewOrder) THEN
	machine.state.startProduction:= TRUE;
	machine.state.cycleCountAfterStart:= 0;
	machine.state.iCntPushAfterStartProduction:= 0;
	xNewOrder:= TRUE;
END_IF


(* ################################################################################################################################ *)
CASE distep_EndPig OF
(* ################################################################################################################################ *)
0:
IF FillerProcessCom.Command.RequestToPig THEN
	machine.state.pigStart:= TRUE;	
END_IF

IF FillerProcessCom.Command.RequestToPig AND FillerProcessCom.Command.PigInProgress THEN
	machine.state.pigStart:= TRUE;	
	distep_EndPig:= 10;
END_IF

10:
IF (NOT FillerProcessCom.Command.PigInProgress) AND (NOT FillerProcessCom.Command.RequestToPig) THEN
	distep_EndPig:= 20;	
END_IF

20:
IF machine.packML_u2.state.workMode.auto AND fl_production THEN
	xCheckingEndTank:= TRUE;
	distep_EndPig:= 30;	
ELSE
	machine.state.pigStart:= FALSE;
	distep_EndPig:= 0;	
END_IF

30:
xCheckingEndTank:= TRUE;
IF xCheckingEndTank THEN
	distep_EndPig:= 40;		
END_IF

40:
IF (rVolumeMeasureBuffertank_L  < (machine.state.pigLevel+2)) THEN
	machine.state.completingRequest:= TRUE;
	xCheckingEndTank:= FALSE;
	machine.state.pigStart:= FALSE;
END_IF	

IF (NOT machine.state.pigStart) AND (NOT xCheckingEndTank) THEN
	distep_EndPig:= 50;
ELSIF (NOT machine.packML_u2.state.workMode.auto) OR (NOT fl_production) THEN
	distep_EndPig:= 50;
END_IF

50:
machine.state.pigStart:= FALSE;	 
xCheckingEndTank:= FALSE;
machine.state.completingRequest:= FALSE;
distep_EndPig:= 0;



END_CASE

(* ################################################################################################################################ *)
TON_CompletingRequest(IN:= machine.state.completingRequest, PT:= T#2S, Q=> , ET=> );
IF TON_CompletingRequest.Q THEN
	machine.state.completingRequest:= FALSE;	
END_IF

IF machine.state.pigStart AND (machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted) AND
	(ETH_PackMLToFl_MCpackMLState.stopped OR ETH_PackMLToFl_MCpackMLState.aborted OR ETH_PackMLToFl_MCpackMLState.complete) THEN
	machine.state.pigStart:= FALSE;	 
	xCheckingEndTank:= FALSE;
	machine.state.completingRequest:= FALSE;
	distep_EndPig:= 0;
END_IF

(*IF xCheckingEndTank THEN
	IF (rVolumeMeasureBuffertank_L  < machine.state.pigLevel+1) THEN
		machine.state.completingRequest:= TRUE;
		xCheckingEndTank:= FALSE;
		machine.state.pigStart:= FALSE;
	END_IF	
END_IF*)


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
TON_PulseStopExt(IN:= xExtStop, PT:= T#200MS, Q=> , ET=> );
IF TON_PulseStopExt.Q THEN
	xExtStop:= FALSE;
	//ETH_Fl2ToPDP_StopPulse:= FALSE;
	//ETH_FillerToCDP_StopPulse:= FALSE;
	//ETH_FillerToCapper_StopPulse:= FALSE;
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(*
CASE distep_CheckFinishProduction OF

0:
IF machine.pushingServo.state.posIn AND machine.state.finishProduction THEN
	distep_CheckFinishProduction:= 10;	
END_IF

10:
IF machine.pushingServo.state.posOut THEN
	distep_CheckFinishProduction:= 20;
ELSIF (NOT machine.state.finishProduction) THEN
	distep_CheckFinishProduction:= 0;
END_IF

20:
IF (machine.state.cycleCountAfterFinish >= 3) THEN
	machine.state.stoping:= TRUE;
	distep_CheckFinishProduction:= 30;
ELSE
	distep_CheckFinishProduction:= 0;	
END_IF

30:
IF (NOT machine.state.active) OR (NOT machine.state.stoping) THEN
	ETH_Fl2ToPDP_StopPulse:= TRUE;
	//ETH_FillerToCDP_StopPulse:= TRUE;
	ETH_FillerToCapper_StopPulse:= TRUE;
	xExtStop:= TRUE;
	distep_CheckFinishProduction:= 0;	

END_IF
	

END_CASE
*)
(* ################################################################################################################################ *)


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
