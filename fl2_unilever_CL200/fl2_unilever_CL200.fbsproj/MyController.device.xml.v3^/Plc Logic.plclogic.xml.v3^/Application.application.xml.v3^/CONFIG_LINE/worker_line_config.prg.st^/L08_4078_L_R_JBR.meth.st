__METADATA__
{
  "v3Meta": {
    "objectGuid": "eb18bf69-d878-40ba-a28a-bb1a6209c6a3",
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
METHOD L08_4078_L_R_JBR
VAR_INPUT
END_VAR
__IMPLEMENTATION__
machine.config.factorySim 								:= TRUE;
machine.config.nozzlesPos_Clean							:= 2700;
machine.config.enableValveT								:= FALSE;

machine.lineConfig.rotator1Cam_IP				:= '172.16.111.226';

machine.lineConfig.BottleSorter_serverPLC_IPAdr	:= '172.16.111.245';
machine.lineConfig.CapSorter_serverPLC_IPAdr	:= '172.16.111.246';
machine.lineConfig.Outfeed_serverPLC_IPAdr		:= '172.16.111.239';
machine.lineConfig.Multicarrier_serverPLC_IPAdr	:= '172.16.111.244';

machine.lineConfig.hmi_ip						:= '172.16.111.251';
machine.lineConfig.hmi_pdp_ip					:= '172.16.111.215';


machine.lineConfig.valveA_prod_mode				:= TRUE; //0 - valve A still open during normal production; 1 - valve A opening and closing using hy
machine.lineConfig.valveF_venting_mode			:= FALSE;//0 - valve F not opening during first phase of filling
machine.lineConfig.maintainTankLevel_bypass_Cleaning := TRUE; //1 - control level by opening bypass D
