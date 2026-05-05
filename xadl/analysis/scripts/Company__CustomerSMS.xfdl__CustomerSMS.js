/********************************************************************************
 * Name			: CustomerSMS.xfdl
 * Title		: 문자보내기
 * Desc			: 문자보내기
 * 작성자		: S.H.J
 * 작성일		: 2016.11.29
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 
 var fv_Type = "S";

//  var fv_Type = "SMS";
 var empCode = gds_userInfo.getColumn(0,"사원코드");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
	
		{code:"IS101",	dsName:"ds_IS101", targetObj:Tab00.tabpage2.Combo00}	//대분류
		,{code:"IS102",	dsName:"ds_IS102", targetObj:Tab00.tabpage2.Combo01}	//중분류
		// 재직상세
	    ,{code:"HU212", dsName:"_ds_HU212",selecttype:"A",targetObj:div_search.cbo_position00} 
	     // 직급
 	    ,{code:"IS10", dsName:"_ds_cdJobres",selecttype:"A",targetObj:div_search.cbo_position01, edit: false} 
	    //{code:"IS191", dsName:"ds_challengeField",selecttype:"A",targetObj:div_search.Combo00}
	    //,{code:"HU202", dsName:"HU202", selecttype:"A", notCd:["001","002","003"], targetObj:div_search.cho_position00, edit:false}
		//,{code:"IS10", dsName:"ds_IS10", selecttype:"S",targetObj:div_search.cbo_position}
		 
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	 
	div_search.edt_FPemp.value = gv_userId;
	div_search.edt_FPnm.value = gv_userName;
	
	if(gv_orgAuthCode == '99'){
		
		div_search.btn_FP.visible = false;
		div_search.btn_reset.visible = false;
		div_search.sta_YYMM.visible = false;
		div_search.cp_monthCal00.visible = false;
		div_search.btn_01.visible = false;
		div_search.btn_02.visible = false;

	}
	//권한가져오기
    fnc_getComboData();

    
	//Div00.Div00.Edit00.value = comSys.getUserInfo('휴대폰')+"(보내는사람)";
	//Div00.Div00.Edit00.value = "0264698010"+"(보내는사람)";
	
	//fn_cusListData("A"); //고객리스트 조회
	//fn_resultData("M");	 // 전송결과 조회
	
	Tab00.tabindex = 2;
	
	exGrid02.setFocus();
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	exGrid02.setFocus();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search()
{
    fn_cusListData("B");
    fn_resultData("M");	 // 전송결과 조회
	Tab00.tabpage3.btn_03.enable = true;//조회시 재조회 활성화
	Tab00.tabpage3.btn_04.enable = true;//조회시 재전송 활성화
	Tab00.tabindex = 2;
}

/**
 * 설계사리스트, 설계사그룹 조회
 */
function fn_cusListData(sMod){
	var specialRegular = /[!@$%^*?_~-]/;	//특수문자 #,&,(,| 4가지 제외
    var namePhoneReg = div_search.edt_pNamePhone.value;//이름휴대폰    
    
    //조회 검색에서 휴대폰번호 '-' 포함한 특수문자 체크.
	if(specialRegular.test(namePhoneReg)) {
		comSys.showMsg("휴대폰(또는 이름) 입력란에 '-' 와 같은 특수문자 제거한 후 조회해주세요.", "I");
		return false;
	}
	
 // 데이터셋 초기화------------------
	ds_agent.enableevent = false;
	ds_agent.clearData();
	ds_agent.enableevent = true;
	
	ds_sms.enableevent = false;
	ds_sms.clearData();
	ds_sms.enableevent = true;
	
	// 20170118 s 고객을 조회 하더라도 내가 보낸 전송 결과는 그대로 남는다
	//ds_result_m.enableevent = false;
	//ds_result_m.clearData();
	//ds_result_m.enableevent = true;
	
	//ds_result_dt.enableevent = false;
	//ds_result_dt.clearData();
	//ds_result_dt.enableevent = true;
	//----------------------------------------------
	
	ds_group.enableevent = false;
	ds_group.clearData();
	ds_group.enableevent = true;
//-----------------------------------
 
	var sDeptCd ="";
	var sPostionCd = div_search.cbo_position.value;
	if(sMod == "B"){
		sDeptCd = fn_ogranLastVal();
	}else{
		sDeptCd = gv_DeptCode;
	}
	
// 	var sFPemp = comSys.transNullToEmpty(div_search.edt_FPemp.value);
// 	var sCusNM = comSys.transNullToEmpty(div_search.edt_pNM.value);
// 	var sCusGP = comSys.transNullToEmpty(div_search.Combo00.value);

	// 20170119 s 둘중의 하나의 값을 선택하라
// 	if(sFPemp == "" && sDeptCd == "0000000001" && sCusNM == ""){
// 		alert("조직 또는 취급자를 선택하십시오. 데이터가 너무 많습니다.");
// 		return;
// 	}

	// 20170118 s 그룹에서 전체를 선택하면 고객리스트 발췌가 안됨
//	if(sCusGP == "0") sCusGP = "";
	//-----------------------------------
	var workGbn = div_search.cbo_position00.value;//재직구분
	var jobGrade = div_search.cbo_position01.value;//직급코드
	var dateGbn = div_search.Combo02.value;//위해촉구분
	var dateS = div_search.cp_periodCal_btn01.getData()[0];//위해촉일자시작
	var dateE = div_search.cp_periodCal_btn01.getData()[1];//위해촉일자종료
	var namePhoneGbn = div_search.Combo01.value;//이름휴대폰구분
	var namePhone = div_search.edt_pNamePhone.value;//이름휴대폰
	
	ds_input.setColumn(0,"점포코드",sDeptCd); // CD_DEPT 담기
	
	
	ds_input.setColumn(0,"재직구분",workGbn); // CD_DEPT 담기
	ds_input.setColumn(0,"직급코드",jobGrade);
	ds_input.setColumn(0,"직책코드",sPostionCd);
	ds_input.setColumn(0,"위해촉구분",dateGbn);
	ds_input.setColumn(0,"위해촉일자시작",dateS);
	ds_input.setColumn(0,"위해촉일자종료",dateE);
	ds_input.setColumn(0,"이름휴대폰구분",namePhoneGbn);
	ds_input.setColumn(0,"이름휴대폰",namePhone);
// 	ds_input.setColumn(0,"관리사원코드",sFPemp);
// 	ds_input.setColumn(0,"고객명",sCusNM);
// 	ds_input.setColumn(0,"고객그룹",sCusGP);
	fsp_clear();
	fsp_addSearch("10.metlife/company:CustomerSMS_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
		,"ds_agent=ds_output"	// outDs 
		,""	// args 
		,"fn_afterSearch"
		,true
		,false
		,true
		,''
	); 
	
}

 /**
 * 전송결과 조회
 */
 function fn_resultData(sMod)
{	
	// 20170118 s 전송결과는 내 코드로 보낸 것을 보여준다
	//var sFPemp = comSys.transNullToEmpty(div_search.edt_FPemp.value);
	var sFPemp = gv_userId;
	//-------------------------------------------------
	var sDate = "";
	var sMSG  = "";
	var sOutDs = "";
	switch(sMod){
		case "M":
			sOutDs = "ds_result_m";
			break;
		default:
			sOutDs = "ds_result_dt";
			sDate = comSys.transNullToEmpty(ds_result_m.getColumn(ds_result_m.rowposition,"전송일자"));
			sMSG  = comSys.transNullToEmpty(ds_result_m.getColumn(ds_result_m.rowposition,"메시지"));
	}       
	
	
	ds_input_dt.setColumn(0,"MOD",sMod);
	ds_input_dt.setColumn(0,"사원코드",sFPemp);
	ds_input_dt.setColumn(0,"전송일자",sDate);
	ds_input_dt.setColumn(0,"메시지",sMSG);
 
	var sendDateS = div_search.cp_periodCal_btn00.getData()[0];//발송일자시작
	var sendDateE = div_search.cp_periodCal_btn00.getData()[1];//발송일자종료 
	ds_input.setColumn(0,"발송일자시작",sendDateS);
	ds_input.setColumn(0,"발송일자종료",sendDateE);
	ds_input.setColumn(0,"발신사원코드",empCode);
	
	//문자발송 결과 처리.(SMS:90BYTE까지, LMS:2000BYTE까지)
	transaction("msgResult"
	, "FSPService::Jsp/msgSendResult.jsp?empCode="+empCode+"&sendDateS="+sendDateS+"&sendDateE="+sendDateE
	, "" //inDs
	, "" //outDs
	, "in_var2=2"
	, "fn_afterSendResult"
	, true  //true(비동기식) [false : 동기식]
	, 0
	, false);
 
 
// 	fsp_clear();
// 	fsp_addSearch("company:CustomerSMS_result_s", false);
// 	// connect the server 
// 	fsp_callService(
// 		""
// 		,""
// 		,"ds_input=ds_input_dt"	// inDs
// 		,sOutDs+"=ds_output"	// outDs
// 		,""//MOD="+sMod+" 사원코드="+sFPemp+" 전송일자="+sDate+" 메시지="+sMSG	// args 
// 		,""
// 		,true
// 	);   	 
}

 /**
 * 전송결과 상세조회
 */
