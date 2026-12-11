__METADATA__
{
  "v3Meta": {
    "objectGuid": "f11723ba-ee74-4eb5-a1d8-0b97092a836b",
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
METHOD L07_4042_L_R_BZG
VAR_INPUT
END_VAR
__IMPLEMENTATION__
rotatorMachine.rotator12VacumPump.ster.dir				:= FALSE;
rotatorMachine.rotator34VacumPump.ster.dir				:= FALSE;		

machine.config.factorySim 								:= FALSE;
machine.config.nozzlesPos_Clean							:= 2600;
machine.config.enableValveT								:= TRUE;

machine.lineConfig.rotator1Cam_IP				:= '172.16.111.226';

machine.lineConfig.BottleSorter_serverPLC_IPAdr	:= '172.16.111.245';
machine.lineConfig.CapSorter_serverPLC_IPAdr	:= '172.16.111.246';
machine.lineConfig.Outfeed_serverPLC_IPAdr		:= '172.16.111.239';
machine.lineConfig.Multicarrier_serverPLC_IPAdr	:= '172.16.111.244';

machine.lineConfig.hmi_ip						:= '172.16.111.251';
machine.lineConfig.hmi_pdp_ip					:= '172.16.111.215';

machine.lineConfig.tank_linearization_a			:= 0.01470588;
machine.lineConfig.tank_linearization_b			:= 0.0;

machine.lineConfig.valveA_prod_mode				:= TRUE; //0 - valve A still open during normal production; 1 - valve A opening and closing using hy

machine.fillerAutoVenting.param.ventingByDose	:= TRUE;
