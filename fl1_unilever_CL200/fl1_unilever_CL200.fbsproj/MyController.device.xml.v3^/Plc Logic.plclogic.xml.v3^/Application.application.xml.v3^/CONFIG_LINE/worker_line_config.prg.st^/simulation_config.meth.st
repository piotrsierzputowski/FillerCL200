__METADATA__
{
  "v3Meta": {
    "objectGuid": "a27d7fbe-3471-4ee0-abf9-bd59a0561bb1",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD simulation_config
VAR_INPUT
END_VAR
__IMPLEMENTATION__
rotatorMachine.rotator12VacumPump.driveCtrl.dir				:= FALSE;
rotatorMachine.rotator34VacumPump.driveCtrl.dir				:= FALSE;		

machine.config.factorySim 								:= TRUE;
machine.config.nozzlesPos_Clean							:= 2700;
machine.config.enableValveT_V2								:= FALSE;

machine.lineConfig.BottleSorter_serverPLC_IPAdr	:= '172.16.111.245';
machine.lineConfig.CapSorter_serverPLC_IPAdr	:= '172.16.111.246';
machine.lineConfig.Outfeed_serverPLC_IPAdr		:= '172.16.111.239';
machine.lineConfig.Multicarrier_serverPLC_IPAdr	:= '172.16.111.244';

machine.lineConfig.hmi_ip						:= '172.16.111.251';
machine.lineConfig.hmi_pdp_ip					:= '172.16.111.215';

machine.lineConfig.MES := SIMULATION;

machine.lineConfig.valveA_V1_prod_mode				:= TRUE; //0 - valve A still open during normal production; 1 - valve A opening and closing using hy
machine.lineConfig.valveF_V4_venting_mode			:= FALSE;//0 - valve F not opening during first phase of filling
machine.lineConfig.maintainTankLevel_bypass_Cleaning := TRUE; //1 - control level by opening bypass D

machine.Y_errorCode.motorName:='52A1';
machine.P_errorCode.motorName:='54A1';
machine.Y_errorCode.dynamicTextNumber:=9;	// HMI FL1.ALARM.2
machine.P_errorCode.dynamicTextNumber:=10;	// HMI FL1.ALARM.128
rotatormachine.R1_errorCode.motorName:='82A1';
rotatormachine.R2_errorCode.motorName:='84A1';
rotatormachine.R3_errorCode.motorName:='86A1';
rotatormachine.R4_errorCode.motorName:='88A1';


machine.CPX_1.drive.i_sDeviceName := 'Device 380A1';
machine.CPX_1.drive.i_iNumberOfModules := 16;
machine.CPX_1.drive.i_iConnectionID := 264;
machine.CPX_1.drive.i_iDynamicTextNumber := 3;

machine.CPX_1_1.drive.i_sDeviceName := 'Device 392A1';
machine.CPX_1_1.drive.i_iNumberOfModules := 5;
machine.CPX_1_1.drive.i_iConnectionID := 265;
machine.CPX_1_1.drive.i_iDynamicTextNumber := 4;

machine.CPX_1_2.drive.i_sDeviceName := 'Device 392A2';
machine.CPX_1_2.drive.i_iNumberOfModules := 5;
machine.CPX_1_2.drive.i_iConnectionID := 266;
machine.CPX_1_2.drive.i_iDynamicTextNumber := 5;
