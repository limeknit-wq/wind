/********************************************************************************
 * Name			: PayRedemptionFPs.xfdl
 * Title		: FC 미환수관리
 * Desc			: FC 미환수관리
 * 작성자		: Y.H.Y
 * 작성일		: 2019.05.01
 * 변경사항	: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드

// 날짜 변수 설정
var today;

var FV_EMP_CODE = application.gds_userInfo.getColumn(0,"사원코드");//작업자
var fv_TabGbn = 0; //탭 인덱스
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	
	div_search.cp_monthCal00.setData(today);
	
	//밸리데이션 설정
	Tab00.tabpage2.exGrid01.valid 				= "지급년월|required^사원코드|required^발생일자|required^미환수구분코드|required";
	Tab00.tabpage2.Div00.exGrid02.valid 		= "상담일자|required";
	Tab00.tabpage2.Div02.exGrid04.valid 		= "사원코드|required^사건구분|required";
	Tab00.tabpage2.Div04.exGrid03.valid 		= "귀속년도|required^정산기준년월|required";
	
	var param = [
		{code:"SY61", dsName:"ds_unRedemptionGbn",selecttype:"S", targetObj:Tab00.tabpage2.exGrid01} 			// ds_listDetail 미환수구분명
		,{code:"SY61", dsName:"ds_unRedemptionGbnRepay",selecttype:"S", targetObj:Tab00.tabpage3.exGrid00} 		// ds_repay 미환수구분명
		,{code:"IS1426", dsName:"ds_accidentGbn",selecttype:"S", targetObj:Tab00.tabpage2.Div02.exGrid04} 			// ds_accident 미환수 사건구분
		,{code:"IS1427", dsName:"ds_sendGbn",selecttype:"S", targetObj:Tab00.tabpage2.Div04.exGrid03} 				// ds_sign 미환수 발송방식
		,{code:"IS1427", dsName:"ds_sendGbn_tab",selecttype:"S", targetObj:Tab00.tabpage5.exGrid00} 			// ds_sign_tab 미환수 발송방식
	];
	
	//공통코드 가져오기
	gfn_comCode(param);
	
	//미환수 상세내역 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.btn_add03.enable = false;
	Tab00.tabpage2.btn_del03.enable = false;
	
	//미환수 상담내역 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div00.btn_add.enable = false;
	Tab00.tabpage2.Div00.btn_del.enable = false;
	
	//미환수 사건관리 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div02.btn_add01.enable = false;
	Tab00.tabpage2.Div02.btn_del01.enable = false;
	
	//미환수 문자발송 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div03.btn_add02.enable = false;
	Tab00.tabpage2.Div03.btn_del02.enable = false;
	
	//미환수 상환안내문 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div04.btn_add00.enable = false;
	Tab00.tabpage2.Div04.btn_del00.enable = false;
	
	Tab00.tabpage2.btn_03.enable = true; //미환수관리TAB > 문자일괄발송
	Tab00.tabpage2.btn_00.enable = true; //미환수관리TAB > 상환안내문일괄등록
	Tab00.tabpage5.btn_00.enable = true; //상환안내문리스트TAB > 상환안내문일괄출력
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */ 
function fn_search() {
	var sDate = div_search.cp_monthCal00.getData();
	var empCode = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	var sOutds;
	
	switch(fv_TabGbn){
		case "0"://미환수관리 TAB
			sOutds = "ds_list=ds_output";
			var schDateGbn = div_search.Combo00.value;//조회년월구분
			
			ds_input.setColumn(0, "작업자", FV_EMP_CODE);
			ds_input.setColumn(0, "지급년월", sDate);
			ds_input.setColumn(0, "점포코드", sCd_Dept);
			ds_input.setColumn(0, "사원코드", empCode);
			ds_input.setColumn(0, "조회년월구분", schDateGbn);
			
			//미환수 관리Master 조회
			fsp_clear();
			fsp_addSearch("10.metlife/pay:PayRedemptionFPs_01_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_input"		// inDs
				, sOutds		// outDs
				, ""		// args 
				, "fn_afterSearch"
				, true
			);
			break;
		case "1"://상환내역 TAB
			if(comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원코드"))==''){
				comSys.showMsg("[미환수 관리] 탭에서 조회 된 사번이 있어야 상환내역 조회가능합니다.", "I");
				Tab00.tabindex = 0;
				break;
			}
			
			sOutds = "ds_repay=ds_output";
			var nRow		= ds_list.rowposition;
			var giveDate	= ds_list.getColumn(nRow, "지급년월");
			var empCode		= ds_list.getColumn(nRow, "사원코드");
			var workGbn		= "10";//작업구분(10 : 상환내역tab, 20 : 상세내역조회, 30 : 지급년월 기준 전체내역조회)
			var worker		= FV_EMP_CODE;
			
			//상환내역(한 사원의 결과조회)
			fsp_clear();
			fsp_addSearch("10.metlife/pay:PayRedemptionFPs_02_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_input="				// inDs
				, "ds_repay=ds_output"	// outDs
				, "지급년월="		+ giveDate
				  + " 사원코드="	+ empCode	
				  + " 작업구분="	+ workGbn
				  + " 작업자="		+ worker// args
				, "fn_afterSearchRepay"
				, true
			);
			break;
		case "2"://문자발송이력 TAB
			var sendDateS = div_search.cp_periodCal_btn00.getData()[0];//발송일자시작
			var sendDateE = div_search.cp_periodCal_btn00.getData()[1];//발송일자종료
			var empCode = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);//사원코드
			
			ds_input_smsTab.setColumn(0, "점포코드", sCd_Dept);
			ds_input_smsTab.setColumn(0, "사원코드", empCode);
			ds_input_smsTab.setColumn(0, "발송일자시작", sendDateS);
			ds_input_smsTab.setColumn(0, "발송일자종료", sendDateE);
			
			sOutds = "ds_sms_tab=ds_output";
			
			//상환내역(한 사원의 결과조회)
			fsp_clear();
			fsp_addSearch("10.metlife/pay:PayRedemptionFPs_07_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_input_smsTab"				// inDs
				, sOutds	// outDs
				, ""// args
				, "fn_afterSearchSmsTab"
				, true
			);
			break;
		case "3"://상환안내문 리스트 TAB
			var sendDateS = comSys.transNullToEmpty(div_search.cp_periodCal_btn00.getData()[0]);//발송일자시작
			var sendDateE = comSys.transNullToEmpty(div_search.cp_periodCal_btn00.getData()[1]);//발송일자종료
			var sendPayDate = comSys.transNullToEmpty(div_search.cp_monthCal00.getData());//지급년월
			var empCode = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);//사원코드
			
			ds_input_signTab.setColumn(0, "점포코드", sCd_Dept);
			ds_input_signTab.setColumn(0, "사원코드", empCode);
			ds_input_signTab.setColumn(0, "지급년월", sendPayDate);
			ds_input_signTab.setColumn(0, "발송일자시작", sendDateS);
			ds_input_signTab.setColumn(0, "발송일자종료", sendDateE);
			
			sOutds = "ds_sign_tab=ds_output";
			
			//상환내역(한 사원의 결과조회)
			fsp_clear();
			fsp_addSearch("10.metlife/pay:PayRedemptionFPs_08_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_input_signTab"				// inDs
				, sOutds	// outDs
				, ""//args
				, "fn_afterSearchSignTab"
				, true
			);
			break;
		default:;
	}
	

}

