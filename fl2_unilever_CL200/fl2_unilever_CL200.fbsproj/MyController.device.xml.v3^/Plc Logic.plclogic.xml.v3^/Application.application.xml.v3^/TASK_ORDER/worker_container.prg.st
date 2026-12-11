__METADATA__
{
  "v3Meta": {
    "objectGuid": "8af327fc-c034-4131-be79-14706e8559cc",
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
PROGRAM worker_container
VAR
	distep_ContainerHandle: DINT := 0;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ##################################################################################### *)
xMBRun_ContainerAdd		:= R403074.0;
xMBStop_ContainerAdd	:= R403075.0;
(* ##################################################################################### *)
IF xMBRun_ContainerAdd THEN
	machine.state.containerLevel:= machine.state.containerLevel + WORD_TO_REAL(wMB_ContainerAddValue);
	xMBRun_ContainerAdd:= FALSE;
	R403074:= R403074 AND ( 2#1111_1111_1111_1110);
END_IF
IF xMBStop_ContainerAdd THEN
	xMBStop_ContainerAdd:= FALSE;
	R403075:= R403075 AND ( 2#1111_1111_1111_1110);
END_IF

(* ##################################################################################### *)
xMBRun_ContainerClr		:= R403074.1;
xMBStop_ContainerClr	:= R403075.1;
(* ##################################################################################### *)
IF xMBRun_ContainerClr THEN
	machine.state.containerLevel:= 0.0;
	xMBRun_ContainerClr:= FALSE;
	R403074:= R403074 AND ( 2#1111_1111_1111_1101);
END_IF
IF xMBStop_ContainerClr THEN
	xMBStop_ContainerClr:= FALSE;
	R403075:= R403075 AND ( 2#1111_1111_1111_1101);
END_IF

(* ##################################################################################### *)
xMBRun_EmptyContainerClr	:= R403074.2;
xMBStop_EmptyContainerClr	:= R403075.2;
(* ##################################################################################### *)
IF xMBRun_EmptyContainerClr THEN
	xMB_ContainerEmpty:= FALSE;
	xMBRun_EmptyContainerClr:= FALSE;
	R403074:= R403074 AND ( 2#1111_1111_1111_1011);
END_IF
IF xMBStop_EmptyContainerClr THEN
	xMBStop_EmptyContainerClr:= FALSE;
	R403075:= R403075 AND ( 2#1111_1111_1111_1011);
END_IF

(* ######################################################################################### *)

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(*
machine.state.liquidCycleVolume:= ETH_STMToFiller_SetNozzle[1] + ETH_STMToFiller_SetNozzle[2] + ETH_STMToFiller_SetNozzle[3] + ETH_STMToFiller_SetNozzle[4]+
									ETH_STMToFiller_SetNozzle[5] + ETH_STMToFiller_SetNozzle[6] + ETH_STMToFiller_SetNozzle[7] + ETH_STMToFiller_SetNozzle[8];
*)
									
wMB_VolumeMeasureContainer:=  REAL_TO_WORD (machine.state.containerLevel);
//xMB_ContainerEmpty
//wMB_ContainerAddValue
IF machine.config.containerEn THEN
	IF (machine.state.containerLevel >= machine.state.liquidCycleVolume) THEN
		machine.state.containerOK:= TRUE;	
	ELSE
		machine.state.containerOK:= FALSE;
	END_IF
ELSE
	machine.state.containerOK:= TRUE;	
END_IF

(* ############################################################################################################## *)
IF machine.config.containerEn THEN
	IF machine.state.containerEmpty AND (NOT xMB_ContainerEmpty) AND (machine.state.containerLevel > machine.state.liquidCycleVolume) THEN
		machine.state.containerEmpty:= FALSE;	
	END_IF
	IF machine.state.containerEmpty AND (NOT machine.state.active) THEN
		machine.state.containerEmpty:= FALSE;
	END_IF
ELSE
	machine.state.containerEmpty:= FALSE;
END_IF
(* ############################################################################################################## *)
(* ############################################################################################################## *)
CASE distep_ContainerHandle OF 

(* ########################################### *)
0:
IF machine.state.containerCmdSubLiquidCycle THEN
	IF machine.config.containerEn THEN
		distep_ContainerHandle:= 10;
	ELSE
		machine.state.containerCmdSubLiquidCycle:= FALSE;
		
	END_IF	
END_IF

(* ########################################### *)
10:
IF (machine.state.containerLevel >= machine.state.liquidCycleVolume) THEN
	machine.state.containerLevel:= machine.state.containerLevel - machine.state.liquidCycleVolume;	
END_IF
distep_ContainerHandle:= 20;

(* ########################################### *)
20:
IF (machine.state.containerLevel < machine.state.liquidCycleVolume) THEN
	xMB_ContainerEmpty:= TRUE;
	machine.state.containerEmpty:= TRUE;	
END_IF
distep_ContainerHandle:= 30;

(* ########################################### *)
30:
machine.state.containerCmdSubLiquidCycle:= FALSE;
distep_ContainerHandle:= 0;


END_CASE
 

(* ############################################################################################################## *)
(* ############################################################################################################## *)
