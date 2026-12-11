__METADATA__
{
  "v3Meta": {
    "objectGuid": "12ce7e02-82cc-4274-8945-da1ababf12ba",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(*
ETH_FillerToCapperMultibelt.conveyorWork		:= machine.multibeltCoveyor.state.runing;

ETH_FillerToCapperMultibelt.rMB1_ActPos			:= MB1_Axis.fActPosition;
ETH_FillerToCapperMultibelt.xMB1_PosIn			:= machine.multibeltModule.state.mb1_PosIn;
ETH_FillerToCapperMultibelt.xMB1_PosOut			:= machine.multibeltModule.state.mb1_PosOut; 
ETH_FillerToCapperMultibelt.xMB1_Separator		:= machine.separatorMB1.state.out;
ETH_FillerToCapperMultibelt.xMB1_SepaHide		:= machine.separatorMB1.state.inOK;

ETH_FillerToCapperMultibelt.rMB2_ActPos			:= MB2_Axis.fActPosition;
ETH_FillerToCapperMultibelt.xMB2_PosIn			:= machine.multibeltModule.state.mb2_PosIn;
ETH_FillerToCapperMultibelt.xMB2_PosOut			:= machine.multibeltModule.state.mb2_PosOut;
ETH_FillerToCapperMultibelt.xMB2_Separator		:= machine.separatorMB2.state.out;
ETH_FillerToCapperMultibelt.xMB2_SepaHide		:= machine.separatorMB2.state.inOK;

ETH_FillerToCapperMultibelt.rRangefinderValue	:= iiTM5SAI4L_AnalogInput01;

ETH_FillerToCapperMultibelt.paxInitRdy			:= machine.multibeltModule.state.initPaxRdy;
ETH_FillerToCapperMultibelt.paxRdy				:= machine.multibeltModule.state.paxRdy;
ETH_FillerToCapperMultibelt.refilingPAX			:= machine.multibeltModule.state.refilingPAX;

ETH_FillerToCapperMultibelt.iPaxCountInCapper	:= machine.state.paxCountOnConveyor;
ETH_FillerToCapperMultibelt.iPaxCoutnOnConv		:= machine.state.paxCountOnConveyor;
*)

(* ############################################################################################################## *)
(* ############################################################################################################## *)