/**
 * 저장 호출
 */
function fn_save() {

	var sProcGbn = "";
    var sDsGbn = "";
    
    //==== 데이터셋 구분해주기
	if(comSys.isDsUpdateChk(ds_listDetail))
	{	
		sProcGbn = "detail";
		sDsGbn	= "DT";
		
		if(!comValid.isValid(Tab00.tabpage2.exGrid01)) return;
		
	}
	
	else if(comSys.isDsUpdateChk(ds_counseling))
	{	
		sProcGbn = "counseling";
		sDsGbn	= "csDT";
		
		if(!comValid.isValid(Tab00.tabpage2.Div00.exGrid02)) return;
		
	}
	
	else if(comSys.isDsUpdateChk(ds_accident))
	{	
		sProcGbn = "accident";
		sDsGbn	= "acDT";
		
		if(!comValid.isValid(Tab00.tabpage2.Div02.exGrid04)) return;
		
	}
	
	else if(comSys.isDsUpdateChk(ds_sms))
	{	
		sProcGbn = "sms";
		sDsGbn	= "smsDT";
		
		if(!comValid.isValid(Tab00.tabpage2.Div03.exGrid05)) return;
		
	}
	
	else if(comSys.isDsUpdateChk(ds_sign))
	{	
		sProcGbn = "sign";
		sDsGbn	= "signDT";
		
		if(!comValid.isValid(Tab00.tabpage2.Div04.exGrid03)) return;
		
	}
	
	else if(comSys.isDsUpdateChk(ds_sign_tab))
	{	
		sProcGbn = "sign_tab";
		sDsGbn	= "signTabDT";
		
		if(!comValid.isValid(Tab00.tabpage5.exGrid00)) return;
		
	}
    
    //밸리데이션 체크
    var sInds = "";    //== 데이터셋 구분해서 넣기

	switch(sProcGbn){
		case "detail" : //미환수 상세내역 저장
			sInds = "ds_input=ds_listDetail:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"10.metlife/pay:PayRedemptionFPs_02_i"		// insert
					, "10.metlife/pay:PayRedemptionFPs_02_u"	// update
					, "10.metlife/pay:PayRedemptionFPs_02_d"	// delete
					, ""						// flag column 명
					, ""						// key sql id
					, 0							// key 증가 값
					, "" 
					, 0 
					, "N"						// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, sInds	// inDs
					, ""							// outDs
					, ""// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		case "counseling" : //미환수 상담내역 저장
			sInds = "ds_input=ds_counseling:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"10.metlife/pay:PayRedemptionFPs_03_i"		// insert
					, "10.metlife/pay:PayRedemptionFPs_03_u"	// update
					, "10.metlife/pay:PayRedemptionFPs_03_d"	// delete
					, ""						// flag column 명
					, ""						// key sql id
					, 0							// key 증가 값
					, "" 
					, 0 
					, "N"						// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, sInds	// inDs
					, ""							// outDs
					, ""// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		case "accident" : //미환수 사건관리 저장
			sInds = "ds_input=ds_accident:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"10.metlife/pay:PayRedemptionFPs_04_i"		// insert
					, "10.metlife/pay:PayRedemptionFPs_04_u"	// update
					, "10.metlife/pay:PayRedemptionFPs_04_d"	// delete
					, ""						// flag column 명
					, ""						// key sql id
					, 0							// key 증가 값
					, "" 
					, 0 
					, "N"						// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, sInds	// inDs
					, ""							// outDs
					, ""// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		case "sms" : //미환수 문자발송 저장
			
			sInds = "ds_input=ds_sms:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				
				fsp_clear();
				fsp_addSave(
					"10.metlife/pay:PayRedemptionFPs_05_i"		// insert
					, "10.metlife/pay:PayRedemptionFPs_05_u"	// update
					, "10.metlife/pay:PayRedemptionFPs_05_d"	// delete
					, ""						// flag column 명
					, ""						// key sql id
					, 0							// key 증가 값
					, "" 
					, 0 
					, "N"						// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, sInds	// inDs
					, ""							// outDs
					, ""// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		case "sign" : //미환수 상환안내문 저장
			sInds = "ds_input=ds_sign:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"10.metlife/pay:PayRedemptionFPs_06_i"		// insert
					, "10.metlife/pay:PayRedemptionFPs_06_u"	// update
					, "10.metlife/pay:PayRedemptionFPs_06_d"	// delete
					, ""						// flag column 명
					, ""						// key sql id
					, 0							// key 증가 값
					, "" 
					, 0 
					, "N"						// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, sInds	// inDs
					, ""							// outDs
					, ""// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		case "sign_tab" : //미환수 상환안내문 저장
			sInds = "ds_input=ds_sign_tab:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					""		// insert
					, ""	// update
					, "10.metlife/pay:PayRedemptionFPs_06_d"	// delete
					, ""						// flag column 명
					, ""						// key sql id
					, 0							// key 증가 값
					, "" 
					, 0 
					, "N"						// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, sInds	// inDs
					, ""							// outDs
					, ""// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
	}
    
    
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sSheetName = "Sheet1";		// 시트명
	
	switch(fv_TabGbn){
		case "0"://미환수관리 TAB
			if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
				comSys.exportExcel2(Tab00.tabpage2.exGrid06, "미환수관리내역", sSheetName);   
			}  
			break;
		case "1"://상환내역 TAB	
			if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
				comSys.exportExcel2(Tab00.tabpage3.exGrid01, "상환내역", sSheetName);   
			} 
			break;
	}

}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 상세조회 콜백
 */
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_listDetail);
	ds_unRedemptionGbn.filterstr = "CD_CODE != '00000' || CD_CODE == ''";
}

