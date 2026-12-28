__METADATA__
{
  "v3Meta": {
    "objectGuid": "d5813dd0-a16c-4334-bc7d-9006d63644b5",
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
PROGRAM work_ethIP_mc_out
(*
	Purpose     : Writes filler and rotator status, PackML states/acks, product OK words and counters to EtherNet/IP output words for the MC.
	Called from : work_ethIP_mc_io
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
// FIL-75: MC knows modes 0-3 only, Emptying (4) is sent as Stop (3)
ETH_FLToMC_FillingMode				:= MIN(machine.param.fl1_workMode, 3);
ETH_FLToMC_uns_blockTag			:= uns_blockTag;

(* ###################################################################################################################### *)
qwEthernetIP_QW0.0:=				ETH_FLToMC.work;
qwEthernetIP_QW0.1:=				ETH_FLToMC.watchdog;
qwEthernetIP_QW0.2:=				ETH_FLToMC.estopStatus;
qwEthernetIP_QW0.3:=				ETH_FLToMC.guardStatus;
qwEthernetIP_QW0.4:=				ETH_FLToMC.initializationStatus;
qwEthernetIP_QW0.5:=				ETH_FLToMC.initializationRunning;
qwEthernetIP_QW0.6:=				ETH_FLToMC.ready;
qwEthernetIP_QW0.7:=				ETH_FLToMC.firstRun;

qwEthernetIP_QW0.8:=				ETH_FLToMC.active;
qwEthernetIP_QW0.9:=				ETH_FLToMC.globalAlarm;
qwEthernetIP_QW0.10:=				ETH_FLToMC.alarmStopNextMachine;
qwEthernetIP_QW0.11:=				ETH_FLToMC.stoping;
qwEthernetIP_QW0.12:=				ETH_FLToMC.manualMode;
qwEthernetIP_QW0.13:=				ETH_FLToMC.clearing;
qwEthernetIP_QW0.14:=				ETH_FLToMC.finishProduction;
qwEthernetIP_QW0.15:=				ETH_FLToMC.transparentMode;

qwEthernetIP_QW1.0:= 				ETH_FLToMC.keyStart;
qwEthernetIP_QW1.1:= 				ETH_FLToMC.keyStop;
qwEthernetIP_QW1.2:= 				ETH_FLToMC.keyReset;

qwEthernetIP_QW1.8:=				ETH_FLToMC_fillerMCSimulation;
qwEthernetIP_QW1.9:= 				ETH_FLToMC_fillerMCInterface;

qwEthernetIP_QW2:= 					ETH_FLToMC.recepNr;

(* ###################################################################################################################### *)
qwEthernetIP_QW3:= 					DINT_TO_WORD (ETH_FLToPackML_State.workMode.nMode);

qwEthernetIP_QW4:= 					DINT_TO_WORD (ETH_FLToPackML_State.workState.nState);

(* ###################################################################################################################### *)
qwEthernetIP_QW5.0:= 				ETH_FLToPackML_Ack.resetDone;
qwEthernetIP_QW5.1:= 				ETH_FLToPackML_Ack.startDone;
qwEthernetIP_QW5.2:= 				ETH_FLToPackML_Ack.stopDone;
qwEthernetIP_QW5.3:= 				ETH_FLToPackML_Ack.abortDone;

qwEthernetIP_QW5.4:= 				ETH_FLToPackML_Ack.resetError;
qwEthernetIP_QW5.5:= 				ETH_FLToPackML_Ack.startError;
qwEthernetIP_QW5.6:= 				ETH_FLToPackML_Ack.stopError;
qwEthernetIP_QW5.7:= 				ETH_FLToPackML_Ack.abortError;

(* ###################################################################################################################### *)
qwEthernetIP_QW5.8:= 				ETH_FLToMC_SDI_Out.Done[0];
qwEthernetIP_QW5.9:= 				ETH_FLToMC_SDI_Out.Done[1];
qwEthernetIP_QW5.10:= 				ETH_FLToMC_SDI_Out.Done[2];
qwEthernetIP_QW5.11:= 				ETH_FLToMC_SDI_Out.xSafeToMoveCarriers;
qwEthernetIP_QW5.12:= 				ETH_FLToMC_Active;
qwEthernetIP_QW5.13:= 				ETH_FLToMC_uns_blockTag;
qwEthernetIP_QW5.14:=				machine.filler_station1.state.xFillingInProgress;
qwEthernetIP_QW5.15:=				fillerMachine.fillerModule.state.inCycle;




(* ###################################################################################################################### *)
qwEthernetIP_QW6.0:= 				ETH_Rotator1ToMC_SDI_Out.Done[0];
qwEthernetIP_QW6.1:= 				ETH_Rotator1ToMC_SDI_Out.Done[1];
qwEthernetIP_QW6.2:= 				ETH_Rotator1ToMC_SDI_Out.Done[2];
qwEthernetIP_QW6.3:= 				ETH_Rotator1ToMC_SDI_Out.xSafeToMoveCarriers;

qwEthernetIP_QW6.4:= 				ETH_Rotator2ToMC_SDI_Out.Done[0];
qwEthernetIP_QW6.5:= 				ETH_Rotator2ToMC_SDI_Out.Done[1];
qwEthernetIP_QW6.6:= 				ETH_Rotator2ToMC_SDI_Out.Done[2];
qwEthernetIP_QW6.7:= 				ETH_Rotator2ToMC_SDI_Out.xSafeToMoveCarriers;

(* ###################################################################################################################### *)
qwEthernetIP_QW6.8:= 				ETH_FL1RotToPackML_Ack.resetDone;
qwEthernetIP_QW6.9:= 				ETH_FL1RotToPackML_Ack.startDone;
qwEthernetIP_QW6.10:= 				ETH_FL1RotToPackML_Ack.stopDone;
qwEthernetIP_QW6.11:= 				ETH_FL1RotToPackML_Ack.abortDone;

qwEthernetIP_QW6.12:= 				ETH_FL1RotToPackML_Ack.resetError;
qwEthernetIP_QW6.13:= 				ETH_FL1RotToPackML_Ack.startError;
qwEthernetIP_QW6.14:= 				ETH_FL1RotToPackML_Ack.stopError;
qwEthernetIP_QW6.15:= 				ETH_FL1RotToPackML_Ack.abortError;

(* ###################################################################################################################### *)
qwEthernetIP_QW7:= 					DINT_TO_WORD (ETH_FL1RotToPackML_State.workMode.nMode);

qwEthernetIP_QW8:= 					DINT_TO_WORD (ETH_FL1RotToPackML_State.workState.nState);



(* ###################################################################################################################### *)
qwEthernetIP_QW9:=				ProductOK_TO_WORD(
											P1:= ETH_FLToMC_SDI_Out.ProductOk[1], 
											P2:= ETH_FLToMC_SDI_Out.ProductOk[2], 
											P3:= ETH_FLToMC_SDI_Out.ProductOk[3], 
											P4:= ETH_FLToMC_SDI_Out.ProductOk[4], 
											P5:= ETH_FLToMC_SDI_Out.ProductOk[5], 
											P6:= ETH_FLToMC_SDI_Out.ProductOk[6], 
											P7:= ETH_FLToMC_SDI_Out.ProductOk[7], 
											P8:= ETH_FLToMC_SDI_Out.ProductOk[8]);

qwEthernetIP_QW10:=				ProductOK_TO_WORD(
											P1:= ETH_FLToMC_SDI_Out.ProductOk[9], 
											P2:= ETH_FLToMC_SDI_Out.ProductOk[10], 
											P3:= ETH_FLToMC_SDI_Out.ProductOk[11], 
											P4:= ETH_FLToMC_SDI_Out.ProductOk[12], 
											P5:= ETH_FLToMC_SDI_Out.ProductOk[13], 
											P6:= ETH_FLToMC_SDI_Out.ProductOk[14], 
											P7:= ETH_FLToMC_SDI_Out.ProductOk[15], 
											P8:= ETH_FLToMC_SDI_Out.ProductOk[16]);

qwEthernetIP_QW11:=				ProductOK_TO_WORD(
											P1:= ETH_FLToMC_SDI_Out.ProductOk[17], 
											P2:= ETH_FLToMC_SDI_Out.ProductOk[18], 
											P3:= ETH_FLToMC_SDI_Out.ProductOk[19], 
											P4:= ETH_FLToMC_SDI_Out.ProductOk[20], 
											P5:= ETH_FLToMC_SDI_Out.ProductOk[21], 
											P6:= ETH_FLToMC_SDI_Out.ProductOk[22], 
											P7:= ETH_FLToMC_SDI_Out.ProductOk[23], 
											P8:= ETH_FLToMC_SDI_Out.ProductOk[24]);

qwEthernetIP_QW12:=				ProductOK_TO_WORD(
											P1:= ETH_FLToMC_SDI_Out.ProductOk[25], 
											P2:= ETH_FLToMC_SDI_Out.ProductOk[26], 
											P3:= ETH_FLToMC_SDI_Out.ProductOk[27], 
											P4:= ETH_FLToMC_SDI_Out.ProductOk[28], 
											P5:= ETH_FLToMC_SDI_Out.ProductOk[29], 
											P6:= ETH_FLToMC_SDI_Out.ProductOk[30], 
											P7:= ETH_FLToMC_SDI_Out.ProductOk[31], 
											P8:= ETH_FLToMC_SDI_Out.ProductOk[32]);

(* ###################################################################################################################### *)
qwEthernetIP_QW13:= 			ETH_FLToMC_FillingMode;

(* ###################################################################################################################### *)
qwEthernetIP_QW14.0:= 			machine.state.completingRequest;

qwEthernetIP_QW15:= 			machine.state.fillerCycleCounter;

(* ###################################################################################################################### *)
qwEthernetIP_QW16:= 			g_W_Performance_ALL;