function ds_result_m_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	
	
} 


/**
 * 문자보내기 전 체크
 */
function fn_send(obj:Button,  e:ClickEventInfo)
{
/*	var sHP = comSys.getUserInfo('휴대폰');*/
	//var sHP = Div00.Div00.Edit00.value;
	
//  	if(Base.isEmpty(sHP)){
//  		alert("발신자 정보가 없습니다. 내정보에서 등록 후 문자 보내세요.");
//  		return;
//  	}

	var sMSG = comSys.transNullToEmpty(Div00.Div00.TextArea00.value);
	var msgbytes = 0;//메시지내용 바이트수
	
	for (i=0; i<sMSG.length; i++) {

		var ch = sMSG.charAt(i);

		if (escape(ch).length > 4) {
				msgbytes += 2;

		} else if (ch != '\r') {
				msgbytes++;
			
		}
	}

	if(msgbytes > 2000){
		comSys.showMsg("메시지내용 입력은 최대 2000바이트까지로 초과 할 수 없습니다.", "I");
		Div00.Div00.TextArea00.setFocus();
		return;
	}
	
	if(Base.isEmpty(sMSG)){
		alert("메시지를 입력하세요.");
		Div00.Div00.TextArea00.setFocus();
		return;
	}
	
	if(ds_sms.rowcount == 0){
		alert("문자 전송할 대상을 선택 하세요.");
		return;
	}
	
	
	
	
	//엑셀 업로드 데이터 중 수신번호 '-' 포함 체크. 포함시 제거후 발송. 다른 특수문자는 발송제한.
	var textChk = "F";//수신번호 '-' 미포함
	for(var i = 0; i < ds_sms.rowcount; i++){
		var empName = ds_sms.getColumn(i, "설계사명");//수신명
		var receiveNum = ds_sms.getColumn(i, "수신번호");//수신번호
		
		var specialRegular = /[!@$%^*?_~]/;	
		var specialRegular2 = /[-]/;	
		
		//조회 검색에서 수신번호 '-' 이 아닌 특수문자 포함유무 체크.
		if(specialRegular.test(receiveNum)) {
			comSys.showMsg("엑셀파일 업로드 데이터 중 [No."+(i+1)+"]의 수신번호에 '-' 이 아닌 특수문자를 포함 할 수 없습니다. 확인바랍니다.", "I");
			return false;
		}
		
		//조회 검색에서 수신번호 '-' 포함한 특수문자 체크. 제거처리 후 발송.
		if(specialRegular2.test(receiveNum)) {
			ds_sms.setColumn(i, "수신번호", receiveNum.replace('-',''));
			textChk = "T";
		}
	}
	
	if(textChk == "T"){
		comSys.showMsg("엑셀파일 업로드 데이터 중 수신번호에 '-' 포함되어 해당 행들의 제거 처리완료되었습니다.", "I");
	}
	
	//문자발송 엑셀파일 업로드 후 발송시 예외처리.(1.수신번호가 공백시 제거후 발송처리, 2.수신번호 중복시 발송 제한)
	for(var i = 0; i < ds_sms.rowcount; i++){
		var empName = ds_sms.getColumn(i, "설계사명");//수신명
		var receiveNum = ds_sms.getColumn(i, "수신번호");//수신번호
		
		if(!Base.isEmpty(empName) && Base.isEmpty(receiveNum)){//수신번호 공백시 실패처리
			comSys.showMsg("엑셀파일 업로드 데이터 중 [No."+(i+1)+"]의 수신번호가 없습니다. 확인바랍니다.", "I");
			ds_sms.rowposition = i;
			return false;
		}
		
		//문자전송 엑셀업로드 데이터 수신번호 중복체크
		for(var k = 0; k < ds_sms.rowcount; k++){
			if(i != k){
				var empNameChk = ds_sms.getColumn(k, "설계사명");//수신명
				var receiveNumChk = ds_sms.getColumn(k, "수신번호");//수신번호
				
				if(receiveNum == receiveNumChk){
					comSys.showMsg("엑셀파일 업로드 데이터 중 [No."+(i+1)+" 와 No."+(k+1)+"]의 수신번호("+receiveNum+")가 중복되어 문자발송 할 수 없습니다.\n중복제거 후 이용바랍니다.", "I");
					ds_sms.rowposition = i;
					return false;
				}
			}
		}
		
	}
	
	//엑셀 업로드시 수신번호 첫자리 '0' 을 시작안하면 발송제한. 엑셀 서식 텍스트 설정안해서 발생하는 이슈.
	for(var i = 0; i < ds_sms.rowcount; i++){
		var empName = ds_sms.getColumn(i, "설계사명");//수신명
		var receiveNum = ds_sms.getColumn(i, "수신번호");//수신번호
		
		//수신번호 첫자리가 0으로 시작안하는 경우 체크.
		if(!Base.isEmpty(receiveNum) && receiveNum.substring(0,1)!='0'){
			comSys.showMsg("엑셀 업로드 데이터 중 [No."+(i+1)+"]의 수신번호 첫자리가 '0' 이 아닙니다.\n엑셀 [수신번호 열]의 서식을 텍스트로 변경 후 입력해주세요.", "I");
			ds_sms.rowposition = i;
			return false;
		}
			
		
	}
	
	//공백제거(설계사명, 수신번호 2개 항목이 공백인 경우만 공백제거 후 발송처리함)
	for(var i = 0; i < ds_sms.rowcount; i++){
		var empName = ds_sms.getColumn(i, "설계사명");//수신명
		var receiveNum = ds_sms.getColumn(i, "수신번호");//수신번호
		
		if(Base.isEmpty(empName) && Base.isEmpty(receiveNum)){//설계사명, 수신번호 2개 항목이 공백인 경우
			comSys.showMsg("엑셀 업로드 데이터 중 [No."+(i+1)+"]의 설계사명, 수신번호 항목이 공백이여서 해당 행 제거 후 정상발송됩니다.", "I");
			ds_sms.rowposition = i;
			ds_sms.deleteRow(i);
		}
		
		
	}
	
	if(obj.name == "Button01"){ //즉시보내기
		
// 		for(var i=0; i < ds_sms.getRowCount();i++){
// 			ds_sms.setColumn(i,"MOD",fv_Type);
// 			ds_sms.setColumn(i,"전송방법","A");
// 			ds_sms.setColumn(i,"메시지",sMSG);
//  
// 		}
		
		//저장하시겠습니까 질의
		if(comSys.showMsg("1. 카카오톡에서 [메트라이프금융서비스] 친구추가 후 친구톡 발송이 가능합니다.\n"
							+"2. 20시 이후 친구톡 발송시 문자로 우회발송 됩니다.\n전송하시겠습니까?","Q"))
		{
		//	fn_sendSMS();
			
			var msgTypeGbn = Div00.Div00.Radio00.value;//친구톡:친구톡,문자:문자
			
			for(var i=0; i < ds_sms.getRowCount();i++){
				if(msgTypeGbn == "친구톡"){
					fv_Type = "C";
				}
				ds_sms.setColumn(i,"MOD",fv_Type);
                
                //var receivePhoneNum = ds_sms.getColumn(i, "수신번호");//수신번호
                var sendMessage = "";
                if(fv_Type == "C"){
					sendMessage = sMSG;//개행 문자화
                }else{
					sendMessage = sMSG.replace(/(\n|\r\n)/g, "//n");//개행 문자화
                }
                ds_sms.setColumn(i,"메시지",sendMessage);
                ds_sms.setColumn(i,"발신번호",Div00.Div00.Combo00.value);
				ds_sms.setColumn(i,"발신사원코드",empCode);
				
// 				var address = "FSPService::Jsp/msgSend.jsp?msgType="+fv_Type+"&message="+sMSG+"&phoneNum="+phoneNum
// 				trace(address);
// 				trace("구분 : "+fv_Type+" 메시지내용: "+sMSG+" 수신번호: "+phoneNum);
			
			}
			
				
			//문자발송 보내기 처리.(SMS:90BYTE까지, LMS:2000BYTE까지)
			transaction("msgResult"
			, "FSPService::Jsp/msgSend.jsp"//?msgType="+fv_Type+"&message="+sendMessage+"&receivePhoneNum="+receivePhoneNum
			, "in_ds=ds_sms" //inDs
			, "" //outDs
			, "in_var2=2"
			, "fn_afterSend"
			, true  //true(비동기식) [false : 동기식]
			, 0
			, false);
				
			
		}

	}else{ // 예약전송
	
		
		var rtn = comSys.openPopup("Company::CustomerSMS_p01.xfdl", "CustomerSMS_p01", "");
		
		if(!Base.isEmpty(rtn))
		{
			for(var i=0; i < ds_sms.getRowCount();i++){
				
				ds_sms.setColumn(i,"MOD",fv_Type);
				//ds_sms.setColumn(i,"전송방법","B");
				ds_sms.setColumn(i,"메시지",sMSG);
				ds_sms.setColumn(i,"날짜",rtn[0]);
				ds_sms.setColumn(i,"시간",rtn[1]);
			}
		
			//저장하시겠습니까 질의
			if(comSys.showMsg("전송하시겠습니까?","Q"))
			{	
				fn_sendSMS();
			}
		} 
	}
}

