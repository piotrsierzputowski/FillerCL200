__METADATA__
{
  "v3Meta": {
    "objectGuid": "2cdf7aca-9856-43bf-9ff0-2516bba5a1b2",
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
PROGRAM worker_alrArray
(*
	Purpose     : Fills the alarm array with filler and buffer tank alarm texts and sets active flags from Modbus error words.
	Called from : worker_PackOS
*)
VAR
	inx : INT;
END_VAR
__IMPLEMENTATION__
FOR inx:= 0 TO 319 DO
	arrAlarm[inx].ID:= inx;
END_FOR

arrAlarm[0].Message:= '';
arrAlarm[1].Message:= 'FL1.ALARM.1 Lack of communication with HMI.';
arrAlarm[2].Message:= 'FL1.ALARM.2 Filling pipes servo-drive error.';
arrAlarm[3].Message:= 'FL1.ALARM.3 Filling pipes servo-drive error. Initialization not possible.'; 
arrAlarm[4].Message:= 'FL1.ALARM.4 Piston initialization time exceeded.';
arrAlarm[5].Message:= 'FL1.ALARM.5 Maximal pumping time exceeded.'; 
arrAlarm[6].Message:= 'FL1.ALARM.6 Maximal dosing time exceeded.';
arrAlarm[7].Message:= 'FL1.ALARM.7 Nozzle raised.'; 	
arrAlarm[8].Message:= 'FL1.ALARM.8 Front door open during active state.'; 
arrAlarm[9].Message:= 'FL1.ALARM.9 Tank filler 1 - air pressure out of range';
arrAlarm[10].Message:= 'FL1.ALARM.10 Air pressure out of range'; 
arrAlarm[11].Message:= 'FL1.ALARM.11 FTank filler 2 - air pressure out OF range';
arrAlarm[12].Message:= 'FL1.ALARM.12 EMERGENCY STOP! Release emergency button and press reset switch';
arrAlarm[13].Message:= 'FL1.ALARM.13 HMI not ready';
arrAlarm[14].Message:= 'FL1.ALARM.14 No packages in PAX';
arrAlarm[15].Message:= '';

arrAlarm[16].Message:= 'FL1.ALARM.16 Frequency conveyor error';
arrAlarm[17].Message:= 'FL1.ALARM.17 Dripping tray error';
arrAlarm[18].Message:= 'FL1.ALARM.18 Buffer tank overflowed';
arrAlarm[19].Message:= 'FL1.ALARM.19 Dosing module not ready';
arrAlarm[20].Message:= 'FL1.ALARM.20 ';
arrAlarm[21].Message:= 'FL1.ALARM.21 Positioner initialization error';
arrAlarm[22].Message:= 'FL1.ALARM.22 Positioner drive error';
arrAlarm[23].Message:= 'FL1.ALARM.23 Filling pipes and positioner collision. Reduce filling pipes speed or increase positioner speed';
arrAlarm[24].Message:= 'FL1.ALARM.24 Filling pipes/positioner movement NOT possible. Check drive FINAL position'; 
arrAlarm[25].Message:= 'FL1.ALARM.25 No liquid in infeed pump';
arrAlarm[26].Message:= 'FL1.ALARM.26 Nozzles cycle time exceeded';
arrAlarm[27].Message:= 'FL1.ALARM.27 Fluid in the drain dripping tray (under dosing nozzles)';
arrAlarm[28].Message:= 'FL1.ALARM.28 Centring device not closed properly';
arrAlarm[29].Message:= 'FL1.ALARM.29 Main air valve fault. Check valve'; 
arrAlarm[30].Message:= 'FL1.ALARM.30 Tank filler 1 air valve fault. Check valve';
arrAlarm[31].Message:= 'FL1.ALARM.31 Tank filler 2 air valve fault. Check valve';

arrAlarm[32].Message:= 'FL1.ALARM.32 Slide vacuum pump fault. Please check inverter.'; 			
arrAlarm[33].Message:= 'FL1.ALARM.33 Rotator vacuum pump fault. Please check inverter.';			
arrAlarm[34].Message:= 'FL1.ALARM.34 Filler 1 break valve - air pressure out of range'; 			
arrAlarm[35].Message:= 'FL1.ALARM.35 Filler 2 break valve - air pressure out of range'; 				
arrAlarm[36].Message:= 'FL1.ALARM.36 CPX communication error'; 									
arrAlarm[37].Message:= 'FL1.ALARM.37 Rotator servodrive axis error.'; 								
arrAlarm[38].Message:= 'FL1.ALARM.38 Rotator servodrive timeout error.'; 							
arrAlarm[39].Message:= 'FL1.ALARM.39 Rotator servodrive maximum torque error.'; 					
arrAlarm[40].Message:= 'FL1.ALARM.40 Communication error with CPU'; 								
arrAlarm[41].Message:= 'FL1.ALARM.41 No liquid in auto cleaning system'; 							
arrAlarm[42].Message:= 'FL1.ALARM.42 Pax approach sensor error - check sensor'; 						
arrAlarm[43].Message:= 'FL1.ALARM.43 PSE Filler left centering drive error'; 							
arrAlarm[44].Message:= 'FL1.ALARM.44 PSE Filler middle centering drive error'; 						
arrAlarm[45].Message:= 'FL1.ALARM.45 PSE Filler right centering drive error'; 						
arrAlarm[46].Message:= 'FL1.ALARM.46 PSE Filler centering drive missing power'; 						
arrAlarm[47].Message:= 'FL1.ALARM.47 PSE Filler centering drive - motors in diffrent position'; 		

arrAlarm[48].Message:= 'FL1.ALARM.48 Pushing servodrive error during operation - timeout'; 		
arrAlarm[49].Message:= 'FL1.ALARM.49 Pushing servodrive error. Push move is not safety.'; 			
arrAlarm[50].Message:= 'FL1.ALARM.50 Conveyor servodrive axis error'; 								
arrAlarm[51].Message:= 'FL1.ALARM.51 Conveyor servodrive error. Pushing motor in wrong position.'; 
arrAlarm[52].Message:= 'FL1.ALARM.52 Conveyor servodrive error - overload'; 						
arrAlarm[53].Message:= 'FL1.ALARM.53 Conveyor servodrive error - output sensor active'; 			
arrAlarm[54].Message:= 'FL1.ALARM.54 Outfeed overflow'; 												
arrAlarm[55].Message:= 'FL1.ALARM.55 Defective product 2'; 											
arrAlarm[56].Message:= 'FL1.ALARM.56 Conveyor servodrive error - no signal from home sensor'; 		
arrAlarm[57].Message:= 'FL1.ALARM.57 Capper machine active during filler initialization'; 			
arrAlarm[58].Message:= 'FL1.ALARM.58 Pushing motor in capper in wrong position'; 					
arrAlarm[59].Message:= 'FL1.ALARM.59 Too much paxes in pushing area - remove paxes'; 				
arrAlarm[60].Message:= 'FL1.ALARM.60 Pax cage conveyor in wrong position'; 						
arrAlarm[61].Message:= 'FL1.ALARM.61 No sensor signal from the pusher'; 							
arrAlarm[62].Message:= 'FL1.ALARM.62 Conveyor servodrive error - timeout'; 						
arrAlarm[63].Message:= 'FL1.ALARM.63 Input paxes in wrong position. Check paxes.'; 

arrAlarm[64].Message:= 'FL1.ALARM.64 Burkert 1 positioner valve error.'; 	
arrAlarm[65].Message:= 'FL1.ALARM.65 Burkert 2 positioner valve error.'; 	
arrAlarm[66].Message:= 'FL1.ALARM.66 Burkert 3 positioner valve error.'; 	
arrAlarm[67].Message:= 'FL1.ALARM.67 Burkert 4 positioner valve error.'; 	
arrAlarm[68].Message:= 'FL1.ALARM.68 Burkert 5 positioner valve error.'; 	 
arrAlarm[69].Message:= 'FL1.ALARM.69 Burkert 6 positioner valve error.'; 	
arrAlarm[70].Message:= 'FL1.ALARM.70 Burkert 7 positioner valve error.'; 	
arrAlarm[71].Message:= 'FL1.ALARM.71 Burkert 8 positioner valve error.'; 	
arrAlarm[72].Message:= 'FL1.ALARM.72 Burkert 9 positioner valve error.'; 	
arrAlarm[73].Message:= 'FL1.ALARM.73 Burkert 10 positioner valve error.'; 	
arrAlarm[74].Message:= 'FL1.ALARM.74 Burkert 11 positioner valve error.'; 	
arrAlarm[75].Message:= 'FL1.ALARM.75 Burkert 12 positioner valve error.'; 	
arrAlarm[76].Message:= 'FL1.ALARM.76 Burkert 13 positioner valve error.'; 	
arrAlarm[77].Message:= 'FL1.ALARM.77 Burkert 14 positioner valve error.'; 	
arrAlarm[78].Message:= 'FL1.ALARM.78 Burkert 15 positioner valve error.'; 	
arrAlarm[79].Message:= 'FL1.ALARM.79 Burkert 16 positioner valve error.'; 	

arrAlarm[80].Message:= 'FL1.ALARM.80 Burkert 17 positioner valve error.'; 	
arrAlarm[81].Message:= 'FL1.ALARM.81 Burkert 18 positioner valve error.'; 	
arrAlarm[82].Message:= 'FL1.ALARM.82 Burkert 19 positioner valve error.'; 
arrAlarm[83].Message:= 'FL1.ALARM.83 Burkert 20 positioner valve error.'; 	
arrAlarm[84].Message:= 'FL1.ALARM.84 Burkert 21 positioner valve error.'; 	 
arrAlarm[85].Message:= 'FL1.ALARM.85 Burkert 22 positioner valve error.'; 	
arrAlarm[86].Message:= 'FL1.ALARM.86 Burkert 23 positioner valve error.'; 
arrAlarm[87].Message:= 'FL1.ALARM.87 Burkert 24 positioner valve error.'; 
arrAlarm[88].Message:= 'FL1.ALARM.88 Burkert 25 positioner valve error.';  
arrAlarm[89].Message:= 'FL1.ALARM.89 Burkert 26 positioner valve error.'; 
arrAlarm[90].Message:= 'FL1.ALARM.90 Burkert 27 positioner valve error.'; 
arrAlarm[91].Message:= 'FL1.ALARM.91 Burkert 28 positioner valve error.'; 	
arrAlarm[92].Message:= 'FL1.ALARM.92 Burkert 29 positioner valve error.'; 	
arrAlarm[93].Message:= 'FL1.ALARM.93 Burkert 30 positioner valve error.'; 	
arrAlarm[94].Message:= 'FL1.ALARM.94 Burkert 31 positioner valve error.'; 
arrAlarm[95].Message:= 'FL1.ALARM.95 Burkert 32 positioner valve error.'; 	

arrAlarm[96].Message:= 'FL1.ALARM.96  Nozzle 1 raised'; 
arrAlarm[97].Message:= 'FL1.ALARM.97  Nozzle 2 raised'; 
arrAlarm[98].Message:= 'FL1.ALARM.98  Nozzle 3 raised'; 
arrAlarm[99].Message:= 'FL1.ALARM.99  Nozzle 4 raised'; 
arrAlarm[100].Message:= 'FL1.ALARM.100 Nozzle 5 raised';  
arrAlarm[101].Message:= 'FL1.ALARM.101 Nozzle 6 raised'; 
arrAlarm[102].Message:= 'FL1.ALARM.102 Nozzle 7 raised'; 
arrAlarm[103].Message:= 'FL1.ALARM.103 Nozzle 8 raised'; 
arrAlarm[104].Message:= 'FL1.ALARM.104 Nozzle 9 raised'; 
arrAlarm[105].Message:= 'FL1.ALARM.105 Nozzle 10 raised';
arrAlarm[106].Message:= 'FL1.ALARM.106 Nozzle 11 raised';
arrAlarm[107].Message:= 'FL1.ALARM.107 Nozzle 12 raised';	
arrAlarm[108].Message:= 'FL1.ALARM.108 Nozzle 13 raised';	
arrAlarm[109].Message:= 'FL1.ALARM.109 Nozzle 14 raised';	
arrAlarm[110].Message:= 'FL1.ALARM.110 Nozzle 15 raised';
arrAlarm[111].Message:= 'FL1.ALARM.111 Nozzle 16 raised';	

arrAlarm[112].Message:= 'FL1.ALARM.112 Nozzle 17 raised';	
arrAlarm[113].Message:= 'FL1.ALARM.113 Nozzle 18 raised';	
arrAlarm[114].Message:= 'FL1.ALARM.114 Nozzle 19 raised';
arrAlarm[115].Message:= 'FL1.ALARM.115 Nozzle 20 raised';	
arrAlarm[116].Message:= 'FL1.ALARM.116 Nozzle 21 raised';	 
arrAlarm[117].Message:= 'FL1.ALARM.117 Nozzle 22 raised';	
arrAlarm[118].Message:= 'FL1.ALARM.118 Nozzle 23 raised';
arrAlarm[119].Message:= 'FL1.ALARM.119 Nozzle 24 raised';
arrAlarm[120].Message:= 'FL1.ALARM.120 Nozzle 25 raised'; 
arrAlarm[121].Message:= 'FL1.ALARM.121 Nozzle 26 raised';
arrAlarm[122].Message:= 'FL1.ALARM.122 Nozzle 27 raised';
arrAlarm[123].Message:= 'FL1.ALARM.123 Nozzle 28 raised';	
arrAlarm[124].Message:= 'FL1.ALARM.124 Nozzle 29 raised';	
arrAlarm[125].Message:= 'FL1.ALARM.125 Nozzle 30 raised';	
arrAlarm[126].Message:= 'FL1.ALARM.126 Nozzle 31 raised';
arrAlarm[127].Message:= 'FL1.ALARM.127 Nozzle 32 raised';	

arrAlarm[128].Message:= 'FL1.ALARM.128 Horizontal nozzle drive axis error'; 										
arrAlarm[129].Message:= 'FL1.ALARM.129 Horizontal nozzle drive timeout';											
arrAlarm[130].Message:= 'FL1.ALARM.130 Horizontal nozzle drive overload'; 										
arrAlarm[131].Message:= 'FL1.ALARM.131 Horizontal nozzle drive stop - no safety sensor signal'; 					
arrAlarm[132].Message:= 'FL1.ALARM.132 Horizontal nozzle drive collision'; 											 
arrAlarm[133].Message:= 'FL1.ALARM.133 Communication error with Filler 2'; 											
arrAlarm[134].Message:= 'FL1.ALARM.134 Communication error with PDP'; 											
arrAlarm[135].Message:= 'FL1.ALARM.135 Communication error with MC'; 											
arrAlarm[136].Message:= 'FL1.ALARM.136 Dosing time not achieved during test cycles'; 							 
arrAlarm[137].Message:= 'FL1.ALARM.137 '; 																		
arrAlarm[138].Message:= 'FL1.ALARM.138 Rotator camera PSE motor adjustment fault'; 								
arrAlarm[139].Message:= 'FL1.ALARM.139 Rotator camera PSE motor - missing power'; 									
arrAlarm[140].Message:= 'FL1.ALARM.140 Filler 2 in collision position - please change position of filler 2'; 		
arrAlarm[141].Message:= 'FL1.ALARM.141 Burker valve init fault'; 													
arrAlarm[142].Message:= 'FL1.ALARM.142 Filling mode filler 1 and 2 wrong setting'; 								
arrAlarm[143].Message:= 'FL1.ALARM.143 PSE rotator camera drive error'; 											

arrAlarm[144].Message:= 'FL1.ALARM.144 Center device - no signal FROM open sensors'; 		
arrAlarm[145].Message:= 'FL1.ALARM.145 Center device - no signal from close sensors'; 		
arrAlarm[146].Message:= 'FL1.ALARM.146 Leak detection - please check all nozzles'; 		
arrAlarm[147].Message:= ''; 	
arrAlarm[148].Message:= ''; 	 
arrAlarm[149].Message:= ''; 	
arrAlarm[150].Message:= ''; 
arrAlarm[151].Message:= ''; 
arrAlarm[152].Message:= '';  
arrAlarm[153].Message:= ''; 
arrAlarm[154].Message:= ''; 
arrAlarm[155].Message:= ''; 	
arrAlarm[156].Message:= ''; 	
arrAlarm[157].Message:= ''; 	
arrAlarm[158].Message:= ''; 
arrAlarm[159].Message:= ''; 	



arrAlarm[201].Message:= 'PTANK1.ALARM.1'; 
arrAlarm[202].Message:= 'PTANK1.ALARM.2 Temperature too high';
arrAlarm[203].Message:= 'PTANK1.ALARM.3';
arrAlarm[204].Message:= 'PTANK1.ALARM.4';
arrAlarm[205].Message:= 'PTANK1.ALARM.5 Liquid level in the tank exceeded maximum level';
arrAlarm[206].Message:= 'PTANK1.ALARM.6 Pressure in the tank exceeded maximum value'; 
arrAlarm[207].Message:= 'PTANK1.ALARM.7';
arrAlarm[208].Message:= 'PTANK1.ALARM.8';
arrAlarm[209].Message:= 'PTANK1.ALARM.9';
arrAlarm[210].Message:= 'PTANK1.ALARM.10';
arrAlarm[211].Message:= 'PTANK1.ALARM.11 Too high level in tank to start nozzle cleaning';
arrAlarm[212].Message:= 'PTANK1.ALARM.12';
arrAlarm[213].Message:= 'PTANK1.ALARM.13';
arrAlarm[214].Message:= 'PTANK1.ALARM.14';
arrAlarm[215].Message:= 'PTANK1.ALARM.15';

arrAlarm[216].Message:= 'PTANK1.ALARM.16'; 	
arrAlarm[217].Message:= 'PTANK1.ALARM.17'; 	
arrAlarm[218].Message:= 'PTANK1.ALARM.18'; 
arrAlarm[219].Message:= 'PTANK1.ALARM.19'; 	
arrAlarm[220].Message:= 'PTANK1.ALARM.20'; 	 
arrAlarm[221].Message:= 'PTANK1.ALARM.21'; 	
arrAlarm[222].Message:= 'PTANK1.ALARM.22'; 
arrAlarm[223].Message:= 'PTANK1.ALARM.23 Rinse valve Y close error';
arrAlarm[224].Message:= 'PTANK1.ALARM.24';  
arrAlarm[225].Message:= 'PTANK1.ALARM.25'; 
arrAlarm[226].Message:= 'PTANK1.ALARM.26'; 
arrAlarm[227].Message:= 'PTANK1.ALARM.27'; 	
arrAlarm[228].Message:= 'PTANK1.ALARM.28'; 	
arrAlarm[229].Message:= 'PTANK1.ALARM.29'; 	
arrAlarm[230].Message:= 'PTANK1.ALARM.30'; 
arrAlarm[231].Message:= 'PTANK1.ALARM.31'; 	

arrAlarm[232].Message:= 'PTANK1.ALARM.32 Tank drain valve F open error';
arrAlarm[233].Message:= 'PTANK1.ALARM.33 Tank drain valve F close error';
arrAlarm[234].Message:= 'PTANK1.ALARM.34 CIP valve T open error';
arrAlarm[235].Message:= 'PTANK1.ALARM.35 CIP valve T close error';
arrAlarm[236].Message:= 'PTANK1.ALARM.36 Manifold cleaning valve O open error';
arrAlarm[237].Message:= 'PTANK1.ALARM.37 Manifold cleaning valve O close error';
arrAlarm[238].Message:= 'PTANK1.ALARM.38 Manifold cleaning valve P open error';
arrAlarm[239].Message:= 'PTANK1.ALARM.39 Manifold cleaning valve P close error';
arrAlarm[240].Message:= 'PTANK1.ALARM.40 Manifold cleaning valve R open error';
arrAlarm[241].Message:= 'PTANK1.ALARM.41 Manifold cleaning valve R close error';
arrAlarm[242].Message:= 'PTANK1.ALARM.42 Manifold cleaning valve S open error';
arrAlarm[243].Message:= 'PTANK1.ALARM.43 Manifold cleaning valve S close error';
arrAlarm[244].Message:= 'PTANK1.ALARM.44 Colector drain valve J1 open error';
arrAlarm[245].Message:= 'PTANK1.ALARM.45 Colector drain valve J1 close error';
arrAlarm[246].Message:= 'PTANK1.ALARM.46 Inlet valve A open error';
arrAlarm[247].Message:= 'PTANK1.ALARM.47 Inlet valve A close error';

arrAlarm[248].Message:= 'PTANK1.ALARM.48 Inlet valve L open error';
arrAlarm[249].Message:= 'PTANK1.ALARM.49 Inlet valve L close error';
arrAlarm[250].Message:= 'PTANK1.ALARM.50 Inlet drain valve D open error';
arrAlarm[251].Message:= 'PTANK1.ALARM.51 Inlet drain valve D close error';
arrAlarm[252].Message:= 'PTANK1.ALARM.52 Colector drain valve J2 open error';
arrAlarm[253].Message:= 'PTANK1.ALARM.53 Colector drain valve J2 close error';
arrAlarm[254].Message:= 'PTANK1.ALARM.54 Manifold valve N open error';
arrAlarm[255].Message:= 'PTANK1.ALARM.55 Manifold valve N close error';
arrAlarm[256].Message:= 'PTANK1.ALARM.56 Sprayball valve H open error';
arrAlarm[257].Message:= 'PTANK1.ALARM.57 Sprayball valve H close error';
arrAlarm[258].Message:= 'PTANK1.ALARM.58 Sprayball valve I open error';
arrAlarm[259].Message:= 'PTANK1.ALARM.59 Sprayball valve I close error';
arrAlarm[260].Message:= 'PTANK1.ALARM.60 Rinse valve Z open error';
arrAlarm[261].Message:= 'PTANK1.ALARM.61 Rinse valve Z close error';
arrAlarm[262].Message:= 'PTANK1.ALARM.62';
arrAlarm[263].Message:= 'PTANK1.ALARM.63';


arrAlarm[0].Active:=   machine.state.globalAlarm;
arrAlarm[1].Active:=   wMBErr0.1;
arrAlarm[2].Active:=   wMBErr0.2;
arrAlarm[3].Active:=   wMBErr0.3;
arrAlarm[4].Active:=   wMBErr0.4;
arrAlarm[5].Active:=   wMBErr0.5;
arrAlarm[6].Active:=   wMBErr0.6;
arrAlarm[7].Active:=   wMBErr0.7;
arrAlarm[8].Active:=   wMBErr0.8;
arrAlarm[9].Active:=   wMBErr0.9;
arrAlarm[10].Active:=  wMBErr0.10;
arrAlarm[11].Active:=  wMBErr0.11;
arrAlarm[12].Active:=  wMBErr0.12;
arrAlarm[13].Active:=  wMBErr0.13;
arrAlarm[14].Active:=  wMBErr0.14;
arrAlarm[15].Active:=  wMBErr0.15;

arrAlarm[16].Active:=  wMBErr1.0;
arrAlarm[17].Active:=   wMBErr1.1;
arrAlarm[18].Active:=   wMBErr1.2;
arrAlarm[19].Active:=   wMBErr1.3;
arrAlarm[20].Active:=   wMBErr1.4;
arrAlarm[21].Active:=   wMBErr1.5;
arrAlarm[22].Active:=   wMBErr1.6;
arrAlarm[23].Active:=   wMBErr1.7;
arrAlarm[24].Active:=   wMBErr1.8;
arrAlarm[25].Active:=   wMBErr1.9;
arrAlarm[26].Active:=  wMBErr1.10;
arrAlarm[27].Active:=  wMBErr1.11;
arrAlarm[28].Active:=  wMBErr1.12;
arrAlarm[29].Active:=  wMBErr1.13;
arrAlarm[30].Active:=  wMBErr1.14;
arrAlarm[31].Active:=  wMBErr1.15;

arrAlarm[32].Active:=  wMBErr2.0;
arrAlarm[33].Active:=  wMBErr2.1;
arrAlarm[34].Active:=  wMBErr2.2;
arrAlarm[35].Active:=  wMBErr2.3;
arrAlarm[36].Active:=  wMBErr2.4;
arrAlarm[37].Active:=  wMBErr2.5;
arrAlarm[38].Active:=  wMBErr2.6;
arrAlarm[39].Active:=  wMBErr2.7;
arrAlarm[40].Active:=  wMBErr2.8;
arrAlarm[41].Active:=  wMBErr2.9;
arrAlarm[42].Active:=  wMBErr2.10;
arrAlarm[43].Active:=  wMBErr2.11;
arrAlarm[44].Active:=  wMBErr2.12;
arrAlarm[45].Active:=  wMBErr2.13;
arrAlarm[46].Active:=  wMBErr2.14;
arrAlarm[47].Active:=  wMBErr2.15;

arrAlarm[48].Active:=  wMBErr3.0;
arrAlarm[49].Active:=  wMBErr3.1;
arrAlarm[50].Active:=  wMBErr3.2;
arrAlarm[51].Active:=  wMBErr3.3;
arrAlarm[52].Active:=  wMBErr3.4;
arrAlarm[53].Active:=  wMBErr3.5;
arrAlarm[54].Active:=  wMBErr3.6;
arrAlarm[55].Active:=  wMBErr3.7;
arrAlarm[56].Active:=  wMBErr3.8;
arrAlarm[57].Active:=  wMBErr3.9;
arrAlarm[58].Active:=  wMBErr3.10;
arrAlarm[59].Active:=  wMBErr3.11;
arrAlarm[60].Active:=  wMBErr3.12;
arrAlarm[61].Active:=  wMBErr3.13;
arrAlarm[62].Active:=  wMBErr3.14;
arrAlarm[63].Active:=  wMBErr3.15;

arrAlarm[64].Active:=  wMBErr4.0;
arrAlarm[65].Active:=  wMBErr4.1;
arrAlarm[66].Active:=  wMBErr4.2;
arrAlarm[67].Active:=  wMBErr4.3;
arrAlarm[68].Active:=  wMBErr4.4;
arrAlarm[69].Active:=  wMBErr4.5;
arrAlarm[70].Active:=  wMBErr4.6;
arrAlarm[71].Active:=  wMBErr4.7;
arrAlarm[72].Active:=  wMBErr4.8;
arrAlarm[73].Active:=  wMBErr4.9;
arrAlarm[74].Active:=  wMBErr4.10;
arrAlarm[75].Active:=  wMBErr4.11;
arrAlarm[76].Active:=  wMBErr4.12;
arrAlarm[77].Active:=  wMBErr4.13;
arrAlarm[78].Active:=  wMBErr4.14;
arrAlarm[79].Active:=  wMBErr4.15;

arrAlarm[80].Active:=  wMBErr5.0;
arrAlarm[81].Active:=  wMBErr5.1;
arrAlarm[82].Active:=  wMBErr5.2;
arrAlarm[83].Active:=  wMBErr5.3;
arrAlarm[84].Active:=  wMBErr5.4;
arrAlarm[85].Active:=  wMBErr5.5;
arrAlarm[86].Active:=  wMBErr5.6;
arrAlarm[87].Active:=  wMBErr5.7;
arrAlarm[88].Active:=  wMBErr5.8;
arrAlarm[89].Active:=  wMBErr5.9;
arrAlarm[90].Active:=  wMBErr5.10;
arrAlarm[91].Active:=  wMBErr5.11;
arrAlarm[92].Active:=  wMBErr5.12;
arrAlarm[93].Active:=  wMBErr5.13;
arrAlarm[94].Active:=  wMBErr5.14;
arrAlarm[95].Active:=  wMBErr5.15;

arrAlarm[96].Active:=  wMBErr6.0;
arrAlarm[97].Active:=  wMBErr6.1;
arrAlarm[98].Active:=  wMBErr6.2;
arrAlarm[99].Active:=  wMBErr6.3;
arrAlarm[100].Active:= wMBErr6.4;
arrAlarm[101].Active:= wMBErr6.5;
arrAlarm[102].Active:= wMBErr6.6;
arrAlarm[103].Active:= wMBErr6.7;
arrAlarm[104].Active:= wMBErr6.8;
arrAlarm[105].Active:= wMBErr6.9;
arrAlarm[106].Active:= wMBErr6.10;
arrAlarm[107].Active:= wMBErr6.11;
arrAlarm[108].Active:= wMBErr6.12;
arrAlarm[109].Active:= wMBErr6.13;
arrAlarm[110].Active:= wMBErr6.14;
arrAlarm[111].Active:= wMBErr6.15;

arrAlarm[112].Active:= wMBErr7.0;
arrAlarm[113].Active:= wMBErr7.1;
arrAlarm[114].Active:= wMBErr7.2;
arrAlarm[115].Active:= wMBErr7.3;
arrAlarm[116].Active:= wMBErr7.4;
arrAlarm[117].Active:= wMBErr7.5;
arrAlarm[118].Active:= wMBErr7.6;
arrAlarm[119].Active:= wMBErr7.7;
arrAlarm[120].Active:= wMBErr7.8;
arrAlarm[121].Active:= wMBErr7.9;
arrAlarm[122].Active:= wMBErr7.10;
arrAlarm[123].Active:= wMBErr7.11;
arrAlarm[124].Active:= wMBErr7.12;
arrAlarm[125].Active:= wMBErr7.13;
arrAlarm[126].Active:= wMBErr7.14;
arrAlarm[127].Active:= wMBErr7.15;

arrAlarm[128].Active:= wMBErr8.0;
arrAlarm[129].Active:= wMBErr8.1;
arrAlarm[130].Active:= wMBErr8.2;
arrAlarm[131].Active:= wMBErr8.3;
arrAlarm[132].Active:= wMBErr8.4;
arrAlarm[133].Active:= wMBErr8.5;
arrAlarm[134].Active:= wMBErr8.6;
arrAlarm[135].Active:= wMBErr8.7;
arrAlarm[136].Active:= wMBErr8.8;
arrAlarm[137].Active:= wMBErr8.9;
arrAlarm[138].Active:= wMBErr8.10;
arrAlarm[139].Active:= wMBErr8.11;
arrAlarm[140].Active:= wMBErr8.12;
arrAlarm[141].Active:= wMBErr8.13;
arrAlarm[142].Active:= wMBErr8.14;
arrAlarm[143].Active:= wMBErr8.15;

arrAlarm[144].Active:= wMBErr9.0;
arrAlarm[145].Active:= wMBErr9.1;
arrAlarm[146].Active:= wMBErr9.2;
arrAlarm[147].Active:= wMBErr9.3;
arrAlarm[148].Active:= wMBErr9.4;
arrAlarm[149].Active:= wMBErr9.5;
arrAlarm[150].Active:= wMBErr9.6;
arrAlarm[151].Active:= wMBErr9.7;
arrAlarm[152].Active:= wMBErr9.8;
arrAlarm[153].Active:= wMBErr9.9;
arrAlarm[154].Active:= wMBErr9.10;
arrAlarm[155].Active:= wMBErr9.11;
arrAlarm[156].Active:= wMBErr9.12;
arrAlarm[157].Active:= wMBErr9.13;
arrAlarm[158].Active:= wMBErr9.14;
arrAlarm[159].Active:= wMBErr9.15;
