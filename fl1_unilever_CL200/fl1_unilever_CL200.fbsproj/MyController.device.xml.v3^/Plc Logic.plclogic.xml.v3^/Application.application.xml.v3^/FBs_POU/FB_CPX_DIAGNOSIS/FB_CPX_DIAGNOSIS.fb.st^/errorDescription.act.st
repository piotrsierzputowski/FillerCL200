__METADATA__
{
  "v3Meta": {
    "objectGuid": "a9a405f1-d27a-4ae3-ad39-abeae9344a7d",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
sErrorString:= Concat('A;',INT_TO_STRING(i_iDynamicTextNumber));
sErrorString:= Concat(sErrorString,';');
sErrorString:= Concat(sErrorString,i_sDeviceName);
sErrorString:= Concat(sErrorString,' ');


IF CPXAP_Diag_0.ChannelHealth <>1 THEN
	NumberOfActiveErrors := NumberOfActiveErrors +1;
	sErrorString := Concat(sErrorString, 'No communication with device. ');
END_IF


FOR i := 1 TO (i_iNumberOfModules) DO 
	IF CPXAP_Diag_0.stGlobalDiagnosticData.astModuleDiagnosis[i].diDiagnosisCode <> 0 AND CPXAP_Diag_0.stGlobalDiagnosticData.astModuleDiagnosis[i].xModuleError THEN
		
		auxModuleNumber[i] := Concat(' Module ', TO_STRING(CPXAP_Diag_0.stGlobalDiagnosticData.astModuleDiagnosis[i].siModuleNumber));
		auxModuleNumber[i] := Concat(auxModuleNumber[i],' ');
			
		CASE CPXAP_Diag_0.stGlobalDiagnosticData.astModuleDiagnosis[i].diDiagnosisCode OF 
		0: 			sAuxString[i] := 'No error';
		16777644: 	sAuxString[i] := 'Current sense resistor overloaded';
		16843019: 	sAuxString[i] := 'Short circuit overload in sensor supply';
		16843020: 	sAuxString[i] := 'Output signal short circuit overload';
		16843105:	sAuxString[i] := 'Short circuit check installation';
		16843106:   sAuxString[i] := 'Earth fault check installation';
		16843130:   sAuxString[i] := 'Short circuit on IQ';
		16843131:   sAuxString[i] := 'Short circuit on CQ';
		16843132:	sAuxString[i] := 'Overload on IQ';
		16843133:   sAuxString[i] := 'Overload on CQ';
		33619990:   sAuxString[i] := 'Undervoltage logic supply PL';
		33619991:   sAuxString[i] := 'Overvoltage logic supply PS';
		33620229:	sAuxString[i] := 'Undervoltage load supply PL';
		33620230:   sAuxString[i] := 'Switch off load supply PL';
		33620287:   sAuxString[i] := 'Overvoltage load supply PL';
		33620297:   sAuxString[i] := 'General power supply error';
		33882439:	sAuxString[i] := 'Memory error';
		33882440:   sAuxString[i] := 'Batteries weak';
		50397229:   sAuxString[i] := 'Temperature in device too low';
		50397231:   sAuxString[i] := 'Device overtemperature';
		50397506:	sAuxString[i] := 'Temperature error overload';
		50397569:   sAuxString[i] := 'Phy overtemperature';
		100663561:  sAuxString[i] := 'Start up parameter rejected';
		100663562:  sAuxString[i] := 'Start up parameter deviation in length';
		100663631: 	sAuxString[i] := 'Parameter error';
		100663632:  sAuxString[i] := 'Parameter missing in the device';
		100663688:  sAuxString[i] := 'Module identification check skipped';
		100663689:  sAuxString[i] := 'Module identification check failed';
		100794678: 	sAuxString[i] := 'Higher threshold exceeded';
		100794679:  sAuxString[i] := 'Lower threshold underflow';
		100794680:  sAuxString[i] := 'Value out of range';
		100991074:  sAuxString[i] := 'Parameter set invalid';
		117768550:  sAuxString[i] := 'Measuring range exceeded';
		117899621:  sAuxString[i] := 'Overflow of the process variable range';
		117899623:  sAuxString[i] := 'Underflow of the process variable range';
		134218030:  sAuxString[i] := 'Device address invalid';
		134218037:  sAuxString[i] := 'Wirefracture detected';
		134218130:  sAuxString[i] := 'Invalid cycle time';
		134283556:  sAuxString[i] := 'AP master lost';
		134283559:  sAuxString[i] := 'Communication to AP module interrupted';
		134283568:  sAuxString[i] := 'Output process data watchdog of the AP module expired';
		134283569:  sAuxString[i] := 'Input process data watchdog of the AP module expired';
		134283570:  sAuxString[i] := 'Output process data watchdog of the interface expired';
		134283571:  sAuxString[i] := 'Input process data watchdog of the interface expired';
		134283572:  sAuxString[i] := 'AP master toggle bit error';
		134283682:  sAuxString[i] := 'Device in emergency operation system state';
		134283684:  sAuxString[i] := 'Device variant mismatch';
		134283693:  sAuxString[i] := 'System state change to operation failed';
		134283716:  sAuxString[i] := 'AP modules detected';						  
		134283775:  sAuxString[i] := 'Device not ready';								  
		134283797:  sAuxString[i] := 'Device forced to communication loopback';		  
		134283813:  sAuxString[i] := 'Invalid topology';								  
		134318095:  sAuxString[i] := 'AP process data internal error';				  
		134480273:  sAuxString[i] := 'Status change request';							  
		134480275:  sAuxString[i] := 'Sync manager invalid address';					  
		134480276:  sAuxString[i] := 'Sync manager invalid IO size';					  
		134480277: 	sAuxString[i] := 'Sync manager invalid configuration';			  
		134480278:  sAuxString[i] := 'Dc activation register invalid';				  
		134480279:  sAuxString[i] := 'Sync type not supported';						  
		134873352:  sAuxString[i] := 'IO link event';									  
		134873420:  sAuxString[i] := 'IO link invalid cycle time';					  
		134873421:  sAuxString[i] := 'Version error incompatible protocol version';	  
		134873422:  sAuxString[i] := 'ISDU batch failed';								  
		134873451:  sAuxString[i] := 'Wrong vendorID';								  
		134873463:  sAuxString[i] := 'Backup inconsistency upload error';				  
		134873464:  sAuxString[i] := 'Parmeter inconsistency download error';			  
		134873471:  sAuxString[i] := 'Process data configuration error';				  
		134873474:  sAuxString[i] := 'IO link events overflow';						  
		134873475:  sAuxString[i] := 'Memory out of range';							  
		134873476:  sAuxString[i] := 'Data storage index not available';				  
		134873477:  sAuxString[i] := 'Non specific error during data storage';		  
		134873512:  sAuxString[i] := 'Wrong deviceID';								  
		134873513:  sAuxString[i] := 'No device connected';							  
		167772490:  sAuxString[i] := 'Fuse blown opened';								  
		167837945:  sAuxString[i] := 'Error Rte module watchdog monitoring';			  
		184549646:  sAuxString[i] := 'General software error';						  
		184549696:  sAuxString[i] := 'System retart';									  
		184811703:  sAuxString[i] := 'Firmware invalid';								  
		185074063:  sAuxString[i] := 'Unsupported full diagnostic image version';		
		185074064:  sAuxString[i] := 'Unsupported diagnostic version';			  
		185139496:  sAuxString[i] := 'APDD invalid';									  
		185139497:  sAuxString[i] := 'Start up APDD invalid';							  
		218169821:  sAuxString[i] := 'Diagnosis trace resetted';						  
		65535:      sAuxString[i] := 'Invalid slaveID or communication error';		  
																				  
		ELSE
			sAuxString[i] := 'Unknown error. Check communication with device. ' ;	
		END_CASE
		
		sAuxString[i]:=Concat (auxModuleNumber[i], sAuxString[i]);
	
		
		sErrorString := Concat(sErrorString,sAuxString[i]);
		sErrorString := Concat(sErrorString,'. ');
		//q_stState.error := TRUE;
		//sAuxString[i] := Concat(q_sErrorString,sAuxString[i]);	
	END_IF
	//q_sErrorString := sAuxString[i];
END_FOR

q_sErrorString := Concat(sErrorString, ' ');
q_sErrorString := Concat(q_sErrorString, ';');
