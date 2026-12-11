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
VAR
	bTempPackMLState	: BYTE;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(*

	ETH_MCToFl1						: ETH_DATE;	

	ETH_MCToFl1_SDI_In				: ST_SDI_In;
	ETH_MCToRotator1_SDI_In			: ST_SDI_In;
	ETH_MCToRotator1_Path1			: BOOL;
	ETH_MCToRotator1_Path2			: BOOL;
	ETH_MCToRotator2_SDI_In			: ST_SDI_In;
	ETH_MCToRotator2_Path1			: BOOL;
	ETH_MCToRotator2_Path2			: BOOL;	
	
	ETH_PackMLToFl1_Cmd 			: ETH_PACKML_CMD;
	ETH_PackMLToFl1_PDPpackMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_MCpackMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_FL1packMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_FL2packMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_CAP1packMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_CAP2packMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_CDPpackMLState	: PackML_CurrState_Type;
	ETH_PackMLToFl1_OUTpackMLState	: PackML_CurrState_Type;
	
*)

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
ETH_PackMLToFl1_RotCmd.abortCmd		:= iwEthernetIP_IW3.4; 
ETH_PackMLToFl1_RotCmd.resetCmd		:= iwEthernetIP_IW3.5; 
ETH_PackMLToFl1_RotCmd.startCmd		:= iwEthernetIP_IW3.6; 
ETH_PackMLToFl1_RotCmd.stopCmd		:= iwEthernetIP_IW3.7; 

(* ######################################################################## *)
bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW3,8)); //WORD_TO_BYTE (iwEthernetIP_IW3_1 / 16#FF);
ETH_PackMLToFl_PDPpackMLState	:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW4);
ETH_PackMLToFl_MCpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW4,8));
ETH_PackMLToFl1_ROTpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);


bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW5);
ETH_PackMLToFl_FL1packMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW5,8));
ETH_PackMLToFl_FL2packMLState	:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW6);
ETH_PackMLToFl_CAP1packMLState	:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW6,8));
ETH_PackMLToFl_CAP2packMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (iwEthernetIP_IW7);
ETH_PackMLToFl_CDPpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);

bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW7,8));
ETH_PackMLToFl_OUTpackMLState		:= BYTE_TO_PackML_CurrState (bTempPackMLState);


(* ######################################################################## *)
ETH_MCToFl_SDI_In.Start[0]		:= iwEthernetIP_IW8.0;
ETH_MCToFl_SDI_In.Start[1]		:= iwEthernetIP_IW8.1;
ETH_MCToFl_SDI_In.Start[2]		:= iwEthernetIP_IW8.2;

(* ######################################################################## *)
ETH_MCToRotator1_SDI_In.Start[0]	:= iwEthernetIP_IW8.8;
ETH_MCToRotator1_SDI_In.Start[1]	:= iwEthernetIP_IW8.9;
ETH_MCToRotator1_SDI_In.Start[2]	:= iwEthernetIP_IW8.10;
ETH_MCToRotator1_Path1				:= iwEthernetIP_IW8.11;
ETH_MCToRotator1_Path2				:= iwEthernetIP_IW8.12;
ETH_MCToRotator1_On					:= iwEthernetIP_IW8.13;
ETH_MCToRotatorNoProduct			:= iwEthernetIP_IW8.14;
ETH_MCToRotatorCameraErr	    	:= iwEthernetIP_IW8.15;

(* ######################################################################## *)
ETH_MCToRotator2_SDI_In.Start[0]	:= iwEthernetIP_IW9.0;
ETH_MCToRotator2_SDI_In.Start[1]	:= iwEthernetIP_IW9.1;
ETH_MCToRotator2_SDI_In.Start[2]	:= iwEthernetIP_IW9.2;
ETH_MCToRotator2_Path1				:= iwEthernetIP_IW9.3;
ETH_MCToRotator2_Path2				:= iwEthernetIP_IW9.4;
ETH_MCToRotator2_On					:= iwEthernetIP_IW9.5;	
ETH_MCToRotatorReleasingMode		:= iwEthernetIP_IW9.6;	

(* ######################################################################## *)
ETH_MCToRotator2_VacumLev			:= iwEthernetIP_IW10;
ETH_MCToRotator1_VacumLev			:= iwEthernetIP_IW11;

wMB_ActVacumRot1:= ETH_MCToRotator1_VacumLev;
wMB_ActVacumRot2:= ETH_MCToRotator2_VacumLev;

(* ######################################################################## *)
ETH_MCToFl_SDI_In.ProductOk[1]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,0);
ETH_MCToFl_SDI_In.ProductOk[2]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,1);
ETH_MCToFl_SDI_In.ProductOk[3]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,2);
ETH_MCToFl_SDI_In.ProductOk[4]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,3);
ETH_MCToFl_SDI_In.ProductOk[5]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,4);
ETH_MCToFl_SDI_In.ProductOk[6]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,5);
ETH_MCToFl_SDI_In.ProductOk[7]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,6);
ETH_MCToFl_SDI_In.ProductOk[8]		:= WORD_TO_ProduktOK(iwEthernetIP_IW9,7);

