__METADATA__
{
  "v3Meta": {
    "objectGuid": "35b266a9-5899-40e9-8668-0b38cc199e37",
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
PROGRAM MB_REFRESH
(*
	Purpose     : Decodes HMI Modbus command/acknowledge bits and computes filler hold-up, door and production status flags.
	Called from : POU_Slow
*)
VAR
	R_TRIG_1: R_TRIG;
	R_TRIG_2: R_TRIG;

	TON_FilterPressStartMFill: TON;
	TON_FilterForPressKeyStartMFill: TON;

	TON_DoorClose_Dis: TON;
	g_b_CloseAllDoor: BOOL;

	TON_WaitForPackage: TON;
	TON_WaitForNoPackage: TON;
	TON_CheckPushSens: TON;
	TON_CheckQueFiller: TON;
	TON_PulseCancel: TON;
	TON_CheckOvrPaxFeeder: TON;
	
	xCheckProdBeforeFiller : BOOL;
	TON_CheckProdBeforeFiller: TON;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStr_Clr_Buf_BAD				:= wMBStr_ClearAck.0;
xMBStr_Clr_Cnt					:= wMBStr_ClearAck.1;
xMBStr_Clr_Cnt_BAD				:= wMBStr_ClearAck.2;
xMBStr_START_Rcv				:= wMBStr_ClearAck.3;
xMBStr_PLC_EN					:= wMBStr_ClearAck.4;
xMBStr_PLC_DIS					:= wMBStr_ClearAck.5;
xMBStr_HMI_OK					:= wMBStr_ClearAck.6;
xMBStr_Clr_CapperOFF_Info			:= wMBStr_ClearAck.7;
xMBStr_Clr_Err_Z5				:= wMBStr_ClearAck.9;
xMBStr_ClrEndOfLiquid			:= wMBStr_ClearAck.10;
xMBStr_CLR_MAX_PumpTime		:= wMBStr_ClearAck.11;
xMBStr_CLR_QUE					:= wMBStr_ClearAck.12;
xMBStr_CLR_Collision				:= wMBStr_ClearAck.14;
xMBStr_CLR_Cnt_Capper				:= wMBStr_ClearAck.15;


(* ###################################################################################################################### *)
xMBStr_Clr_Cnt_Zx				:= wMBStr_ClearAckZx.1;
xMBStr_PLC_EN_Zx				:= wMBStr_ClearAckZx.4;
xMBStr_PLC_DIS_Zx				:= wMBStr_ClearAckZx.5;
xMBStr_Clr_Cnt_Z12				:= wMBStr_ClearAckZx.6;


(* ###################################################################################################################### *)
xMBStr_SkipTraversingCycleMax	:= wMBStr_Production.14;
xMBStr_ClrTraversingCycleMax	:= wMBStr_Production.15;

IF xMBStr_SkipTraversingCycleMax THEN
	xMBStr_SkipTraversingCycleMax:= FALSE;
	xMB_TraversingCycleMax:= FALSE;
	wMBStr_Production.14 := FALSE;
END_IF


IF xMBStr_ClrTraversingCycleMax THEN
	xMBStr_ClrTraversingCycleMax:= FALSE;
	xMB_TraversingCycleMax:= FALSE;
	traversingCycleCounter:= 0;
	wMBStr_Production.15 := FALSE;
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Status  JAM *)
xMBHoldUp_All:= xMBHoldUp_NoPackage OR xMBHoldUp_Overflow OR xMBHoldUp_TankLowLevel OR xMBHoldUp_TankPressureOutRange;

IF machine.state.active THEN
	xMBHoldUp_NoPackage				:= TON_CheckProdBeforeFiller.Q AND xMBPar_DosingON;
	xMBHoldUp_Overflow				:= ETH_PackMLToFl_MCpackMLState.held OR (NOT ETH_PackMLToFl_MCpackMLState.execute) OR 
										ETH_PackMLToFl_OUTpackMLState.held OR (NOT ETH_PackMLToFl_OUTpackMLState.execute);
	xMBHoldUp_TankLowLevel			:= (NOT machine.tankVolume.state.tankLowLevel) AND xMBPar_DosingON;
	xMBHoldUp_TankPressureOutRange	:= (NOT machine.tankVolume.state.tankPressureOK) AND xMBPar_DosingON;
ELSE
	xMBHoldUp_NoPackage				:= FALSE;
	xMBHoldUp_Overflow				:= FALSE;
	xMBHoldUp_TankLowLevel			:= FALSE;
	xMBHoldUp_TankPressureOutRange	:= FALSE;
END_IF
		

xMBRun_ConfirmUNSBlock			:= wMBRun_Confirm.0;

IF xMBRun_ConfirmUNSBlock  THEN
	xMBRun_ConfirmUNSBlock:= FALSE;
	xMB_UNS_Block:= FALSE;
	wMBRun_Confirm.0 := FALSE;
END_IF;

IF (NOT uns_blockTag) THEN
	xMB_UNS_Block:= FALSE;
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStr_StartProduction				:= wMBStr_Production.6;

xMB_StartProduction:= machine.state.startProduction;
(* ############################################################ *)
IF xMBStr_StartProduction  THEN
	xMBStr_StartProduction:= FALSE;
	machine.state.startProduction:= TRUE;
	wMBStr_Production.6 := FALSE;
END_IF;


(* ###################################################################################################################### *)
xMBStr_EndProd					:= wMBStr_Production.7;

xMBEndProd:= machine.state.finishProduction;
(* ############################################################ *)
IF xMBStr_EndProd  THEN
	xMBStr_EndProd:= FALSE;
	xEndProdPushed:= FALSE;
	machine.state.finishProduction:= TRUE;
	wCycleEndProd:= 8;
	iCnt_MaxToStopProd:= WORD_TO_INT (g_W_MaxCycleToStop);
	wMBStr_Production.7 := FALSE;
END_IF;

(* ###################################################################################################################### *)
xMBStr_CancelOrder:= wMBStr_Production.12;
(* ###################################################################################################################### *)
IF xMBStr_CancelOrder  THEN
	xMBStr_CancelOrder:= FALSE;
	wMBStr_Production.12 := FALSE;
END_IF;

(* ###################################################################################################################### *)
xMBStr_EmptyingPipeAfterFinish		:= wMBStr_Misc.0;
xMBStr_NoEmptyingPipeAfterFinish		:= wMBStr_Misc.1;

xMB_EmptyingPipeAfterFinish:= machine.actOrderParam.emtingTankAfterEndOrder;
(* ###################################################################################################################### *)
IF xMBStr_EmptyingPipeAfterFinish  THEN
	xMBStr_EmptyingPipeAfterFinish:= FALSE;
	machine.actOrderParam.emtingTankAfterEndOrder:= TRUE; 
	wMBStr_Misc.0 := FALSE;
END_IF;

IF xMBStr_NoEmptyingPipeAfterFinish  THEN
	xMBStr_NoEmptyingPipeAfterFinish:= FALSE;
	machine.actOrderParam.emtingTankAfterEndOrder:= FALSE;  
	wMBStr_Misc.1 := FALSE;
END_IF;


(* ###################################################################################################################### *)
xMBStr_ClrMainCounter				:= wMBStr_Misc.2;

IF xMBStr_ClrMainCounter  THEN
	xMBStr_ClrMainCounter:= FALSE;
 	machine.state.mainCounter:= 0;
	machine.actOrderParam.diCnt_ToProduce:= 0;
	wMBStr_Misc.2 := FALSE;
END_IF;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
TON_FilterPressStartMFill (IN:= machine.io.in.KeyStart, PT:= T#100MS, Q=> , ET=> );

(* ###################################################################################################################### *)
xMB_Z7_Active:= ETH_Cap1ToFl.ready;
xMB_MFill_Active_Zx:= g_b_Flag_RUN_EN;

(* ###################################################################################################################### *)
(* ###################################### *)
(* Set flag RUN Enable *)
IF xMBStr_PLC_EN  THEN
	xMBStr_PLC_EN:= FALSE;
	g_b_Flag_RUN_EN:= TRUE;
	wMBStr_ClearAck.4 := FALSE;
END_IF;

(* ###################################### *)
(* Clear flag RUN Enable *)
IF xMBStr_PLC_DIS  THEN
	xMBStr_PLC_DIS:= FALSE;
	g_b_Flag_RUN_EN:= FALSE;
	wMBStr_ClearAck.5 := FALSE;
END_IF;

(* ###################################################################################################################### *)
(* ###################################### *)
TON_FilterForPressKeyStartMFill (IN:= machine.io.in.KeyStart, PT:= T#100ms, Q=> , ET=> );
(* Set flag START key pressed - doser*)
R_TRIG_1(CLK:= (TON_FilterForPressKeyStartMFill.Q  ) , Q=> );
IF R_TRIG_1.Q THEN
	xMB_START:= TRUE;
END_IF

(* ###################################### *)
(* ###################################### *)
(* Flag: START press received by HMI *)
IF xMBStr_START_Rcv THEN
	xMB_START:= FALSE;
	xMBStr_START_Rcv:= FALSE;
	wMBStr_ClearAck.3 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################### *)
(* Flag  - clear counter *)
IF xMBStr_CLR_Cnt THEN
	xMBStr_CLR_Cnt:= FALSE;
	userCounter:= 0;
	wMBStr_ClearAck.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################### *)
(* Clear window PUMP MAX RUNNING TIME *)
IF xMBStr_CLR_MAX_PumpTime THEN
	xMBStr_CLR_MAX_PumpTime:= FALSE;
	xMB_MaxTime_ExtPump:= FALSE;
	wMBStr_ClearAck.10 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ############################################################################# *)
xMBRun_DOOR_DIS:= wMBRun_Disable.13;
xMBStop_DOOR_DIS:= wMBStop_Disable.13;

(* ############################################################################# *)
xMB_DOOR_DIS:= g_b_Flag_Door_DIS;
(* ###################################### *)
(* Door activation / deactivation *)
IF xMBRun_DOOR_DIS THEN
	xMBRun_DOOR_DIS:= FALSE;
	g_b_Flag_Door_DIS:= TRUE;
	TON_DoorClose_Dis(IN:= FALSE, PT:= , Q=> , ET=> );
	wMBRun_Disable.13 := FALSE;
END_IF
IF xMBStop_DOOR_DIS THEN
	xMBStop_DOOR_DIS:= FALSE;
	g_b_Flag_Door_DIS:= FALSE;
	TON_DoorClose_Dis(IN:= FALSE, PT:= , Q=> , ET=> );
	wMBStop_Disable.13 := FALSE;
END_IF

g_b_CloseAllDoor:= machine.io.in.CS40_FronDoorL AND machine.io.in.CS40_FronDoorR;

TON_DoorClose_Dis(IN:= g_b_Flag_Door_DIS AND g_b_CloseAllDoor, PT:= T#15S, Q=> , ET=> );
IF TON_DoorClose_Dis.Q THEN
	g_b_Flag_Door_DIS:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################### *)
IF xMBStr_CLR_Collision THEN
	xMBStr_CLR_Collision:= FALSE;
	xMB_NozzleColision:= FALSE;
	wMBStr_ClearAck.14 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBStr_ClrEndOfLiquid THEN
	xMBStr_ClrEndOfLiquid:= FALSE;
	xMB_EndOfLiquid:= FALSE;
	wMBStr_ClearAck.10 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################### *)
wCNT_CONST_L:= DINT_TO_WORD (constCounter);
wCNT_CONST_H:= DINT_TO_WORD (constCounter/16#FFFF);

IF machine.param.fl1_production THEN
wCNT_GOOD_L:= DINT_TO_WORD (userCounter);
wCNT_GOOD_H:= DINT_TO_WORD (userCounter/16#FFFF);
ELSIF machine.param.fl2_production THEN
	wCNT_GOOD_L:= DINT_TO_WORD (ETH_FL2ToFL1_UserCounter);
	wCNT_GOOD_H:= DINT_TO_WORD (ETH_FL2ToFL1_UserCounter/16#FFFF);
ELSE
	wCNT_GOOD_L:= DINT_TO_WORD (userCounter);
	wCNT_GOOD_H:= DINT_TO_WORD (userCounter/16#FFFF);
END_IF
	
IF machine.param.fl1_production THEN
	g_W_Performance_ALL:= wFillerPerformance;
ELSIF machine.param.fl2_production THEN
	g_W_Performance_ALL:= ETH_FL2ToFL1_wFillerPerformance;
ELSE
g_W_Performance_ALL:= wFillerPerformance;
END_IF
(* ###################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
