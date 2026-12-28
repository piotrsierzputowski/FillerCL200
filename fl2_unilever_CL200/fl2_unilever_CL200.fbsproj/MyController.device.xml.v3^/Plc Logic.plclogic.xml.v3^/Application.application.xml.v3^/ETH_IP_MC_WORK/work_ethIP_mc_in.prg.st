__METADATA__
{
  "v3Meta": {
    "objectGuid": "fda30a99-f9da-4f71-a3e3-fb6bd69a8727",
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
PROGRAM work_ethIP_mc_in
(*
	Purpose     : Maps EtherNet/IP input words from the main controller into filler status, PackML states and station start signals.
	Called from : work_ethIP_mc_io
*)
VAR
	bTempPackMLState	: BYTE;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
ETH_MCToFl.work					:= iwEthernetIP_IW0.0;
ETH_MCToFl.watchdog				:= iwEthernetIP_IW0.1;
ETH_MCToFl.estopStatus				:= iwEthernetIP_IW0.2;
ETH_MCToFl.guardStatus				:= iwEthernetIP_IW0.3;
ETH_MCToFl.initializationStatus	:= iwEthernetIP_IW0.4;
ETH_MCToFl.initializationRunning	:= iwEthernetIP_IW0.5;
ETH_MCToFl.ready					:= iwEthernetIP_IW0.6;
ETH_MCToFl.firstRun				:= iwEthernetIP_IW0.7;

ETH_MCToFl.active					:= iwEthernetIP_IW0.8;
ETH_MCToFl.globalAlarm				:= iwEthernetIP_IW0.9;
ETH_MCToFl.alarmStopNextMachine	:= iwEthernetIP_IW0.10;
ETH_MCToFl.stoping					:= iwEthernetIP_IW0.11;
ETH_MCToFl.manualMode				:= iwEthernetIP_IW0.12;
ETH_MCToFl.clearing				:= iwEthernetIP_IW0.13;
ETH_MCToFl.finishProduction		:= iwEthernetIP_IW0.14;
ETH_MCToFl.transparentMode			:= iwEthernetIP_IW0.15;

ETH_MCToFl.keyStart				:= iwEthernetIP_IW1.0;
ETH_MCToFl.keyStop					:= iwEthernetIP_IW1.1;
ETH_MCToFl.keyReset				:= iwEthernetIP_IW1.2;

ETH_MCToFl.recepNr					:= iwEthernetIP_IW2;

(* ######################################################################## *)
ETH_PackMLToFl_Cmd.abortCmd		:= iwEthernetIP_IW3.0;
ETH_PackMLToFl_Cmd.resetCmd		:= iwEthernetIP_IW3.1;
ETH_PackMLToFl_Cmd.startCmd		:= iwEthernetIP_IW3.2; 
ETH_PackMLToFl_Cmd.stopCmd			:= iwEthernetIP_IW3.3; 

(* ######################################################################## *)
bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW3,8));
ETH_PackMLToFl_PDPpackMLState	:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW4);
IF NOT twin_xSimMC THEN		// digital twin: with the MC model the state comes from worker_twinMC
	ETH_PackMLToFl_MCpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);
END_IF

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW4,8));
ETH_PackMLToFl_FL1packMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW5);
ETH_PackMLToFl_FL2packMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW5,8));
ETH_PackMLToFl_CAP1packMLState	:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW6);
ETH_PackMLToFl_CAP2packMLState	:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW6,8));
ETH_PackMLToFl_CDPpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW7);
ETH_PackMLToFl_OUTpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);


(* ######################################################################## *)
IF NOT twin_xSimMC THEN		// digital twin: with the MC model the starts come from worker_twinMC
	ETH_MCToFl_SDI_In.Start[0]		:= iwEthernetIP_IW7.8;
	ETH_MCToFl_SDI_In.Start[1]		:= iwEthernetIP_IW7.9;
	ETH_MCToFl_SDI_In.Start[2]		:= iwEthernetIP_IW7.10;
END_IF

(* ######################################################################## *)
(* ######################################################################## *)

(* ######################################################################## *)

(* ###################################################################################################################### *)
IF NOT twin_xSimMC THEN		// digital twin: with the MC model the carrier numbers come from worker_twinMC
	ETH_PackMLToFl_FirstCarrierNr		:= WORD_TO_BYTE (iwEthernetIP_IW19) AND 16#00FF;
	ETH_PackMLToFl_LastCarrierNr		:= WORD_TO_BYTE (SHR(iwEthernetIP_IW19,8));
END_IF


(* ###################################################################################################################### *)