ETH_MCToFl_SDI_In.ProductOk[9]		:= WORD_TO_ProduktOK(iwEthernetIP_IW10,0);
ETH_MCToFl_SDI_In.ProductOk[10]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,1);
ETH_MCToFl_SDI_In.ProductOk[11]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,2);
ETH_MCToFl_SDI_In.ProductOk[12]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,3);
ETH_MCToFl_SDI_In.ProductOk[13]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,4);
ETH_MCToFl_SDI_In.ProductOk[14]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,5);
ETH_MCToFl_SDI_In.ProductOk[15]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,6);
ETH_MCToFl_SDI_In.ProductOk[16]	:= WORD_TO_ProduktOK(iwEthernetIP_IW10,7);

ETH_MCToFl_SDI_In.ProductOk[17]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,0);
ETH_MCToFl_SDI_In.ProductOk[18]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,1);
ETH_MCToFl_SDI_In.ProductOk[19]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,2);
ETH_MCToFl_SDI_In.ProductOk[20]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,3);
ETH_MCToFl_SDI_In.ProductOk[21]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,4);
ETH_MCToFl_SDI_In.ProductOk[22]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,5);
ETH_MCToFl_SDI_In.ProductOk[23]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,6);
ETH_MCToFl_SDI_In.ProductOk[24]	:= WORD_TO_ProduktOK(iwEthernetIP_IW11,7);

ETH_MCToFl_SDI_In.ProductOk[25]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,0);
ETH_MCToFl_SDI_In.ProductOk[26]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,1);
ETH_MCToFl_SDI_In.ProductOk[27]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,2);
ETH_MCToFl_SDI_In.ProductOk[28]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,3);
ETH_MCToFl_SDI_In.ProductOk[29]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,4);
ETH_MCToFl_SDI_In.ProductOk[30]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,5);
ETH_MCToFl_SDI_In.ProductOk[31]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,6);
ETH_MCToFl_SDI_In.ProductOk[32]	:= WORD_TO_ProduktOK(iwEthernetIP_IW12,7);

(* ###################################################################################################################### *)

ETH_PackMLToFl_pdpChangeOver		:= iwEthernetIP_IW16.0;
ETH_PackMLToFl_mcChangeOver		:= iwEthernetIP_IW16.1;
ETH_PackMLToFl_flChangeOver		:= iwEthernetIP_IW16.2;
ETH_PackMLToFl_capChangeOver		:= iwEthernetIP_IW16.3;
ETH_PackMLToFl_cdpChangeOver		:= iwEthernetIP_IW16.4;
ETH_PackMLToFl_outChangeOver		:= iwEthernetIP_IW16.5;
ETH_PackMLToFl_completingState		:= iwEthernetIP_IW16.6;
ETH_PackMLToFl_completeState		:= iwEthernetIP_IW16.7;

(* ###################################################################################################################### *)
ETH_PackMLToFl_FirstCarrierNr		:= WORD_TO_BYTE (iwEthernetIP_IW19) AND 16#00FF;
ETH_PackMLToFl_LastCarrierNr		:= WORD_TO_BYTE (SHR(iwEthernetIP_IW19,8));


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