/**
 * 상담내역 콜백
 */
function fn_afterSearchCounseling(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.Div00.sta_gridListCnt01.text = comSys.getGridRowCntText(ds_counseling);
}

/**
 * 사건관리 콜백
 */
function fn_afterSearchAccident(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.Div02.sta_gridListCnt02.text = comSys.getGridRowCntText(ds_accident);
}

/**
 * 문자발송 콜백
 */
function fn_afterSearchSms(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.Div03.sta_gridListCnt03.text = comSys.getGridRowCntText(ds_sms);
}

/**
 * 상환안내문 콜백
 */
function fn_afterSearchSign(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.Div04.sta_gridListCnt04.text = comSys.getGridRowCntText(ds_sign);
}

/**
 * 상환내역 콜백
 */
function fn_afterSearchRepay(ErrorCode, ErrorMsg) {
	Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_repay);
	ds_repay.rowposition = -1;
}

/**
 * 문자발송이력 콜백
 */
function fn_afterSearchSmsTab(ErrorCode, ErrorMsg) {
	Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(ds_sms_tab);
	ds_sms_tab.rowposition = -1;
}

/**
 * 상환안내문 리스트 콜백
 */
function fn_afterSearchSignTab(ErrorCode, ErrorMsg) {
	Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(ds_sign_tab);
	ds_sign_tab.rowposition = -1;
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/**
 * 문자(친구톡) 콜백
 */
function fn_afterFriendMsgSend(){
	
	//trace(ds_output.saveXML());

}
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, nDataset:Dataset, nCode, nName) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nCode, rtn[0]);
			nDataset.setColumn(0, nName, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nCode, "");
		nDataset.setColumn(0, nName, "");
    }
}

