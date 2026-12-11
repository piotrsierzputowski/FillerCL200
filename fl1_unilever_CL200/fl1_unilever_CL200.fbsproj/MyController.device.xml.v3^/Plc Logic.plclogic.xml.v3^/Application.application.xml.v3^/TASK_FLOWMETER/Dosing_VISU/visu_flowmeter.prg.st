__METADATA__
{
  "v3Meta": {
    "objectGuid": "53885baa-6acc-433b-a383-ac18230b29e4",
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
PROGRAM visu_flowmeter
VAR
	idx	: UINT;
	idy	: UINT;
	counter : INT;
	R_trigger_visu	: R_TRIG;
END_VAR
__IMPLEMENTATION__
Visu_Xmin:=0.5;
Visu_Xmax:=MAX_NR_NOZZLES+0.5;

R_trigger_visu(CLK:=fillerMachine.dosingModule.state.done);
IF R_trigger_visu.Q THEN
	Visu_Trigger:=TRUE;
END_IF

(* Trigger ############################################################################################*)
IF Visu_Trigger THEN
	Visu_Trigger:=FALSE;
	//Setting index for nozzles data, just for visu
	FOR idx:=1 TO MAX_NR_NOZZLES+1 DO
		Visu_DataArray[1].index[idx]:=idx-0.5;
	END_FOR
	//Pushing previous data
	FOR idx:=10 TO 2 BY -1 DO//idx:=1 TO (10-1) DO
		Visu_DataArray[idx]:=Visu_DataArray[idx-1];
	END_FOR
	//Insert new data
	FOR idy:=1 TO MAX_NR_NOZZLES DO	
		Visu_DataArray[1].dosingTime[idy]:= fillerMachine.nozzleDosing[idy].state.rActDosingTime; //(SIN(counter*idy)*COS(counter*idy)+1)*10;//
		Visu_DataArray[1].avgFlow[idy]:= fillerMachine.nozzleDosing[idy].state.rAvgFlowSpeed; //(SIN(counter*idy)*COS(counter*idy)+1)*20;//
	END_FOR
	//Last oolumn equals to nozzle 32
		Visu_DataArray[1].dosingTime[idy]:= fillerMachine.nozzleDosing[idy].state.rActDosingTime;//fillerMachine.nozzleDosing[1].state.rActDosingTime; //
		Visu_DataArray[1].avgFlow[idy]:= fillerMachine.nozzleDosing[idy].state.rAvgFlowSpeed;
		
	Visu_TrendSelect:=1;
	Visu_DataArrayToShow:=Visu_DataArray[Visu_TrendSelect];
END_IF

(* Zeroing values in database ############################################################################################*)
IF Visu_reset THEN
	Visu_reset:=FALSE;
	FOR idx:=1 TO 10 DO
		FOR idy:=1 TO MAX_NR_NOZZLES DO	
		Visu_DataArray[idx].dosingTime[idy]:= 0;
		END_FOR
	END_FOR
END_IF

(* Simulating values ############################################################################################
counter:=counter+1;
IF counter > 30 THEN
	counter := 0;
END_IF*)

(* Data selector ############################################################################################*)
IF Visu_TrendSelect < 1 OR Visu_TrendSelect >10 THEN
	Visu_TrendSelect:=10;
	Visu_DataArrayToShow:=Visu_DataArray[Visu_TrendSelect];
END_IF

IF Visu_NextTable THEN
	Visu_NextTable:=FALSE;
	IF Visu_TrendSelect <10 THEN
		Visu_TrendSelect := Visu_TrendSelect+1;
		Visu_DataArrayToShow:=Visu_DataArray[Visu_TrendSelect];
	END_IF
END_IF

IF Visu_PrevTable THEN
	Visu_PrevTable:=FALSE;
	IF Visu_TrendSelect > 1 THEN
		Visu_TrendSelect := Visu_TrendSelect-1;
		Visu_DataArrayToShow:=Visu_DataArray[Visu_TrendSelect];
	END_IF
END_IF
(* Data selector ############################################################################################*)
