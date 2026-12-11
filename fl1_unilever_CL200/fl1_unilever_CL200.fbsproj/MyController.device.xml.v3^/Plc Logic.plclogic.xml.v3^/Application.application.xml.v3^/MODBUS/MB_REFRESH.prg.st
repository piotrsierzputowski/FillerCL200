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
VAR
	R_TRIG_1: R_TRIG;
	R_TRIG_2: R_TRIG;

	TON_FiltrPressStartMFill: TON;
	TON_FiltrPressStartZx: TON;
	TON_FiltrForPressKeyStartMFill: TON;
	TON_FiltrForPressKeyStartZx: TON;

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
xMBStr_Clr_Buf_BAD				:= R40050.0;
xMBStr_Clr_Cnt					:= R40050.1;
xMBStr_Clr_Cnt_BAD				:= R40050.2;
xMBStr_START_Rcv				:= R40050.3;
xMBStr_PLC_EN					:= R40050.4;
xMBStr_PLC_DIS					:= R40050.5;
xMBStr_HMI_OK					:= R40050.6;
xMBStr_Clr_ZakrOFF_Info			:= R40050.7;
xMBStr_Clr_Err_Z5				:= R40050.9;
xMBStr_ClrEndOfLiquid			:= R40050.10;
xMBStr_CLR_MAX_CzasPompy		:= R40050.11;
xMBStr_CLR_QUE					:= R40050.12;
xMBStr_CLR_Kolizja				:= R40050.14;
xMBStr_CLR_Cnt_Zakr				:= R40050.15;


