__METADATA__
{
  "v3Meta": {
    "objectGuid": "4b673845-ad3a-48cc-b182-78df0cbfd113",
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
FUNCTION_BLOCK FB_MCSimulate
VAR_INPUT
	run			: BOOL;
	mc_SDI_In	: ST_SDI_In;
	param 		: MCSimulate_PARAM;
END_VAR
VAR_IN_OUT
	//dataInterface			: ST_DataInterface;
	dataInterface			: ST_StationDataInterface;
	//stationDataInterface 	: ST_StationDataInterface;
	readyForPlace			: BOOL;
	placeRuning				: BOOL;
	placeDone				: BOOL;
	safePlaceZone			: BOOL;
END_VAR
VAR_OUTPUT
	state : MCSimulate_STATE;
END_VAR
VAR
	distep_MCSimulate	: DINT:= 0;
	
	TON_WaitForNextPlace: TON;
END_VAR
VAR CONSTANT
	Const_udiMaxNumberOfProducts 			: UDINT:= 16;
	Const_udiMaxNumberOfStartDoneCommands 	: UDINT:= 2;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
CASE distep_MCSimulate OF
	
(* ###################################### *)
0:
IF param.placeMCInterface THEN
	dataInterface.StationIn.Start[0]:= mc_SDI_In.Start[0];
	dataInterface.StationIn.Start[1]:= mc_SDI_In.Start[1];
	dataInterface.StationIn.Start[2]:= mc_SDI_In.Start[2];
END_IF
IF run AND param.placeMCSimulation THEN
	distep_MCSimulate:= 10;	
ELSIF run AND param.placeMCInterface THEN
	distep_MCSimulate:= 200;
END_IF

(* ###################################### *)
10:
dataInterface.StationIn.Start[0]:= TRUE;
distep_MCSimulate:= 20;

(* ###################################### *)
20:
IF (NOT run) THEN
	distep_MCSimulate:= 2000;	
ELSIF dataInterface.StationOut.Done[0] THEN
	dataInterface.StationIn.Start[0]:= FALSE;
	distep_MCSimulate:= 30;	
END_IF

(* ###################################### *)
30:
dataInterface.StationIn.Start[1]:= TRUE;
distep_MCSimulate:= 40;

(* ###################################### *)
40:
IF (NOT run) THEN
	distep_MCSimulate:= 2000;	
ELSIF dataInterface.StationOut.Done[1] THEN
	dataInterface.StationIn.Start[1]:= FALSE;
	distep_MCSimulate:= 50;	
END_IF

(* ###################################### *)
50:
dataInterface.StationIn.Start[2]:= TRUE;
distep_MCSimulate:= 60;

(* ###################################### *)
60:
IF (NOT run) THEN
	distep_MCSimulate:= 2000;	
ELSIF dataInterface.StationOut.Done[2] THEN
	dataInterface.StationIn.Start[2]:= FALSE;
	distep_MCSimulate:= 100;	
END_IF


(* ###################################### *)
100:
clearStarts();
distep_MCSimulate:= 110;

(* ###################################### *)
110:
TON_WaitForNextPlace(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForNextPlace.Q) THEN
	distep_MCSimulate:= 120;	
END_IF

(* ###################################### *)
120:
TON_WaitForNextPlace(IN:= TRUE, PT:= T#200MS, Q=> , ET=> );
IF TON_WaitForNextPlace.Q AND run THEN
	distep_MCSimulate:= 0;	
ELSIF (NOT run) THEN
	distep_MCSimulate:= 2000;
END_IF

(* ####################################################### *)
(* ###################################### *)
200:
dataInterface.StationIn.Start[0]:= mc_SDI_In.Start[0];
dataInterface.StationIn.Start[1]:= mc_SDI_In.Start[1];
dataInterface.StationIn.Start[2]:= mc_SDI_In.Start[2];
IF (NOT run) THEN
	distep_MCSimulate:= 0;
ELSIF (NOT param.placeMCInterface) THEN
	distep_MCSimulate:= 0;
END_IF


(* ####################################################### *)
(* ###################################### *)
2000:
clearStarts();
clearDones ();
distep_MCSimulate:= 0;




END_CASE

(* ###################################################################################################################### *)