/**
 * 문자보내기
 */
function fn_sendSMS(){
 
	//if(fv_Type == 'MMS'){
	if(fv_Type == 'L'){
		ds_sms.setColumn(0,"제목","[제목없음]");
	}
 
		fsp_clear();
		fsp_addSave(
			"company:CustomerSMS_sms_i"	// insert
			, ""	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_sms:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,true

		);
}

/**
 * 재전송
 */
function fn_reSend(obj:Button,  e:ClickEventInfo)
{
	if(ds_result_dt.rowcount == 0) return;
	
	ds_sms.enableevent = false;
	ds_sms.clearData();
	ds_sms.enableevent = true;

	var sType 	= ds_result_m.getColumn(ds_result_m.rowposition,"문자종류");
	var sMSG	= ds_result_m.getColumn(ds_result_m.rowposition,"메시지");
	
	var sCount = 0;
	var sCK = "";
	var sHP = "";//수신번호
	var rHP = "";//발신번호
	var sHP_sms = "";
	var empName = ""; //수신설계사명
	
	for(var i=0; i<ds_result_dt.getRowCount();i++){
		sCK = ds_result_dt.getColumn(i,"YN_CHECK");
		if(sCK == 1){

			var sYN = "F";
			sHP = ds_result_dt.getColumn(i,"수신번호");
			rHP = ds_result_dt.getColumn(i,"발신번호");
			empName = ds_result_dt.getColumn(i,"수신설계사명");
			
			for(var j=0; j< ds_sms.getRowCount(); j++){		//중복 수신번호 방지
			
					sHP_sms = ds_sms.getColumn(j,"수신번호");
					if(sHP == sHP_sms){
						sYN = "T";		//중복건..
					}
				
			}	

			if(sYN == "F"){
				
				var nRow = ds_sms.addRow();
			
				ds_sms.setColumn(nRow,"MOD",sType);
				
				if(sType == 'MMS'){
					ds_sms.setColumn(nRow,"제목","[제목없음]");
				}
				
				ds_sms.setColumn(nRow,"메시지",sMSG.replace(/(\n|\r\n)/g, "//n"));//개행처리
				
				sHP = ds_result_dt.getColumn(i,"수신번호");
				ds_sms.setColumn(nRow,"수신번호",sHP);
				ds_sms.setColumn(nRow,"설계사명",empName);
				ds_sms.setColumn(nRow,"발신번호",rHP);
				ds_sms.setColumn(nRow,"발신사원코드",empCode);
				//ds_sms.setColumn(nRow,"고객명",sHP);
				//ds_sms.setColumn(nRow,"전송방법","A");
					
				sCount = sCount+1;
			}
		}
	}
	
	if (sCount == 0){
		alert("재전송할 건을 선택하세요.");
		return;
	}
 
	//저장하시겠습니까 질의
    if(comSys.showMsg("1. 카카오톡에서 [메트라이프금융서비스] 친구추가 후 친구톡 발송이 가능합니다.\n"
							+"2. 20시 이후 친구톡 발송시 문자로 우회발송 됩니다.\n재전송하시겠습니까?","Q"))
    {
		//문자발송 보내기 처리.(SMS:90BYTE까지, LMS:2000BYTE까지)
		transaction("msgResult"
		, "FSPService::Jsp/msgSend.jsp"//?msgType="+fv_Type+"&message="+sendMessage+"&receivePhoneNum="+receivePhoneNum
		, "in_ds=ds_sms" //inDs
		, "" //outDs
		, "in_var2=2"
		, "fn_afterSend"
		, true  //true(비동기식) [false : 동기식]
		, 0
		, false);
	}
}
 


/**
* 상태정보
*/
function fn_stateInfo(){
 
	fsp_clear();
	fsp_addSearch("company:CustomerSMS_stateInfo", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_stateInfo=ds_output_state"	// outDs
		,""// args 
		,"fn_afterStateInfo"
		,true
	);   
 
}