(* ###################################################################################################################### *)
xMBStr_Clr_Cnt_Zx				:= R40550.1;
xMBStr_PLC_EN_Zx				:= R40550.4;
xMBStr_PLC_DIS_Zx				:= R40550.5;
xMBStr_Clr_Cnt_Z12				:= R40550.6;


(* ###################################################################################################################### *)
xMBStr_SkipTrawersingCycleMax	:= R40051.14;
xMBStr_ClrTrawersingCycleMax	:= R40051.15;

IF xMBStr_SkipTrawersingCycleMax THEN
	xMBStr_SkipTrawersingCycleMax:= FALSE;
	xMB_TrawersingCycleMax:= FALSE;
	R40051:= R40051 AND ( 2#1011_1111_1111_1111);
END_IF


IF xMBStr_ClrTrawersingCycleMax THEN
	xMBStr_ClrTrawersingCycleMax:= FALSE;
	xMB_TrawersingCycleMax:= FALSE;
	trawersingCycleCounter:= 0;
	R40051:= R40051 AND ( 2#0111_1111_1111_1111);
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Status  ZATOR *)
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
		
(*TON_CheckOvrPaxFeeder(IN:= (NOT ETH_Cap1ToFl1_OutputEmpty) AND ETH_Cap1ToFl1.conveyor, PT:= T#4S, Q=> , ET=> );
xCheckProdBeforeFiller:= machine.state.active AND ETH_PackMLToFl1_MCpackMLState.execute AND (NOT xMBHoldUp_Overflow) AND (NOT ETH_MCToFl1_SDI_In.Start[0]);
TON_CheckProdBeforeFiller (IN:= xCheckProdBeforeFiller, PT:= T#90S, Q=> , ET=> );
xCheckProdBeforeFiller:= machine.state.active AND ETH_PackMLToFl1_MCpackMLState.execute AND (NOT xMBHoldUp_Overflow) AND (NOT ETH_MCToFl1_SDI_In.Start[0]);
TON_CheckProdBeforeFiller (IN:= xCheckProdBeforeFiller, PT:= T#90S, Q=> , ET=> );
xCheckProdBeforeFiller:= machine.state.active AND ETH_PackMLToFl1_MCpackMLState.execute AND (NOT xMBHoldUp_Overflow) AND (NOT ETH_MCToFl1_SDI_In.Start[0]);
TON_CheckProdBeforeFiller (IN:= xCheckProdBeforeFiller, PT:= T#90S, Q=> , ET=> );
END_IF*)

//wMBInfoZator_PushingSensor:= FALSE;

xMBRun_ConfirmUNSBlock			:= R40061.0;

IF xMBRun_ConfirmUNSBlock  THEN
	xMBRun_ConfirmUNSBlock:= FALSE;
	xMB_UNS_Block:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1110);
END_IF;

IF (NOT uns_blockTag) THEN
	xMB_UNS_Block:= FALSE;
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStr_StartProduction				:= R40051.6;

xMB_StartProduction:= machine.state.startProduction;
(* ############################################################ *)
IF xMBStr_StartProduction  THEN
	xMBStr_StartProduction:= FALSE;
	machine.state.startProduction:= TRUE;
	R40051:= R40051 AND ( 2#1111_1111_1011_1111);
END_IF;


(* ###################################################################################################################### *)
xMBStr_EndProd					:= R40051.7;

xMBEndProd:= machine.state.finishProduction;
(* ############################################################ *)
IF xMBStr_EndProd  THEN
	xMBStr_EndProd:= FALSE;
	xEndProdPushed:= FALSE;
	machine.state.finishProduction:= TRUE;
	wCycleEndProd:= 8;
	iCnt_MaxToStopProd:= WORD_TO_INT (g_W_MaxCycleToStop);
	R40051:= R40051 AND ( 2#1111_1111_0111_1111);
END_IF;

(* ###################################################################################################################### *)
xMBStr_CancelOrder:= R40051.12;
(* ###################################################################################################################### *)
IF xMBStr_CancelOrder  THEN
	xMBStr_CancelOrder:= FALSE;
	//ETH_FillerToProcesOrder_Cancel:= TRUE;
	R40051:= R40051 AND ( 2#1110_1111_1111_1111);
END_IF;

(*TON_PulseCancel(IN:= ETH_FillerToProcesOrder_Cancel, PT:= T#2S, Q=> , ET=> );
IF TON_PulseCancel.Q THEN
	ETH_FillerToProcesOrder_Cancel:= FALSE;	
END_IF*)

(* ###################################################################################################################### *)
xMBStr_EmptingPipeAfterFinish		:= R40052.0;
xMBStr_NoEmptingPipeAfterFinish		:= R40052.1;

xMB_EmptingPipeAfterFinish:= machine.actOrderParam.emtingTankAfterEndOrder;
(* ###################################################################################################################### *)
IF xMBStr_EmptingPipeAfterFinish  THEN
	xMBStr_EmptingPipeAfterFinish:= FALSE;
	machine.actOrderParam.emtingTankAfterEndOrder:= TRUE; 
	R40052:= R40052 AND ( 2#1111_1111_1111_1110);
END_IF;

IF xMBStr_NoEmptingPipeAfterFinish  THEN
	xMBStr_NoEmptingPipeAfterFinish:= FALSE;
	machine.actOrderParam.emtingTankAfterEndOrder:= FALSE;  
	R40052:= R40052 AND ( 2#1111_1111_1111_1101);
END_IF;


(* ###################################################################################################################### *)
xMBStr_ClrMainCounter				:= R40052.2;

IF xMBStr_ClrMainCounter  THEN
	xMBStr_ClrMainCounter:= FALSE;
 	machine.state.mainCounter:= 0;
	machine.actOrderParam.diCnt_ToProduce:= 0;
	R40052:= R40052 AND ( 2#1111_1111_1111_1011);
END_IF;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
TON_FiltrPressStartMFill (IN:= xIn_KeyStart, PT:= T#100MS, Q=> , ET=> );

(* ###################################################################################################################### *)
xMB_Z7_Active:= ETH_Cap1ToFl.ready;
xMB_MFill_Active_Zx:= g_b_Zn_PRACA_EN;

(* ###################################################################################################################### *)
(* ###################################### *)
(* Ustawianie znacznika PRACA Enable *)
IF xMBStr_PLC_EN  THEN
	xMBStr_PLC_EN:= FALSE;
	g_b_Zn_PRACA_EN:= TRUE;
	R40050:= R40050 AND ( 2#1111_1111_1110_1111);
END_IF;

(* ###################################### *)
(* Kasowanie znacznika PRACA Enable *)
IF xMBStr_PLC_DIS  THEN
	xMBStr_PLC_DIS:= FALSE;
	g_b_Zn_PRACA_EN:= FALSE;
	R40050:= R40050 AND ( 2#1111_1111_1101_1111);
END_IF;

(* ###################################################################################################################### *)
(* ###################################### *)
TON_FiltrForPressKeyStartMFill (IN:= xIn_KeyStart, PT:= T#100ms, Q=> , ET=> );
(* Ustawianie znacznika wcisniecia klawicsza START - Dozownik*)
R_TRIG_1(CLK:= (TON_FiltrForPressKeyStartMFill.Q  ) , Q=> );
IF R_TRIG_1.Q THEN
	xMB_START:= TRUE;
END_IF

(* ###################################### *)
(* ###################################### *)
(* Znacznik odebrania wcisniecia START przez HMI *)
IF xMBStr_START_Rcv THEN
	xMB_START:= FALSE;
	xMBStr_START_Rcv:= FALSE;
	R40050:= R40050 AND ( 2#1111_1111_1111_0111);
END_IF

(* ###################################################################################################################### *)
(* ###################################### *)
(* Znacznik  - kasowanie licznika *)
IF xMBStr_CLR_Cnt THEN
	xMBStr_CLR_Cnt:= FALSE;
	userCounter:= 0;
	R40050:= R40050 AND ( 2#1111_1111_1111_1101);
END_IF

(* ###################################################################################################################### *)
(* ###################################### *)
(* Kasowanie okna MAX CZAS PRACY POMPY *)
IF xMBStr_CLR_MAX_CzasPompy THEN
	xMBStr_CLR_MAX_CzasPompy:= FALSE;
	xMB_Max_Czas_Pompy_Zewn:= FALSE;
	R40050:= R40050 AND ( 2#1111_1011_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ############################################################################# *)
xMBRun_DOOR_DIS:= R40059.13;
xMBStop_DOOR_DIS:= R40060.13;

(* ############################################################################# *)
xMB_DOOR_DIS:= g_b_Zn_Drzwi_DIS;
(* ###################################### *)
(* Aktywacja / deaktywacja drzwi *)
IF xMBRun_DOOR_DIS THEN
	xMBRun_DOOR_DIS:= FALSE;
	g_b_Zn_Drzwi_DIS:= TRUE;
	TON_DoorClose_Dis(IN:= FALSE, PT:= , Q=> , ET=> );
	R40059:= R40059 AND ( 2#1101_1111_1111_1111);
END_IF
IF xMBStop_DOOR_DIS THEN
	xMBStop_DOOR_DIS:= FALSE;
	g_b_Zn_Drzwi_DIS:= FALSE;
	TON_DoorClose_Dis(IN:= FALSE, PT:= , Q=> , ET=> );
	R40060:= R40060 AND ( 2#1101_1111_1111_1111);
END_IF

g_b_CloseAllDoor:= xIn_CS40_FronDoorL AND xIn_CS40_FronDoorR;

TON_DoorClose_Dis(IN:= g_b_Zn_Drzwi_DIS AND g_b_CloseAllDoor, PT:= T#15S, Q=> , ET=> );
IF TON_DoorClose_Dis.Q THEN
	g_b_Zn_Drzwi_DIS:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################### *)
IF xMBStr_CLR_Kolizja THEN
	xMBStr_CLR_Kolizja:= FALSE;
	xMB_NozzleColision:= FALSE;
	R40050:= R40050 AND ( 2#1011_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBStr_ClrEndOfLiquid THEN
	xMBStr_ClrEndOfLiquid:= FALSE;
	xMB_EndOfLiquid:= FALSE;
	R40050:= R40050 AND ( 2#1111_1011_1111_1111);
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
	
//g_W_Wydajnosc_ALL:= wFillerPerformance * 60;
IF machine.param.fl1_production THEN
	g_W_Wydajnosc_ALL:= wFillerPerformance;
ELSIF machine.param.fl2_production THEN
	g_W_Wydajnosc_ALL:= ETH_FL2ToFL1_wFillerPerformance;
ELSE
g_W_Wydajnosc_ALL:= wFillerPerformance;
END_IF
(* ###################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
