__METADATA__
{
  "v3Meta": {
    "objectGuid": "56ea9320-125c-4395-8d7a-0e4a538a571e",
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
PROGRAM MB_StateRefresh_Zx
(*
	Purpose     : Packs machine zone status bits (run, init, doors, ready, queues, air) into Modbus status words 40501+ for the HMI.
	Called from : POU_Slow
*)
VAR
	Refr_001: BIT_AS_WORD;
	Refr_010: BIT_AS_WORD;
	Refr_501: BIT_AS_WORD;
	Refr_502: BIT_AS_WORD;
	Refr_508: BIT_AS_WORD;
	Refr_509: BIT_AS_WORD;
	Refr_510: BIT_AS_WORD;
	Refr_514: BIT_AS_WORD;
	Refr_515: BIT_AS_WORD;
	Refr_517: BIT_AS_WORD;
	Refr_518: BIT_AS_WORD;
	Refr_521: BIT_AS_WORD;
	Refr_540: BIT_AS_WORD;
	Refr_541: BIT_AS_WORD;
	Refr_542: BIT_AS_WORD;
	Refr_543: BIT_AS_WORD;
	Refr_544: BIT_AS_WORD;
	Refr_545: BIT_AS_WORD;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################ *)
(* ############################################################ *)
(* 40501 *)
Refr_501(
	B00:= xMB_RUN, 
	B01:= xMB_InitDrives_Zx, 
	B02:= xMB_START_Zx, 
	B03:= xMB_MFill_Active_Zx, 
	B04:= xMB_STOP_Zx, 
	B05:= xMB_PWR_Zx, 
	B06:= xMB_Ovr_Z12_PAX, 
	B07:= xMB_Ovr_Z12_PACK, 
	B08:= xMB_Wait_Z12, 
	B09:= xMB_Wait_Z34, 
	B10:= xMB_Que_Pack_Z12, 
	B11:= xMB_Que_Pack_Z34, 
	B12:= xMB_WaitForCap_Z1, 
	B13:= xMB_Que_Nak_Z2, 
	B14:= xMB_Que_Cap_Sorter_Down, 
	B15:= xMB_Que_Nak_Sort_Up, 
	W=> wMB_StateZx1);

(* ############################################################ *)	
(* 40502 *)	
Refr_502(
	B00:= xMB_AIR_ON, 
	B01:= xMB_FLEX_ON, 
	B02:= xMB_DOOR1_Zx, 
	B03:= xMB_DOOR2_Zx, 
	B04:= xMB_DOOR3_Zx, 
	B05:= xMB_DOOR4_Zx, 
	B06:= xMB_DOOR5_Zx, 
	B07:= xMB_DOOR6_Zx, 
	B08:= xMB_Rdy_Z1, 
	B09:= xMB_Rdy_Z2, 
	B10:= xMB_Rdy_Z3, 
	B11:= xMB_Rdy_Z4, 
	B12:= xMB_Low_Cap_Sorter_Bin, 
	B13:= xMB_Low_Z2, 
	B14:= xMB_Low_Z3, 
	B15:= xMB_Clr_Line, 
	W=> wMB_StateZx2);
	
(* ############################################################ *)	
(* ############################################################ *)
(* ############################################################ *)
