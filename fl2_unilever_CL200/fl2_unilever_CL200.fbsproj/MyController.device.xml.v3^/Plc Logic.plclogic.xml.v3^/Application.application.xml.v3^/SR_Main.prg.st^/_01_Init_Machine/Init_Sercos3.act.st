__METADATA__
{
  "v3Meta": {
    "objectGuid": "a3a92fe0-696f-47e3-9ad4-75c0e8579ffc",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Inicjalizacja napedow serwo na Sercosie3

// Wywolania cykliczne poza sekwencja case-ow

// Sekwencja inicjalizacji
CASE diInitSercos3State OF
	// -----------------------
	0: // Start init, Sercos to phase NRT (non-real-time communication, -1) to set nodes parameters
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;
		xInitSercos3Done := FALSE;
		xInitSercos3Error := FALSE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;
		IF g_xSercos3SimulatedMode THEN
			diInitSercos3State := 3000;
		ELSIF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.NRT THEN
			diInitSercos3State := 20;
		END_IF
(*
	// -----------------------
	5: // Sercos to phase CP2 
		etSercosPhaseSet := S3M.ET_SercosPhase.Phase2;
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;
		IF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Phase2 THEN
			diInitSercos3State := 10;
		ELSIF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Error THEN
			diInitSercos3State := 2000;
		END_IF
	// -----------------------	
	10: // Axis config for Velocity Mode (parameter can only be set in LXM32S when Sercos3 in CP2 or CP3 phase)
		// S-0-0033.0.0 := 2 - LXM32S Operating mode Cyclic Synchronous Velocity
		// Create structure/inferfaces varaibles for axes, due to lack of consistency in varisbles types in libs
		xSuccessSlave 		:= __QUERYINTERFACE(LXM32_RollersMotor_32U1, ifSercosDevAccess);
		IF xSuccessSlave THEN
			ifSlaveAxis		:= ifSercosDevAccess.SercosDevice.GetSercosSlaveHandle(); 
			diInitSercos3State := 11;
		ELSE
			diInitSercos3State := 2000; // Error
		END_IF
	// -----------------------			
	11: // Axis config for Velocity Mode (parameter can only be set in LXM32S when Sercos3 in CP2 or CP3 phase)
		// S-0-0033.0.0 := 2 - LXM32S Operating mode Cyclic Synchronous Velocity
		// Building IDN parameter number
		dwParameterIDNCoded := SERC.FC_BuildIDN(
							i_xP:= FALSE, // S/P parameter:, FALSE = S standard IDN, TRUE = P propreriary IDN 
							i_udiPS:= 0, 
							i_udiIDN:= 0033, 
							i_udiSI:= 0, 
							i_udiSE:= 0, 
							q_etResult=> etBuildIDNResult , 
							q_sResultMsg=> );
		IF etBuildIDNResult = SERC.ET_Result.Ok THEN 
			// diInitSercos3State := 12;
			diInitSercos3State := 15;
		ELSE
			diInitSercos3State := 2000; // Building IDN structure completed with error
		END_IF
		// skalowanie
		//DRV01_Traverse_Lxm32S.Scaling.PositionResolution := gc_lrTraverse_Resolution;
		//DRV01_Traverse_Lxm32S.Scaling.GearIn := gc_udiTraverse_GearIn;
		//DRV01_Traverse_Lxm32S.Scaling.GearOut := gc_udiTraverse_GearOut;
		// typ osi: liniowa bez software-owych limitow
		//DRV01_Traverse_Lxm32S.Axis.SetAxisTypeLinearWithoutLimits(
		//						q_xError => ,
		//						q_etResult => );
		// typ osi: liniowa z software-owymi limitami
		(*
		C1_Axis.Axis.SetAxisTypeLinearWithLimits(
								i_lrNegativeDirectionLimit := -10.0,
								i_lrPositiveDirectionLimit := 1000.0,
								q_xError => ,
								q_etResult => );
		*)
	// -----------------------	
	12: // Writing parameter IDN to axis config for Velocity Mode (parameter can only be set in LXM32S when Sercos3 in CP2 or CP3 phase)
		// S-0-0033.0.0 := 2 - LXM32S Operating mode Cyclic Synchronous Velocity
		// Writing parameter process
		dwParamIDNWriteData := 2; // S-0-0033.0.0 := 2
		fbWriteIDN(
			i_etSVCAccessMode:= S3M.ET_ServicChannelAccessingMode.TopoAddress, 
			i_xExecute:= TRUE, 
			i_uiTopologicalAddress:= LXM32_RollersMotor_32U1.Identification.SercosAddress, 
			i_stSlave:= ifSlaveAxis, 
			i_dwParameterIdn:= dwParameterIDNCoded, 
			i_pbDataPointer:= ADR(dwParamIDNWriteData), 
			i_uiDataLength:= SIZEOF(dwParamIDNWriteData), 
			i_timTimeOut:= , 
			q_xDone=> , 
			q_xError=> , 
			q_diErrorId=> , 
			q_xActive=> );
		IF fbWriteIDN.q_xDone THEN 
			diInitSercos3State := 13;
		ELSIF fbWriteIDN.q_xError THEN
			diInitSercos3State := 2000; // write IDN paramater with error
		END_IF
	// -----------------------	
	13: // Writing parameter IDN to axis config for Velocity Mode (parameter can only be set in LXM32S when Sercos3 in CP2 or CP3 phase)
		// Clear execute input
		fbWriteIDN(
			i_etSVCAccessMode:= S3M.ET_ServicChannelAccessingMode.TopoAddress, 
			i_xExecute:= FALSE, 
			i_uiTopologicalAddress:= LXM32_RollersMotor_32U1.Identification.SercosAddress, 
			i_stSlave:= ifSlaveAxis, 
			i_dwParameterIdn:= dwParameterIDNCoded, 
			i_pbDataPointer:= ADR(dwParamIDNWriteData), 
			i_uiDataLength:= SIZEOF(dwParamIDNWriteData), 
			i_timTimeOut:= , 
			q_xDone=> , 
			q_xError=> , 
			q_diErrorId=> , 
			q_xActive=> );
		diInitSercos3State := 15;
	// -----------------------
	15: // Writing parameter IDN to axis config for Velocity Mode (parameter can only be set in LXM32S when Sercos3 in CP2 or CP3 phase)
		// Read previously written parameter to control if parameter was changed by writing process
		// Reading parameter IDN process
		// diExecProcCommandAsynchResult := S3M.FC_ExecuteProcedureCommandAsync(i_uiTopologicalAddress:= LXM32_RollersMotor_32U1.Identification.TopologyAddress, i_dwParameterIdn:= dwParameterIDNCoded);
		// diExecProcCommandAsynchViaHandleResult := S3M.FC_ExecuteProcedureCommandAsyncViaHandle(i_stSlave:= ifSlaveAxis, i_dwParameterIdn:= dwParameterIDNCoded);
		IF diExecProcCommandAsynchResult = 0 OR g_xTestBit01 THEN
			fbReadIDN(
				i_etSVCAccessMode:= S3M.ET_ServicChannelAccessingMode.TopoAddress,
				// i_etSVCAccessMode:= S3M.ET_ServicChannelAccessingMode.SlaveHandle, 
				i_xExecute:= TRUE, 
				i_uiTopologicalAddress:= LXM32_RollersMotor_32U1.Identification.TopologyAddress, 
				i_stSlave:= ifSlaveAxis, 
				i_dwParameterIdn:= dwParameterIDNCoded, 
				i_usParameterElement:= , 
				i_pbDataPointer:= ADR(dwParamIDNReadData), 
				i_uiDataLength:= SIZEOF(dwParamIDNReadData), 
				i_timTimeOut:= , 
				q_xDone=> , 
				q_xError=> , 
				q_diErrorId=> , 
				q_xActive=> );
			IF fbReadIDN.q_xDone THEN 
				diInitSercos3State := 16;
			ELSIF fbWriteIDN.q_xError THEN
				diInitSercos3State := 2000; // write IDN paramater with error
			END_IF
		END_IF			
	// -----------------------
	16: // Writing parameter IDN to axis config for Velocity Mode (parameter can only be set in LXM32S when Sercos3 in CP2 or CP3 phase)
		// Read previously written parameter to control if parameter was changed by writing process
		// Read clear execute
		fbReadIDN(
			i_etSVCAccessMode:= S3M.ET_ServicChannelAccessingMode.TopoAddress, 
			i_xExecute:= FALSE, 
			i_uiTopologicalAddress:= LXM32_RollersMotor_32U1.Identification.SercosAddress, 
			i_stSlave:= ifSlaveAxis, 
			i_dwParameterIdn:= dwParameterIDNCoded, 
			i_usParameterElement:= , 
			i_pbDataPointer:= ADR(dwParamIDNReadData), 
 			i_uiDataLength:= SIZEOF(dwParamIDNReadData), 
			i_timTimeOut:= , 
			q_xDone=> , 
			q_xError=> , 
			q_diErrorId=> , 
			q_xActive=> );
		diInitSercos3State := 20;
		*)
	// -----------------------
	20: // Sercos to operational phase CP4 (phase 4) 
		etSercosPhaseSet := S3M.ET_SercosPhase.Phase4;
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;
		IF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Phase4 THEN
			diInitSercos3State := 100;
		ELSIF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Error THEN
			diInitSercos3State := 2000;
		END_IF
	// -----------------------		
	100: // Init done successfully  
		xInitSercos3Done := TRUE;
	// -----------------------		
	2000: // Init done with error  
		xInitSercos3Done := FALSE;
		xInitSercos3Error := TRUE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;
	// -----------------------		
	3000: // Init done when simulated devices  
		xInitSercos3Done := TRUE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;

END_CASE



(*
_DCOMopmd_act Active operating mode
-6 / Manual Tuning / Autotuning: ManualTuning / Autotuning
-3 / Motion Sequence: Motion Sequence
-2 / Electronic Gear: Electronic Gear
-1 / Jog: Jog
0 / Reserved: Reserved
1 / Profile Position: Profile Position
3 / Profile Velocity: Profile Velocity
4 / Profile Torque: Profile Torque
6 / Homing: Homing
7 / Interpolated Position: Interpolated Position
8 / Cyclic Synchronous Position: Cyclic Synchronous Position
9 / Cyclic Synchronous Velocity: Cyclic Synchronous Velocity
10 / Cyclic Synchronous Torque: Cyclic Synchronous Torque
Type: Signed decimal - 2 bytes
unit, min, default, max: -, -6, -, 10
INT16
R/-
--
Modbus 6920
IDN P-0-3027.0.4

-------------------
DCOMopmode Operating mode
-6 / Manual Tuning / Autotuning: Manual Tuning or Autotuning
-1 / Jog: Jog
0 / Reserved: Reserved
6 / Homing: Homing
8 / Cyclic Synchronous Position: Cyclic Synchronous Position
9 / Cyclic Synchronous Velocity: Cyclic Synchronous Velocity
10 / Cyclic Synchronous Torque: Cyclic Synchronous Torque
Type: Signed decimal - 2 bytes
Write access: CP2, CP3, CP4
Changed settings become active immediately.
unit, min, default, max: -, -6, -, 10
INT16
R/W
--
Modbus 6918
IDN P-0-3027.0.3


-----------------
DEVcmdinterf
ConF → ACGnonE
dEVC
Specification of the control mode
2 / Fieldbus Control Mode / FbuS : Fieldbus control mode
Type: Unsigned decimal - 2 bytes
Write access: CP2, CP3, CP4
Setting can only be changed if power stage is disabled.
Changed settings become active the next time the product is switched on.
unit, min, default, max: ----
UINT16
R/W
per.
-
Modbus 1282
IDN P-0-3005.0.1
10 Parameters LXM32S
426

*)

