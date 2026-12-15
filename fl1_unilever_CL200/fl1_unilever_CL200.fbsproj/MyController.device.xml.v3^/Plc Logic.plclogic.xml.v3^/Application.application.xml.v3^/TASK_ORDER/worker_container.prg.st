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
(*
	Purpose     : Tracks product container level from HMI add/clear commands, subtracts each liquid cycle volume and flags container empty/OK.
	Called from : POU_Main
*)
VAR
	distep_ContainerHandle: DINT := 0;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ##################################################################################### *)
xMBRun_ContainerAdd		:= wMBRun_Container.0;
xMBStop_ContainerAdd	:= wMBStop_Container.0;
(* ##################################################################################### *)
IF xMBRun_ContainerAdd THEN
	machine.state.containerLevel:= machine.state.containerLevel + WORD_TO_REAL(wMB_ContainerAddValue);
	xMBRun_ContainerAdd:= FALSE;
	wMBRun_Container.0 := FALSE;
END_IF
IF xMBStop_ContainerAdd THEN
	xMBStop_ContainerAdd:= FALSE;
	wMBStop_Container.0 := FALSE;
END_IF

(* ##################################################################################### *)
xMBRun_ContainerClr		:= wMBRun_Container.1;
xMBStop_ContainerClr	:= wMBStop_Container.1;
(* ##################################################################################### *)
IF xMBRun_ContainerClr THEN
	machine.state.containerLevel:= 0.0;
	xMBRun_ContainerClr:= FALSE;
	wMBRun_Container.1 := FALSE;
END_IF
IF xMBStop_ContainerClr THEN
	xMBStop_ContainerClr:= FALSE;
	wMBStop_Container.1 := FALSE;
END_IF

(* ##################################################################################### *)
xMBRun_EmptyContainerClr	:= wMBRun_Container.2;
xMBStop_EmptyContainerClr	:= wMBStop_Container.2;
(* ##################################################################################### *)
IF xMBRun_EmptyContainerClr THEN
	xMB_ContainerEmpty:= FALSE;
	xMBRun_EmptyContainerClr:= FALSE;
	wMBRun_Container.2 := FALSE;
END_IF
IF xMBStop_EmptyContainerClr THEN
	xMBStop_EmptyContainerClr:= FALSE;
	wMBStop_Container.2 := FALSE;
END_IF

(* ######################################################################################### *)

(* ############################################################################################################## *)
(* ############################################################################################################## *)
									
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