/**
* 상태정보 콜백 - 팝업
*/
function fn_afterStateInfo(){
	var sMSG = ds_stateInfo.getColumn(0,"SMS_STATUS");
	
	if(Base.isEmpty(sMSG)){
		sMSG = "없음"
	}
	
	alert(sMSG);
}


/**
* 정산파일
*/
function fn_calcFile(){

	var sDate = div_search.cp_monthCal00.getData();
	
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sDate+"' 년월의 정산자료를 불러오시겠습니까?","Q"))
    {
		var sDeptCd = sDeptCd = fn_ogranLastVal();
		
		fsp_clear();
		fsp_addSearch("company:CustomerSMS_calcFile", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_calcFile=ds_output_calc"	// outDs
			,"점포코드="+sDeptCd+" 정산년월="+sDate// args 
			,"fn_afterCalcFile"
			,true
		);   
	}
}

/**
* 정산파일 콜백 - 엑셀 다운로드
*/
function fn_afterCalcFile(){

	if(ds_calcFile.rowcount == 0){
		alert("정산자료가 없습니다.");
		return;
	}
	comSys.exportExcel2(Grid00, "문자_정산파일", "정산파일", false);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
* 조회 콜백
*/
function fn_afterSearch(){
	//div_search.Combo00.index = 0;
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_agent);
}
 
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode > -1 )
    {
 
        ds_sms.enableevent = false;
		ds_sms.clearData();
		ds_sms.enableevent = true;
		
		Div00.Div00.TextArea00.value = "";
		
        comSys.showMsg("처리가 완료되었습니다.","I");
		
		// 전송 후 결과값 조회
        fn_afterSMSsend();
      }
 
}

/**
 * 전송 후 결과값 조회
 */
function fn_afterSMSsend(){
	
	fn_resultData("M");
	Tab00.tabindex = 2;
     
}
/**
* 권한 불러온후
**/
function fn_afterAuth(){
	ds_syAuth.insertRow(0);
	ds_syAuth.setColumn(0,"권한명",'-전체-');
	ds_syAuth.setColumn(0,"권한코드",'');
	div_search.cbo_position.index=0;

}

/**
* 문자 발송 후
**/
function fn_afterSend(){
	
	if(ds_sms.rowcount > 0){
		alert("문자 "+ds_sms.rowcount+"건 발송완료하였습니다.");
		
		Div00.Div00.TextArea00.value = "";
		Div00.Div00.Static00.text = "0/90";
		Div00.Div00.TextArea00.background = "#ffffffff";
		Tab00.tabpage3.btn_03.enable = true;//조회시 재조회 활성화
		Tab00.tabpage3.btn_04.enable = true;//조회시 재전송 활성화
		
		fn_resultData("M");	 // 전송결과 조회
	}
	//trace(ds_output.saveXML());//발송Response

}

/**
* 조회시 문자 발송결과 조회 콜백
**/
function fn_afterSendResult(){
	var sendEmpCode = ds_input.getColumn(0, "발신사원코드");//발신사원코드
	var sendDateS = ds_input.getColumn(0, "발송일자시작");//발송일자시작
	var sendDateE = ds_input.getColumn(0, "발송일자종료");//발송일자종료

	fsp_clear();
	fsp_addSearch("10.metlife/company:CustomerSMS_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
		,"ds_result_m=ds_output"	// outDs 
		,"발신사원코드="+sendEmpCode+" 발송일자시작="+sendDateS+" 발송일자종료="+sendDateE	// args 
		,"fn_afterSendResultCallback"
		,true
		,false
		,true
		,''
	); 
	
	//trace(ds_output.saveXML());//발송Response

}

/**
* 문자 발송결과 조회 콜백
**/
function fn_afterSendResultCallback(){
	
	Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_result_m);
}

/**
* 문자 발송결과 상세조회 콜백
**/
function fn_afterSendResultDetailCallback(){
	Tab00.tabpage3.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_result_dt);
}
 /*===============================================================================
  * 5.사용자 FUNCTION 영역
  *=============================================================================*/  
/**
 * 선택된 조직 최종값
 */
  function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 
 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	var oArgs = "";
 
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    

			if(!Base.isEmpty(rtn))
			{
				div_search.edt_FPemp.value = rtn[0];
				div_search.edt_FPnm.value = rtn[1];
				
				fn_cusListData("B");

			} 
}

 /**
 * 사번찾기 초기화
 */
function div_search_btn_recruitFP00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPemp.value = "";
	div_search.edt_FPnm.value = "";
}

/**
* 엔터키 조회
*/
function fn_enterSearch(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_cusListData("B");
	}
}
 
 
 // 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"fn_afterAuth" //---- 콜백
					,true);
					
					
						
     
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*==============================================================================*/
/**
 * 전송메세지 상세보기
 */
function Tab00_tabpage3_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sMSG  = ds_result_m.getColumn(e.row,"메시지");
	
	//textarea 개행처리.
	Div00.Div00.TextArea00.value = sMSG.replace(/(\\n|\\r\\n)/g, String.fromCharCode(13)+String.fromCharCode(10));
}

/**
 * 전송결과 재조회
 */

/**
 * 고객그룹 선택시 조회
 */
function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	fn_cusListData("B");
}
 
/**
 * 선택
 */
function fn_addBtn(obj:Button,  e:ClickEventInfo)
{
	if(ds_agent.rowcount == 0 ){
		comSys.showMsg("선택할 설계사리스트 정보가 없습니다.", "I");
		return;
	} 
	
	var checkCount = 0;
	var sCK = 0;
	for(var i=0; i<ds_agent.getRowCount();i++){
		sCK = ds_agent.getColumn(i,"체크");
		checkCount += sCK;
	}
	if(checkCount == 0){
		comSys.showMsg("설계사리스트 중에 문자 전송할 설계사를 체크해주세요.", "I");
		return;
	}
	
	var sChck = 0;
	
	for(var i=0; i<ds_agent.getRowCount();i++){
		
		sChck = ds_agent.getColumn(i,"체크");
 
		if(sChck == 1){
			var cusNM = ds_agent.getColumn(i,"설계사명");
			var sHP_l = ds_agent.getColumn(i,"휴대폰");
			var sHP_t = "";
			var sYN = "T";
			
			if(ds_sms.rowcount != 0){ //중복 대상 방지
				for(var j=0; j< ds_sms.getRowCount(); j++){
					sHP_t = ds_sms.getColumn(j,"수신번호");
				
					if(sHP_l == sHP_t){
						sYN = "F";
					}
				}	
			}
			
			if(sYN == "T"){
				
				var nRow = ds_sms.addRow();
				ds_sms.setColumn(nRow,"수신번호",sHP_l);
				ds_sms.setColumn(nRow,"설계사명",cusNM);
				ds_sms.setColumn(nRow,"발신사원코드",empCode);//로그인한 사원코드
			}
		}
	}
}

/**
 * 착신자 추가 (번호 직접입력)
 */