/**
 * 미환수 상세내역 조회
 */
function fn_searchDetail() {
	var nRow		= ds_list.rowposition;
	var giveDate	= ds_list.getColumn(nRow, "지급년월");
	var empCode		= ds_list.getColumn(nRow, "사원코드");
	var workGbn		= "20";//작업구분(10 : 상환내역tab, 20 : 상세내역조회, 30 : 지급년월 기준 전체내역조회)
	var worker		= FV_EMP_CODE;
	
	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("10.metlife/pay:PayRedemptionFPs_02_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_listDetail=ds_output"	// outDs
			, "지급년월="		+ giveDate
			  + " 사원코드="	+ empCode	
			  + " 작업구분="	+ workGbn
			  + " 작업자="		+ FV_EMP_CODE// args
			, "fn_afterSearchDetail"
			, true
		);
	}
	
	//미환수 상세내역 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.btn_add03.enable = true;
	Tab00.tabpage2.btn_del03.enable = true;
}

/**
 * 미환수 상담내역 조회
 */
function fn_searchCounseling() {
	var nRow		= ds_list.rowposition;
	var empCode		= ds_list.getColumn(nRow, "사원코드");

	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("10.metlife/pay:PayRedemptionFPs_03_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_counseling=ds_output"	// outDs
			, "사원코드="		+ empCode // args
			, "fn_afterSearchCounseling"
			, true
		);
	}
	
	//미환수 상담내역 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div00.btn_add.enable = true;
	Tab00.tabpage2.Div00.btn_del.enable = true;
}

/**
 * 미환수 사건관리 조회
 */
function fn_searchAccident() {
	var nRow		= ds_list.rowposition;
	var empCode		= ds_list.getColumn(nRow, "사원코드");
	
	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("10.metlife/pay:PayRedemptionFPs_04_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_accident=ds_output"	// outDs
			, "사원코드="		+ empCode // args
			, "fn_afterSearchAccident"
			, true
		);
	}
	
	//미환수 사건관리 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div02.btn_add01.enable = true;
	Tab00.tabpage2.Div02.btn_del01.enable = true;
}

/**
 * 미환수 문자발송 조회
 */
