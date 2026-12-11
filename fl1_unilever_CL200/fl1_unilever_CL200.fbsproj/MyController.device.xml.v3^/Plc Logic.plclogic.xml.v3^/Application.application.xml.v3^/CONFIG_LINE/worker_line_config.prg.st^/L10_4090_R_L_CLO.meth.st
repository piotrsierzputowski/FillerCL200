__METADATA__
{
  "v3Meta": {
    "objectGuid": "25e9d459-e2c9-4182-8632-0b09e0985a02",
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
METHOD L10_4090_R_L_CLO
VAR_INPUT
END_VAR
__IMPLEMENTATION__
rotatorMachine.rotator12VacumPump.ster.dir				:= FALSE;
rotatorMachine.rotator34VacumPump.ster.dir				:= FALSE;		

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

machine.lineConfig.MES := SIMULATION;

N1_Axis.Scaling.InvertDirection := TRUE;
P1_Axis.Scaling.InvertDirection := TRUE;
