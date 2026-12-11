__METADATA__
{
  "v3Meta": {
    "objectGuid": "6416c600-5ca8-432c-8676-736e6ae14be4",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
	RETURN;	
END_IF

CASE diStep_ReadWriteSDO OF

0: 
IF q_stState.can_OK THEN
	diStep_ReadWriteSDO:= 10;
END_IF

//############## Read I2TM ##############

10:
fbWriteSDO.ENABLE:=FALSE;
fbReadSDO.ENABLE:=TRUE;
fbReadSDO.INDEX:= 16#2042;
fbReadSDO.SUBINDEX:= 16#23;
fbReadSDO.DATA:= ADR(arrayReadI2tm); 

IF fbReadSDO.CONFIRM OR fbReadSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 15;
END_IF

15: 
stConvI2TM.abValue := arrayReadI2tm ;
q_stState.I2TM := INT_TO_REAL(stConvI2TM.rValue); 

IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 20;
END_IF
	
//############## Read OTR ##############

20:
fbWriteSDO.ENABLE:=FALSE;
fbReadSDO.ENABLE:=TRUE;
fbReadSDO.INDEX:= 16#2002;
fbReadSDO.SUBINDEX:= 16#6;
fbReadSDO.DATA:= ADR(arrayReadOTR); 

IF fbReadSDO.CONFIRM OR fbReadSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 25;
END_IF

25: 
stConvOTR.abValue := arrayReadOTR ; 

IF q_stState.runing THEN 
	q_stState.motTorque := ABS(INT_TO_REAL(WORD_TO_INT(stConvOTR.rValue))/10.0);
ELSE
	q_stState.motTorque := 0.0;
END_IF

IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 30;
END_IF


//############## Read THR ##############

30:
fbWriteSDO.ENABLE:=FALSE;
fbReadSDO.ENABLE:=TRUE;
fbReadSDO.INDEX:= 16#2042;
fbReadSDO.SUBINDEX:= 16#1F;
fbReadSDO.DATA:= ADR(arrayReadTHR); 

IF fbReadSDO.CONFIRM OR fbReadSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 35;
END_IF

35: 
stConvTHR.abValue := arrayReadTHR ;
q_stState.THR := stConvTHR.rValue; 

IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 40;	//100;
END_IF

//############## Read ACC ##############

40:
fbWriteSDO.ENABLE:=FALSE;
fbReadSDO.ENABLE:=TRUE;
fbReadSDO.INDEX:= 16#203C;
fbReadSDO.SUBINDEX:= 16#2;
fbReadSDO.DATA:= ADR(arrayReadACC); 

IF fbReadSDO.CONFIRM OR fbReadSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 45;
END_IF

45: 
stConvACC.abValue := arrayReadACC;
q_stState.ACC := (stConvACC.rValue * 0.1); 

IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 100;
END_IF

//############## Autotune ##############

100:
IF i_stSter.enable AND q_stState.can_OK AND q_stState.pwrStatus AND NOT q_stState.runing AND xAutotune THEN
	xAutotuneDone := FALSE;
	xAutotuneError := FALSE;
	diStep_ReadWriteSDO:= 110;
ELSE 
	diStep_ReadWriteSDO:= 0;
END_IF

//Write default FR1 value
110:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2036;
fbWriteSDO.SUBINDEX:= 16#E;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(1);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 115;
END_IF

115:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 120;
END_IF

//Write default CD1 value
120:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2036;
fbWriteSDO.SUBINDEX:= 16#18;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(1);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 125;
END_IF

125:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 130;
END_IF

//Write default CHCF value
130:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2036;
fbWriteSDO.SUBINDEX:= 16#2;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(1);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 135;
END_IF

135:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 140;
END_IF

//Write default RFC value
140:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2036;
fbWriteSDO.SUBINDEX:= 16#C;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(96); //96? 98???
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 145;
END_IF

145:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 200;
END_IF

//Autotune
200:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2042;
fbWriteSDO.SUBINDEX:= 16#9;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(1);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 205;
END_IF

205:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 210;
END_IF

//Read Autotune status
210:
fbWriteSDO.ENABLE:=FALSE;
fbReadSDO.ENABLE:=TRUE;
fbReadSDO.INDEX:= 16#2042;
fbReadSDO.SUBINDEX:= 16#A;
fbReadSDO.DATA:= ADR(arrayReadTest); 

IF fbReadSDO.CONFIRM OR fbReadSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 215;
END_IF

215: 
IF fbTP_RWSDO_Interval.Q THEN
	IF arrayReadTest[0]=4 THEN // IF autotune 4 = Done
		diStep_ReadWriteSDO:= 300;
	ELSIF arrayReadTest[0]=3 THEN // IF autotune 3 = Failed
		diStep_ReadWriteSDO:= 5000;
	ELSIF arrayReadTest[0]=1 OR arrayReadTest[0]=2 THEN // IF autotune 1 = Pending or 2 = In progress
		diStep_ReadWriteSDO:= 210;
	ELSIF arrayReadTest[0]=0 THEN
		diStep_ReadWriteSDO:= 200;	// IF autotune 0 = Not done
	END_IF
END_IF


//Write FR1 value
300:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2036;
fbWriteSDO.SUBINDEX:= 16#E;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(167);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 305;
END_IF

305:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 310;
END_IF


//Write CD1 value
310:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2036;
fbWriteSDO.SUBINDEX:= 16#18;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(20);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 315;
END_IF

315:
IF fbTP_RWSDO_Interval.Q THEN
	IF THIS^.i_stParam.synchronousMotor THEN
		diStep_ReadWriteSDO:= 400;
	ELSE
		diStep_ReadWriteSDO:= 4000;
	END_IF
END_IF

//Synchronous motors: write RSAS, LDS, LQS

//Write RSAS value
400:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2042;
fbWriteSDO.SUBINDEX:= 16#53;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(THIS^.i_stParam.RSAS);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 405;
END_IF

405:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 410;
END_IF


//Write LDS value
410:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2042;
fbWriteSDO.SUBINDEX:= 16#4B;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(THIS^.i_stParam.LDS);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 415;
END_IF

415:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 420;
END_IF

//Write LQS value
420:
fbReadSDO.ENABLE:= FALSE;
fbWriteSDO.ENABLE:= TRUE;
fbWriteSDO.INDEX:= 16#2042;
fbWriteSDO.SUBINDEX:= 16#4C;
fbWriteSDO.DATALENGTH:= 2;
arrayWrite[0] := WORD_TO_BYTE(THIS^.i_stParam.LQS);
arrayWrite[1] := WORD_TO_BYTE(0);
fbWriteSDO.DATA:= ADR(arrayWrite);

IF fbWriteSDO.CONFIRM OR fbWriteSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 425;
END_IF

425:
IF fbTP_RWSDO_Interval.Q THEN
	diStep_ReadWriteSDO:= 4000;
END_IF





//Custom read SDO
500: //Set Dead SDO parameters and go to 501
501:
fbWriteSDO.ENABLE:= FALSE;
fbReadSDO.ENABLE:= TRUE;
fbReadSDO.INDEX;
fbReadSDO.SUBINDEX;
fbReadSDO.DATA:= ADR(arrayReadTest); 

IF fbReadSDO.CONFIRM OR fbReadSDO.ERROR <> 0 THEN
	fbWriteSDO.ENABLE:=FALSE;
	fbReadSDO.ENABLE:=FALSE;
	diStep_ReadWriteSDO:= 502;
END_IF

502: 
stConvTest.abValue := arrayReadTest ;

// End of Autotune part
4000:
xAutotune := FALSE;
xAutotuneDone := TRUE;
diStep_ReadWriteSDO := 0;


5000:
xAutotune := FALSE;
xAutotuneError := TRUE;
diStep_ReadWriteSDO := 0;

END_CASE

//############## Read/Write FBs ##############
uiDataSize := 2;

fbReadSDO(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	TIMEOUT:= 500, 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	DATALENGTH:= uiDataSize);


fbWriteSDO(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	TIMEOUT:= 500, 
	DEVICE:= UINT_TO_USINT (i_uiNodeID));
	
fbTP_RWSDO_Interval(IN:= NOT fbWriteSDO.ENABLE AND NOT fbReadSDO.ENABLE, PT:= T#1000MS,);
