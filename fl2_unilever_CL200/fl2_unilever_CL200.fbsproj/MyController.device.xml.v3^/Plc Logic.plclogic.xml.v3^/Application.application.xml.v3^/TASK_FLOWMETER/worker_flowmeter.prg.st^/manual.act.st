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
IF R46057.0 THEN	fillerMachine.nozzleDosing[1].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1111_1110);	END_IF
IF R46058.0 THEN	fillerMachine.nozzleDosing[1].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1111_1110);	END_IF
//Nozzle 2
IF R46057.1 THEN	fillerMachine.nozzleDosing[2].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1111_1101);	END_IF
IF R46058.1 THEN	fillerMachine.nozzleDosing[2].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1111_1101);	END_IF
//Nozzle 3
IF R46057.2 THEN	fillerMachine.nozzleDosing[3].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1111_1011);	END_IF
IF R46058.2 THEN	fillerMachine.nozzleDosing[3].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1111_1011);	END_IF
//Nozzle 4
IF R46057.3 THEN	fillerMachine.nozzleDosing[4].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1111_0111);	END_IF
IF R46058.3 THEN	fillerMachine.nozzleDosing[4].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1111_0111);	END_IF
//Nozzle 5
IF R46057.4 THEN	fillerMachine.nozzleDosing[5].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1110_1111);	END_IF
IF R46058.4 THEN	fillerMachine.nozzleDosing[5].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1110_1111);	END_IF
//Nozzle 6
IF R46057.5 THEN	fillerMachine.nozzleDosing[6].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1101_1111);	END_IF
IF R46058.5 THEN	fillerMachine.nozzleDosing[6].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1101_1111);	END_IF
//Nozzle 7
IF R46057.6 THEN	fillerMachine.nozzleDosing[7].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_1011_1111);	END_IF
IF R46058.6 THEN	fillerMachine.nozzleDosing[7].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_1011_1111);	END_IF
//Nozzle 8
IF R46057.7 THEN	fillerMachine.nozzleDosing[8].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1111_0111_1111);	END_IF
IF R46058.7 THEN	fillerMachine.nozzleDosing[8].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1111_0111_1111);	END_IF
//Nozzle 9
IF R46057.8 THEN	fillerMachine.nozzleDosing[9].drive.openNozzle(TRUE);		R46057:= R46057 AND ( 2#1111_1110_1111_1111);	END_IF
IF R46058.8 THEN	fillerMachine.nozzleDosing[9].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1110_1111_1111);	END_IF
//Nozzle 10
IF R46057.9 THEN	fillerMachine.nozzleDosing[10].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#1111_1101_1111_1111);	END_IF
IF R46058.9 THEN	fillerMachine.nozzleDosing[10].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1101_1111_1111);	END_IF
//Nozzle 11
IF R46057.10 THEN
	fillerMachine.nozzleDosing[11].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#1111_1011_1111_1111);	END_IF
IF R46058.10 THEN	
	fillerMachine.nozzleDosing[11].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_1011_1111_1111);	END_IF