function fn_addCus(obj:Button,  e:ClickEventInfo)
{
 
	var sHP = ds_addCus.getColumn(0,"휴대폰"); // 직접입력번호
	if(Base.isEmpty(sHP) || sHP.length < 11){
		alert("수신번호가 없거나 잘못 입력되었습니다.");
		exGrid02.setFocus();
		return;
	}
 
	var sYN = "T";
	
	if(ds_sms.rowcount != 0){ //중복 번호 방지
		for(var j=0; j< ds_sms.getRowCount(); j++){
			sHP_t = ds_sms.getColumn(j,"수신번호"); //중복번호 체크
		
			if(sHP_t == sHP){
				sYN = "F";
			}
		}	
	}
	
	if(sYN == "T"){
	 
		var nRow = ds_sms.addRow();
		ds_sms.setColumn(nRow,"수신번호",sHP);
		//ds_sms.setColumn(nRow,"설계사명",sHP);
		ds_sms.setColumn(nRow,"발신사원코드",empCode);
		
		// 20170118 s 추가하고나면 휴대전화번호를 지워준다.
		ds_addCus.setColumn(0, "휴대폰", "");
		//---------------------------------
	}
}

/**
 * 착신자 삭제
 */
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	if(ds_sms.rowcount == 0) return;
	
	ds_sms.enableevent = false;
	ds_sms.deleteRow(ds_sms.rowposition);
	ds_sms.enableevent = true;
}

/**
 * 글자 수 체크
 */
function fn_textLengthCheck(){
	
	var msg = Div00.Div00.TextArea00.text;
	var sbackground = Div00.Div00.TextArea00.background;
	var msgbytes = 0;
	
	if(msg.length == 0){
		Div00.Div00.Static00.text = "0/90";
	 
		if(sbackground == "azure"){
		
			Div00.Div00.TextArea00.background = "#ffffffff";
		}
	}
 
	for (i=0; i<msg.length; i++) {

		var ch = msg.charAt(i);

		if (escape(ch).length > 4) {
				msgbytes += 2;

		} else if (ch != '\r') {
				msgbytes += 1;
			
		}
		if(msgbytes > 0 && msgbytes <= 90){
			
			Div00.Div00.Static00.text = msgbytes+"/"+"90 [SMS]";
			Div00.Div00.Static00.style.color = "#333333ff";
			if(sbackground == "azure"){
				Div00.Div00.TextArea00.background = "#ffffffff";
			}
			
			if(fv_Type == "L"){
				//fv_Type = "SMS";
				fv_Type = "S";
			}
		}else if(msgbytes > 90 && msgbytes <= 2000){ // 90자초과일시 lms표시(2000까지)
			//fv_Type = "MMS";
			fv_Type = "L";
			Div00.Div00.Static00.text =msgbytes+"/"+"2000 [LMS]";
			Div00.Div00.TextArea00.background ="azure";
			Div00.Div00.Static00.style.color = "#333333ff";
		}else if(msgbytes > 2000){
			fv_Type = "L";
			Div00.Div00.Static00.text =msgbytes+"/"+"2000 [초과]";
			Div00.Div00.TextArea00.background ="azure";
			Div00.Div00.Static00.style.color = "red";
		}
	}
	
	
}
function Div00_Div00_TextArea00_ontextchange(obj:TextArea,  e:TextChangeEventInfo)
{

 
}




/**
 * 이모티콘 반영
 */
function fn_emoticon(obj:Grid, e:GridClickEventInfo)
{
	if(ds_sms.rowcount == 0){
		alert("문자 전송할 대상을 선택 하세요.");
		exGrid02.setFocus();
		return false;
	}
	
	
	var sData_bf = obj.getCellProperty("body",e.cell,"text");
	var sData_af = sData_bf.replace("bind:","");
	
	//var sData_old = comSys.transNullToEmpty(ds_sms.getColumn(0,"메시지"));
	
	var sData_get = "";
	
	if(obj.name == "Grid00"){
		sData_get = ds_sc.getColumn(e.row,sData_af);
		 
	}else{
		sData_get = ds_emoticon.getColumn(e.row,sData_af);
	}
	
    //ds_sms.setColumn(0,"메시지",sData_old+" "+sData_get);
 //   for (i=0; i<ds_sms.rowcount; i++) {
// 		ds_sms.setColumn(i,"메시지",sData_old+" "+sData_get);
//     
//     }
	var msg_old = Div00.Div00.TextArea00.text
	Div00.Div00.TextArea00.value = msg_old + sData_get;
    // 20170118 s
    fn_textLengthCheck();
    //------------------------
 
}
 
 
 
 /**
 * 단문 - 대분류 선택시 
 */
function Tab00_tabpage2_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	ds_IS102.filter(" STR_RELATION1 == '"+e.postvalue+"'");
	 
	Tab00.tabpage2.Combo01.index = 0;
	
	fn_comboChanged(Tab00.tabpage2.Combo01.value);
}

 /**
 * 단문 - 중분류 선택시
 */
function Tab00_tabpage2_Combo01_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	fn_comboChanged(e.postvalue);
}

/**
 * 단문 -  선택시
 */
function fn_smsClick(obj:Static,  e:ClickEventInfo)
{
	if(ds_sms.rowcount == 0){
		alert("문자 전송할 대상을 선택 하세요.");
		exGrid02.setFocus();
		return false;
	}
	
	ds_sms.setColumn(0,"메시지",obj.text+"\n"+gv_userName);
	
	Div00.Div00.TextArea00.value = obj.text+"\n"+gv_userName;
	// 20170118 s 길이 체크
	fn_textLengthCheck();
	//------------------------------
}

 /**
 * 단문 문자 setting
 */
