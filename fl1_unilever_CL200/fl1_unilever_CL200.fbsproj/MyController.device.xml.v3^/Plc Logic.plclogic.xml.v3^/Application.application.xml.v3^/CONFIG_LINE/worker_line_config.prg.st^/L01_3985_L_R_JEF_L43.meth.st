__METADATA__
{
  "v3Meta": {
    "objectGuid": "5a122a77-04b4-47c2-923f-4c6a1a62d494",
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
METHOD L01_3985_L_R_JEF_L43
VAR_INPUT
END_VAR
__IMPLEMENTATION__
rotatorMachine.rotator12VacumPump.ster.dir				:= FALSE;
rotatorMachine.rotator34VacumPump.ster.dir				:= FALSE;		

machine.config.factorySim 								:= FALSE;
machine.config.nozzlesPos_Clean							:= 2700;


machine.lineConfig.rotator1Cam_IP				:= '172.16.111.226';

machine.lineConfig.BottleSorter_serverPLC_IPAdr	:= '172.16.111.245';
machine.lineConfig.CapSorter_serverPLC_IPAdr	:= '172.16.111.246';
machine.lineConfig.Outfeed_serverPLC_IPAdr		:= '172.16.111.239';
machine.lineConfig.Multicarrier_serverPLC_IPAdr	:= '172.16.111.244';

machine.lineConfig.hmi_ip						:= '172.16.111.251';
machine.lineConfig.hmi_pdp_ip					:= '172.16.111.215';