function fn_searchSms() {
	var nRow		= ds_list.rowposition;
	var empCode		= ds_list.getColumn(nRow, "사원코드");
	
	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("10.metlife/pay:PayRedemptionFPs_05_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_sms=ds_output"	// outDs
			, "사원코드="		+ empCode // args
			, "fn_afterSearchSms"
			, true
		);
	}
	
	//미환수 문자발송 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div03.btn_add02.enable = true;
	Tab00.tabpage2.Div03.btn_del02.enable = true;
}

/**
 * 미환수 상환안내문 조회
 */
function fn_searchSign() {
	var nRow		= ds_list.rowposition;
	var empCode		= ds_list.getColumn(nRow, "사원코드");
	
	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("10.metlife/pay:PayRedemptionFPs_06_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_sign=ds_output"	// outDs
			, "사원코드="		+ empCode // args
			, "fn_afterSearchSign"
			, true
		);
	}
	
	//미환수 상환안내문 행추가, 행삭제 버튼 제어
	Tab00.tabpage2.Div04.btn_add00.enable = true;
	Tab00.tabpage2.Div04.btn_del00.enable = true;
}


/**
 * 인쇄
 */
function fn_ReportOutput()
{

	var cRow 	 			= ds_list.rowposition;
 	var empCode  			= ds_sign.getColumn(cRow,"사원코드");
 	var giveYYMM 			= ds_list.getColumn(cRow,"지급년월");
 	var docNo 	 			= ds_sign.getColumn(cRow,"문서번호");
 	var calcStandardDate 	= ds_sign.getColumn(cRow,"정산기준년월");

	var args = { popJrfName:"경리회계_상환안내문"
				 ,popArgs:"empCode#"+empCode+"#giveYYMM#"+giveYYMM+"#docNo#"+docNo+"#calcStandardDate#"+calcStandardDate
				 ,popTitle:"상환안내문 출력"
				 ,popDataList:null
				 ,popCnt:0 //여러건 출력아니면 : 0
			   };  

	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
		
}

/**
 * 인쇄
 */
function fn_ReportAllOutput()
{
	var arg_chk = "";
		
	var cnt = 1;

	var empCode;
	var giveYYMM;
	var docNo;
	var calcStandardDate;
	
	for(var i = 0; i < ds_sign_tab.rowcount; i++){
		var chk = ds_sign_tab.getColumn(i,"체크")
		if(chk == 1){
			empCode  			= ds_sign_tab.getColumn(i,"사원코드");
			giveYYMM 			= ds_sign_tab.getColumn(i,"지급년월");
			docNo 	 			= ds_sign_tab.getColumn(i,"문서번호");
			calcStandardDate 	= ds_sign_tab.getColumn(i,"정산기준년월");
			
			arg_chk = arg_chk + "empCode." 			+ cnt +"#" + empCode 
						+ "#" + "giveYYMM." 		+ cnt +"#" + giveYYMM 
						+ "#" + "docNo." 			+ cnt +"#" + docNo 
						+ "#" + "calcStandardDate." + cnt +"#" + calcStandardDate + "#";
			cnt++;
		}
	}

	var args = { popJrfName:"경리회계_상환안내문"
				 ,popArgs:arg_chk
				 ,popTitle:"상환안내문 출력"
				 ,popDataList:null
				 ,popCnt:cnt-1 //여러건 출력아니면 : 0
			   };  

	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
		
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

// 상세내역 행추가
function Div00_btn_add03_onclick(obj:Button,  e:ClickEventInfo) {
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
	var monthDay = div_search.cp_monthCal00.getData(); //지급년월
	
	ds_unRedemptionGbn.filterstr = "CD_CODE != '00000'";
		
	// 오늘날짜 가져오기
	var objDate = new Date();
		
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_listDetail.addRow();
	ds_listDetail.setColumn(nRow, "지급년월", monthDay.substring(0,6));
	ds_listDetail.setColumn(nRow, "사원코드", empCode);
	ds_listDetail.setColumn(nRow, "발생일자", fv_sDate);
	ds_listDetail.setColumn(nRow, "수정불가여부", "N");//Y : 자동생성 
	

}

// 상세내역 행삭제
function Div00_btn_del03_onclick(obj:Button,  e:ClickEventInfo) {
	ds_listDetail.deleteRow(ds_listDetail.rowposition);
}

// 상담내역 행추가
function Div00_btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
		
	// 오늘날짜 가져오기
	var objDate = new Date();
		
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_counseling.addRow();

	ds_counseling.setColumn(nRow, "사원코드", empCode);
	ds_counseling.setColumn(nRow, "상담일자", fv_sDate);
	

}