function fn_comboChanged(sValue){
	
	switch(sValue){
		//감사
		case "S0101": //갱신
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = false;
			Tab00.tabpage2.Div01.Static03.visible = false;
			Tab00.tabpage2.Div01.Static04.visible = false;
			Tab00.tabpage2.Div01.Static05.visible = false;
		
			Tab00.tabpage2.Div01.Static00.text = "보험이 갱신되었습니다.\n고객님을 위해 최선을\n다하겠습니다.";
			Tab00.tabpage2.Div01.Static01.text = "고객님의사랑\n♡。♥♡ ' ♥/\n♡ /  ˚♡+♡/ * \n항상감사합니다!";
			break;           
		case "S0102": //재계약
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = false;
			Tab00.tabpage2.Div01.Static03.visible = false;
			Tab00.tabpage2.Div01.Static04.visible = false;
			Tab00.tabpage2.Div01.Static05.visible = false;
			
			Tab00.tabpage2.Div01.Static00.text = "보험계약 만료일\n이 다가옵니다. \n재계약 하심을 알\n려드립니다.";
			Tab00.tabpage2.Div01.Static01.text = "보험 재계약을 알\n립니다. 납기일 \n안에 하시길 바랍\n니다.";
			break;                    
		case "S0103": //첫계약
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = false;
			Tab00.tabpage2.Div01.Static03.visible = false;
			Tab00.tabpage2.Div01.Static04.visible = false;
			Tab00.tabpage2.Div01.Static05.visible = false;
		
			Tab00.tabpage2.Div01.Static00.text = "저희와의 첫 인연\n 감사드리며 한결\n 같은 마음으로 \n모시겠습니다.";
			Tab00.tabpage2.Div01.Static01.text = "첫 계약을 축하합\n니다. 항상 노력 \n하는 KGA에셋이\n 되겠습니다.";
			break;                    
		case "S0104"://추천
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = false;
			Tab00.tabpage2.Div01.Static03.visible = false;
			Tab00.tabpage2.Div01.Static04.visible = false;
			Tab00.tabpage2.Div01.Static05.visible = false;
			
			Tab00.tabpage2.Div01.Static00.text = "KGA에셋을 추\n천해 주셔서 감사\n합니다. 항상 정성\n을 다하겠습니다.";
			Tab00.tabpage2.Div01.Static01.text = "귀한 분을 추천해\n 주셔서 감사합니\n다. 항상 열심히 \n하겠습니다.";
			break; 
			   
		//계약관리
		case "S0201": //보험료 납입안내
			Tab00.tabpage2.Div01.Static01.visible = false;
			Tab00.tabpage2.Div01.Static02.visible = false;
			Tab00.tabpage2.Div01.Static03.visible = false;
			Tab00.tabpage2.Div01.Static04.visible = false;
			Tab00.tabpage2.Div01.Static05.visible = false;
			
			Tab00.tabpage2.Div01.Static00.text = "ㅇㅇㅇ고객님\n당월보험료가 미납\n상태입니다.보험료\n입금을원하시면\n연락주세요.";
			break;
			
		//기념일
		case "S0301": //결혼기념일
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "함께한 1년을 기\n념하는 특별한 날\n. 결혼기념일을\n 축하드립니다.";
			Tab00.tabpage2.Div01.Static01.text = "한그루 나무처럼\n 단단하게 이어온\n 두 분의 목혼식을\n 축하드려요.";
			Tab00.tabpage2.Div01.Static02.text = "10년 동안 한결같\n은 두 분의 사랑. \n더 행복하시길 \n기원합니다.";
			Tab00.tabpage2.Div01.Static03.text = "결혼 15주년, 두\n 분의 사랑이 보석\n처럼 빛나길 기원\n합니다.";
			Tab00.tabpage2.Div01.Static04.text = "두 분의 인생에\n 꽃을 피고, 결실\n을 이루게 되심을\n 축하드립니다.";
			Tab00.tabpage2.Div01.Static05.text = "결혼 1주년을 맞\n이하며 서로에게\n 사랑의 마음을 전\n해보세요.";
			break;
		case "S0302"://생일
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "자녀분의 생일을\n 축하합니다. 자녀\n분과 즐거운 시간\n 보내세요.";
			Tab00.tabpage2.Div01.Static01.text = "배우자의 생일입\n니다.사랑한다는\n 말보다 더 큰 선\n물이 있을까요?";
			Tab00.tabpage2.Div01.Static02.text = "생일을 맞은 배우\n자 분께 축하인사\n드려요. 행복한 \n하루 되세요.";
			Tab00.tabpage2.Div01.Static03.text = "생일을 진심으로\n 축하드립니다. 즐\n겁고 행복한 하루\n되세요 *^_^*";
			Tab00.tabpage2.Div01.Static04.text = "     ~ⅰⅰⅰ~\n     ┍★☆┑\n   ┍♡생일♡┑\n ┍♣  축하 ♧┑\n ┖☆:~**~:☆┙";
			Tab00.tabpage2.Div01.Static05.text = " .*''*.     ζζζ\n┣━┫┓~~~┏\n┗━┛┗━━┛\n따뜻한밥+미역국\n생일축하♣";                              
			break;
			
		//안부
		case "S0401": //건강
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "봄의 불청객 황사\n!  외출 후엔 손,\n 발을 깨끗이 씻\n어주세요.";
			Tab00.tabpage2.Div01.Static01.text = "Θ_Θ 황사의 계\n절이 돌아왔습니\n다. 가급적 외출\n을 삼가세요.";
			Tab00.tabpage2.Div01.Static02.text = "퇴근 후에 가벼운\n 운동으로 하루의\n 피곤함을 풀어보\n세요.";
			Tab00.tabpage2.Div01.Static03.text = "최근 유행성 독감\n이 퍼지고 있습니\n다. 건강에 유념\n하세요.";
			Tab00.tabpage2.Div01.Static04.text = "겨울에서 봄으로\n 넘어가는 환절기.\n 감기조심하시고\n 건강하세요.";
			Tab00.tabpage2.Div01.Static05.text = "요즘처럼 일교차\n가 심한 환절기에\n는 건강에 특히 \n주의하세요.";
			break;                            
		case "S0402"://기후
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "많은 눈이 내렸습\n니다. 빙판길 조\n심하시고 안전 운\n전하세요.";
			Tab00.tabpage2.Div01.Static01.text = "며칠째 장마비가\n 내리고 있습니다.\n 가정에 평안함을\n 기원합니다";
			Tab00.tabpage2.Div01.Static02.text = "갑작스런 폭우로 \n피해가 속출합니\n다. 해 없도록 주\n의하세요.";
			Tab00.tabpage2.Div01.Static03.text = "거센 바람과 태풍\n이 몰려옵니다 큰\n 피해 없도록 미\n리 준비하세요";
			Tab00.tabpage2.Div01.Static04.text = "날씨가 무척이나 \n춥습니다. 감기 \n조심하세요. *^^*";
			Tab00.tabpage2.Div01.Static05.text = "무더위와의 전쟁, \n지친 몸과 마음\n을 달래주는 여행\n은 어때요?";
			break;   
			   
		//위로
		case "S0501": //교통사고
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = false;
			Tab00.tabpage2.Div01.Static04.visible = false;
			Tab00.tabpage2.Div01.Static05.visible = false;
			
			Tab00.tabpage2.Div01.Static00.text = "신속한 보상처리\n로 사고 피해를 \n원만하게 해결하\n길 바랍니다.";
			Tab00.tabpage2.Div01.Static01.text = "갑작스런 소식을 \n접하여 안타깝습\n니다. 빠른 쾌차 \n기원합니다.";
			Tab00.tabpage2.Div01.Static02.text = "사고로 걱정이 많\n은 가족 분에게 \n빠른 쾌유와 위로\n를 전합니다.";
			break;
		case "S0502"://입원
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "성공적인 수술과 \n빠른 회복 있으시\n길 진심으로 기원\n합니다.";
			Tab00.tabpage2.Div01.Static01.text = "좋은 결과를 기다\n리며, 건강을 되\n찾으시길 진심으\n로 기원합니다.";
			Tab00.tabpage2.Div01.Static02.text = "수술이 성공적으\n로 끝났다니 축하\n드려요. 빠른 쾌\n유를 빕니다.";
			Tab00.tabpage2.Div01.Static03.text = "하루빨리 회복하\n시고, 건강한 생\n활을 하시길 기원\n합니다.";
			Tab00.tabpage2.Div01.Static04.text = "툭툭털고, 웃음짓\n는 고객님의 모습\n을 기원합니다. \n파이팅!!";
			Tab00.tabpage2.Div01.Static05.text = "충분한 휴식으로 \n부상에서 하루 빨\n리 쾌차하시길 기\n원합니다.";                            
			break;
		case "S0503"://사망
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "모친의 별세를 애\n도하오며 삼가 고\n인의 명복을 빕니\n다.";
			Tab00.tabpage2.Div01.Static01.text = "고인의 고결한 삶\n을 기억하며, 심\n심한 위로의 말씀\n을 전합니다."; 
			Tab00.tabpage2.Div01.Static02.text = "배우자 분의 별세\n를 애도하오며 삼\n가 고인의 명복을\n 빕니다."; 
			Tab00.tabpage2.Div01.Static03.text = "개인사정으로 조\n문치 못하여 죄\n송하오며 고인의 명복을 빕니다.";
			Tab00.tabpage2.Div01.Static04.text = "큰 슬픔을 위로하\n오며 삼가 고인의\n 명복을 빕니다.";
			Tab00.tabpage2.Div01.Static05.text = "큰 슬픔에 애도를\n 표하며, 가족 분\n들에게 위로의 말\n을 전합니다.";
			break;
			
		//즐거운하루
		case "S0601"://즐거운하루
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "한주를 시작하는\n아침.휴일의 즐거\n움을 벗삼아 활기\n찬 하루되세요~^^";
			Tab00.tabpage2.Div01.Static01.text = "좋은 아침입니다\n즐거운 하루♪ 행\n복한 하루♪ 신나\n는 하루♪ 되세요\n^^";
			Tab00.tabpage2.Div01.Static02.text = "↖(^0^)↖(^.^)↗\n     ↖(^~^)↗  \n고객님~힘내세요~\n♬화이팅!팅팅팅";
			Tab00.tabpage2.Div01.Static03.text = "*♡♡*^^*♡♡*\n사랑으로시작하고\n기쁨으로만나..\n행복으로끝나는\n그런날되세요~";
			Tab00.tabpage2.Div01.Static04.text = "~♧(^__^)♧~\n지금처럼~웃는날\n지금처럼~밝은날\n지금처럼~좋은날 \n행복한날되세요";
			Tab00.tabpage2.Div01.Static05.text = "☆...*'~\n제가보내는문자한\n통으로힘이나는행\n복한한주시작하시\n길바래요~...★";
			break;                            
		
		//축하
		case "S0701": //결혼
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "새로운 시작, 새\n로운 인생의 축복\n이 함께하시길! \n결혼 축하해요!";
			Tab00.tabpage2.Div01.Static01.text = "사랑의 결실을 맺\n으신 오늘, 앞으\n로 더 예쁜 사랑\n하시길 바래요.";
			Tab00.tabpage2.Div01.Static02.text = "소중하고 예쁜 두\n 분의 사랑이 행\n복으로 거듭나길\n 바랍니다.";
			Tab00.tabpage2.Div01.Static03.text = "사랑 가득한 두분\n의 언약이 세상에\n서 가장 빛나시길\n 기원합니다.";
			Tab00.tabpage2.Div01.Static04.text = "자제분의 결혼을 \n축하합니다. 행복\n하고 건강한가정 \n만드시길기원합니\n다";
			Tab00.tabpage2.Div01.Static05.text = "사랑하는 자제분\n의 결혼이 또다른\n 행복과 기쁨의\n 시작이 되길...";
			break;                            
		case "S0702"://교육
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "자녀분의 입학을 \n축하드려요 새로\n운 마음으로 새학\n기 맞이하세요";
			Tab00.tabpage2.Div01.Static01.text = "예쁜 자제분의 입\n학날이군요. 좋은\n 출발하시길 바래\n요!^ㅇ^♬";
			Tab00.tabpage2.Div01.Static02.text = "자녀분의 졸업을 \n축하드리며, 새로\n운 출발에 기쁨이\n 가득하길";
			Tab00.tabpage2.Div01.Static03.text = "꿈을 향해 다시 시\n작하는 자녀분\n을 위해 힘찬 응\n원 보냅니다.";
			Tab00.tabpage2.Div01.Static04.text = "자녀분의 합격을 \n축하드리며 가족\n분들께도 축하 인\n사드립니다.";
			Tab00.tabpage2.Div01.Static05.text = "운전 면허증 취득\n 축하합니다.멋진\n 베스트 드라이버\n 되세요.";
			break;                            
		case "S0703"://실버
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "인생은 60부터! \n언제나 건강한 고\n객님의 모습 기대\n하겠습니다.";
			Tab00.tabpage2.Div01.Static01.text = "(--)(__) 오래 오\n래 만수무강 하세\n요.";
			Tab00.tabpage2.Div01.Static02.text = "고희를 맞아 더욱 \n건강하고 즐거운 \n날이 되시길\n 바랍니다.";
			Tab00.tabpage2.Div01.Static03.text = "인생의 희로애락\n을 지내오신 어머\n님! 고희를 축하\n드립니다.";
			Tab00.tabpage2.Div01.Static04.text = "팔순을 축하드립\n니다. 일생의 보\n람이 빛나시길 기\n원합니다.";
			Tab00.tabpage2.Div01.Static05.text = "아버님의 팔순을 \n축하드려요. 고객\n님 가정의 번성을\n 기원합니다.";
			break;                            
		case "S0704"://자녀
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "예쁜 아기를 가지\n셨다구요? 더없이\n 행복한 일 축하\n드립니다.";
			Tab00.tabpage2.Div01.Static01.text = "엄마가 되신걸 축\n하해요. 산모와 \n아기가 건강하시\n길 바래요.";
			Tab00.tabpage2.Div01.Static02.text = "아빠가 되신걸 축\n하해요. 건강한 \n아기가 큰 기쁨이\n 될꺼예요.";
			Tab00.tabpage2.Div01.Static03.text = "(*^.^*) 아기의 \n탄생을 축하드립\n니다.";
			Tab00.tabpage2.Div01.Static04.text = "아기의 백일을 축\n하해요. 사랑스런\n 아기로 건강하게\n 키우세요.";
			Tab00.tabpage2.Div01.Static05.text = "아기의 첫돌을 축\n하하며 건강하고 \n행복한 아이가 되\n길바랍니다.";
			break;                            
			
		//인사
		case "S0801"://감사합니다.
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "☆언제나변함없는\n고객님의한결같은\n마음에 행복과 사\n랑을 느낍니다★";
			Tab00.tabpage2.Div01.Static01.text = "보내주신관심어린\n격려많은도움이되\n었습니다.변함없\n는성원부탁드립니\n다";
			Tab00.tabpage2.Div01.Static02.text = "언제나 변함없이\n고객님의 곁에 있\n겠습니다.항상좋\n은일만가득하시길\n..";
			Tab00.tabpage2.Div01.Static03.text = "♥맺어주신 인연, \n저에게 항상 고\n귀함으로 간직 하\n겠습니다.♥";
			Tab00.tabpage2.Div01.Static04.text = "물은 여전히 변치\n않듯 물과 같은 \n마음으로 고객님\n께 다가가겠습니\n다.";
			Tab00.tabpage2.Div01.Static05.text = "맑은 햇살처럼 고\n객님의 앞날에 밝\n은 빛으로 남고 \n싶습니다♬";
			break;                            
		case "S0802"://계절인사
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "완연한 봄 내음이\n 나는 계절입니다\n. 몸과 마음을 활\n짝 펴보세요.";
			Tab00.tabpage2.Div01.Static01.text = "시원한 팥빙수 한\n 그릇으로 이 무\n더위를 식혀보시\n면 어떨까요?";
			Tab00.tabpage2.Div01.Static02.text = "풍성한 가을, 마\n음도 넉넉한 계절\n이 되시길 기원합\n니다.";
			Tab00.tabpage2.Div01.Static03.text = "아침저녁 서늘한\n날씨가 옷깃을 여\n미게합니다 환절\n기에 건강 조심하\n세요.";
			Tab00.tabpage2.Div01.Static04.text = "고객님! 감기 조\n심하시고, 건강하\n고 따뜻한 겨울 \n보내세요.";
			Tab00.tabpage2.Div01.Static05.text = "온 세상이 하얀 \n눈으로 덮인 신나\n는 겨울을 즐겨보\n세요.";
		 	break;                            
		case "S0803"://명절
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "새해 복 많이 받\n으세요. 하시는 \n모든 일 꼭 잘 되\n시길 바랍니다.";
			Tab00.tabpage2.Div01.Static01.text = "새해가 밝았습니\n다. 고객님 가정\n에 행복이 가득하\n길 기원합니다.";
			Tab00.tabpage2.Div01.Static02.text = "♧   ♧      * ^-^\n /♧  풍요로운\n┃      한가위\n┃ 늘평안하세요.";
			Tab00.tabpage2.Div01.Static03.text = "★즐거운명절추석\n입니다.고향길편\n안히다녀오시고행\n복한추석보내세요★";
			Tab00.tabpage2.Div01.Static04.text = "메리 크리스마스!\n 사랑과 기쁨이 \n넘쳐 나는 크리스\n마스 입니다.";
			Tab00.tabpage2.Div01.Static05.text = "다사다난했던 한 \n해! 새해에는 행\n복한 일만 가득하\n길 기원합니다.";
			break;                            
		case "S0804"://안전운전
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "안전운행!오늘당\n신이 하늘만큼 땅\n만큼 행복했으면 \n좋겠어요~♬";
			Tab00.tabpage2.Div01.Static01.text = "눈이 펑펑! 복이 \n펑펑! 당신에게내\n리네여! 눈길 안\n전운행 하세요＾\n＊＾";
			Tab00.tabpage2.Div01.Static02.text = "장거리 주행시에\n는 반드시 주기적\n으로 휴식을 취하\n는 습관을 가지세\n요.";
			Tab00.tabpage2.Div01.Static03.text = "옆 차량이 끼어들\n때에는 가볍게 미\n소지으며 양보하\n는 당신이 멋지네\n요.";
			Tab00.tabpage2.Div01.Static04.text = "큰길에 들어설땐\n일단정지,이것이\n예기치못한 사고\n를 방지하는방법\n입니다.";
			Tab00.tabpage2.Div01.Static05.text = "⊙~⊙어머나?▣카\n메라?☆◑!◐과속\n하지마시고, 안전\n운행하세요♡";
			break;                            
		case "S0805"://월별인사
			Tab00.tabpage2.Div01.Static01.visible = true;
			Tab00.tabpage2.Div01.Static02.visible = true;
			Tab00.tabpage2.Div01.Static03.visible = true;
			Tab00.tabpage2.Div01.Static04.visible = true;
			Tab00.tabpage2.Div01.Static05.visible = true;
			
			Tab00.tabpage2.Div01.Static00.text = "한 해를 시작하며\n 세운 멋진 계획!\n 혹시 作心三日은\n? ^^";
			Tab00.tabpage2.Div01.Static01.text = "겨울의 끝자락 2\n월! 묵은 먼지를 \n털고 새봄을 맞이\n하세요.";
			Tab00.tabpage2.Div01.Static02.text = "봄을 시기하는 꽃\n샘 추위 조심하시\n고 즐거운 계절 3\n월 되세요.";
			Tab00.tabpage2.Div01.Static03.text = "`연두 빛으로 화\n사한 봄 생기가 \n넘치는 4월이 되\n세요.";
			Tab00.tabpage2.Div01.Static04.text = "계절의 여왕 5월! \n시원한 산들바람\n으로 봄 향기를\n 느껴보세요.";
			Tab00.tabpage2.Div01.Static05.text = "똑! 똑! 똑 ! 초\n록 빛 여름의 시\n작을 알리는 6월\n이 노크합니다.";
			break;                            
 
	}

}




