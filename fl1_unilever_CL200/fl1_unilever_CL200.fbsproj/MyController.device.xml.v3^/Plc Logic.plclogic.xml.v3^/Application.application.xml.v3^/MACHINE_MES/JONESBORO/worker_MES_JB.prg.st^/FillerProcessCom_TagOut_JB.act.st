__METADATA__
{
  "v3Meta": {
    "objectGuid": "5d3dacfb-b076-4170-af1e-f4a37745c96c",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
Filler1_To_Supervisor_Dint[40].0 := FillerProcessCom.Status.Heartbeat;								//Data_To_Process.WRITE.DATA[0].15	
//Filler1_To_Supervisor_Dint[40].1;																	////Data_To_Process.WRITE.DATA[0].16
Filler1_To_Supervisor_Dint[41].0 := FillerProcessCom.Status.SideBowlLevelHiHi;                      //Data_To_Process.WRITE.DATA[1].0	
Filler1_To_Supervisor_Dint[42].4:=FillerProcessCom.Status.OilFlushInProgress;						////Data_To_Process.WRITE.DATA[1].4
Filler1_To_Supervisor_Dint[42].6:=FillerProcessCom.Status.OilFlushComplete;							////Data_To_Process.WRITE.DATA[1].6
Filler1_To_Supervisor_Dint[42].8:=FillerProcessCom.Status.OilFlush_Drain;							////Data_To_Process.WRITE.DATA[1].8
//Filler1_To_Supervisor_Dint[42];                                                                   ////Data_To_Process.WRITE.DATA[2]	
Filler1_To_Supervisor_Dint[43] := FillerProcessCom.Status.SpeedBPM;                                 //Data_To_Process.WRITE.DATA[3]	  
//Filler1_To_Supervisor_Dint[44];                                                                   ////Data_To_Process.WRITE.DATA[4]	
//Filler1_To_Supervisor_Dint[45];                                                                   ////Data_To_Process.WRITE.DATA[5]	
//Filler1_To_Supervisor_Dint[46];                                                                   ////Data_To_Process.WRITE.DATA[6]	
//Filler1_To_Supervisor_Dint[47];                                                                   ////Data_To_Process.WRITE.DATA[7]	
Filler1_To_Supervisor_Dint[48].0 := FillerProcessCom.Status.FillerReadyForCIP;                      //Data_To_Process.WRITE.DATA[8].0	
//Filler1_To_Supervisor_Dint[48].1;                                                                 ////Data_To_Process.WRITE.DATA[8].1	
//Filler1_To_Supervisor_Dint[49];                                                                   ////Data_To_Process.WRITE.DATA[9]	
Filler1_To_Supervisor_Dint[50].0 := FillerProcessCom.Status.FillerReadyForFlush;                    //Data_To_Process.WRITE.DATA[10].0
//Filler1_To_Supervisor_Dint[50].1;                                                                 ////Data_To_Process.WRITE.DATA[10].1 	
Filler1_To_Supervisor_Dint[51].0 := FillerProcessCom.Status.FillerReadyForPig;                      //Data_To_Process.WRITE.DATA[11].0
//Filler1_To_Supervisor_Dint[51].1;                                                                 ////Data_To_Process.WRITE.DATA[11].1 	
Filler1_To_Supervisor_Dint[52].0 := FillerProcessCom.Status.FillerReadyForProduct;                  //Data_To_Process.WRITE.DATA[12].0
//Filler1_To_Supervisor_Dint[52].1;                                                                 ////Data_To_Process.WRITE.DATA[12].1 	
//Filler1_To_Supervisor_Dint[53];                                                                   ////Data_To_Process.WRITE.DATA[13]	
Filler1_To_Supervisor_Dint[54].0 := FillerProcessCom.Status.EStopActive;                            //Data_To_Process.WRITE.DATA[14].0
//Filler1_To_Supervisor_Dint[54].1;                                                                 ////Data_To_Process.WRITE.DATA[14].1 	
Filler1_To_Supervisor_Dint[55].0:=FillerProcessCom.Status.RunPermissive;                            ////Data_To_Process.WRITE.DATA[15]
Filler1_To_Supervisor_Dint[56]:=FillerProcessCom.Status.TankLevel;         						    ////Data_To_Process.WRITE.DATA[16]
//Filler1_To_Supervisor_Dint[57];                                                                   ////Data_To_Process.WRITE.DATA[17]
//Filler1_To_Supervisor_Dint[58];                                                                   ////Data_To_Process.WRITE.DATA[18]
//Filler1_To_Supervisor_Dint[59];                                                                   ////Data_To_Process.WRITE.DATA[19]
//Filler1_To_Supervisor_Dint[60];                                                                   ////Data_To_Process.WRITE.DATA[20]
Filler1_To_Supervisor_Dint[61].0 := FillerProcessCom.Status.SprayballValveOpen;                     //Data_To_Process.WRITE.DATA[21].0	
Filler1_To_Supervisor_Dint[61].1 := FillerProcessCom.Status.SprayballValveClosed;                   //Data_To_Process.WRITE.DATA[21].1	
Filler1_To_Supervisor_Dint[61].2 := FillerProcessCom.Status.MainInletValveOpen;                     //Data_To_Process.WRITE.DATA[21].2	
Filler1_To_Supervisor_Dint[61].3 := FillerProcessCom.Status.MainInletValveClosed;                   //Data_To_Process.WRITE.DATA[21].3	
Filler1_To_Supervisor_Dint[61].4 := FillerProcessCom.Status.InletDrainValveOpen;                    //Data_To_Process.WRITE.DATA[21].4
Filler1_To_Supervisor_Dint[61].5 := FillerProcessCom.Status.InletDrainValveClosed;                  //Data_To_Process.WRITE.DATA[21].5	
Filler1_To_Supervisor_Dint[61].6 := FillerProcessCom.Status.CIPValveOpen;                           //Data_To_Process.WRITE.DATA[21].6	
Filler1_To_Supervisor_Dint[61].7 := FillerProcessCom.Status.CIPValveClosed;                         //Data_To_Process.WRITE.DATA[21].7
Filler1_To_Supervisor_Dint[61].8 := FillerProcessCom.Status.SideSprayballValveOpen;                 //Data_To_Process.WRITE.DATA[21].8	
Filler1_To_Supervisor_Dint[61].9 := FillerProcessCom.Status.SideSprayballValveClosed;               //Data_To_Process.WRITE.DATA[21].9	
//Filler1_To_Supervisor_Dint[61].10;                                                                ////Data_To_Process.WRITE.DATA[21].10	
//Filler1_To_Supervisor_Dint[61].11;                                                                ////Data_To_Process.WRITE.DATA[21].11	
//Filler1_To_Supervisor_Dint[61].12;                                                                ////Data_To_Process.WRITE.DATA[21].12	
//Filler1_To_Supervisor_Dint[61].13;                                                                ////Data_To_Process.WRITE.DATA[21].13	
//Filler1_To_Supervisor_Dint[61].14;                                                                ////Data_To_Process.WRITE.DATA[21].14	
//Filler1_To_Supervisor_Dint[61].15;                                                                ////Data_To_Process.WRITE.DATA[21].15	
//Filler1_To_Supervisor_Dint[61].16;                                                                ////Data_To_Process.WRITE.DATA[21].16	
//Filler1_To_Supervisor_Dint[61].17;                                                                ////Data_To_Process.WRITE.DATA[21].17	
//Filler1_To_Supervisor_Dint[61].18;                                                                ////Data_To_Process.WRITE.DATA[21].18	
//Filler1_To_Supervisor_Dint[61].19;                                                                ////Data_To_Process.WRITE.DATA[21].19	
//Filler1_To_Supervisor_Dint[61].20;                                                                ////Data_To_Process.WRITE.DATA[21].20	
//Filler1_To_Supervisor_Dint[61].21;                                                                ////Data_To_Process.WRITE.DATA[21].21	
Filler1_To_Supervisor_Dint[61].22 := FillerProcessCom.Status.SprayballValveFaulted;                 //Data_To_Process.WRITE.DATA[21].22
Filler1_To_Supervisor_Dint[61].23 := FillerProcessCom.Status.MainInletValveFaulted;                 //Data_To_Process.WRITE.DATA[21].23	
Filler1_To_Supervisor_Dint[61].24 := FillerProcessCom.Status.InletDrainValveFaulted;                //Data_To_Process.WRITE.DATA[21].24
Filler1_To_Supervisor_Dint[61].25 := FillerProcessCom.Status.CIPValveFaulted;                       //Data_To_Process.WRITE.DATA[21].25
Filler1_To_Supervisor_Dint[61].26 := FillerProcessCom.Status.SideSprayballValveFaulted;             //Data_To_Process.WRITE.DATA[21].26	
//Filler1_To_Supervisor_Dint[61].27;                                                                ////Data_To_Process.WRITE.DATA[21].27	
//Filler1_To_Supervisor_Dint[61].28;                                                                ////Data_To_Process.WRITE.DATA[21].28	
//Filler1_To_Supervisor_Dint[61].29;                                                                ////Data_To_Process.WRITE.DATA[21].29	
//Filler1_To_Supervisor_Dint[61].30;                                                                ////Data_To_Process.WRITE.DATA[21].30	
//Filler1_To_Supervisor_Dint[61].31;                                                                ////Data_To_Process.WRITE.DATA[21].31	
Filler1_To_Supervisor_Dint[62].0 := FillerProcessCom.Status.RequestToPurgeToTote;                   //Data_To_Process.WRITE.DATA[22].0
//Filler1_To_Supervisor_Dint[62].1;                                                                 ////Data_To_Process.WRITE.DATA[22].1 	
Filler1_To_Supervisor_Dint[62].2 := FillerProcessCom.Status.RequestToOpenDrainValve;                //Data_To_Process.WRITE[22].3  	
Filler1_To_Supervisor_Dint[62].4 := FillerProcessCom.Status.VentingWay1;                			//Data_To_Process.WRITE[22].4  	
Filler1_To_Supervisor_Dint[62].5 := FillerProcessCom.Status.VentingWay2;                			//Data_To_Process.WRITE[22].5  	
Filler1_To_Supervisor_Dint[62].6 := FillerProcessCom.Status.VentingDrain;                			//Data_To_Process.WRITE[22].6 
//Filler1_To_Supervisor_Dint[63];                                                                   ////Data_To_Process.WRITE.DATA[23]
Filler1_To_Supervisor_Dint[64] := FillerProcessCom.Status.ProductionSetpoint;						////Data_To_Process.WRITE[24]
//Filler1_To_Supervisor_Dint[119];                                                                  ////Data_To_Process.WRITE.DATA[79]
Filler1_To_Supervisor_Dint[120] := FillerProcessCom.Status.ProductCodeConfirmation;                 //Data_To_Process.WRITE.DATA[80] 	 
//Filler1_To_Supervisor_Dint[121];                                                                  ////Data_To_Process.WRITE.DATA[81]	
//Filler1_To_Supervisor_Dint[122];                                                                  ////Data_To_Process.WRITE.DATA[82]
Filler1_To_Supervisor_Dint[123].2 := FillerProcessCom.Status.ConfirmationCodeRequestAcknowledged;   //Data_To_Process.WRITE.DATA[83].2
//Filler1_To_Supervisor_Dint[123].3;                                                                ////Data_To_Process.WRITE.DATA[83].3 	
//Filler2_To_Supervisor_Dint.Data[139];                                                             ////Data_To_Process.WRITE.DATA[99]