// 상담내역 행삭제
function Div00_btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	ds_counseling.deleteRow(ds_counseling.rowposition);
}

// 사건관리 행추가
function Div00_btn_add01_onclick(obj:Button,  e:ClickEventInfo) {
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
		
	// 오늘날짜 가져오기
	var objDate = new Date();
		
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_accident.addRow();

	ds_accident.setColumn(nRow, "사원코드", empCode);
	ds_accident.setColumn(nRow, "의뢰일", fv_sDate);
	ds_accident.setColumn(nRow, "법원접수일", fv_sDate);
	ds_accident.setColumn(nRow, "확정일", fv_sDate);
	ds_accident.setColumn(nRow, "시효마감일", fv_sDate);
	ds_accident.setColumn(nRow, "소취하일", fv_sDate);

}

// 사건관리 행삭제
function Div00_btn_del01_onclick(obj:Button,  e:ClickEventInfo) {
	ds_accident.deleteRow(ds_accident.rowposition);
}

// 문자발송 행추가
function Div00_btn_add02_onclick(obj:Button,  e:ClickEventInfo) {
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
		
	// 오늘날짜 가져오기
	var objDate = new Date();
		
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_sms.addRow();
	
	//수신번호 세팅
	var receivePhoneNum1 = ds_list.getColumn(ds_list.rowposition, "휴대폰1");//수신번호1
	var receivePhoneNum2 = ds_list.getColumn(ds_list.rowposition, "휴대폰2");//수신번호2
	var receivePhoneNum3 = ds_list.getColumn(ds_list.rowposition, "휴대폰3");//수신번호3
	var receivePhoneNum = receivePhoneNum1 + receivePhoneNum2 + receivePhoneNum3;
	
	//발신번호 세팅
	var sendPhoneNum = "0234699412";//친구톡 실패시 우회발송용 발신번호.
	
	ds_sms.setColumn(nRow, "발송일자", fv_sDate);
	ds_sms.setColumn(nRow, "수신번호", receivePhoneNum);
	ds_sms.setColumn(nRow, "발신번호", sendPhoneNum);
	ds_sms.setColumn(nRow, "발송내용", "");
	ds_sms.setColumn(nRow, "사원코드", empCode);
}

// 문자발송 행삭제
function Div00_btn_del02_onclick(obj:Button,  e:ClickEventInfo) {
	ds_sms.deleteRow(ds_sms.rowposition);
}

// 상환안내문 행추가
function Div00_btn_add00_onclick(obj:Button,  e:ClickEventInfo) {
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
	var sendPayDate = ds_list.getColumn(ds_list.rowposition, "지급년월");;//지급년월
	
	// 오늘날짜 가져오기
	var objDate = new Date();
		
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_sign.addRow();

	ds_sign.setColumn(nRow, "사원코드", empCode);
	ds_sign.setColumn(nRow, "상환기한", fv_sDate);
	ds_sign.setColumn(nRow, "비고", "");
	
	fv_sDate = objDate.toFormatString("%Y%m");
	ds_sign.setColumn(nRow, "정산기준년월", fv_sDate);
	ds_sign.setColumn(nRow, "발송일자", fv_sDate);
	
	fv_sDate = objDate.toFormatString("%Y");
	ds_sign.setColumn(nRow, "귀속년도", fv_sDate);
	ds_sign.setColumn(nRow, "지급년월", sendPayDate);
}

// 상환안내문 행삭제
function Div00_btn_del00_onclick(obj:Button,  e:ClickEventInfo) {
	ds_sign.deleteRow(ds_sign.rowposition);
}

// 상세 사원 찾기
function Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.col == 4) {
		fn_schSawon("I", ds_listDetail, "사원코드", "사원명");
	}
}

//상환안내문 리포트 출력
function Tab00_tabpage2_exGrid03_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 8) {
		if(comSys.showMsg("※상세보기 진행하시겠습니까?", "Q")){ 
			fn_ReportOutput(); //리포트출력
		}
	}
}

//탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabGbn = Tab00.tabindex;   
	switch(fv_TabGbn){
		case "0"://미환수 관리
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			break;
		case "1"://상환내역
			Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_repay);
			break; 
		case "2"://문자발송이력
			Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(ds_sms_tab);
			break; 
		case "3"://상환안내문 리스트
			Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(ds_sign_tab);
			break; 		
	}	
}

//문자일괄발송
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var empNameArr = [];//선택된 사원명
	var empCodeArr = [];//선택된 사원코드
	var receivePhoneNumArr = [];//선택된 수신번호
	var sendPhoneNum = "0234699412";//발신번호
	var noRedemptionAllMoneyArr = []; //선택된 당월미환수 총액
	var forCount = 0;
	
	//미환수 관리 Master 에서 체크 된 사원코드 배열에 담기.
	var listChkTF = 0;	//체크 True, False
	for(var i = 0; i < ds_list.rowcount; i++){
		var listChk = ds_list.getColumn(i,"체크");
		//trace(listChk);
		if(listChk == 1) {
			empNameArr[forCount] = ds_list.getColumn(i,"사원명");
			empCodeArr[forCount] = ds_list.getColumn(i,"사원코드");
			receivePhoneNumArr[forCount] = 	ds_list.getColumn(i,"휴대폰1") 
											+ ds_list.getColumn(i,"휴대폰2") 
											+ ds_list.getColumn(i,"휴대폰3");//수신번호
			noRedemptionAllMoneyArr[forCount] = ds_list.getColumn(i,"당월미환수총액");
			listChkTF = 1;
			forCount++;
		}
	}

	if(listChkTF == 0){	//미환수 관리 Master 에서 한명도 체크 안한 경우. 문자일괄발송 버튼 기능 제한.
		comSys.showMsg("[미환수 관리 Master] 에서 문자일괄발송 할 사원정보를 선택해주세요.", "I");
		return;
	}
	
	var oArgs = {
					pv_empNameArr 				: empNameArr				//사원명
					,pv_empCodeArr 				: empCodeArr				//사원코드
					,pv_receivePhoneNumArr 		: receivePhoneNumArr		//수신번호
					,pv_sendPhoneNum 			: sendPhoneNum				//발신번호
					,pv_noRedemptionAllMoneyArr : noRedemptionAllMoneyArr	//당월미환수 총액
				};
	
	var rtn = comSys.openPopup("Pay::PayRedemptionFPs_p01.xfdl", "PayRedemptionFPs_p01", oArgs); 
	
	fn_search();	//문자일괄발송 후 재조회.
}

//상환안내문일괄등록
function btn_00_onclick(obj:Button,  e:ClickEventInfo)
{
	var empNameArr = [];
	var empCodeArr = [];
	var sendPayDateArr = [];//지급년월
	var curNoRedemptionAllSumArr = [];//당월미환수총액
	var forCount = 0;
	
	//미환수 관리 Master 에서 체크 된 사원코드 배열에 담기.
	var listChkTF = 0;	//체크 True, False
	for(var i = 0; i < ds_list.rowcount; i++){
		var listChk = ds_list.getColumn(i,"체크");
		//trace(listChk);
		if(listChk == 1) {
			empNameArr[forCount] = ds_list.getColumn(i,"사원명");
			empCodeArr[forCount] = ds_list.getColumn(i,"사원코드");
			sendPayDateArr[forCount] = ds_list.getColumn(i,"지급년월");
			curNoRedemptionAllSumArr[forCount] = ds_list.getColumn(i,"당월미환수총액");
			listChkTF = 1;
			forCount++;
		}
	}

	if(listChkTF == 0){	//미환수 관리 Master 에서 한명도 체크 안한 경우. 상환안내문일괄등록 버튼 기능 제한.
		comSys.showMsg("[미환수 관리 Master] 에서 상환안내문일괄등록 할 사원정보를 선택해주세요.", "I");
		return;
	}
	
	var oArgs = {
					pv_empNameArr 					: empNameArr				//사원명
					,pv_empCodeArr 					: empCodeArr				//사원코드
					,pv_sendPayDateArr 				: sendPayDateArr			//지급년월
					,pv_curNoRedemptionAllSumArr 	: curNoRedemptionAllSumArr	//당월미환수총액
				};
	
	var rtn = comSys.openPopup("Pay::PayRedemptionFPs_p02.xfdl", "PayRedemptionFPs_p02", oArgs); 
	
	fn_search();	//상환안내문일괄등록 후 재조회.
}

