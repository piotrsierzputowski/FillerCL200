__METADATA__
{
  "v3Meta": {
    "objectGuid": "f41bcfd8-8a5a-4fc7-94e6-b8af6ebf636a",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
FillerProcessCom.Command.Heartbeat := Supervisor_To_Filler1_Dint[16].15;							//Data_From_Process[0].15;  
//Supervisor_To_Filler1_Dint[17];                                           						//Data_From_Process[1];   
FillerProcessCom.Command.HotFlush_Bypass:= Supervisor_To_Filler1_Dint[19];                                           					//Data_From_Process[3];   
FillerProcessCom.Command.HotFlush_Sprayballs:= Supervisor_To_Filler1_Dint[20];                                           				//Data_From_Process[4];   
FillerProcessCom.Command.ColdFlush_Bypass:= Supervisor_To_Filler1_Dint[21];                                           					//Data_From_Process[5];   
FillerProcessCom.Command.ColdFlush_Sprayballs:= Supervisor_To_Filler1_Dint[22];                                           				//Data_From_Process[6];   
FillerProcessCom.Command.HotCIP_Bypass:= Supervisor_To_Filler1_Dint[23];                                           						//Data_From_Process[7];   
FillerProcessCom.Command.HotCIP_Sprayballs:= Supervisor_To_Filler1_Dint[24];                                           					//Data_From_Process[8];   
FillerProcessCom.Command.ColdCIP_Bypass:= Supervisor_To_Filler1_Dint[25];                                           					//Data_From_Process[9];   
FillerProcessCom.Command.ColdCIP_Sprayballs:= Supervisor_To_Filler1_Dint[26];                                           				//Data_From_Process[10];   
FillerProcessCom.Command.CIPSanitizer_Bypass:= Supervisor_To_Filler1_Dint[27];                                           				//Data_From_Process[11];   
FillerProcessCom.Command.CIPSanitizer_Sprayballs:= Supervisor_To_Filler1_Dint[28];                                           			//Data_From_Process[12];   
FillerProcessCom.Command.CIPWash_Bypass:= Supervisor_To_Filler1_Dint[29];                                           					//Data_From_Process[13];   
FillerProcessCom.Command.CIPWash_Sprayballs:= Supervisor_To_Filler1_Dint[30];                                           				//Data_From_Process[14];   
FillerProcessCom.Command.CIPBlow_Bypass:= Supervisor_To_Filler1_Dint[31];                                           					//Data_From_Process[15];   
FillerProcessCom.Command.CIPBlow_Sprayballs:= Supervisor_To_Filler1_Dint[32];   					//Data_From_Process[16];
//Supervisor_To_Filler1_Dint[39];                                           						//Data_From_Process[23];     
FillerProcessCom.Command.CIPInProgress := Supervisor_To_Filler1_Dint[40].0;               			//Data_From_Process[24].0;   
FillerProcessCom.Command.FlushInProgress := Supervisor_To_Filler1_Dint[40].1;               		//Data_From_Process[24].1;   
FillerProcessCom.Command.PigInProgress := Supervisor_To_Filler1_Dint[40].2;               			//Data_From_Process[24].2;   
//Supervisor_To_Filler1_Dint[40].3;                                         						//Data_From_Process[24].3; 
//Supervisor_To_Filler1_Dint[40].4;                                         						//Data_From_Process[24].4; 
//Supervisor_To_Filler1_Dint[40].5;                                         						//Data_From_Process[24].5; 
FillerProcessCom.Command.OilFlushReadyToStart:=Supervisor_To_Filler1_Dint[40].6;                    //Data_From_Process[24].6; 
FillerProcessCom.Command.ProductDeliveryInProgress := Supervisor_To_Filler1_Dint[41].0;             //Data_From_Process[25].0;   
//Supervisor_To_Filler1_Dint[41].1;                                         						//Data_From_Process[25].1; 
//Supervisor_To_Filler1_Dint[42];                                           						//Data_From_Process[26];  
FillerProcessCom.Command.HandshakeConuter := Supervisor_To_Filler1_Dint[46];						//Data_From_Process[30]; // handshake (write do LineControl > Read from LineControl)   
//Supervisor_To_Filler1_Dint[67];                                           						//Data_From_Process[51];     
FillerProcessCom.Command.RequestToCIP := Supervisor_To_Filler1_Dint[68].0;              		 	//Data_From_Process[52].0;   
FillerProcessCom.Command.RequestToFlush := Supervisor_To_Filler1_Dint[68].1;               			//Data_From_Process[52].1;   
FillerProcessCom.Command.RequestToPig := Supervisor_To_Filler1_Dint[68].2;               			//Data_From_Process[52].2;   
//Supervisor_To_Filler1_Dint[68].3;                                         						//Data_From_Process[52].3; 
//Supervisor_To_Filler1_Dint[68].4;                                         						//Data_From_Process[52].4; 
//Supervisor_To_Filler1_Dint[68].5;                                         						//Data_From_Process[52].5; 
FillerProcessCom.Command.CIPInProgress;// := Supervisor_To_Filler1_Dint[69].0;               			//Data_From_Process[53].0;   
//Supervisor_To_Filler1_Dint[69].1;                                         						//Data_From_Process[53].1; 
FillerProcessCom.Command.FlushInProgress;// := Supervisor_To_Filler1_Dint[69].2;               		//Data_From_Process[53].2;   
FillerProcessCom.Command.PigInProgress;// := Supervisor_To_Filler1_Dint[69].3;               			//Data_From_Process[53].3;   
FillerProcessCom.Command.PigInProductTranferLine := Supervisor_To_Filler1_Dint[69].4;               //Data_From_Process[53].4;   
//Supervisor_To_Filler1_Dint[69].5;                                         						//Data_From_Process[53].5; 
//Supervisor_To_Filler1_Dint[69].6;                                         						//Data_From_Process[53].6; 
//Supervisor_To_Filler1_Dint[69].7;                                         						//Data_From_Process[53].7; 
//Supervisor_To_Filler1_Dint[69].8;                                         						//Data_From_Process[53].8; 
//Supervisor_To_Filler1_Dint[69].9;                                         						//Data_From_Process[53].9; 
FillerProcessCom.Command.SprayballValveRequestToOpen := Supervisor_To_Filler1_Dint[70].0;           //Data_From_Process[54].0;   
FillerProcessCom.Command.InletValveRequestToOpen := Supervisor_To_Filler1_Dint[70].1;               //Data_From_Process[54].1;   
FillerProcessCom.Command.InletDrainValveRequestToOpen := Supervisor_To_Filler1_Dint[70].2;          //Data_From_Process[54].2;   
//Supervisor_To_Filler1_Dint[70].3;                                         						//Data_From_Process[54].3; 
//Supervisor_To_Filler1_Dint[70].4;                                         						//Data_From_Process[54].4; 
//Supervisor_To_Filler1_Dint[70].5;                                         						//Data_From_Process[54].5; 
//Supervisor_To_Filler1_Dint[71];                                           						//Data_From_Process[55];     
FillerProcessCom.Command.RelayTankSelectedProductLevel := Supervisor_To_Filler1_Dint[72];           //Data_From_Process[56];       
FillerProcessCom.Command.ProductTransferRelayTankSelected := Supervisor_To_Filler1_Dint[73];        //Data_From_Process[57];       
FillerProcessCom.Command.CurrentCIPStage := Supervisor_To_Filler1_Dint[74];                 		//Data_From_Process[58];       
FillerProcessCom.Command.TimeRemainingInCIP := Supervisor_To_Filler1_Dint[75];                 		//Data_From_Process[59];       
FillerProcessCom.Command.CIPDestination := Supervisor_To_Filler1_Dint[76];                 			//Data_From_Process[60];       
// NOWE STANY FillerProcessCom.Command.CIPProcessState := Supervisor_To_Filler1_Dint[77];                 		//Data_From_Process[61];       
IF Supervisor_To_Filler1_Dint[77] = 1200 THEN
	FillerProcessCom.Command.CIPProcessState := 4;
ELSIF Supervisor_To_Filler1_Dint[77] >= 6000 AND Supervisor_To_Filler1_Dint[77] <= 6999 THEN
	FillerProcessCom.Command.CIPProcessState := 9;
ELSIF Supervisor_To_Filler1_Dint[77] = 4999 THEN
	FillerProcessCom.Command.CIPProcessState := 10;
ELSIF Supervisor_To_Filler1_Dint[77] >= 8000 AND Supervisor_To_Filler1_Dint[77] <= 8999 THEN
	FillerProcessCom.Command.CIPProcessState := 5;
ELSIF Supervisor_To_Filler1_Dint[77] >= 9000 AND Supervisor_To_Filler1_Dint[77] <= 9999 THEN
	FillerProcessCom.Command.CIPProcessState := 7;
ELSIF Supervisor_To_Filler1_Dint[77] >= 8000 AND Supervisor_To_Filler1_Dint[77] <= 8999 THEN
	FillerProcessCom.Command.CIPProcessState := 5;
ELSE
	FillerProcessCom.Command.CIPProcessState := 1;
END_IF

//Supervisor_To_Filler1_Dint[78];                                           						//Data_From_Process[62];     
																				                	//Data_From_Process[63];    
IF Supervisor_To_Filler1_Dint[79] = 4 THEN	
	FillerProcessCom.Command.FlushingProcessState := 4; // Running
ELSIF Supervisor_To_Filler1_Dint[79] = 7 THEN
	FillerProcessCom.Command.FlushingProcessState := 10; //Complete
ELSIF Supervisor_To_Filler1_Dint[79] = 6 THEN
	FillerProcessCom.Command.FlushingProcessState := 9; //Holding
ELSIF Supervisor_To_Filler1_Dint[79] = 1 THEN
	FillerProcessCom.Command.FlushingProcessState := 1; //Idle
END_IF
   
FillerProcessCom.Command.PiggingProcessState := Supervisor_To_Filler1_Dint[80];                 	//Data_From_Process[64];       
FillerProcessCom.Command.FeedPumpRun := Supervisor_To_Filler1_Dint[81].0;               			//Data_From_Process[65].0;   
FillerProcessCom.Command.FeedPumpFault := Supervisor_To_Filler1_Dint[81].1;               			//Data_From_Process[65].1;   
//Supervisor_To_Filler1_Dint[81].2;                                         						//Data_From_Process[65].2; 
//Supervisor_To_Filler1_Dint[81].3;                                         						//Data_From_Process[65].3; 
FillerProcessCom.Command.FeedPumpSpeed := Supervisor_To_Filler1_Dint[82];                			//Data_From_Process[66];       
FillerProcessCom.Command.PigwWaterSideSelected := Supervisor_To_Filler1_Dint[83];                 	//Data_From_Process[67];       
//FillerProcessCom.Command.TimeRemainingFlushing := Supervisor_To_Filler1_Dint[84];                 	//Data_From_Process[68];       
FillerProcessCom.Command.TimeRemainingPigging := Supervisor_To_Filler1_Dint[85];                 	//Data_From_Process[69];       
FillerProcessCom.Command.DischargePressure := Supervisor_To_Filler1_Dint[86];                 		//Data_From_Process[70];       
//Supervisor_To_Filler1_Dint[87];                                           						//Data_From_Process[71];     
//Supervisor_To_Filler1_Dint[88];                                           						//Data_From_Process[72];     
FillerProcessCom.Command.FlushDestination := Supervisor_To_Filler1_Dint[89];                 		//Data_From_Process[73];       
//Supervisor_To_Filler1_Dint[90];                                           						//Data_From_Process[74];     
//Supervisor_To_Filler1_Dint[91];                                           						//Data_From_Process[75]; 
FillerProcessCom.Command.TotalCIPStageTime := Supervisor_To_Filler1_Dint[92];						//Data_From_Process[76];
FillerProcessCom.Command.TotalFlushStageTime := Supervisor_To_Filler1_Dint[93];						//Data_From_Process[77];    
FillerProcessCom.Command.TimeRemainingFlushing := Supervisor_To_Filler1_Dint[94];						///Data_From_Process[78];
FillerProcessCom.Command.CurrentFlushStage:= Supervisor_To_Filler1_Dint[95];							//Data_From_Process[79];     
FillerProcessCom.Command.ProductCodeTagRead := Supervisor_To_Filler1_Dint[96];                 		//Data_From_Process[80];       
FillerProcessCom.Command.RelayTankBatchID1 := Supervisor_To_Filler1_Dint[97];                 		//Data_From_Process[81];       
FillerProcessCom.Command.RelayTankBatchID2 := Supervisor_To_Filler1_Dint[98];                 		//Data_From_Process[82];       
FillerProcessCom.Command.ConfirmationCodeRequest := Supervisor_To_Filler1_Dint[99].0;               //Data_From_Process[83].0;   
//Supervisor_To_Filler1_Dint[99].1;                                         						//Data_From_Process[83].1; 
FillerProcessCom.Command.CommunicationStructure := Supervisor_To_Filler1_Dint[100];                	//Data_From_Process[84];      
//Supervisor_To_Filler1_Dint[101];                                          						//Data_From_Process[85];    
//Supervisor_To_Filler1_Dint[102];                                          						//Data_From_Process[86];    
//Supervisor_To_Filler1_Dint[103];                                          						//Data_From_Process[87];    
FillerProcessCom.Command.PurgeToToteFillerRequestAcknowledged := Supervisor_To_Filler1_Dint[104].0; //Data_From_Process[88].0;  
//Supervisor_To_Filler1_Dint[104].1;                                        						//Data_From_Process[88].1;
//Supervisor_To_Filler1_Dint[115];                                          						//Data_From_Process[99];    
                                                                            