function Tab00_tabpage3_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	//var sFPemp = comSys.transNullToEmpty(div_search.edt_FPemp.value);
	
	/*
	if(Base.isEmpty(sFPemp)){
		alert("선택된 사원이 없습니다. 사원을 선택하세요.");
		fnc_grd_btn_click();
		return;
	}
	*/
	
	// 20170118 s 조회는 전송결과만 가져오면 될것 같네요.
	//fn_cusListData("A");
	fn_resultData("M");//전송결과 조회
}



//메시지 내용 초기화
function Div00_Div01_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.Div00.TextArea00.value = "";	//메시지내용 초기화
	Div00.Div00.Static00.text = "0/90"; //입력된 메시지길이수 초기화
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.showMsg("다운받은 엑셀파일의 [(참고)샘플예제] 시트 참고하여 [업로드폼] 시트를 작성 후 엑셀업로드 진행바랍니다.", "I");
	comSys.ExportMultSheet("문자_엑셀양식", "exGrid03::업로드폼::TITLE1,exGrid04::(참고)샘플예제::TITLE2"); //Sheet1 여러개일 때
}

/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	//엑셀파일 업로드시에는 행삭제 기능 제어(수정포함)
	btn_del.enable = false;
	
	fnc_exUpload(ds_sms);
}

 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {

	upObj.clearData();
	upObj.deleteAll();
	sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
	
    if(sPath != ""){
		this.setWaitCursor(true, true);
		
		var bSucc = comSys.oExtComp.excelMultiImportByIndex(
			sPath
			,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		);
		
		//sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
		
		
		this.setWaitCursor(false, true);
    }
	
	
}

