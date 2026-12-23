__METADATA__
{
  "v3Meta": {
    "objectGuid": "fc0606d0-e280-495a-935f-9decfddd4386",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
iuiDRV_R1_MaxCurrent:= rotatorMachine.rotator1Module.param.wCTRL_I_max;
iuiDRV_R1_FollowingErr:= rotatorMachine.rotator1Module.param.wp_diff;

iuiDRV_R2_MaxCurrent:= rotatorMachine.rotator2Module.param.wCTRL_I_max;
iuiDRV_R2_FollowingErr:= rotatorMachine.rotator2Module.param.wp_diff;

iuiDRV_R3_MaxCurrent:= rotatorMachine.rotator3Module.param.wCTRL_I_max;
iuiDRV_R3_FollowingErr:= rotatorMachine.rotator3Module.param.wp_diff;

iuiDRV_R4_MaxCurrent:= rotatorMachine.rotator4Module.param.wCTRL_I_max;
iuiDRV_R4_FollowingErr:= rotatorMachine.rotator4Module.param.wp_diff;

iTorqueRotoator1 	:= iuDRV_R1_ActTorque;
iCurrentRotator1	:= iuDRV_R1_ActCurrent;

iTorqueRotoator2 	:= iuDRV_R2_ActTorque;
iCurrentRotator2	:= iuDRV_R2_ActCurrent;

iTorqueRotoator3 	:= iuDRV_R3_ActTorque;
iCurrentRotator3	:= iuDRV_R3_ActCurrent;

iTorqueRotoator4 	:= iuDRV_R4_ActTorque;
iCurrentRotator4	:= iuDRV_R4_ActCurrent;