//Nozzle 12
IF R46057.11 THEN	fillerMachine.nozzleDosing[12].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#1111_0111_1111_1111);	END_IF
IF R46058.11 THEN	fillerMachine.nozzleDosing[12].drive.closeNozzle();		R46058:= R46058 AND ( 2#1111_0111_1111_1111);	END_IF
//Nozzle 13
IF R46057.12 THEN	fillerMachine.nozzleDosing[13].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#1110_1111_1111_1111);	END_IF
IF R46058.12 THEN	fillerMachine.nozzleDosing[13].drive.closeNozzle();		R46058:= R46058 AND ( 2#1110_1111_1111_1111);	END_IF
//Nozzle 14
IF R46057.13 THEN	fillerMachine.nozzleDosing[14].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#1101_1111_1111_1111);	END_IF
IF R46058.13 THEN	fillerMachine.nozzleDosing[14].drive.closeNozzle();		R46058:= R46058 AND ( 2#1101_1111_1111_1111);	END_IF
//Nozzle 15
IF R46057.14 THEN	fillerMachine.nozzleDosing[15].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#1011_1111_1111_1111);	END_IF
IF R46058.14 THEN	fillerMachine.nozzleDosing[15].drive.closeNozzle();		R46058:= R46058 AND ( 2#1011_1111_1111_1111);	END_IF
//Nozzle 16
IF R46057.15 THEN	fillerMachine.nozzleDosing[16].drive.openNozzle(TRUE);	R46057:= R46057 AND ( 2#0111_1111_1111_1111);	END_IF
IF R46058.15 THEN	fillerMachine.nozzleDosing[16].drive.closeNozzle();		R46058:= R46058 AND ( 2#0111_1111_1111_1111);	END_IF
//Nozzle 17
IF R46059.0 THEN	fillerMachine.nozzleDosing[17].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1111_1110);	END_IF
IF R46060.0 THEN	fillerMachine.nozzleDosing[17].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1111_1110);	END_IF
//Nozzle 18
IF R46059.1 THEN	fillerMachine.nozzleDosing[18].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1111_1101);	END_IF
IF R46060.1 THEN	fillerMachine.nozzleDosing[18].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1111_1101);	END_IF
//Nozzle 19
IF R46059.2 THEN	fillerMachine.nozzleDosing[19].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1111_1011);	END_IF
IF R46060.2 THEN	fillerMachine.nozzleDosing[19].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1111_1011);	END_IF
//Nozzle 20
IF R46059.3 THEN	fillerMachine.nozzleDosing[20].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1111_0111);	END_IF
IF R46060.3 THEN	fillerMachine.nozzleDosing[20].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1111_0111);	END_IF
//Nozzle 21
IF R46059.4 THEN	fillerMachine.nozzleDosing[21].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1110_1111);	END_IF
IF R46060.4 THEN	fillerMachine.nozzleDosing[21].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1110_1111);	END_IF
//Nozzle 22
IF R46059.5 THEN	fillerMachine.nozzleDosing[22].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1101_1111);	END_IF
IF R46060.5 THEN	fillerMachine.nozzleDosing[22].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1101_1111);	END_IF
//Nozzle 23
IF R46059.6 THEN	fillerMachine.nozzleDosing[23].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_1011_1111);	END_IF
IF R46060.6 THEN	fillerMachine.nozzleDosing[23].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_1011_1111);	END_IF
//Nozzle 24
IF R46059.7 THEN	fillerMachine.nozzleDosing[24].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1111_0111_1111);	END_IF
IF R46060.7 THEN	fillerMachine.nozzleDosing[24].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1111_0111_1111);	END_IF
//Nozzle 25
IF R46059.8 THEN	fillerMachine.nozzleDosing[25].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1110_1111_1111);	END_IF
IF R46060.8 THEN	fillerMachine.nozzleDosing[25].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1110_1111_1111);	END_IF
//Nozzle 26
IF R46059.9 THEN	fillerMachine.nozzleDosing[26].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1101_1111_1111);	END_IF
IF R46060.9 THEN	fillerMachine.nozzleDosing[26].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1101_1111_1111);	END_IF
//Nozzle 27
IF R46059.10 THEN	fillerMachine.nozzleDosing[27].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_1011_1111_1111);	END_IF
IF R46060.10 THEN	fillerMachine.nozzleDosing[27].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_1011_1111_1111);	END_IF
//Nozzle 28
IF R46059.11 THEN	fillerMachine.nozzleDosing[28].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1111_0111_1111_1111);	END_IF
IF R46060.11 THEN	fillerMachine.nozzleDosing[28].drive.closeNozzle();		R46060:= R46060 AND ( 2#1111_0111_1111_1111);	END_IF
//Nozzle 29
IF R46059.12 THEN	fillerMachine.nozzleDosing[29].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1110_1111_1111_1111);	END_IF
IF R46060.12 THEN	fillerMachine.nozzleDosing[29].drive.closeNozzle();		R46060:= R46060 AND ( 2#1110_1111_1111_1111);	END_IF
//Nozzle 30
IF R46059.13 THEN	fillerMachine.nozzleDosing[30].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1101_1111_1111_1111);	END_IF
IF R46060.13 THEN	fillerMachine.nozzleDosing[30].drive.closeNozzle();		R46060:= R46060 AND ( 2#1101_1111_1111_1111);	END_IF
//Nozzle 31
IF R46059.14 THEN	fillerMachine.nozzleDosing[31].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#1011_1111_1111_1111);	END_IF
IF R46060.14 THEN	fillerMachine.nozzleDosing[31].drive.closeNozzle();		R46060:= R46060 AND ( 2#1011_1111_1111_1111);	END_IF
//Nozzle 32
IF R46059.15 THEN	fillerMachine.nozzleDosing[32].drive.openNozzle(TRUE);	R46059:= R46059 AND ( 2#0111_1111_1111_1111);	END_IF
IF R46060.15 THEN	fillerMachine.nozzleDosing[32].drive.closeNozzle();		R46060:= R46060 AND ( 2#0111_1111_1111_1111);	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
///////All nozzles manual mode
IF R40081.15 THEN
	FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
		fillerMachine.nozzleDosing[idxNozzle].drive.openNozzle(TRUE);
	END_FOR
	R40081:= R40081 AND ( 2#0111_1111_1111_1111);
END_IF
IF R40082.15 THEN
	FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
		fillerMachine.nozzleDosing[idxNozzle].drive.closeNozzle();
	END_FOR
	R40082:= R40082 AND ( 2#0111_1111_1111_1111);
END_IF