//전송결과 메인grid 에서 전송메시지 보여지는 것만 개행-> ' ' 변환처리.
function fn_msgConvert(nRow)
{
	var msg = ds_result_m.getColumn(nRow, "메시지");
	var msgConvert = msg.replace(/(\\n|\\r\\n)/g," ");
	
	return msgConvert;
}

//전송결과 상세조회
function Tab00_tabpage3_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var resultGbn = "";//결과구분(대기건수:W, 전송건수:A, 성공건수:S, 실패건수:F)
	var curRow = ds_result_m.rowposition;
	var sendEmpCode = ds_result_m.getColumn(curRow, "발신사원코드");//발신사원코드
	var sendDate = ds_result_m.getColumn(curRow, "전송일자");//전송일자
	var sendReqCode = ds_result_m.getColumn(curRow, "고객사발송요청코드");//고객사발송요청코드
		
	if(e.col == 4) {//대기건수 클릭시 상세조회
		resultGbn = "W";
		
		fsp_clear();
		fsp_addSearch("10.metlife/company:CustomerSMS_03_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
			,"ds_result_dt=ds_output"	// outDs 
			,"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode	// args 
			,"fn_afterSendResultDetailCallback"
			,true
			,false
			,true
			,''
		); 
	} else if(e.col == 5){//전송건수 클릭시 상세조회(대기,전송,성공,실패 포함)
		
		resultGbn = "A";
		
		fsp_clear();
		fsp_addSearch("10.metlife/company:CustomerSMS_03_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
			,"ds_result_dt=ds_output"	// outDs 
			,"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode	// args 
			,"fn_afterSendResultDetailCallback"
			,true
			,false
			,true
			,''
		); 
	} else if(e.col == 6){//성공건수 클릭시 상세조회
		
		resultGbn = "S";
		
		fsp_clear();
		fsp_addSearch("10.metlife/company:CustomerSMS_03_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
			,"ds_result_dt=ds_output"	// outDs 
			,"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode	// args 
			,"fn_afterSendResultDetailCallback"
			,true
			,false
			,true
			,''
		); 
	} else if(e.col == 7){//실패건수 클릭시 상세조회
		
		resultGbn = "F";
		
		fsp_clear();
		fsp_addSearch("10.metlife/company:CustomerSMS_03_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
			,"ds_result_dt=ds_output"	// outDs 
			,"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode	// args 
			,"fn_afterSendResultDetailCallback"
			,true
			,false
			,true
			,''
		); 
	}
}

//이름&&휴대폰 입력란에서 엔터시 조회처리.
function div_search_edt_pNamePhone_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}