function Tab00_tabpage5_btn_00_onclick(obj:Button,  e:ClickEventInfo)
{
	var chkCount = 0;
	for(var i = 0; i < ds_sign_tab.rowcount; i++){
		var chk = ds_sign_tab.getColumn(i, "체크");
		if(chk == 1){
			chkCount++;
		}
	}
	
	if(chkCount == 0){
		comSys.showMsg("상환안내문 일괄출력 할 정보를 체크바랍니다.", "I");
		return;
	}

	if(comSys.showMsg("※선택하신 [ "+chkCount+" ]건 상환안내문 일괄 상세보기 진행하시겠습니까?", "Q")){ 
			fn_ReportAllOutput(); //리포트출력
	}
}

//미환수관리 Master 상세 수수료금액 팝업창
function Tab00_tabpage2_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
	var sendPayDate = ds_list.getColumn(ds_list.rowposition, "지급년월");
	var popGbn = "";//팝업창 구분
	var popGbn2 = "";//팝업창ID 구분
	
	//상세Grid 조회
	ds_listDetail.deleteAll();
	ds_counseling.deleteAll();
	ds_accident.deleteAll();
	ds_sms.deleteAll();
	ds_sign.deleteAll();
	
	fn_searchDetail();		//상세내역 조회
	fn_searchCounseling();	//상담내역	조회
	fn_searchAccident();	//사건관리	조회
	fn_searchSms();			//문자관리 조회
	fn_searchSign();		//상환안내문 조회
	
	if(e.col != '8' && e.col != '10' && e.col != '11' && e.col != '12' && e.col != '13'){
		return;
	}
	
	if(e.col == '8'){//com/over 증번별 수수료 상세
		popGbn = "Pay::PayRedemptionFPs_p03.xfdl";//com/over
		popGbn2 = "PayRedemptionFPs_p03";
	}else if(e.col == '10'){//PB 증번별 수수료 상세
		popGbn = "Pay::PayRedemptionFPs_p04.xfdl";
		popGbn2 = "PayRedemptionFPs_p04";
	}else if(e.col == '11'){//SS 항목별 수수료 상세
		popGbn = "Pay::PayRedemptionFPs_p05.xfdl";
		popGbn2 = "PayRedemptionFPs_p05";
	}else if(e.col == '12'){//기타 항목별 수수료 상세
		popGbn = "Pay::PayRedemptionFPs_p06.xfdl";
		popGbn2 = "PayRedemptionFPs_p06";
	}
	else if(e.col == '13'){//타생손보 증번별 수수료 상세
		popGbn = "Pay::PayRedemptionFPs_p07.xfdl";
		popGbn2 = "PayRedemptionFPs_p07";
	}
	
	var oArgs = {
					pv_empCode 					: empCode				//사원코드
					,pv_sendPayDate				: sendPayDate			//지급년월
				};
	
	var rtn = comSys.openPopup(popGbn, popGbn2, oArgs); 
}

//상환안내문 리스트 일괄 행삭제 버튼
function Tab00_tabpage5_btn_del00_onclick(obj:Button,  e:ClickEventInfo)
{
	var chkRowDelCount = 0;//행삭제 카운트
	for(var i = 0; i < ds_sign_tab.rowcount; i++){
		var chk = ds_sign_tab.getColumn(i, "체크");
		if(chk == 1){
			chkRowDelCount++;
		}
	}
	
	if(chkRowDelCount == 0){
		comSys.showMsg("상환안내문 일괄삭제 할 정보를 체크바랍니다.", "I");
		return;
	}
	
	for(var i = 0; i < ds_sign_tab.rowcount; i++){
		var chk = ds_sign_tab.getColumn(i, "체크");
		if(chk == 1){
			ds_sign_tab.deleteRow(i);
			i--;//deleteRow 가 되면 i 위치가 앞으로 옮겨지므로, i-- 로 처리한다.
		}
	}
	
	Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(ds_sign_tab);
}
