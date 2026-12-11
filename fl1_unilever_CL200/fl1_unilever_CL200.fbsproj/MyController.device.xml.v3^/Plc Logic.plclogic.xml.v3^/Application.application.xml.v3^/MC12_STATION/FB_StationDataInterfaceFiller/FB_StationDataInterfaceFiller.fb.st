__METADATA__
{
  "v3Meta": {
    "objectGuid": "7d253df1-e227-4482-8539-3ceb97cfc6b9",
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
FUNCTION_BLOCK FB_StationDataInterfaceFiller
VAR_INPUT
	//processData : POINTER TO FB_ProcessData; //Pointer to the ProcessData structure for all carriers. On the Station side set 0;
	active		: BOOL;
	fillerON	: BOOL;
	alarm		: BOOL;
	dosingStart	: BOOL;
	nozzleOnDownPos: BOOL;
	param 		: StationDataInterfaceFiller_PARAM;
END_VAR
VAR_OUTPUT
	state 	: StationDataInterfaceFiller_STATE;
END_VAR
VAR_IN_OUT
	stationDataInterface 	: ST_StationDataInterface;
	readyForFilling			: BOOL;
	startFilling			: BOOL;
	endFilling				: BOOL;
	safePlaceZone			: BOOL;
	center					: FB_ACTUATOR;
END_VAR
VAR
	distep_StationDataInterface	: DINT:= 0;
	TON_WaitForNextStep			: TON;
	dosingStarted				: BOOL;
END_VAR
VAR CONSTANT
	Const_udiMaxNumberOfProducts 			: UDINT:= 32;
	Const_udiMaxNumberOfStartDoneCommands 	: UDINT:= 2;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
stationDataInterface.StationOut.xSafeToMoveCarriers:= safePlaceZone;

state.distep:= distep_StationDataInterface;

(* ###################################################################################################################### *)
CASE distep_StationDataInterface OF
	
(* ###################################### *)
0:
IF stationDataInterface.StationIn.Start[0] AND active THEN
	state.gripperClosed:= FALSE;
	state.xFillingInProgress:=TRUE;
	//stationDataInterface.StationOut.Done[0]:= TRUE;
	IF fillerON THEN
		center.fastStart ();
	END_IF
	IF param.faster THEN
		readyForFilling:= TRUE;	
	END_IF
	dosingStarted:= FALSE;
	endFilling:= FALSE;
	distep_StationDataInterface:= 20;
ELSIF  stationDataInterface.StationIn.Start[1] AND active THEN
	IF fillerON THEN
		center.fastStart ();
	END_IF
	dosingStarted:= FALSE;
	endFilling:= FALSE;
	distep_StationDataInterface:= 20;
ELSE	
	state.xFillingInProgress:=FALSE;
	endFilling:= FALSE;
	TON_WaitForNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
END_IF


(* ###################################### *)
20:
TON_WaitForNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
readyForFilling:= TRUE;
distep_StationDataInterface:= 40;

(*
IF stationDataInterface.StationIn.Start[1] THEN
	readyForFilling:= TRUE;
	distep_StationDataInterface:= 40;
ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 600;
END_IF
*)

(* ###################################### *)
40:
IF nozzleOnDownPos THEN
	stationDataInterface.StationOut.Done[0]:= TRUE;
END_IF

IF startFilling THEN
	distep_StationDataInterface:= 50;	
ELSIF endFilling THEN
	readyForFilling:= FALSE;
	stationDataInterface.StationOut.Done[0]:= TRUE;
	distep_StationDataInterface:= 100;
ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 600;
(*ELSIF (NOT active) AND (NOT startFilling) THEN
	readyForFilling:= FALSE;
	distep_StationDataInterface:= 500;*)
END_IF

(* ###################################### *)
50:
IF nozzleOnDownPos THEN
	stationDataInterface.StationOut.Done[0]:= TRUE;
END_IF

IF dosingStart THEN
	dosingStarted:= TRUE;
END_IF
IF endFilling THEN
	readyForFilling:= FALSE;
	stationDataInterface.StationOut.Done[0]:= TRUE;
	distep_StationDataInterface:= 100;
(*ELSIF (NOT startFilling) AND (NOT endFilling) AND (NOT stationDataInterface.StationIn.Start[0]) AND stationDataInterface.StationIn.Start[1] AND
		(NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 40;*)
(*ELSIF (NOT active) AND (NOT startFilling) THEN
	readyForFilling:= FALSE;
	distep_StationDataInterface:= 500;*)
ELSIF alarm THEN
	distep_StationDataInterface:= 60;	
ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 600;
END_IF

(* ###################################### *)
60:
readyForFilling:= FALSE;
distep_StationDataInterface:= 130;	
(*
IF (NOT alarm) AND active THEN
	IF  dosingStarted THEN
		readyForFilling:= FALSE;
		stationDataInterface.StationOut.Done[1]:= TRUE;
		distep_StationDataInterface:= 100;
	ELSE
		distep_StationDataInterface:= 20;
	END_IF
END_IF
*)

(* ###################################### *)
100:
IF stationDataInterface.StationIn.Start[1] THEN
	state.xFillingInProgress:=FALSE;
	stationDataInterface.StationOut.Done[1]:= TRUE;
END_IF
	
IF stationDataInterface.StationOut.Done[1] AND stationDataInterface.StationIn.Start[2] THEN
	stationDataInterface.StationOut.Done[2]:= TRUE;
	state.xFillingInProgress:=FALSE;
	state.gripperClosed:= TRUE;
	distep_StationDataInterface:= 130;
ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 600;
ELSE	
	TON_WaitForNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
END_IF

(* ###################################### *)
130:
IF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 600;
END_IF

(* ###################################### *)
500:
readyForFilling:= FALSE;
distep_StationDataInterface:= 0;


(* ###################################### *)
600:
readyForFilling:= FALSE;
clearDones ();
state.xFillingInProgress:=FALSE;
distep_StationDataInterface:= 0;


END_CASE
(* ###################################################################################################################### *)
