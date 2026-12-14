__METADATA__
{
  "v3Meta": {
    "objectGuid": "951dc0ec-0396-49fb-9840-bf1bcf9299f4",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
///////Single nozzle manual mode
//Nozzle 1
IF wMBDos_NozzleOpen01_16.0 THEN	fillerMachine.nozzleDosing[1].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.0 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.0 THEN	fillerMachine.nozzleDosing[1].drive.closeNozzle();		wMBDos_NozzleClose01_16.0 := FALSE;	END_IF
//Nozzle 2
IF wMBDos_NozzleOpen01_16.1 THEN	fillerMachine.nozzleDosing[2].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.1 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.1 THEN	fillerMachine.nozzleDosing[2].drive.closeNozzle();		wMBDos_NozzleClose01_16.1 := FALSE;	END_IF
//Nozzle 3
IF wMBDos_NozzleOpen01_16.2 THEN	fillerMachine.nozzleDosing[3].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.2 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.2 THEN	fillerMachine.nozzleDosing[3].drive.closeNozzle();		wMBDos_NozzleClose01_16.2 := FALSE;	END_IF
//Nozzle 4
IF wMBDos_NozzleOpen01_16.3 THEN	fillerMachine.nozzleDosing[4].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.3 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.3 THEN	fillerMachine.nozzleDosing[4].drive.closeNozzle();		wMBDos_NozzleClose01_16.3 := FALSE;	END_IF
//Nozzle 5
IF wMBDos_NozzleOpen01_16.4 THEN	fillerMachine.nozzleDosing[5].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.4 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.4 THEN	fillerMachine.nozzleDosing[5].drive.closeNozzle();		wMBDos_NozzleClose01_16.4 := FALSE;	END_IF
//Nozzle 6
IF wMBDos_NozzleOpen01_16.5 THEN	fillerMachine.nozzleDosing[6].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.5 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.5 THEN	fillerMachine.nozzleDosing[6].drive.closeNozzle();		wMBDos_NozzleClose01_16.5 := FALSE;	END_IF
//Nozzle 7
IF wMBDos_NozzleOpen01_16.6 THEN	fillerMachine.nozzleDosing[7].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.6 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.6 THEN	fillerMachine.nozzleDosing[7].drive.closeNozzle();		wMBDos_NozzleClose01_16.6 := FALSE;	END_IF
//Nozzle 8
IF wMBDos_NozzleOpen01_16.7 THEN	fillerMachine.nozzleDosing[8].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.7 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.7 THEN	fillerMachine.nozzleDosing[8].drive.closeNozzle();		wMBDos_NozzleClose01_16.7 := FALSE;	END_IF
//Nozzle 9
IF wMBDos_NozzleOpen01_16.8 THEN	fillerMachine.nozzleDosing[9].drive.openNozzle(TRUE);		wMBDos_NozzleOpen01_16.8 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.8 THEN	fillerMachine.nozzleDosing[9].drive.closeNozzle();		wMBDos_NozzleClose01_16.8 := FALSE;	END_IF
//Nozzle 10
IF wMBDos_NozzleOpen01_16.9 THEN	fillerMachine.nozzleDosing[10].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.9 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.9 THEN	fillerMachine.nozzleDosing[10].drive.closeNozzle();		wMBDos_NozzleClose01_16.9 := FALSE;	END_IF
//Nozzle 11
IF wMBDos_NozzleOpen01_16.10 THEN
	fillerMachine.nozzleDosing[11].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.10 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.10 THEN	
	fillerMachine.nozzleDosing[11].drive.closeNozzle();		wMBDos_NozzleClose01_16.10 := FALSE;	END_IF
//Nozzle 12
IF wMBDos_NozzleOpen01_16.11 THEN	fillerMachine.nozzleDosing[12].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.11 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.11 THEN	fillerMachine.nozzleDosing[12].drive.closeNozzle();		wMBDos_NozzleClose01_16.11 := FALSE;	END_IF
//Nozzle 13
IF wMBDos_NozzleOpen01_16.12 THEN	fillerMachine.nozzleDosing[13].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.12 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.12 THEN	fillerMachine.nozzleDosing[13].drive.closeNozzle();		wMBDos_NozzleClose01_16.12 := FALSE;	END_IF
//Nozzle 14
IF wMBDos_NozzleOpen01_16.13 THEN	fillerMachine.nozzleDosing[14].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.13 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.13 THEN	fillerMachine.nozzleDosing[14].drive.closeNozzle();		wMBDos_NozzleClose01_16.13 := FALSE;	END_IF
//Nozzle 15
IF wMBDos_NozzleOpen01_16.14 THEN	fillerMachine.nozzleDosing[15].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.14 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.14 THEN	fillerMachine.nozzleDosing[15].drive.closeNozzle();		wMBDos_NozzleClose01_16.14 := FALSE;	END_IF
//Nozzle 16
IF wMBDos_NozzleOpen01_16.15 THEN	fillerMachine.nozzleDosing[16].drive.openNozzle(TRUE);	wMBDos_NozzleOpen01_16.15 := FALSE;	END_IF
IF wMBDos_NozzleClose01_16.15 THEN	fillerMachine.nozzleDosing[16].drive.closeNozzle();		wMBDos_NozzleClose01_16.15 := FALSE;	END_IF
//Nozzle 17
IF wMBDos_NozzleOpen17_32.0 THEN	fillerMachine.nozzleDosing[17].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.0 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.0 THEN	fillerMachine.nozzleDosing[17].drive.closeNozzle();		wMBDos_NozzleClose17_32.0 := FALSE;	END_IF
//Nozzle 18
IF wMBDos_NozzleOpen17_32.1 THEN	fillerMachine.nozzleDosing[18].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.1 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.1 THEN	fillerMachine.nozzleDosing[18].drive.closeNozzle();		wMBDos_NozzleClose17_32.1 := FALSE;	END_IF
//Nozzle 19
IF wMBDos_NozzleOpen17_32.2 THEN	fillerMachine.nozzleDosing[19].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.2 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.2 THEN	fillerMachine.nozzleDosing[19].drive.closeNozzle();		wMBDos_NozzleClose17_32.2 := FALSE;	END_IF
//Nozzle 20
IF wMBDos_NozzleOpen17_32.3 THEN	fillerMachine.nozzleDosing[20].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.3 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.3 THEN	fillerMachine.nozzleDosing[20].drive.closeNozzle();		wMBDos_NozzleClose17_32.3 := FALSE;	END_IF
//Nozzle 21
IF wMBDos_NozzleOpen17_32.4 THEN	fillerMachine.nozzleDosing[21].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.4 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.4 THEN	fillerMachine.nozzleDosing[21].drive.closeNozzle();		wMBDos_NozzleClose17_32.4 := FALSE;	END_IF
//Nozzle 22
IF wMBDos_NozzleOpen17_32.5 THEN	fillerMachine.nozzleDosing[22].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.5 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.5 THEN	fillerMachine.nozzleDosing[22].drive.closeNozzle();		wMBDos_NozzleClose17_32.5 := FALSE;	END_IF
//Nozzle 23
IF wMBDos_NozzleOpen17_32.6 THEN	fillerMachine.nozzleDosing[23].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.6 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.6 THEN	fillerMachine.nozzleDosing[23].drive.closeNozzle();		wMBDos_NozzleClose17_32.6 := FALSE;	END_IF
//Nozzle 24
IF wMBDos_NozzleOpen17_32.7 THEN	fillerMachine.nozzleDosing[24].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.7 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.7 THEN	fillerMachine.nozzleDosing[24].drive.closeNozzle();		wMBDos_NozzleClose17_32.7 := FALSE;	END_IF
//Nozzle 25
IF wMBDos_NozzleOpen17_32.8 THEN	fillerMachine.nozzleDosing[25].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.8 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.8 THEN	fillerMachine.nozzleDosing[25].drive.closeNozzle();		wMBDos_NozzleClose17_32.8 := FALSE;	END_IF
//Nozzle 26
IF wMBDos_NozzleOpen17_32.9 THEN	fillerMachine.nozzleDosing[26].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.9 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.9 THEN	fillerMachine.nozzleDosing[26].drive.closeNozzle();		wMBDos_NozzleClose17_32.9 := FALSE;	END_IF
//Nozzle 27
IF wMBDos_NozzleOpen17_32.10 THEN	fillerMachine.nozzleDosing[27].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.10 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.10 THEN	fillerMachine.nozzleDosing[27].drive.closeNozzle();		wMBDos_NozzleClose17_32.10 := FALSE;	END_IF
//Nozzle 28
IF wMBDos_NozzleOpen17_32.11 THEN	fillerMachine.nozzleDosing[28].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.11 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.11 THEN	fillerMachine.nozzleDosing[28].drive.closeNozzle();		wMBDos_NozzleClose17_32.11 := FALSE;	END_IF
//Nozzle 29
IF wMBDos_NozzleOpen17_32.12 THEN	fillerMachine.nozzleDosing[29].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.12 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.12 THEN	fillerMachine.nozzleDosing[29].drive.closeNozzle();		wMBDos_NozzleClose17_32.12 := FALSE;	END_IF
//Nozzle 30
IF wMBDos_NozzleOpen17_32.13 THEN	fillerMachine.nozzleDosing[30].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.13 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.13 THEN	fillerMachine.nozzleDosing[30].drive.closeNozzle();		wMBDos_NozzleClose17_32.13 := FALSE;	END_IF
//Nozzle 31
IF wMBDos_NozzleOpen17_32.14 THEN	fillerMachine.nozzleDosing[31].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.14 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.14 THEN	fillerMachine.nozzleDosing[31].drive.closeNozzle();		wMBDos_NozzleClose17_32.14 := FALSE;	END_IF
//Nozzle 32
IF wMBDos_NozzleOpen17_32.15 THEN	fillerMachine.nozzleDosing[32].drive.openNozzle(TRUE);	wMBDos_NozzleOpen17_32.15 := FALSE;	END_IF
IF wMBDos_NozzleClose17_32.15 THEN	fillerMachine.nozzleDosing[32].drive.closeNozzle();		wMBDos_NozzleClose17_32.15 := FALSE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
///////All nozzles manual mode
IF wMBRun_Cleaning.15 THEN
	FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
		fillerMachine.nozzleDosing[idxNozzle].drive.openNozzle(TRUE);
	END_FOR
	wMBRun_Cleaning.15 := FALSE;
END_IF
IF wMBStop_Cleaning.15 THEN
	FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
		fillerMachine.nozzleDosing[idxNozzle].drive.closeNozzle();
	END_FOR
	wMBStop_Cleaning.15 := FALSE;
END_IF

