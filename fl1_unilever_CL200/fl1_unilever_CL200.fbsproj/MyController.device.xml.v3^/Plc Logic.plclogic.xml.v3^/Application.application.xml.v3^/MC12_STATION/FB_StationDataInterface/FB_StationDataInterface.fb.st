__METADATA__
{
  "v3Meta": {
    "objectGuid": "2306427e-2eb9-4bfd-b246-d89f02198e89",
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
FUNCTION_BLOCK FB_StationDataInterface
VAR_INPUT
	//processData : POINTER TO FB_ProcessData; //Pointer to the ProcessData structure for all carriers. On the Station side set 0;
	active	: BOOL;
	dosing	: BOOL;
	param 	: StationDataInterface_PARAM;
END_VAR
VAR_OUTPUT
	state 	: StationDataInterface_STATE;
END_VAR
VAR_IN_OUT
	stationDataInterface 	: ST_StationDataInterface;
	readyForPlace			: BOOL;
	placeRuning				: BOOL;
	placeDone				: BOOL;
	safePlaceZone			: BOOL;
	center					: FB_ACTUATOR;
	
END_VAR
VAR
	distep_StationDataInterface	: DINT:= 0;
	TON_WaitForNextStep			: TON;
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
	stationDataInterface.StationOut.Done[0]:= TRUE;
	IF dosing THEN
		center.fastStart ();
	END_IF
	IF param.faster THEN
		readyForPlace:= TRUE;	
	END_IF
	distep_StationDataInterface:= 20;
ELSIF  stationDataInterface.StationIn.Start[1] AND active THEN
	IF dosing THEN
		center.fastStart ();
	END_IF
	distep_StationDataInterface:= 20;
ELSE	
	TON_WaitForNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
END_IF


(* ###################################### *)
20:
TON_WaitForNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
IF stationDataInterface.StationIn.Start[1] THEN
	readyForPlace:= TRUE;
	distep_StationDataInterface:= 40;
ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 500;
ELSIF (NOT active) THEN
	distep_StationDataInterface:= 500;
END_IF


(* ###################################### *)
40:
IF placeRuning THEN
	distep_StationDataInterface:= 50;	
ELSIF placeDone THEN
	readyForPlace:= FALSE;
	setAllProductsOk (16);	
	stationDataInterface.StationOut.Done[1]:= TRUE;
	distep_StationDataInterface:= 100;
ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	setAllProductsNotOk (16);
	distep_StationDataInterface:= 500;
ELSIF (NOT active) THEN
	setAllProductsNotOk (16);
	//distep_StationDataInterface:= 500;
	readyForPlace:= FALSE;
	stationDataInterface.StationOut.Done[1]:= TRUE;
	distep_StationDataInterface:= 100;
END_IF

(* ###################################### *)
50:
IF placeDone THEN
	readyForPlace:= FALSE;
	stationDataInterface.StationOut.Done[1]:= TRUE;
	setAllProductsOk (16);		
	distep_StationDataInterface:= 100;
(*ELSIF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 500;*)
ELSIF (NOT placeRuning) AND (NOT placeDone) AND (NOT stationDataInterface.StationIn.Start[0]) AND stationDataInterface.StationIn.Start[1] AND
		(NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 40;	
ELSIF (NOT active) THEN
	setAllProductsNotOk (16);
	//distep_StationDataInterface:= 500;
	readyForPlace:= FALSE;
	stationDataInterface.StationOut.Done[1]:= TRUE;
	distep_StationDataInterface:= 100;
END_IF

(* ###################################### *)
100:
IF stationDataInterface.StationIn.Start[2] THEN
	stationDataInterface.StationOut.Done[2]:= TRUE;
	state.gripperClosed:= TRUE;
	distep_StationDataInterface:= 130;
ELSIF stationDataInterface.StationIn.Start[0] AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 0;
(*ELSIF stationDataInterface.StationIn.Start[0] AND stationDataInterface.StationIn.Start[1] AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 30;*)
ELSE	
	TON_WaitForNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
END_IF

(* ###################################### *)
130:
IF (NOT stationDataInterface.StationIn.Start[0]) AND (NOT stationDataInterface.StationIn.Start[1]) AND (NOT stationDataInterface.StationIn.Start[2]) THEN
	distep_StationDataInterface:= 500;
ELSIF (NOT active) THEN
	distep_StationDataInterface:= 500;
END_IF

(* ###################################### *)
500:
readyForPlace:= FALSE;
IF active THEN
	clearDones ();
END_IF
distep_StationDataInterface:= 0;



END_CASE
(* ###################################################################################################################### *)
