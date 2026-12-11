__METADATA__
{
  "v3Meta": {
    "objectGuid": "6ae1c829-ef0d-4387-8985-ed45e1f51143",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
PROGRAM worker_opcUA_cleaning
VAR
END_VAR
__IMPLEMENTATION__
opcUA_FillerProcessCom	:= FillerProcessCom;
opcUA_CIP_Inputs		:= CIP_Inputs;
opcUA_CIP_Outputs		:= CIP_Outputs;
opcUA_CIP_DrainValveOpen:= CIP_DrainValveOpen;


opcUA_distep_AutoCleaning			:= worker_autoCleaning.distep_AutoCleaning;
opcUA_distep_FB_NozzlesCleaning		:= machine.nozzlesCleaning.drive.distep_FB_NozzlesCleaning;
opcUA_distep_FB_ConnectionClean		:= machine.connectionCleaning.drive.distep_FB_ConnectionClean;
opcUA_distep_FB_TankCleaning		:= machine.tankCleaning.drive.distep_FB_TankCleaning;
opcUA_distep_FB_NozzlesBlowing		:= machine.nozzlesBlowing.drive.distep_FB_NozzlesBlowing;

opcUA_rVolumeMeasureBuffertank_L	:= rVolumeMeasureBuffertank_L;
opcUA_rPressureMeasureBuffertank_Bar:= rPressureMeasureBuffertank_Bar;

opcUA_vA_MainInletValve					:= machine.vA_MainInletValve.state.out;
opcUA_vD_inletDrainValve				:= machine.vD_inletDrainValve.state.out;
opcUA_vF_TankDrainValve					:= machine.vF_TankDrainValve.state.out;
opcUA_vH_sprayBollsValve				:= machine.vH_sprayBollsValve.state.out;
opcUA_vI_sprayBollsValve				:= machine.vI_sprayBollsValve.state.out;
opcUA_vT_CIPValve						:= machine.vT_CIPValve.state.out;
opcUA_vN_ManifoldValve					:= machine.vN_ManifoldValve.state.out;
opcUA_vO_ManifoldValve					:= machine.vO_ManifoldValve.state.out;
opcUA_vP_ManifoldValve					:= machine.vP_ManifoldValve.state.out;
opcUA_vR_ManifoldValve					:= machine.vR_ManifoldValve.state.out;
opcUA_vS_ManifoldValve					:= machine.vS_ManifoldValve.state.out;
opcUA_vJ1_colectorDrainValve			:= machine.vJ1_colectorDrainValve.state.out;
opcUA_vJ2_colectorDrainValve			:= machine.vJ2_colectorDrainValve.state.out;
opcUA_vJ_CleaningManifoldValve			:= machine.vJ_CleaningManifoldValve.state.out;
opcUA_vK_cleaningValve					:= machine.vK_cleaningValve.state.out;
opcUA_vX_RinsingCollectorValve			:= machine.vX_RinsingCollectorValve.state.out;
opcUA_vY_RinsingCollectorValve			:= machine.vY_RinsingCollectorValve.state.out;
opcUA_vZ_RinsingCollectorValve			:= machine.vZ_RinsingCollectorValve.state.out;


opcUA_xOut_Nozzle						:= xOut_Nozzle;

opcUA_globalAlarm						:= machine.state.globalAlarm;



