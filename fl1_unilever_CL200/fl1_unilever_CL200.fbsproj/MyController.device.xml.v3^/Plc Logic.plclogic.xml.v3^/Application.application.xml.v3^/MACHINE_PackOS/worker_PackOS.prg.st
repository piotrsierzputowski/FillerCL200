__METADATA__
{
  "v3Meta": {
    "objectGuid": "24ba9e6f-c568-4920-a245-642c69242b28",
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
PROGRAM worker_PackOS
VAR

	xInitPackOS	: BOOL;
	indx		: INT;
	distepExeption: DINT:= 0;
	exeptionStr	 : STRING;
	exceptionData: alrData;
	iny : INT;
	
	tmpID	: DINT;
	tmp1ID	: DINT;
	tmp2ID	: DINT;
	tmp3ID	: DINT;
	tmp4ID	: DINT;
	xErrCheck: BOOL;
	
	blockedDelay : TON;
	starvedDelay : TON;
	
	TON_Trig	: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
worker_alrArray ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF (NOT xInitPackOS) THEN
	FOR iny:=0 TO MAX_INTERLOCK_NUM_1 DO
		MachinePackTag.Status.MaterialInterlock[iny]:= TRUE;	
	END_FOR
	xInitPackOS:= TRUE;
END_IF

(* ###################################################################################################################### *)
MachineDescriptor.Class := EXTENDED;
MachineDescriptor.Version := '1.0.0';
MachineDescriptor.Typ := FILLER;
MachineDescriptor.Config := 'fl_unilever_3985 FL1';
MachineDescriptor.MaterialInterlock[0] := 'Liquid';
MachineDescriptor.MaterialInterlock[1] := 'Container empty';
MachineDescriptor.MaterialInterlock[2] := 'Bottle';

	
FOR indx:=0 TO PARAMETERS_NUM_1 DO
	PackTag.Status.Parameter[indx].ID := 0; 
	PackTag.Status.Parameter[indx].Name := '0';
	PackTag.Status.Parameter[indx].Unit := '[0]';
END_FOR;
indx := 0;	

(* ###################################################################################################################### *)
MachinePackTag.Admin.ProdProcessedCount[0].ID 		:= 0;
MachinePackTag.Admin.ProdProcessedCount[0].Name		:= 'User counter';
MachinePackTag.Admin.ProdProcessedCount[0].Unit		:= 'pcs';
MachinePackTag.Admin.ProdProcessedCount[0].Count	:= userCounter;
MachinePackTag.Admin.ProdProcessedCount[0].AccCount	:= constCounter;

MachinePackTag.Admin.ProdDefectiveCount[0].ID		:= 0;
MachinePackTag.Admin.ProdDefectiveCount[0].Name		:= 'User reject counter';
MachinePackTag.Admin.ProdDefectiveCount[0].Unit		:= 'pcs';
MachinePackTag.Admin.ProdDefectiveCount[0].Count	:= userBadCounter;
MachinePackTag.Admin.ProdDefectiveCount[0].AccCount	:= userBadCounter;

(* ###################################################################################################################### *)
MachinePackTag.Status.MachSpeed			:= 170.0;
IF machine.packML_u2.state.workState.execute OR machine.packML_u2.state.workState.starting OR 
	machine.packML_u2.state.workState.completing OR machine.packML_u2.state.workState.stopping OR 
		machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended THEN
	MachinePackTag.Status.CurMachSpeed		:= rGlobalFillerPerformance;//WORD_TO_REAL (wFillerPerformance);
ELSE
	MachinePackTag.Status.CurMachSpeed		:= 0.0;//WORD_TO_REAL (wFillerPerformance);
END_IF
MachinePackTag.Status.UnitModeCurrent	:= machine.packML_u2.state.workMode.nMode;
MachinePackTag.Status.StateCurrent		:= machine.packML_u2.state.workState.nState;

(* ###################################################################################################################### *)
MachinePackTag.Status.EquipmentInterlock.Blocked	:= blockedDelay.Q;
MachinePackTag.Status.EquipmentInterlock.Starved	:= starvedDelay.Q;

MachinePackTag.Status.MaterialInterlock[0]	:= (NOT xMBHoldUp_TankLowLevel);
MachinePackTag.Status.MaterialInterlock[1]	:= TRUE;//(NOT wMBInfoZator_QueOpakMFill);
MachinePackTag.Status.MaterialInterlock[2]	:= TRUE;//(NOT wMBInfoZator_ContainerEmpty);

MachinePackTag.Status.MaterialInterlocked	:= CheckTable(MachinePackTag.Status.MaterialInterlock);

(* ###################################################################################################################### *)
CASE distepExeption OF
	
0:
IF machine.state.globalAlarm  THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 10;	
ELSIF machine.packML_u2.state.workState.stopping THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 600;
ELSIF machine.packML_u2.state.workState.aborted AND (NOT machine.state.globalAlarm) THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 600;
ELSIF ETH_MCToFl.transparentMode THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 700;
END_IF

10:
IF ((wMBErr0 AND 16#EFFE) <> 0) THEN
	xErrCheck:= TRUE;
ELSE
	xErrCheck:= FALSE;
END_IF


//IF ((wMBErr0 AND 16#EFFE) <> 0) THEN
IF xErrCheck THEN
	exceptionData:= AlarmsFiller_400003 (R41003);
	distepExeption:= 500;
ELSE
	distepExeption:= 20;	
END_IF

20:
IF (wMBErr1 <> 0) 				THEN	
	exceptionData:= AlarmsFiller_400004 (R41004);
	distepExeption:= 500;		
ELSE
	distepExeption:= 30;
END_IF

30:
IF (wMBErr2 <> 0) 				THEN	
	exceptionData:= AlarmsFiller_400005 (R41005);
	distepExeption:= 500;	
ELSE
	distepExeption:= 40;
END_IF

40:
IF (wMBErr3 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400006 (R41006);
	distepExeption:= 500;
ELSE	
	distepExeption:= 50;	
END_IF

50:
IF (wMBErr4 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400007 (R41007);
	distepExeption:= 500;
ELSE	
	distepExeption:= 60;	
END_IF

60:
IF (wMBErr5 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400008 (R41008);
	distepExeption:= 500;
ELSE	
	distepExeption:= 70;	
END_IF

70:
IF (wMBErr6 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400009 (R41009);
	distepExeption:= 500;
ELSE	
	distepExeption:= 80;	
END_IF

80:
IF (wMBErr7 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400010 (R41010);
	distepExeption:= 500;
ELSE	
	distepExeption:= 90;	
END_IF

90:
IF (wMBErr8 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400011 (R41011);
	distepExeption:= 500;
ELSE	
	distepExeption:= 100;	
END_IF

100:
IF (wMBErr9 <> 0) 				THEN
	exceptionData:= AlarmsFiller_400012 (R41012);
	distepExeption:= 500;
ELSE	
	distepExeption:= 110;	
END_IF

110:
IF (g_W_Tank_MBErr0 <> 0) 				THEN
	exceptionData:= AlarmsTank_403003 (R403003);
	distepExeption:= 500;
ELSE	
	distepExeption:= 120;	
END_IF

120:
IF (g_W_Tank_MBErr1 <> 0) 				THEN
	exceptionData:= AlarmsTank_403004 (R403004);
	distepExeption:= 500;
ELSE	
	distepExeption:= 130;	
END_IF

130:
IF (g_W_Tank_MBErr2 <> 0) 				THEN
	exceptionData:= AlarmsTank_403005 (R403005);
	distepExeption:= 500;
ELSE	
	distepExeption:= 140;	
END_IF

140:
IF (g_W_Tank_MBErr3 <> 0) 				THEN
	exceptionData:= AlarmsTank_403006 (R403006);
	distepExeption:= 500;
ELSE	
	distepExeption:= 150;	
END_IF



IF (exceptionData.strException = '') THEN
	exeptionStr:= 'Filler A00  Dosing module error';
	exceptionData.dExceptionID:= 0;
END_IF
distepExeption:= 500;



500:
MachinePackTag.Admin.StopReason.ID:= exceptionData.dExceptionID; //StopReasonIDCalc(wMBErr0, wMBErr1, wMBErr2, wMBErr3, 0, 0, 0, 0, 0, 0);
MachinePackTag.Admin.StopReason.Category:= ALARM;
MachinePackTag.Admin.StopReason.Message:= exceptionData.strException;
MachinePackTag.Admin.StopReason.Trigger:= TRUE;
MachinePackTag.Admin.StopReason.DateTime := PackML.FC_GetDateTimeAsArray();	
distepExeption:= 510;

510:
IF (NOT machine.state.globalAlarm) AND (machine.packML_u2.state.workState.execute OR 
	machine.packML_u2.state.workState.suspended OR machine.packML_u2.state.workState.held) THEN
	MachinePackTag.Admin.StopReason.Trigger:= FALSE;
	MachinePackTag.Admin.StopReason.AckDateTime := PackML.FC_GetDateTimeAsArray();
	MachinePackTag.Admin.StopReason.Message:= '';
	MachinePackTag.Admin.StopReason.ID:= 0;
	distepExeption:= 0;	
END_IF


600:
MachinePackTag.Admin.StopReason.ID:= 999;
MachinePackTag.Admin.StopReason.Category:= PML_CategoryBasicType.ALARM;
MachinePackTag.Admin.StopReason.Message:= 'Stopping by operator';
MachinePackTag.Admin.StopReason.Trigger:= TRUE;
MachinePackTag.Admin.StopReason.DateTime := PackML.FC_GetDateTimeAsArray();
TON_Trig(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_Trig.Q) THEN
	distepExeption:= 610;
END_IF


610:
TON_Trig(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF machine.state.globalAlarm THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 10;
ELSIF (machine.packML_u2.state.workState.execute OR machine.packML_u2.state.workState.suspended OR
		machine.packML_u2.state.workState.held) AND TON_Trig.Q AND machine.param.fl1_production THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 620;
ELSIF  TON_Trig.Q AND (NOT machine.param.fl1_production) THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 620;
END_IF

620:
MachinePackTag.Admin.StopReason.Trigger:= FALSE;
MachinePackTag.Admin.StopReason.ID:= 0;
MachinePackTag.Admin.StopReason.AckDateTime := PackML.FC_GetDateTimeAsArray();	
MachinePackTag.Admin.StopReason.Message:= '';
distepExeption:= 0;	


700:
MachinePackTag.Admin.StopReason.ID:= 998;
MachinePackTag.Admin.StopReason.Category:= PML_CategoryBasicType.ALARM;
MachinePackTag.Admin.StopReason.Message:= 'Simulation mode';
MachinePackTag.Admin.StopReason.Trigger:= TRUE;
MachinePackTag.Admin.StopReason.DateTime := PackML.FC_GetDateTimeAsArray();
TON_Trig(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_Trig.Q) THEN
	distepExeption:= 710;
END_IF


710:
TON_Trig(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF machine.state.globalAlarm THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 10;
ELSIF (machine.packML_u2.state.workState.execute OR machine.packML_u2.state.workState.suspended OR
		machine.packML_u2.state.workState.held) AND (NOT ETH_MCToFl.transparentMode) AND TON_Trig.Q THEN
	exeptionStr:= '';
	exceptionData.strException:= '';
	distepExeption:= 720;
END_IF

720:
MachinePackTag.Admin.StopReason.Trigger:= FALSE;
MachinePackTag.Admin.StopReason.ID:= 0;
MachinePackTag.Admin.StopReason.AckDateTime := PackML.FC_GetDateTimeAsArray();	
MachinePackTag.Admin.StopReason.Message:= '';
distepExeption:= 0;	


END_CASE



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)	



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)	
simPackML(
	Enable:= TRUE, 
	StartCmd:= fillerMachine.fillerModule.state.done, 					//  trigger cyklu 
	OperatorConditions:= (NOT xMB_FirstCycle),										// machine.state.emergencyDelayed,   caps refill 
	ProductsDoneInOneCycle:= 8, 
	PackTagIn:= MachinePackTag, 
	PackTagOut:= PackTag);	

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
PackTag.Status.Parameter[0].ID:= 1;
PackTag.Status.Parameter[0].Name:= 'xMBPar_FillerON';
PackTag.Status.Parameter[0].Unit:= '';
PackTag.Status.Parameter[0].Value:= BOOL_TO_REAL (xMBPar_FillerON);

PackTag.Status.Parameter[1].ID:= 2;
PackTag.Status.Parameter[1].Name:= 'xMBPar_DosingON';
PackTag.Status.Parameter[1].Unit:= '';
PackTag.Status.Parameter[1].Value:= BOOL_TO_REAL (xMBPar_DosingON);

PackTag.Status.Parameter[2].ID:= 3;
PackTag.Status.Parameter[2].Name:= 'MainDose';
PackTag.Status.Parameter[2].Unit:= 'ml';
PackTag.Status.Parameter[2].Value:= WORD_TO_REAL(wMB_Plc_MainDose)/10000;

PackTag.Status.Parameter[3].ID:= 4;
PackTag.Status.Parameter[3].Name:= 'InitialDose';
PackTag.Status.Parameter[3].Unit:= '%';
PackTag.Status.Parameter[3].Value:= WORD_TO_REAL(wMB_Plc_InitialDose)/10000;

PackTag.Status.Parameter[4].ID:= 5;
PackTag.Status.Parameter[4].Name:= 'MainDose';
PackTag.Status.Parameter[4].Unit:= '%';
PackTag.Status.Parameter[4].Value:= WORD_TO_REAL(wMB_Plc_MainDose)/10000;

PackTag.Status.Parameter[5].ID:= 6;
PackTag.Status.Parameter[5].Name:= 'Pressure in tank';
PackTag.Status.Parameter[5].Unit:= 'Bar';
PackTag.Status.Parameter[5].Value:= rPressureMeasureBuffertank_Bar;

PackTag.Status.Parameter[6].ID:= 7;
PackTag.Status.Parameter[6].Name:= 'Level in tank';
PackTag.Status.Parameter[6].Unit:= 'L';
PackTag.Status.Parameter[6].Value:= rVolumeMeasureBuffertank_L;

IF machine.packML_u2.state.workState.execute OR machine.packML_u2.state.workState.suspended OR machine.packML_u2.state.workState.held THEN
	IF NOT machine.state.readyForPickPlace THEN
		blockedDelay(IN:=TRUE, PT:=T#8S);
	ELSE
		blockedDelay(IN:=FALSE, PT:=T#0S);
	END_IF
	IF machine.state.startDosing OR machine.state.readyForPickPlace THEN
		blockedDelay(IN:=FALSE, PT:=T#0S);
	END_IF
	IF ((NOT machine.TankBuffer.state.tankLowLevel) OR machine.TankBuffer.state.tankEmpty OR (NOT machine.tankPressure.state.xPressureValueOk) OR
		ETH_PackMLToFl_MCpackMLState.aborted OR ETH_PackMLToFl_MCpackMLState.complete OR ETH_PackMLToFl_MCpackMLState.idle OR
			ETH_PackMLToFl_MCpackMLState.stopped) THEN
		starvedDelay(IN:=TRUE, PT:=T#20S);
	ELSE
		starvedDelay(IN:=FALSE, PT:=T#0S);
	END_IF

ELSE
	blockedDelay(IN:=FALSE, PT:=T#0S);
	starvedDelay(IN:=FALSE, PT:=T#0S);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)	
FillerPackTag.Status.MachSpeed						:= machine.preformanceFiller.main.state.avr_OneCycle;
FillerPackTag.Status.CurMachSpeed					:= machine.preformanceFiller.main.state.oneCycle;
FillerPackTag.Status.EquipmentInterlock_BlockedTime	:= machine.state.blockedTime/1000;
FillerPackTag.Status.EquipmentInterlock_StarvedTime	:= machine.state.starvedTime/1000;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)	
