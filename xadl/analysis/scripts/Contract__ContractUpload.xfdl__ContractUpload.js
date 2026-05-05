/********************************************************************************
 * Name			: ContractUpload.xfdl
 * Title		: 업로드(계약)
 * Desc			: 업로드(계약)
 * 작성자		: JM,Oh
 * 작성일		: 2016.02.29
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

// 날짜 변수 설정
var today, firstDate, lastDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 엑셀항목추가로, 추출자릿수가 맞지 않을경우. 체크값.
var fv_chkExcelNewColumn = true;
var fv_ePos = ""; 
var fv_fName = "";
var fv_fColName = "";
var fv_outHeadName, fv_outBodyName;

// Shift Key 누른 상태인지, 아닌지를 체크하는 변수
var fv_chkShift = false;

// 탭 변경 시 조회 건수 대상 Text Obj 변수 설정
var fv_cntTxt;

// Tabpage 1(계약업로드)에 사용되는 전역변수 설정 - 구분 및 계약구분 변수 설정
var uGubun, cGubun, dGubun, insureCD, insureNM;
var fv_fspName, fv_fspName_del, fv_fspName_del2, fv_fspName_app,fv_fspName_appSuNap;
var fv_callBackfnc, fv_callBackfnc_del, fv_callBackfnc_app;
var fv_arg, fv_targetDs, fv_targetDsTxt, fv_outputGrd;

// 필터옵션 적용 버튼을 눌렀는지 확인 여부
var chkFilterApply = false;

// Tabpage 3 및 4 (업로드결과조회 및 업로드통계조회)에 사용되는 전역변수 설정
var uSchGubun, cSchGubun;
var fspSchName, fspDelName;
var fv_schArg, fv_schDs, fv_schDsTxt, fv_schGrd;

// DB에 분할 업로드를 위한 전역변수 설정
var fv_iDatsetCnt_org = 0;
var fv_iDatsetCnt = 0;
var fv_iRowDisplayCnt = 0;
var fv_iProcCnt = 5000;		// DB에 한번에 올리는 처리건수

// 보종 매칭 여부
var BJMatchDone = false;

// 패턴 추출 상태
var fv_outPutPattern = false; 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
		{code:"IS01",	dsName:"ds_insure1",	selecttype:"A", targetObj:Tab00.tabpage1.div_search.Combo00}			// Tab page1 - 보험사
		,{code:"OG25",	dsName:"ds_org",		selecttype:"A", targetObj:Tab00.tabpage3.div_search.cbo_cdAuthority}	// Tab page3 - 조직
		,{code:"IS01",	dsName:"ds_insure2",	selecttype:"A", targetObj:Tab00.tabpage3.div_search.cbo_insure}			// Tab page3 - 보험사
		,{code:"IS01",	dsName:"ds_insure3",	selecttype:"A", targetObj:Tab00.tabpage4.div_search.cbo_insure}			// Tab page4 - 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode2(param);

	// 동적으로 조직콤보 갯수가 변경될때
	Tab00.tabpage3.div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	Tab00.tabpage3.div_search.exOrg_dept.SetDeptCode = fv_deptCode;		// 소속상위코드
	Tab00.tabpage3.div_search.exOrg_dept.exFn_compoClear();				// 조직콤포넌트 초기화
	
	// 보험사코드 구분 필터 처리
	ds_insure1.filter("STR_RELATION2 == '' || STR_RELATION2 == 'L'");
	
	if(Tab00.tabpage3.div_search.Radio00.value <> "") {
		ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + Tab00.tabpage3.div_search.Radio00.value + "'");
	} else {
		ds_insure2.filter("STR_RELATION2 != ''");
	}
	
	if(Tab00.tabpage4.div_search.Radio00.value <> "") {
		ds_insure3.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + Tab00.tabpage4.div_search.Radio00.value + "''");
	} else {
		ds_insure3.filter("STR_RELATION2 != ''");
	}
	
	ds_insure2.insertRow(1);
	ds_insure2.setColumn(1, "CD_CODE", "ISR100");
	ds_insure2.setColumn(1, "NM_CODE", "생보전체");
	ds_insure2.setColumn(1, "STR_RELATION2", "L");
	
	ds_insure2.insertRow(2);
	ds_insure2.setColumn(2, "CD_CODE", "ISR200");
	ds_insure2.setColumn(2, "NM_CODE", "손보전체");
	ds_insure2.setColumn(2, "STR_RELATION2", "N");
	
	// 보험사정렬
	ds_insure1.updateSortGroup("S:+NO_SORT");
	ds_insure2.updateSortGroup("S:+NO_SORT");
	ds_insure3.updateSortGroup("S:+NO_SORT");
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	lastDate = today.substring(0, 6) + Base.date.getLastDayOfMonth(today);		// 오늘날짜 기준 마지막날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 공통 전역 변수 설정
	fv_cntTxt = Tab00.tabpage1.sta_upGridListCnt;
	
	// Tabpage 1 (계약업로드)
	// 전역 변수 설정
	uGubun = Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun = "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD = Tab00.tabpage1.div_search.Combo00.value;
	insureNM = Tab00.tabpage1.div_search.Combo00.text;
	
	fv_fspName = "ContractUpload_newLong_i";
	fv_fspName_del = "ContractUpload_newLong_d";
	fv_fspName_del2 = "ContractUpload_newLong_jisaD";
	fv_fspName_app = "ContractUpload_newLong_a";
	fv_fspName_appSuNap = "ContractUpload_newLong_suNap";
	
	fv_targetDs = ds_longNewCon;
	fv_targetDsTxt = "ds_longNewCon";
	fv_outputGrd = Tab00.tabpage1.exGrid_longNewCon;
	
	fv_callBackfnc = "fn_afterConSave";
	fv_callBackfnc_del = "fn_afterConDelete";
	fv_callBackfnc_app = "fn_afterConApply";
	
	// 계약일자 및 (기자료 삭제 위한)기준일자 날짜 셋팅
	//Tab00.tabpage1.div_search.cp_periodConDate.setData([firstDate, lastDate]);
	Tab00.tabpage1.cp_monthCal.setData(today);
	
	//Tab00.tabpage1.div_search00.Div01.btn_ptOpenClose.position2 = "absolute r:148 w:75 t:4.88% h:18";
	//Tab00.tabpage1.div_search00.Div01.btn_savePattern.position2 = "absolute r:64 w:83 t:4.88% h:18";
	
	//Tab00.tabpage1.div_search00.Div02.btn_ftOpenClose.position2 = "absolute r:239 w:75 t:4.88% h:18";
	//Tab00.tabpage1.div_search00.Div02.btn_saveRemoveOption.position2 = "absolute r:128 w:110 t:4.88% h:18";
	
	// 반영옵션 위치 정렬
	//Tab00.tabpage1.btn_openSelOpt.position2 = "absolute r:335 w:130 t:63.45% h:48";
	//Tab00.tabpage1.Div00.position2 = "absolute l:25% w:902 t:54.16% h:136";
	
	// 추출 리스트 증권번호 중복 처리 옵션 위치 정렬
	Tab00.tabpage1.stc_cdProgram01.position2 = "absolute r:602 w:438 t:63.45% h:18";
	Tab00.tabpage1.stc_09.position2 = "absolute r:602 w:438 t:65.53% h:31";
	Tab00.tabpage1.btn_chkConNum.position2 = "absolute r:912 w:123 t:66.26% h:19";
	Tab00.tabpage1.btn_chkPlusDel.position2 = "absolute r:788 w:123 t:66.26% h:19";
	Tab00.tabpage1.btn_chkConNumDel.position2 = "absolute r:608 w:179 t:66.26% h:19";
	
	// 그리드 위치 설정 (계약업로드 내부 추출 리스트의 그리드가 여러개로 구성되었기 때문)
	Tab00.tabpage1.exGrid_longNewCon.position2 = "absolute l:0 r:0 t:70.17% h:29.46%";
	Tab00.tabpage1.exGrid_longKeepCon.position2 = "absolute l:0 r:0 t:70.17% h:29.46%";
	Tab00.tabpage1.exGrid_longSelKeepCon.position2 = "absolute l:0 r:0 t:70.17% h:29.46%";
	Tab00.tabpage1.exGrid_basicNewCon.position2 = "absolute l:0 r:0 t:70.17% h:29.46%";
	Tab00.tabpage1.exGrid_conState.position2 = "absolute l:0 r:0 t:70.17% h:29.46%";
	
	// 그리드 Validation 체크
	Tab00.tabpage1.exGrid_longNewCon.valid = "증권번호|required^계약일자|required";
	Tab00.tabpage1.exGrid_longKeepCon.valid = "증권번호|required^계약일자|required";
	Tab00.tabpage1.exGrid_longSelKeepCon.valid = "증권번호|required";
	Tab00.tabpage1.exGrid_basicNewCon.valid = "증권번호|required^계약일자|required";
	Tab00.tabpage1.exGrid_conState.valid = "증권번호|required";
	
	/* 2019.03.20 MetLife 맞춤 설정 부분 */
	// 업로드구분 "보유계약" 삭제
	//ds_uploadGbn.deleteRow(1);
	
	// 추출 리스트 항목 임시 정리
	// 장기신계약 업로드 항목 임시 감춤 처리
	//Tab00.tabpage1.exGrid_longNewCon.setFormatColProperty(7, "size", 0);
	
	//for(var i = 14; i < 23; i++) {
	//	Tab00.tabpage1.exGrid_longNewCon.setFormatColProperty(i, "size", 0);
	//}
	
	//Tab00.tabpage1.exGrid_longNewCon.setFormatColProperty(24, "size", 0); // 계약상태
	/* 2019.03.20 MetLife 맞춤 설정 부분 */
	
	fnc_setReload("");
	fn_setChgUploadChkEnableUI(false);
	
	// Tabpage 3 (업로드결과조회)
	// 계약일자 및 작업일자 날짜 셋팅
	//Tab00.tabpage3.div_search.cp_periodConDate.setData([firstDate, today]);
	//Tab00.tabpage3.div_search.cp_workDate1.setData([firstDate, today]);
	Tab00.tabpage3.div_search00.cp_monthCal.setData(today);
	
	// 그리드 위치 설정 (업로드결과조회 내부 그리드가 여러개로 구성되었기 때문)
	Tab00.tabpage3.grd_conBasicList.position2 = "absolute l:0 r:0 t:226 b:0.37%";
	Tab00.tabpage3.grd_conStateList.position2 = "absolute l:0 r:0 t:226 b:0.37%";
	Tab00.tabpage3.grd_conKeepLongList.position2 = "absolute l:0 r:0 t:226 b:0.37%";
	
	/* 2019.03.20 MetLife 맞춤 설정 부분 */
	// 장기신계약 업로드결과조회 항목 임시 감춤 처리
	//Tab00.tabpage3.grd_conNewLongList.setFormatColProperty(2, "size", 0);
	
	//for(var i = 24; i < 40; i++) {
	//	if(i != 30) {
			//Tab00.tabpage3.grd_conNewLongList.setFormatColProperty(i, "size", 0);
	//	}
	//}
	
	//Tab00.tabpage3.grd_conNewLongList.setFormatColProperty(41, "size", 0);
	//Tab00.tabpage3.grd_conNewLongList.setFormatColProperty(42, "size", 0);
	/* 2019.03.20 MetLife 맞춤 설정 부분 */
	
	// Tabpage 4 (업로드통계조회)
	// 계약일자 날짜 셋팅
	Tab00.tabpage4.div_search.cp_periodConDate.setData([today, today]);
	//Tab00.tabpage4.div_search.cp_workDate1.setData([firstDate, today]);
    
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
	
	// 엑셀내보내기
	fv_btnYN_excel = "T";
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
 * 사용자정보 조회
 */ 
function fn_search() {
	var tIndex = Tab00.tabindex;
	var sCd_Dept = "";
	
	var sDate = "";
	var eDate = "";
	var tDateS = "";
	var tDateE = "";
	
	var matchYN = "";
	
 //trace(tIndex);
	
	if(tIndex > 0) {
	
	 /*
		if(tIndex == 11111 ) {  // => 아래에서 사용...
			sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
			if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
			
			uSchGubun = Tab00.tabpage3.div_search.cbo_conGubun.value;
			cSchGubun = Tab00.tabpage3.div_search.rdo_conGubun2.value;
			matchYN = Tab00.tabpage3.div_search.rdo_match.value;
			
			switch(uSchGubun) {
				case "신계약" :
					switch(cSchGubun) {
						case "0" : // 장기(접수)
						case "1" : // 장기(정산)
							fspSchName = "ContractUpload_newLong_s";
							fspDelName = "ContractUpload_newLongResult_d";
							
							fv_schDs = ds_conNewLongList;
							fv_schDsTxt = "ds_conNewLongList";
							fv_schGrd = Tab00.tabpage3.grd_conNewLongList;
							break;
						
						case "2" : // 일반
							fspSchName = "ContractUpload_newBasic_s";
							fspDelName = "ContractUpload_newBasicResult_d";
							
							fv_schDs = ds_conBasicList;
							fv_schDsTxt = "ds_conBasicList";
							fv_schGrd = Tab00.tabpage3.grd_conBasicList;
							break;
					}
					
					break;
				
				case "보유계약" :
					fspSchName = "ContractUpload_keepLong_s";
					fspDelName = "ContractUpload_keepLongResult_d";
					
					fv_schDs = ds_conKeepLongList;
					fv_schDsTxt = "ds_conKeepLongList";
					fv_schGrd = Tab00.tabpage3.grd_conKeepLongList;
					break;
					
				case "보유계약(선택)" :
					fspSchName = "ContractUpload_keep_s";
					fspDelName = "ContractUpload_keep_d";
					
					fv_schDs = ds_conKeepLongList;
					fv_schDsTxt = "ds_conKeepLongList";
					fv_schGrd = Tab00.tabpage3.grd_conKeepLongList;
					break;
					
				case "계약상태변경" :
					fspSchName = "ContractUpload_conState_s";
					fspDelName = "ContractUpload_conStateResult_d";
					
					fv_schDs = ds_conStateList;
					fv_schDsTxt = "ds_conStateList";
					fv_schGrd = Tab00.tabpage3.grd_conStateList;
					break;
			}
			
			sDate = Tab00.tabpage3.div_search.cp_workDate.getData()[0];
			eDate = Tab00.tabpage3.div_search.cp_workDate.getData()[1];
			//tDateS = Tab00.tabpage3.div_search.cp_workDate1.getData()[0];
			//tDateE = Tab00.tabpage3.div_search.cp_workDate1.getData()[1];
			
			fv_schArg = "ACC_GUBUN="	+ cSchGubun;
			fv_schArg += " MATCHED="	+ matchYN;
			fv_schArg += " INSURE_GBN="	+ Tab00.tabpage3.div_search.Radio00.value;
			fv_schArg += " INSURE_CD="	+ Tab00.tabpage3.div_search.cbo_insure.value;
		
		} else */
		
		if(tIndex == 1) { // 업로드 결과조회... -----------------------
			 
			fn_searchMatch();
			 
			 return;
		
		} else if(tIndex == 2) { // 작업로드...------------------------------------
			uSchGubun = Tab00.tabpage4.div_search.cbo_conGubun.value;
			cSchGubun = Tab00.tabpage4.div_search.rdo_conGubun2.value;
			
			sDate = Tab00.tabpage4.div_search.cp_periodConDate.getData()[0];
			eDate = Tab00.tabpage4.div_search.cp_periodConDate.getData()[1];
			//tDateS = Tab00.tabpage4.div_search.cp_workDate1.getData()[0];
			//tDateE = Tab00.tabpage4.div_search.cp_workDate1.getData()[1];
			
			fspSchName = "ContractUpload_log_s";
			fv_schDs = ds_uploadLog;
			fv_schDsTxt = "ds_uploadLog";
			
			fv_schArg = "UPLOAD_GUBUN="		+ uSchGubun;
			fv_schArg += " CONTRACT_GUBUN=" + cSchGubun;
			fv_schArg += " INSURE_GBN="		+ Tab00.tabpage4.div_search.Radio00.value;
			fv_schArg += " INSURE_CD="		+ Tab00.tabpage4.div_search.cbo_insure.value;
		}
		
		fv_schDs.clearData();
		
		ds_input.setColumn(0, "SHOP_CD",	sCd_Dept);
		ds_input.setColumn(0, "CONT_SDATE", sDate);
		ds_input.setColumn(0, "CONT_EDATE",	eDate);
		//ds_input.setColumn(0, "WORK_SDATE",	tDateS);
		//ds_input.setColumn(0, "WORK_EDATE",	tDateE);
		
		//trace(fv_schArg);
		fsp_clear();
		fsp_addSearch("10.metlife/contract:" + fspSchName, false);
		// connect the server
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"		// inDs
			, fv_schDsTxt + "=ds_list"	// outDs
			, fv_schArg
			, "fn_afterSearch"
			, true
		);
	}
}

/**
 * 저장 호출
 */
function fn_save() {
	var tIdx = Tab00.tabindex;
		
	if(tIdx == 1) {
		cSchGubun = Tab00.tabpage3.div_search.rdo_conGubun2.value;
	    
	    //trace("구분 : "+cSchGubun+"  계약구분: "+cSchGubun+"  DS SET : "+fv_schDsTxt+" fsp : "+fspDelName);
	    
		if(comSys.showMsg("C0001", "Q")) {
			fsp_clear();
			fsp_addSave(
				""										// insert
				, ""									// update
				, "10.metlife/contract:" + fspDelName	// delete
				, ""									// flag column 명
				, ""									// key sql id
				, 0										// key 증가 값
				, "" 
				, 0 
				, "N"									// 실행타입
			);
			
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input=" + fv_schDsTxt + ":U"		// inDs
				, ""									// outDs
				, "계약구분=" + cSchGubun
				  + " 등록사원코드=" + gv_userId		// args
				, "fn_afterUploadSave"
				, false
			);
		}
	}
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 출력 호출
 */
function fn_print() {
	alert("출력");
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var tIdx = Tab00.tabindex;
	var tagetGrid, targetTitle;
	
	if(tIdx == 1) {
		switch(uSchGubun) {
			case "신계약" :
			case "보유계약" :
			case "보유계약(선택)" :
				switch(cSchGubun) {
					case "0" :
					case "1" :
						if(uSchGubun == "신계약") {
							tagetGrid = Tab00.tabpage3.grd_conNewLongList;
							targetTitle = "신계약 업로드 리스트";
						} else {
							tagetGrid = Tab00.tabpage3.grd_conKeepLongList;
							targetTitle = "보유계약 업로드 리스트";
						}
						
						break;
						
					case "2" :
						tagetGrid = Tab00.tabpage3.grd_conBasicList;
						targetTitle = "신계약 업로드 리스트";
						break;
				}
			
				break;
				
			case "계약상태변경" :
				tagetGrid = Tab00.tabpage3.grd_conStateList;
				targetTitle = "계약상태변경 업로드 리스트";
				break;
		}
		
		comSys.exportExcel2(tagetGrid, targetTitle, "Sheet1", false);
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/* Tabpage 1 CALLBACK FUNCTION 영역 시작 */
// 보유계약(선택) 옵션을 위한 반영할 항목 선택 옵션 조회 Callback
function fn_afterSearchOption(ErrorCode, ErrorMsg) {
	var chkSum = 0;

	if(ds_longKeepCon_appOpt.rowcount > 0) {
		fn_setChgUploadChkEnableUI(true);
	} else {
		fn_setChgUploadChkEnableUI(false);
	}
	
	var nRowConState	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_conState.text);		// 계약상태
	var nRowEndDate		= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_endDate.text);		// 소멸일자
	var nRowTerm		= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_Term.text);			// 유지회차
	var nRowNmRtnFee	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_nmRtnFee.text);		// 익월환수금액
	var nRowTmRtnFee	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_tmRtnFee.text);		// 당월환수금액
	var nRowRisenFee	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_risenFee.text);		// 부활금액
	
	var nRowConDate		= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_conDate.text);		// 계약일자
	var nRowRecruitFP	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_recruitFP.text);		// 모집인코드
	var nRowCollectFP	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_collectFP.text);		// 수금인코드
	var nRowContractor	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_contractor.text);	// 계약자
	var nRowInsured		= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_insured.text);		// 주피보험자
	var nRowPrdName		= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_prdName.text);		// 상품명
	var nRowPayKind		= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_payKind.text);		// 납입방법
	var nRowInsureFee	= ds_longKeepCon_appOpt.findRow("컬럼명", Tab00.tabpage1.Div00.chk_insureFee.text);		// 보험가입금액
	
	if(nRowConState > -1)	Tab00.tabpage1.Div00.chk_conState.value		= ds_longKeepCon_appOpt.getColumn(nRowConState, "반영여부");
	if(nRowEndDate > -1)	Tab00.tabpage1.Div00.chk_endDate.value		= ds_longKeepCon_appOpt.getColumn(nRowEndDate, "반영여부");
	if(nRowTerm > -1)		Tab00.tabpage1.Div00.chk_Term.value			= ds_longKeepCon_appOpt.getColumn(nRowTerm, "반영여부");
	if(nRowNmRtnFee > -1)	Tab00.tabpage1.Div00.chk_nmRtnFee.value		= ds_longKeepCon_appOpt.getColumn(nRowNmRtnFee, "반영여부");
	if(nRowTmRtnFee > -1)	Tab00.tabpage1.Div00.chk_tmRtnFee.value		= ds_longKeepCon_appOpt.getColumn(nRowTmRtnFee, "반영여부");
	if(nRowRisenFee > -1)	Tab00.tabpage1.Div00.chk_risenFee.value		= ds_longKeepCon_appOpt.getColumn(nRowRisenFee, "반영여부");
	
	if(nRowConDate > -1)	Tab00.tabpage1.Div00.chk_conDate.value		= ds_longKeepCon_appOpt.getColumn(nRowConDate, "반영여부");
	if(nRowRecruitFP > -1)	Tab00.tabpage1.Div00.chk_recruitFP.value	= ds_longKeepCon_appOpt.getColumn(nRowRecruitFP, "반영여부");
	if(nRowCollectFP > -1)	Tab00.tabpage1.Div00.chk_collectFP.value	= ds_longKeepCon_appOpt.getColumn(nRowCollectFP, "반영여부");
	if(nRowContractor > -1)	Tab00.tabpage1.Div00.chk_contractor.value	= ds_longKeepCon_appOpt.getColumn(nRowContractor, "반영여부");
	if(nRowInsured > -1)	Tab00.tabpage1.Div00.chk_insured.value		= ds_longKeepCon_appOpt.getColumn(nRowInsured, "반영여부");
	if(nRowPrdName > -1)	Tab00.tabpage1.Div00.chk_prdName.value		= ds_longKeepCon_appOpt.getColumn(nRowPrdName, "반영여부");
	if(nRowPayKind > -1)	Tab00.tabpage1.Div00.chk_payKind.value		= ds_longKeepCon_appOpt.getColumn(nRowPayKind, "반영여부");
	if(nRowInsureFee > -1)	Tab00.tabpage1.Div00.chk_insureFee.value	= ds_longKeepCon_appOpt.getColumn(nRowInsureFee, "반영여부");
	
	// 반영여부에 체크한 갯수 Sum
	for(var i = 0; i < ds_longKeepCon_appOpt.rowcount; i++) {
		if(ds_longKeepCon_appOpt.getColumn(i, "반영여부") == "1") {
			chkSum++;
		}
	}
	
	// 현재 반영할 항목 선택 옵션이 14개 이므로, 14개가 되면 전부 체크했다고 보고, 전체에 체크를 해준다.
	if(chkSum >= 14) {
		Tab00.tabpage1.Div00.chk_optAll.value = "1";
	} else {
		Tab00.tabpage1.Div00.chk_optAll.value = "0";
	}
}


// 추출 패턴 저장 Callback
function fn_afterPatternSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fnc_searchPattern();
	}
}

// 필터 옵션 저장 Callback
function fn_afterRemoveOptSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fnc_searchFilterOpt();
	}
}

// 추출 옵션 저장 Callback
function fn_afterOptSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fnc_searchOpt();
	}
}


// 계약 Excel Upload 삭제 Callback
function fn_afterConDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		fnc_saveDB();
	}
}

// 계약 Excel Upload 저장 Callback
function fn_afterConSave(strSvcId, nErrorCode, strErrorMsg) {
	if(nErrorCode < 0) {
		comSys.showMsg("E0002", "E", [strErrorMsg]);
		this.setWaitCursor(false, true);
			 
		for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
			strDsName = "dsRAW_" + i;
			var v_rtnObj = this.removeChild(strDsName);
		}
	} else {
		fv_iDatsetCnt = fv_iDatsetCnt - 1;				// 디비처리횟수 - 1
		var iDsSeq = fv_iDatsetCnt_org - fv_iDatsetCnt;	// 디비처리횟수(org) - (디비처리횟수 - 1)
		strDsName = "dsRAW_" + iDsSeq;					// dsRAW_1 부터시작, dsRAW_0 은 위에서 첫번째로 처리함.
		var oDs = this.objects[strDsName];
		var iCnt = 0;
		
		if(iDsSeq == 0) iDsSeq = 1;
		
		if(fv_iRowDisplayCnt < fv_iProcCnt) {
			iCnt = ds_RAW_data.rowcount - 1;
		} else {
			iCnt = (fv_iRowDisplayCnt * iDsSeq);	
		}
		
		nRow = ds_result_txt.addRow();
		ds_result_txt.setColumn(nRow, "결과", iCnt + " 번째 자료 업로드 되었습니다");
		
		if(fv_iDatsetCnt < 0) { // 완료...
			Tab00.tabpage1.Grid00.visible = false;
			ds_result_txt.clearData();
			
			for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
				strDsName = "dsRAW_" + i;
				var v_rtnObj = this.removeChild(strDsName);
			}
			
			 var MSG = "업로드가 완료되었습니다. \n\n 계약반영을 진행합니다.!";
			 if(Tab00.tabpage1.chk_AutoApp.value=="Y"){
			     MSG = "업로드가 완료되었습니다. \n\n 계약 및 수금자동 반영을 진행합니다.!";
			 }
			    
			comSys.showMsg(MSG, "I");
			fnc_applyDB();
			return;
		}
		
		// DB처리..  
		if(fv_iDatsetCnt >= 0) {		  
			fnc_dbproc("", strDsName, oDs);
		}
	}
}

// 계약 Excel Upload 반영 Callback
function fn_afterConApply(ErrorCode, ErrorMsg) {
	uGubun = Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun = "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	dGubun = Tab00.tabpage1.div_search.rdo_acceptGubun.value;

	//var sDate = Tab00.tabpage1.div_search00.cp_monthCal.getData()+'01';
	//var eDate = "";// Tab00.tabpage1.div_search.cp_periodConDate.getData()[1];
	var insuGbn = Tab00.tabpage1.div_search.Radio00.value;
	var insuCode = Tab00.tabpage1.div_search.Combo00.value;

    this.setWaitCursor(false);
     
    
	if(ErrorCode > 0) {	   
		comSys.showMsg("업로드한 데이터를 계약에 적용을 실패하였습니다.", "W", ["저장"]);
		return;
		
	} else {
	
	
            // 수금동시 반영여부....
            if(Tab00.tabpage1.chk_AutoApp.value=="Y"){
			     var MSG = "계약 반영이 완료되었습니다. \n\n  계속해서,   수금자동 반영을 진행합니다.!";
			     comSys.showMsg(MSG, "I");
			     fnc_applyDB_suNap(); // 수금반영하러 이동....
			     //return;
			 }
             else {


					comSys.showMsg("업로드한 데이터를 계약에 적용하였습니다.", "I");
					fnc_init();
					
					// 업로드 후 해당 계약일자, 보험사 기준 값을 업로드결과조회와 업로드통계조회의 조건으로 자동 셋팅
					Tab00.tabpage3.div_search.Radio00.value = insuGbn;
					Tab00.tabpage4.div_search.Radio00.value = insuGbn;
					
					ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + insuGbn + "'");
					ds_insure3.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + insuGbn + "'");
					
					Tab00.tabpage3.div_search.cbo_insure.value = insuCode;
					//Tab00.tabpage4.div_search.cbo_insure.value = insuCode;
					
					// 업로드구분
					Tab00.tabpage3.div_search.cbo_conGubun.value = uGubun;
					Tab00.tabpage4.div_search.cbo_conGubun.value = uGubun;
					
					// 계약구분
					if(cGubun == "장기") {
						if(dGubun == "접수") {
							Tab00.tabpage3.div_search.rdo_conGubun2.value = "0";
							Tab00.tabpage4.div_search.rdo_conGubun2.value = "0";
						} else {
							Tab00.tabpage3.div_search.rdo_conGubun2.value = "1";
							Tab00.tabpage4.div_search.rdo_conGubun2.value = "1";
						}
					} else {
						Tab00.tabpage3.div_search.rdo_conGubun2.value = "2";
						Tab00.tabpage4.div_search.rdo_conGubun2.value = "2";
					}
					
					fnc_chgGrid("Y");
					fnc_chgUI();
					
					//Tab00.tabpage3.div_search.cp_periodConDate.setData([sDate, eDate]);
					//Tab00.tabpage4.div_search.cp_periodConDate.setData([sDate, eDate]);
					
					if(uGubun == "보유계약" || uGubun == "보유계약(선택)") {
						//Tab00.tabpage3.div_search.cp_periodConDate.setNullValue("F");
						//Tab00.tabpage4.div_search.cp_periodConDate.setNullValue("F");
					}
			}
	}
}


// 계약 Excel Upload 반영 Callback
function fn_afterConApplySuNap(ErrorCode, ErrorMsg) {
	uGubun = Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun = "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	dGubun = Tab00.tabpage1.div_search.rdo_acceptGubun.value;

	//var sDate = Tab00.tabpage1.div_search00.cp_monthCal.getData()+'01';
	//var eDate = "";// Tab00.tabpage1.div_search.cp_periodConDate.getData()[1];
	var insuGbn = Tab00.tabpage1.div_search.Radio00.value;
	var insuCode = Tab00.tabpage1.div_search.Combo00.value;

    this.setWaitCursor(false);
     
    
	if(ErrorCode > 0) {	   
		comSys.showMsg("업로드한 데이터를 수금에 적용을 실패하였습니다.", "W", ["저장"]);
		return;
		
	} else {
	 


					comSys.showMsg("업로드한 데이터를 수금자료에 적용하였습니다.", "I");
					fnc_init();
					
					// 업로드 후 해당 계약일자, 보험사 기준 값을 업로드결과조회와 업로드통계조회의 조건으로 자동 셋팅
					Tab00.tabpage3.div_search.Radio00.value = insuGbn;
					Tab00.tabpage4.div_search.Radio00.value = insuGbn;
					
					ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + insuGbn + "'");
					ds_insure3.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + insuGbn + "'");
					
					Tab00.tabpage3.div_search.cbo_insure.value = insuCode;
					//Tab00.tabpage4.div_search.cbo_insure.value = insuCode;
					
					// 업로드구분
					Tab00.tabpage3.div_search.cbo_conGubun.value = uGubun;
					Tab00.tabpage4.div_search.cbo_conGubun.value = uGubun;
					
					// 계약구분
					if(cGubun == "장기") {
						if(dGubun == "접수") {
							Tab00.tabpage3.div_search.rdo_conGubun2.value = "0";
							Tab00.tabpage4.div_search.rdo_conGubun2.value = "0";
						} else {
							Tab00.tabpage3.div_search.rdo_conGubun2.value = "1";
							Tab00.tabpage4.div_search.rdo_conGubun2.value = "1";
						}
					} else {
						Tab00.tabpage3.div_search.rdo_conGubun2.value = "2";
						Tab00.tabpage4.div_search.rdo_conGubun2.value = "2";
					}
					
					fnc_chgGrid("Y");
					fnc_chgUI();
					
					//Tab00.tabpage3.div_search.cp_periodConDate.setData([sDate, eDate]);
					//Tab00.tabpage4.div_search.cp_periodConDate.setData([sDate, eDate]);
					
					if(uGubun == "보유계약" || uGubun == "보유계약(선택)") {
						//Tab00.tabpage3.div_search.cp_periodConDate.setNullValue("F");
						//Tab00.tabpage4.div_search.cp_periodConDate.setNullValue("F");
					}
			//}
	}
}
/* Tabpage 1 CALLBACK FUNCTION 영역 끝 */

/* Tabpage 3 CALLBACK FUNCTION 영역 시작 */
// 조회 Callback
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	ds_uploadLog.rowposition = -1;
	
	var tIndex = Tab00.tabindex;
	uSchGubun = Tab00.tabpage4.div_search.cbo_conGubun.value; // 계약구분
	
	if (tIndex == 2){  // 신계약일때는 보유계약 매칭건 안보이게..
	    if (uSchGubun == "신계약"){   
	       Tab00.tabpage4.grd_conLongList.setFormatColProperty(7,"size",0);
	       Tab00.tabpage4.grd_conLongList.setFormatColProperty(8,"size",0); 
	    }
	    else {
	      Tab00.tabpage4.grd_conLongList.setFormatColProperty(7,"size",90);
	      Tab00.tabpage4.grd_conLongList.setFormatColProperty(8,"size",120); 
	     
	   }
	}
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = Tab00.tabpage3.div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

// 업로드결과조회 저장 Callback
function fn_afterUploadSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}
/* Tabpage 3 CALLBACK FUNCTION 영역 끝 */

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/* Tabpage 1 사용자 FUNCTION 영역 시작 */
// 이전월 및 다음월
function fn_setMonth(nMonthVal) {
	var nTabObj		= Tab00.tabindex;
	var nTabPgObj;
	
	switch(nTabObj) {
		case 0 :
			nTabPgObj = Tab00.tabpage1;
			break;
			
		case 1 :
			nTabPgObj = Tab00.tabpage3;
			break;
			
		case 2 :
			nTabPgObj = Tab00.tabpage4;
			break;
	}

	var nSDate		= nTabPgObj.div_search.cp_periodConDate.getData()[0];
	var nEDate		= nTabPgObj.div_search.cp_periodConDate.getData()[1];
	
	var nConvDate	= Base.date.addMonth(String(nSDate), nMonthVal);
	var nConvSDate	= Base.date.getFirstDate(nConvDate);									// 해당 월의 첫째날
	var nConvEDate	= String(nConvDate).substring(0, 6) + Base.date.getLastDayOfMonth(nConvDate);	// 해당 월의 마지막날
	
	nTabPgObj.div_search.cp_periodConDate.setData([nConvSDate, nConvEDate]);
	
	//if(nTabObj == 0) {
		//nTabPgObj.div_search00.cp_monthCal.setData(nConvSDate);
	//}//
}

function fn_setDay(nMonthVal) {
	var nTabObj		= Tab00.tabindex;
	var nTabPgObj;
	
	switch(nTabObj) {
		case 0 :
			nTabPgObj = Tab00.tabpage1;
			break;
			
		case 1 :
			nTabPgObj = Tab00.tabpage3;
			break;
			
		case 2 :
			nTabPgObj = Tab00.tabpage4;
			break;
	}

	var nSDate		= nTabPgObj.div_search.cp_dayCal01.getData() 
	
	var nConvDate	= Base.date.addDate(String(nSDate), nMonthVal);
	//var nConvSDate	= Base.date.getFirstDate(nConvDate);									// 해당 월의 첫째날
	//var nConvEDate	= String(nConvDate).substring(0, 6) + Base.date.getLastDayOfMonth(nConvDate);	// 해당 월의 마지막날
	
	nTabPgObj.div_search.cp_dayCal01.setData(nConvDate);
	
	//if(nTabObj == 0) {
	//	nTabPgObj.div_search00.cp_monthCal.setData(nConvSDate);
	//}
} 

// 전역 변수 및 Dataset 재설정, 패턴 조회 함수 모음
function fnc_setReload(gbn) {
	fnc_init();

	fn_setDsServCallFunc();
	
	fnc_chgUploadOpt(gbn);
	
	fnc_getPatternOpt();
	 
	if (gbn == "Insure"){
	  fn_getHis();
	}
}

function fn_getHis(){

  // 작업이력 가져오기....
    var wrkGbn = Tab00.tabpage1.div_search.cbo_conGubun.value; // 신계약 / 보유계약 
    var cGubun = Tab00.tabpage1.div_search.rdo_acceptGubun.value;
    var insureCD = Tab00.tabpage1.div_search.Combo00.value;
       
    fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_procOption_his", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""									// inDs
		, "ds_his=ds_output_his"	// outDs
		, "작업구분="	+ wrkGbn
		  + " 계약구분="	+ cGubun 
		  + " 보험사코드="	+ insureCD
		, "fn_after_ds_his"
		, true
	);


}

// 작업창 초기화
function fnc_init() {
	// 패턴 추출 상태 : false
	fv_outPutPattern = false;
	
	// 필터 적용 옵션 상태 : false;
	chkFilterApply = false;

	ds_RAW_data.clearData();
	ds_RAW_data.deleteAll();
	ds_RAW_data.filter("");
	
	ds_longNewCon.clearData();
	ds_longNewCon.deleteAll();
	ds_longNewCon.filter("");
	
	ds_longKeepCon.clearData();
	ds_longKeepCon.deleteAll();
	ds_longKeepCon.filter("");
	
	ds_longSelKeepCon.clearData();
	ds_longSelKeepCon.deleteAll();
	ds_longSelKeepCon.filter("");
	
	ds_basicNewCon.clearData();
	ds_basicNewCon.deleteAll();
	ds_basicNewCon.filter("");
	
	ds_conState.clearData();
	ds_conState.deleteAll();
	ds_conState.filter("");
	
	Tab00.tabpage1.sta_exGridListCnt.text = comSys.getGridRowCntText(ds_RAW_data);
	Tab00.tabpage1.sta_upGridListCnt.text = comSys.getGridRowCntText(fv_targetDs);
	
	Tab00.tabpage1.chk_AutoApp.value=false;
	// 헤더 배경 색 초기화
	var cellCnt = Tab00.tabpage1.exGrid01.getCellCount("Head");
	
	for(var j = 0; j < cellCnt; j++) {
		Tab00.tabpage1.exGrid01.setCellProperty("head", j, "background", "");
	}
	
	// 헤더 Text 초기화
	var cellCnt2 = fv_outputGrd.getCellCount("Head");
	var getTxt = "";
	
	for(var j = 0; j < cellCnt2; j++) {
		getTxt = fv_outputGrd.getCellProperty("Head", j, "text");
		
		if(!Base.isEmpty(getTxt)) {
			getTxt = getTxt.replace("▲", "");
			getTxt = getTxt.replace("▼", "");
			fv_outputGrd.setCellProperty("Head", j, "text", getTxt);
		}
	}
}


// 업로드구분 및 계약구분에 따라 대상 Dataset, Fsp명, Callback 함수 설정
function fn_setDsServCallFunc() {
	uGubun = Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun = "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD = Tab00.tabpage1.div_search.Combo00.value;
	insureNM = Tab00.tabpage1.div_search.Combo00.text;
	
	switch(uGubun) {
		case "신계약" :
			switch(cGubun) {
				case "장기" :
					fv_fspName = "ContractUpload_newLong_i";
					fv_fspName_del = "ContractUpload_newLong_d";
					fv_fspName_del2 = "ContractUpload_newLong_jisaD";
					fv_fspName_app = "ContractUpload_newLong_a";
					
					fv_targetDs = ds_longNewCon;
					fv_targetDsTxt = "ds_longNewCon";
					fv_outputGrd = Tab00.tabpage1.exGrid_longNewCon;
					break;
					
				case "일반" :
					fv_fspName = "ContractUpload_newBasic_i";
					fv_fspName_del = "ContractUpload_newBasic_d";
					fv_fspName_del2 = "ContractUpload_newBasic_jisaD";
					fv_fspName_app = "ContractUpload_newBasic_a";
				
					fv_targetDs = ds_basicNewCon;
					fv_targetDsTxt = "ds_basicNewCon";
					fv_outputGrd = Tab00.tabpage1.exGrid_basicNewCon;
					break;
			}
			
			break;
			
		case "보유계약" :
			fv_fspName = "ContractUpload_keepLong_i";
			fv_fspName_del = "ContractUpload_keepLong_d";
			fv_fspName_del2 = "ContractUpload_keepLong_jisaD";
			fv_fspName_app = "ContractUpload_keepLong_a";
		
			fv_targetDs = ds_longKeepCon;
			fv_targetDsTxt = "ds_longKeepCon";
			fv_outputGrd = Tab00.tabpage1.exGrid_longKeepCon;
			break;
			
		case "보유계약(선택)" :
			fv_fspName = "ContractUpload_keep_i";
			fv_fspName_del = "ContractUpload_keep_d";
			fv_fspName_del2 = "ContractUpload_keep_d";
			fv_fspName_app = "ContractUpload_keep_a";
		
			fv_targetDs = ds_longSelKeepCon;
			fv_targetDsTxt = "ds_longSelKeepCon";
			fv_outputGrd = Tab00.tabpage1.exGrid_longSelKeepCon;
			break;
			
		case "계약상태변경" :
			fv_fspName = "ContractUpload_conState_i";
			fv_fspName_del = "ContractUpload_conState_d";
			fv_fspName_del2 = "ContractUpload_conState_d";
			fv_fspName_app = "ContractUpload_conState_a";
		
			fv_targetDs = ds_conState;
			fv_targetDsTxt = "ds_conState";
			fv_outputGrd = Tab00.tabpage1.exGrid_conState;
			break;
	}
	
	// 추출옵션 컬럼명 Dataset 셋팅
	var nCellCnt = fv_outputGrd.getCellCount("Head");
	var sText = "";
	var nRow;
	
	ds_optColumn.deleteAll();
	ds_optColumn.clearData();
	
	//trace(fv_outputGrd);
	for(var i = 1; i < nCellCnt; i++) {
		sText = fv_outputGrd.getCellProperty("Head", i, "text");
		//sText = sText.replace("▲", "");
		//sText = sText.replace("▼", "");
		
		if(sText != "체크") {
			nRow = ds_optColumn.addRow();
			ds_optColumn.setColumn(nRow, "COL_CD", sText);
			ds_optColumn.setColumn(nRow, "COL_NM", sText);
		}
	}
}


// 추출 패턴 / 필터 옵션 / 추출 옵션 조회 / 보유계약(선택) 반영할 선택 항목 옵션 조회
function fnc_getPatternOpt() {
	fnc_searchPattern();
	fnc_searchFilterOpt();
	fnc_searchOpt();
	fnc_searchSelOpt();
}

// 추출 패턴 조회
function fnc_searchPattern() {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

    
	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_pattern_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_pattern=ds_patternList"	// outDs
		, "업로드구분="		+ uGubun
		  + " 계약구분="	+ cGubun
		  + " 상세구분="	+ dGubun
		  + " 보험사코드="	+ insureCD
		, ""
		, true
	);
}

// 필터 옵션 조회
function fnc_searchFilterOpt() {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;
	
	if(uGubun == "신계약") {
		cGubun += "(" + dGubun + ")";
	}

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_procOption_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""									// inDs
		, "ds_removeOption=ds_procOptionList"	// outDs
		, "업로드구분="	+ uGubun
		  + " 계약구분="	+ cGubun
		  + " 처리구분="	+ "제거"
		  + " 보험사코드="	+ insureCD
		, ""
		, true
	);
}

// 추출 옵션 조회
function fnc_searchOpt() {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_option_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_option=ds_optionList"		// outDs
		, "업로드구분="	+ uGubun
		  + " 계약구분="	+ cGubun
		  + " 보험사코드="	+ insureCD
		, ""
		, true
	);
}


// 보유계약(선택) 옵션을 위한 반영할 항목 선택 옵션 조회
function fnc_searchSelOpt() {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_conKeepAppOption_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input="						// inDs
		, "ds_longKeepCon_appOpt=ds_list"	// outDs
		, "업로드구분="		+ uGubun
		  + " 계약구분="		+ cGubun
		  + " 보험사코드="	+ insureCD
		, "fn_afterSearchOption"
		, true
	);
}


// 신계약, 보유계약에 따라 UI 변경
function fnc_chgUploadOpt(gbn) {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

	var rdoObj = Tab00.tabpage1.div_search.Radio00;
	var acceptGbn = Tab00.tabpage1.div_search.rdo_acceptGubun.value;
	
	Tab00.tabpage1.cp_monthCal.visible = true;
	Tab00.tabpage1.btn_zoom.text = "크게\n보기";
    Tab00.tabpage1.delChk.visible=true;
    
	// 보험사 선택 시 외에는 계약구분이 "일반" 일 때 보험사 구분을 "손보"로 강제 변경
	if(gbn != "Insure") {
		if(cGubun == "일반") {
			rdoObj.index = 1;
			ds_insure1.filter("STR_RELATION2 == '' || STR_RELATION2 == 'N'");
		} else {
			rdoObj.index = 0;
			ds_insure1.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoObj.value + "'");
		}
	}

	switch(uGubun) {
		case "신계약" :
			// 계약일자 UI 보이기 / 감추기 처리
			Tab00.tabpage1.div_search.sta_ynRetire01.visible = true;
			//Tab00.tabpage1.div_search.cp_periodConDate.visible = true;
			
			// +, - 버튼 보이기 / 감추기
			//Tab00.tabpage1.div_search.btn_minus.visible = true;
			//Tab00.tabpage1.div_search.btn_plus.visible = true;
			
			// 업로드구분, 계약구분 UI 위치 변경
			//Tab00.tabpage1.div_search.sta_conGubun.position2 = "absolute l:386 w:97 t:10 h:21";
			//Tab00.tabpage1.div_search.cbo_conGubun.position2 = "absolute l:482 w:122 t:10 h:21";
			//Tab00.tabpage1.div_search.sta_conGubun2.position2 = "absolute l:706 w:97 t:10 h:21";
			//Tab00.tabpage1.div_search.rdo_conGubun2.position2 = "absolute l:802 w:160 t:10 h:21";
// // // // // 			Tab00.tabpage1.div_search.sta_conGubun3.position2 = "absolute l:253 w:100 t:10 h:21";
// // // // // 			Tab00.tabpage1.div_search.cp_monthCal3.position2 = "absolute l:357 w:89 t:10 h:21";
// // // // // 			
// // // // // 			//계약마감년월 UI 보이기 / 비활성화 처리
// // // // // 			Tab00.tabpage1.div_search.sta_conGubun3.visible = false;
// // // // // 			Tab00.tabpage1.div_search.cp_monthCal3.visible = false;
			
			// 계약구분 UI 강제 셋팅 및 활성화 / 비활성화 처리
			//Tab00.tabpage1.div_search.rdo_conGubun2.enable = true;
			
			// 기자료삭제 관련 UI 보이기 / 감추기 처리
			//if(acceptGbn == "접수") { // "접수"로 올리는 경우는 거의 신규로 올리는 것이기에 "기자료삭제" 자동 체크
				Tab00.tabpage1.cp_monthCal.visible = true;
				Tab00.tabpage1.delChk.visible = true;
				Tab00.tabpage1.delChk.value = "Y";
				Tab00.tabpage1.delChk.enable = true;
				//Tab00.tabpage1.div_search00.Static00.visible = false;
			//} else { // "정산"으로 올리는 경우는 "접수"로 올리는 데이터에 Update 되는 개념이므로 "기자료삭제" 자동 체크 해제
			//	Tab00.tabpage1.cp_monthCal.visible = false;
			//	Tab00.tabpage1.delChk.visible = false;
			//	Tab00.tabpage1.delChk.value = "N";
			//	Tab00.tabpage1.delChk.enable = true;
				//Tab00.tabpage1.div_search00.Static00.visible = false;
			//}
			
			// 업로드구분 UI 활성화 / 비활성화 처리
			// 접수정산 UI 보이기 / 감추기 처리
			if(cGubun == "장기") {
				Tab00.tabpage1.div_search.cbo_conGubun.enable = true;
				Tab00.tabpage1.div_search.sta_acceptGubun.visible = true;
				Tab00.tabpage1.div_search.rdo_acceptGubun.visible = true;
			} else {
				Tab00.tabpage1.div_search.cbo_conGubun.enable = false;
				/*
				Tab00.tabpage1.div_search.sta_acceptGubun.visible = false;
				Tab00.tabpage1.div_search.rdo_acceptGubun.visible = false;
				*/
			}
			
			// 추출 리스트 쪽에 "제거 옵션" UI 위치 조정 및 감추기 / 보이기 처리
			Tab00.tabpage1.stc_cdProgram00.position2 = "absolute r:253 w:348 t:63.45% h:18";
			Tab00.tabpage1.stc_08.position2 = "absolute r:253 w:348 t:65.53% h:31";
			Tab00.tabpage1.btn_delConDate.visible = true;
			Tab00.tabpage1.btn_delMinus.visible = true;
			Tab00.tabpage1.btn_delChkOutList.position2 = "absolute r:261 w:70 t:66.26% h:19";
			
			// 추출 리스트 쪽에 "증권번호 중복 처리 옵션" 감추기 / 보이기 처리
			Tab00.tabpage1.stc_cdProgram01.visible = true;
			Tab00.tabpage1.stc_09.visible = true;
			Tab00.tabpage1.btn_chkConNum.visible = true;
			Tab00.tabpage1.btn_chkPlusDel.visible = true;
			Tab00.tabpage1.btn_chkConNumDel.visible = true;
			
			// 반영할 항목 선택 옵션 감추기 / 보이기 처리
			fn_chgUploadUI(false);
			
			// 추출 리스트 Grid 보이기 / 감추기 처리
			switch(cGubun) {
				case "장기" :
					Tab00.tabpage1.exGrid_longNewCon.visible = true;
					Tab00.tabpage1.exGrid_longKeepCon.visible = false;
					Tab00.tabpage1.exGrid_longSelKeepCon.visible = false;
					Tab00.tabpage1.exGrid_basicNewCon.visible = false;
					Tab00.tabpage1.exGrid_conState.visible = false;
					break;
					
				case "일반" :
					Tab00.tabpage1.exGrid_longNewCon.visible = false;
					Tab00.tabpage1.exGrid_longKeepCon.visible = false;
					Tab00.tabpage1.exGrid_longSelKeepCon.visible = false;
					Tab00.tabpage1.exGrid_basicNewCon.visible = true;
					Tab00.tabpage1.exGrid_conState.visible = false;
					break;
			}
			
			break;
		    
		case "보유계약" :
		//case "보유계약(선택)" :
			// 계약일자 UI 보이기 / 감추기 처리
		/*	Tab00.tabpage1.div_search.sta_ynRetire01.visible = false;
			Tab00.tabpage1.div_search.cp_periodConDate.visible = false;
			Tab00.tabpage1.div_search00.delChk.visible = false;
			
			// +, - 버튼 보이기 / 감추기
			Tab00.tabpage1.div_search.btn_minus.visible = false;
			Tab00.tabpage1.div_search.btn_plus.visible = false;
*/			
			// 업로드구분, 계약구분 UI 위치 변경
		//	Tab00.tabpage1.div_search.sta_conGubun.position2 = "absolute l:20 w:97 t:10 h:21";
		//	Tab00.tabpage1.div_search.cbo_conGubun.position2 = "absolute l:116 w:122 t:10 h:21";
			//Tab00.tabpage1.div_search.sta_conGubun2.position2 = "absolute l:354 w:97 t:10 h:21";
			//Tab00.tabpage1.div_search.rdo_conGubun2.position2 = "absolute l:450 w:160 t:10 h:21";
			 
// // // // // 			Tab00.tabpage1.div_search.sta_conGubun3.position2 = "absolute l:253 w:100 t:10 h:21";
// // // // // 			Tab00.tabpage1.div_search.cp_monthCal3.position2 = "absolute l:357 w:89 t:10 h:21";
// // // // // 			
// // // // // 			//계약마감년월 UI 보이기 / 활성화 처리
// // // // // 			Tab00.tabpage1.div_search.sta_conGubun3.visible = true;
// // // // // 			Tab00.tabpage1.div_search.cp_monthCal3.visible = true;
			
			// 계약구분 UI 강제 셋팅 및 활성화 / 비활성화 처리
			//Tab00.tabpage1.div_search.rdo_conGubun2.index = 0;
			//Tab00.tabpage1.div_search.rdo_conGubun2.enable = false;
			
			// 접수정산 UI 보이기 / 감추기 처리
			Tab00.tabpage1.div_search.sta_acceptGubun.visible = false;
			Tab00.tabpage1.div_search.rdo_acceptGubun.visible = false;
			
			// 기자료삭제 관련 UI 보이기 / 감추기 처리 / 값고정
			//Tab00.tabpage1.cp_monthCal.visible = true;
			Tab00.tabpage1.delChk.visible = true;
			Tab00.tabpage1.delChk.value = "N";
			//Tab00.tabpage1.delChk.enable = false;
			Tab00.tabpage1.Static00.visible = true;
			
			// 추출 리스트 쪽에 "제거 옵션" UI 위치 조정 및 감추기 / 보이기 처리
			Tab00.tabpage1.stc_cdProgram00.position2 = "absolute r:253 w:81 t:63.45% h:18";
			Tab00.tabpage1.stc_08.position2 = "absolute r:253 w:81 t:65.53% h:31";
			Tab00.tabpage1.btn_delConDate.visible = false;
			Tab00.tabpage1.btn_delMinus.visible = false;
			Tab00.tabpage1.btn_delChkOutList.position2 = "absolute r:259 w:70 t:66.26% h:19";
			
			// 추출 리스트 쪽에 "증권번호 중복 처리 옵션" 감추기 / 보이기 처리
			Tab00.tabpage1.stc_cdProgram01.visible = false;
			Tab00.tabpage1.stc_09.visible = false;
			Tab00.tabpage1.btn_chkConNum.visible = false;
			Tab00.tabpage1.btn_chkPlusDel.visible = false;
			Tab00.tabpage1.btn_chkConNumDel.visible = false;
			
			// 반영할 항목 선택 옵션 감추기 / 보이기 처리
			if(uGubun == "보유계약") {
				fn_chgUploadUI(false);
			} else {
				fn_chgUploadUI(true);
			}
			
			// 추출 리스트 Grid 보이기 / 감추기 처리
			Tab00.tabpage1.exGrid_longNewCon.visible = false;
			
			if(uGubun == "보유계약") {
				Tab00.tabpage1.exGrid_longKeepCon.visible = true;
				Tab00.tabpage1.exGrid_longSelKeepCon.visible = false;
			} else {
				Tab00.tabpage1.exGrid_longKeepCon.visible = false;
				Tab00.tabpage1.exGrid_longSelKeepCon.visible = true;
			}
			
			Tab00.tabpage1.exGrid_basicNewCon.visible = false;
			Tab00.tabpage1.exGrid_conState.visible = false;
			break;
	}
}


// Excel Upload 함수
function fnc_exUpload() {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;
	insureNM	= Tab00.tabpage1.div_search.Combo00.text;

	for(var i = 0; i < Tab00.tabpage1.exGrid01.getCellCount("head"); i++) {
		Tab00.tabpage1.exGrid01.setCellProperty("head", i, "background", "");
		Tab00.tabpage1.exGrid01.setCellProperty("body", i, "background", "");
		Tab00.tabpage1.exGrid01.setCellProperty("body", i, "background2", "");
	}
	
	fv_fName = "";

	var sPath = comSys.fileDialog("LOAD", "", "");
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
	Tab00.tabpage1.exGrid01.redraw(false);
	ds_RAW_data.enableevent = false;
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
    
    fv_chkExcelNewColumn = true;  // 엑셀항목추가로 패턴 변경여부 체크
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[Tab00.tabpage1.div_search00.exSheet.index, ds_RAW_data.name, 1, 1, 0, 1] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	//trace(bSucc);
	
	if(bSucc < 0) {
		fv_chkExcelNewColumn = true;
    } else {
		fnc_chkExcelNewColumn();
    }
	
	Tab00.tabpage1.sta_exGridListCnt.text = comSys.getGridRowCntText(ds_RAW_data);
	
	for(var i = 1; i < ds_RAW_data.rowcount; i++) {
		var nRow = fv_targetDs.addRow();
	
		if(uGubun == "신계약" && cGubun == "장기") {
			fv_targetDs.setColumn(nRow, "체크",		"0");
		}
		else {
  		 fv_targetDs.setColumn(nRow, "보험사코드",	insureCD);
		//fv_targetDs.setColumn(nRow, "보험사명",		insureNM);
		}
	}
    
	if(!fv_chkExcelNewColumn) {
		comSys.showMsg("엑셀자료의 변경으로 패턴이 변경되었습니다.[패턴 재설정 필요]", "I");
	}
	
	Tab00.tabpage1.exGrid01.redraw(true);	 
	ds_RAW_data.enableevent = true;
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

// 엑셀파일의 항목과 패턴저장된 항목과 일치하지 않을때...
// 엑셀항목명 자릿수로 위치 체크함, 색깔로 표현해주기...
function fnc_chkExcelNewColumn() {
	var sExcelNm = "";
	var sDbFieldNm = "";
	var iPos = "0";
	var iPosFnm = "";
	
	// 배열 처리를 위한 변수
	var iPosFnmArr, sDbFieldNmArr;
   
	for(var j = 0; j < ds_pattern.rowcount; j++) {
		iPos = ds_pattern.getColumn(j, "엑셀위치");
		
		// 엑셀 위치에 "|" 가 존재하면, 합쳐서 추출하는 방식으로 인식
		// "|" 기준 배열로 하나씩 패턴이 변경되었는지 체크함
		if(String(iPos).indexOf("|") > -1) {
			iPosFnmArr = String(iPos).split("|");
			sDbFieldNmArr = String(ds_pattern.getColumn(j, "엑셀항목명")).split("|");
			
			for(var iPosNum = 0; iPosNum < iPosFnmArr.length; iPosNum++) {
				iPosFnm = "Column" + iPosFnmArr[iPosNum];
       
				sDbFieldNm	= sDbFieldNmArr[iPosNum];				// 디비에 저장된 패턴..
				sExcelNm	= ds_RAW_data.getColumn(0, iPosFnm);	// 실제 엑셀 파일, 필드명...
			   
				if(sDbFieldNm != "undefined") {
					if(sExcelNm != sDbFieldNm) { 
						Tab00.tabpage1.exGrid01.setCellProperty("head", iPosFnmArr[iPosNum], "background", "yellow");
						fv_chkExcelNewColumn = false;
					}
				}
			}
		} else {
			iPosFnm = "Column" + iPos;
       
			sDbFieldNm	= ds_pattern.getColumn(j, "엑셀항목명");	// 디비에 저장된 패턴..
			sExcelNm	= ds_RAW_data.getColumn(0, iPosFnm);		// 실제 엑셀 파일, 필드명...
		   
			if(sDbFieldNm != "undefined") {
				if(sExcelNm != sDbFieldNm) { 
					Tab00.tabpage1.exGrid01.setCellProperty("head", iPos, "background", "yellow");
					fv_chkExcelNewColumn = false;
				}
			}
		}
	}
}

// 패턴추출
function fnc_patternOutput(sGbn) {
	var x;
	var y;
	var xArr;
	
	var strNam;
	var strNam2;
	var strText;
	
	var filterOptYN = false;

	if(ds_RAW_data.rowcount == 0) {
		comSys.showMsg("엑셀파일을 먼저 불러오세요.", "I");
		return false;
	}  

	if(ds_pattern.rowcount == 0) {
		comSys.showMsg("등록된 추출 패턴이 없습니다.", "I");
		return false;
	}
	
	// 필터 옵션 중에 사용 하도록 체크한 것이 있는지 확인
	for(var ft = 0; ft < ds_removeOption.rowcount; ft++) {
		if(ds_removeOption.getColumn(ft, "사용여부") == "1") {
			filterOptYN = true;
		}
	}
	
	// 필터 옵션을 사용하도록 체크한 것이 있으면서 필터 옵션 적용 버튼을 누른 적이 없으면, 메시지 띄우기
	if(filterOptYN == true) {
		if(chkFilterApply == false) {
			comSys.showMsg("필터 옵션을 적용하지 않았습니다.\n필터 옵션을 적용 하신 후 시도해주세요.", "I");
			Tab00.tabpage1.btn_proc.setFocus();
			return false;
		}
	}
	
	if(sGbn == "Y") {
		if(comSys.showMsg("일괄 패턴추출을 진행하시겠습니까?", "Q")) {
		} else {
			return false;
		}
	}

	for(var z = 0; z < ds_pattern.rowcount; z++) {
		strNam = ds_pattern.getColumn(z, "항목명");
		x = ds_pattern.getColumn(z, "엑셀위치");
		
		strNam2 = "";
		
		// 엑셀위치 항목 값에 "|" 글자가 들어갈 경우 배열로 인식하여 엑셀항목명을 받아온다.
		if(x.indexOf("|") > -1) {
			xArr = x.split("|");
			
			for(var txtNum = 0; txtNum < xArr.length; txtNum++) {
				if(txtNum > 0) {
					strNam2 = strNam2 + ", ";
				}
				
				strNam2 = strNam2 + ds_RAW_data.getColumn(0, parseInt(xArr[txtNum]));
			}
		} else {
			x = parseInt(x, 10);
		
			strNam2 = ds_RAW_data.getColumn(0, x);
		}
		
		y = parseInt(ds_pattern.getColumn(z, "위치"), 10);
		
		if(sGbn == "Y") {
			fnc_moveExcelRow(x, y);
		} else {
			if(comSys.showMsg(" " + strNam + " = " + strNam2 + " (엑셀 : " + String(x).replace("|", ", ") + "행)을 추출 하시겠습니까?", "Q")) {
				// 추출해서 아래로 내리기...
				fnc_moveExcelRow(x, y);
			} else {
				return false;
			}
		}
	}
}

// 위치선정 data 추출..
function fnc_moveExcelRow(x, y) {
	var strText = "";
	var outputTxt = "";
	var outputNum = 0;
	var xArr;
	
	var v_ret = "";
	var v_hapRet = "";
	var v_regExp = new RegExp("'");
	
	var columnName;
	var txtRepUse1, txtRepUse2, txtRepUse3, txtRep1, txtRep2, txtRep3;
	var calUse, calOprGbn, calNum;
	var digitUse, digitGbn, digitBAGbn, digitNum, digitTxt;
	var digitTxtLen = 0;
	
	// 대상 데이터에 문자 유형의 데이터 존재 카운트 변수
	var txtCnt = 0;
	var insuCode = Tab00.tabpage1.div_search.Combo00.value;
	
	// 추출 리스트에서 증권번호 위치 지정 변수
	var conNumPos = "2";
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
 
    
	for(var j = 1; j < ds_RAW_data.rowcount; j++) {
		/*
			엑셀위치 항목에 "|"가 들어가있을 경우
			엑셀 여러 항목에서 합쳐서 추출하려고 한다고 판단하고 합쳐서 추출한다.
			-> 숫자 단위로 합산되게 만들려면 합치려는 데이터 유형이 모두 숫자여야 한다.
			   데이터 중 하나라도 문자 타입이 있으면, 문자로 전부 인식하여 합쳐진다.
			   
			   trimAllChar() => 문자제거 => 숫자만 받을수 있게..
			   
		*/
		
		if(String(x).indexOf("|") > -1) {
			xArr = String(x).split("|");
			var xArrTxt1 = "";
			var xArrTxt2 = "";
			
			// "|" 기준 배열로 Loop하여, 문자 타입이 존재하는지 먼저 판별
			for(var txtNum = 0; txtNum < xArr.length; txtNum++) {
				xArrTxt1 = ds_RAW_data.getColumn(j, parseInt(xArr[txtNum]));
			
				// 데이터 타입이 숫자가 아닌게 존재할 경우 문자 존재 수에 + 처리
				if( String(xArrTxt1).substring( String(xArrTxt1).length - 1, String(xArrTxt1).length ) == "-" ) {
					txtCnt = txtCnt + 1;
				} else {
					if( !Base.isNumber( parseInt(xArrTxt1)) ) {
						txtCnt = txtCnt + 1;
					}
				}
			}
			
			// "|" 기준 배열로 한 번 더 Loop하여, 문자 타입이 존재 여부에 따라 합산 기준 방식 결정
			for(var txtNum = 0; txtNum < xArr.length; txtNum++) {
				xArrTxt2 = ds_RAW_data.getColumn(j, parseInt(xArr[txtNum]));
			
				if(txtCnt == 0) { // 합산 시키려는 Data에 문자가 하나도 없을 경우 숫자로 인식하여 더해줌
					outputNum = outputNum + parseInt(xArrTxt2);
				} else {
					if(!Base.isUndefined(xArrTxt2)) {
						outputTxt = outputTxt + comSys.transNullToEmpty( String(xArrTxt2) ).trim();
					} else {
						outputTxt = outputTxt + "";
					}
				}
			}
			
			if(comSys.transNullToEmpty(outputTxt) <> "") {
				strText = comSys.transNullToEmpty(outputTxt);
			} else {
				if(comSys.transNullToEmpty(outputNum) <> "") {
					if(Base.isNumber(parseInt(outputNum))) {
						strText = String(outputNum);
					}
				}
			}
		} else {
			strText = comSys.transNullToEmpty(ds_RAW_data.getColumn(j, x));
			strText = strText.trim();
		}
		
		if(strText == null || strText == "") {
		  
		             /*   v_ret = '';
						if ( y==12 || y == 13 ){  // 보험료 , 환산보험료 => '' 일때, 0 으로 넣어주게 처리.
							v_ret = '0';					     
						}	
						*/
                       // ds_output_list.setColumn(j-1,y,v_ret); 	 
		
		} else {
			strText	= comSys.transNullToEmpty(strText); // 공백제거...
			v_ret	= strText.replace(v_regExp, "");
			v_ret	= v_ret.replace("[", "");
			v_ret	= v_ret.replace("]", "");
			v_ret	= v_ret.replace(',', "");
			 
				   
				  /* if (y == 2 || y == 3){	  // 사용인코드...처리...숫자만...			 한화손보, AIA	    
								if(insuCode=='ISR107' || insuCode == 'ISR109'){ // 8번 사용인코드 => 문자제거하고 숫자만 남게처리,  
								  v_ret = trimAllChar(v_ret);
						}
					}*/					
			    	if (y == 4){ //  납입회차 => 문자제거하고 숫자만 남게처리
					    v_ret = trimAllChar(v_ret);
					    //v_ret = toNumber(v_ret);
					}		 
					if (y == 5 ){  //  최종납입월도...최종입금일자.. 
					   v_ret = trimAllChar(v_ret);
					   if(!IsDateMonth(v_ret)){ 
					      v_ret = "";
					   }
					}	
					if (y == 6 ){ //|| y == 18){  //  최종입금일자.., 소멸일자 
					   v_ret = trimAllChar(v_ret); 
					   if(!IsDate(v_ret)){ 
					      v_ret = "";
					   }
					}
					if ( y==13 ){ //|| y == 14  ){ // 보험료, 환산보험료.
					    v_ret = trimAllChar(v_ret);
					    //v_ret = toNumber(v_ret);
					}
					if (y == 16 || y == 18 || y == 20){	  // 납입기간, 이체일자, 생년월일   문자제거,숫자만 받게 처리..    
						v_ret = trimAllChar(v_ret);
					}
					  
					
					
			// 추출옵션에 따라 내리기 -> 지정한 옵션에서 왼쪽에서 오른쪽 순으로 적용되게끔 개발함
			/*
			 * 1) 적용 조건
			 * 1. 문자제거1,2,3 : 원본(엑셀)데이터의 선택한 값에서 지정한 문자만 제거(replace)해서 추출함
			 * 2. 수식 : 원본(엑셀)데이터의 선택한 값에서 설정한 대로 계산하여 추출함
			 * 3. 자릿수 : 원본(엑셀)데이터의 선택한 값에서 지정한 자릿수 또는 만큼 제거(substring)해서 추출함
			 *    자릿수 적용 조건
			 *	  -> 구분(사용, 제거), 앞/뒤(앞, 뒤), 숫자(문자 자릿수), 문자
			 *    -> 사용 : 앞 -> 값을 앞에서 자릿수 만큼만 추출함
			 *               뒤 -> 값을 뒤에서 자릿수 만큼 추출함
			 *               앞뒤 -> 값을 앞에서 몇자릿수 그리고 뒤에서 몇자리수 만큼만 사용함
			 *    -> 제거 : 앞 -> 값을 앞에서 자릿수 만큼만 빼고 추출함
			 *               뒤 -> 값을 뒤에서 자릿수 만큼만 빼고 추출함
			 *    -> 특정문자기준사용 : 문자 란에 입력한 문자의 기준으로 값을 분리시키고, 숫자에 지정한 순서의 값을 가져온다.
			 *       예) "25 / 14" 라는 값이 존재하고, 25만 가져오고자 할 때
			 *           -> 문자 : " / ", 숫자 : 1
			 *               앞뒤 -> 값을 앞에서 몇자릿수 그리고 뒤에서 몇자리수 만큼만 제거함
			 *    -> 문자 : 현재는 구분(제거) 옵션에만 사용 중이고, 앞/뒤(앞, 뒤) 옵션을 구분 기준으로 한다.
			 *               값을 앞(뒤) 에서 지정한 문자를 제거하여 추출함
			 */
			for(var opt = 0; opt < ds_option.rowcount; opt++) {
				columnName	= ds_option.getColumn(opt, "컬럼명");
				
				txtRepUse1	= ds_option.getColumn(opt, "문자제거사용여부1");
				txtRepUse2	= ds_option.getColumn(opt, "문자제거사용여부2");
				txtRepUse3	= ds_option.getColumn(opt, "문자제거사용여부3");
				txtRep1		= ds_option.getColumn(opt, "문자제거1");
				txtRep2		= ds_option.getColumn(opt, "문자제거2");
				txtRep3		= ds_option.getColumn(opt, "문자제거3");
				
				calUse		= ds_option.getColumn(opt, "수식사용여부");
				calOprGbn	= ds_option.getColumn(opt, "수식연산자구분");
				calNum		= ds_option.getColumn(opt, "수식계산값");
				
				digitUse	= ds_option.getColumn(opt, "자릿수사용여부");
				digitGbn	= ds_option.getColumn(opt, "자릿수구분");
				digitBAGbn	= ds_option.getColumn(opt, "자릿수앞뒤구분");
				digitNum	= ds_option.getColumn(opt, "자릿수");
				digitNum2	= ds_option.getColumn(opt, "자릿수2");
				digitTxt	= ds_option.getColumn(opt, "자릿수문자");
	 
				if(fv_targetDs.getColID(y) == columnName) {
					// 문자 제거 사용 옵션 -> 지정한 문자를 제거함
					if(txtRepUse1 == "1") {
						v_ret = v_ret.replace(txtRep1, "");
					}
					
					if(txtRepUse2 == "1") {
						v_ret = v_ret.replace(txtRep2, "");
					}
					
					if(txtRepUse3 == "1") {
						v_ret = v_ret.replace(txtRep3, "");
					}
					
					// 수식 사용 옵션 -> 계산되어 추출 (현재는 곱셈만 됨)
					if(calUse == "1") {
						if(calOprGbn == "X") {
							v_ret = parseFloat(v_ret) * parseInt(calNum);
						} else if(calOprGbn == "/") {
							v_ret = parseFloat(v_ret) / parseInt(calNum);
						} else if(calOprGbn == "올림") {
							v_ret = parseFloat(v_ret);
							
							if(v_ret > 0) {
								v_ret = Math.ceil(v_ret, parseInt(calNum));
							} else {
								v_ret = Math.floor(v_ret, parseInt(calNum));
							}
						} else if(calOprGbn == "반올림") {
							v_ret = parseFloat(v_ret);
							v_ret = Math.round(v_ret, parseInt(calNum));
						} else if(calOprGbn == "내림") {
							v_ret = parseFloat(v_ret);
							
							if(v_ret > 0) {
								v_ret = Math.floor(v_ret, parseInt(calNum));
							} else {
								v_ret = Math.ceil(v_ret, parseInt(calNum));
							}
						}
					} // end of if : 수식 사용 옵션
					
					// 자릿수 사용 옵션
					if(digitUse == "1") {
						v_ret = String(v_ret);
					
						if(digitGbn == "사용") { // 특정 문자의 자릿수만큼만 사용하고자 할 때..
							if(digitNum > 0) {
								if(digitBAGbn == "앞") {
									v_ret = v_ret.substring(0, digitNum);
								} else if(digitBAGbn == "뒤") {
									v_ret = v_ret.substring(v_ret.length - digitNum, v_ret.length);
								} else { // 앞/뒤
									if(digitNum2 > 0) {
										v_hapRet = v_ret.substring(0, digitNum);
										v_hapRet = v_hapRet + v_ret.substring(v_ret.length - digitNum2, v_ret.length);
									
										v_ret = v_hapRet;
									}
								}
							}
						} else if(digitGbn == "제거") { // 특정 문자의 자릿수만큼 제거하거나 특정 문자만 (앞/뒤)제거하고자 할 때
							if(digitNum > 0) { // 자릿수만큼 제거
								if(digitBAGbn == "앞") {
									v_ret = v_ret.substring(digitNum, v_ret.length);
								} else if(digitBAGbn == "뒤") {
									v_ret = v_ret.substring(0, v_ret.length - digitNum);
									 //trace(v_ret);
									 
								} else { // 앞/뒤
									if(digitNum2 > 0) {
										v_hapRet = v_ret.substring(digitNum, v_ret.length);
										v_hapRet = v_hapRet.substring(0, v_hapRet.length - digitNum2);
									
										v_ret = v_hapRet;
									}
								}
							}
							
							if(comSys.transNullToEmpty(digitTxt) != "") { // 특정 문자만 제거(자릿수구분이 "사용"인 옵션에는 사용하지 않음)
								digitTxtLen = digitTxt.length;
								
								if(digitTxtLen > 0) {
									if(digitBAGbn == "앞") {
										if(v_ret.substring(0, digitTxtLen) == digitTxt) {
											v_ret = v_ret.substring(digitTxtLen, v_ret.length);
										}
									} else if(digitBAGbn == "뒤") {
										if(v_ret.substring(v_ret.length - digitTxtLen, v_ret.length) == digitTxt) {
											v_ret = v_ret.substring(0, v_ret.length - digitTxtLen);
										}
									}
								}
							}
						} else if(digitGbn == "특정문자기준사용") { // 특정 문자 기준으로 배열로 가져옴
							if(comSys.transNullToEmpty(digitTxt) != "") { // 특정 문자 기준으로 분리
								var vArr = v_ret.split(digitTxt);
								
								if(vArr.length > 0 && digitNum > 0) {
									v_ret = vArr[digitNum - 1];
								}
							}
						} 
					} // end of if : 자릿수사용옵션
				} // end of if : 
			} // end of for
			 
			fv_targetDs.setColumn(j - 1, y, v_ret);
			
			outputTxt = "";
			outputNum = 0;
			strText = "";
			
			txtCnt = 0;
		}
	} // end of for
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	// 패턴 추출 상태 : true
	fv_outPutPattern = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
	
	Tab00.tabpage1.btn_delConDate.enable = true;
	Tab00.tabpage1.btn_delMinus.enable = true;
	Tab00.tabpage1.btn_delChkOutList.enable = true;
	
	Tab00.tabpage1.btn_chkConNum.enable = true;
	Tab00.tabpage1.btn_chkPlusDel.enable = true;
	Tab00.tabpage1.btn_chkConNumDel.enable = true;
}


// 문자열 str에서 숫자만 남기고 모든 문자를 제거.
function trimAllChar(str)
{
  var i=0;
  var dst="";
  var dst_Minus = "";
  
  if(str.substr(0,1) == "-") dst_Minus="-";
   
  for (i=0;i<str.length;i++)
  {
    if ( str.charAt(i)>='0' && str.charAt(i)<='9')
      dst+=str.charAt(i);
  }

  return dst_Minus+dst;
} 

/* 6자리 년월 형식 맞는지 체크.. */
function IsDateMonth(sDate)
{	
	if( IsNull(sDate) )	return false;  
	
   // if( sDate.length != 6 )
   //     return false;
    
    if( sDate.length < 6 )
        return false;
       
    if( IsNum(sDate) != true )
        return false;
    
	var nMonth  = parseInt(sDate.substring(4,6), 10);	
    
    if( nMonth < 1 || nMonth > 12 ) 
        return false;
    
    var nDate  = parseInt(sDate.substring(0,4), 10);
    //trace(nDate);
    if( nDate < 1990 || nDate > 2200 )
        return false;
    
    return true;
}

/*******************************************************************************
 ★ 설명
    날짜 형식이 맞는지 확인
 ★ parameter 
    sDate : yyyyMMdd형태의 날짜 ( 예 : "20121122" )
 ★ return 
    - 날짜형식이 맞는 경우 = true
    - 날짜형식이 맞지 않는 경우 = false
    - sDate가 입력되지 않은 경우 = false
******************************************************************************/  
function IsDate(sDate)
{	
	if( IsNull(sDate) )		return false;
	
    if( sDate.length < 8 )
        return false;
    
    if( IsNum(sDate) != true )
        return false;
    
	var nMonth  = parseInt(sDate.substring(4,6), 10);
	var nDate  = parseInt(sDate.substring(6,8), 10);
    
    if( nMonth < 1 || nMonth > 12 ) 
        return false;
        
    var nDate  = parseInt(sDate.substring(0,4), 10);
    if( nDate < 1990 || nDate > 2200 )
        return false;
    
    return true;
}

/*******************************************************************************
 ★ 설명
    문자열이 숫자형식에 맞는지 여부 체크
 ★ Parameter 
    1. sNum   : 체크할 문자열숫자 ( 예 : "-1234.56" ) (단, ","가 들어있으면 안 됨)
 ★ return 
    - 숫자형식에 맞는경우 = true
    - 숫자형식에 맞지않는 경우 = false
 ******************************************************************************/
function IsNum(sNum)
{
	var c;
	var point_cnt=0;
	var ret=true;
	
	if( IsNull(sNum) )		return false;
	
	for( i = 0 ; i < sNum.length ; i++ )
	{
		c = sNum.charAt(i);
		if( i == 0 && ( c == "+" || c == "-" ) );
		else if( c >= "0" && c <= "9" );
		else if( c == "." )
		{
			point_cnt++;
			if( point_cnt > 1 )
			{
				ret = false;
				break;
			}
		}
		else
		{
			ret = false;
			break;
		}
	}
	
	return ret;
}

// 패턴셋팅...============================================================================
function fnc_setPattern(x, y, xNam) {  // y:수납위치..
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

    var colName = fv_outputGrd.getCellProperty("head", y, "text");
    
    // 신계약이 아닌 경우는 상세구분을 "" 처리
    if(uGubun != "신계약") {
		dGubun = "";
    }
    
	// 먼저 등록된 패턴이 있는지 체크..
	var colNameYN = "N";
	var objName = "";
	
	colName = colName.replace("▲", "");
	colName = colName.replace("▼", "");
	
	if(comSys.transNullToEmpty(xNam) != "") {
		xNam = xNam.replace("▲", "");
		xNam = xNam.replace("▼", "");
	}
	
	for(var i = 0; i < ds_pattern.rowcount; i++) {
		objName = ds_pattern.getColumn(i, "항목명");
		objName = objName.replace("▲", "");
		objName = objName.replace("▼", "");
	
		if(colName == objName) {
			ds_pattern.setColumn(i, "엑셀위치",	x);
			ds_pattern.setColumn(i, "위치",			y);
			ds_pattern.setColumn(i, "엑셀항목명",	xNam);
			colNameYN = "Y";
		}
	}
	
	if(colNameYN == "N") {
		var nRow = ds_pattern.addRow(); 
		ds_pattern.setColumn(nRow, "보험사코드",	insureCD);	// 보험사코드
		ds_pattern.setColumn(nRow, "업로드구분",	uGubun);	// 업로드구분
		ds_pattern.setColumn(nRow, "계약구분",		cGubun);	// 계약구분
		ds_pattern.setColumn(nRow, "상세구분",		dGubun);	// 상세구분
		ds_pattern.setColumn(nRow, "항목명",		colName);	// 추출항목명
		ds_pattern.setColumn(nRow, "엑셀위치",		x);			// 엑셀좌표
		ds_pattern.setColumn(nRow, "위치",			y);			// 추출좌표
		ds_pattern.setColumn(nRow, "엑셀항목명",	xNam);		// 엑셀추출항목명
	}
}


// DB에서 기존 데이터 삭제
function fnc_delDB(btnName) {
    var wrkDate = Tab00.tabpage1.div_search.cp_dayCal01.getData();
	var delDate	= Tab00.tabpage1.cp_monthCal.getData();
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;

	fv_arg = "작업일자="		+ wrkDate;
	fv_arg += " 업적년월="      + delDate;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " 접수상태="		+ dGubun;
	fv_arg += " 등록사원코드="	+ gv_userId;
	
	fsp_clear();
	
	if(btnName == "btn_10") {
		fsp_addSingle("10.metlife/contract:" + fv_fspName_del, "", 0, "N");
	} else {
		fsp_addSingle("10.metlife/contract:" + fv_fspName_del2, "", 0, "N");
	}
	
	// 서버 호출
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""		// outDs
		, fv_arg	// args 
		, fv_callBackfnc_del
		, false
	);
}

// DB에 데이터 저장
// (설정 값 만큼)건 단위로 나눠서 업로드
function fnc_saveDB() {
	var iRowCnt = fv_outputGrd.rowcount; 
	var iDbGridCnt = parseInt(iRowCnt / fv_iProcCnt);    
	var sLastGbn = "";
	var iRowRealCnt = 0;
	
	fv_iRowDatsetCnt = 0;
    fv_iDatsetCnt = iDbGridCnt;
    fv_iDatsetCnt_org = iDbGridCnt;
    
    // 업로드 진행 상태 창 보이기
	Tab00.tabpage1.Grid00.visible = true;
	
	ds_tmp.enableevent = false;
	ds_tmp.clearData();
	ds_tmp.deleteAll();
	ds_tmp.copyData(fv_targetDs, true);
	ds_tmp.enableevent = true;
    
	for(var k = 0; k <= iDbGridCnt; k++) {
		var cColumnID, cColumnType;
	
		fv_iRowDatsetCnt = 0;
		sLastGbn = "";
		strDsName = "dsRAW_" + k;
		objDataset = new Dataset();
		objDataset.name = strDsName;
		this.addChild(strDsName, objDataset);
		
		for(var tmp = 0; ds_tmp < ds_tmp.colcount; tmp++) {
			cColumnID = ds_tmp.getColID(tmp);
			cColumnType = ds_tmp.getColumnInfo(cColumnID).type;
		
			objDataset.addColumn(cColumnID, cColumnType, "256");
		}
		 
		var row		= objDataset.addRow();
		iRowCnt		= fv_iProcCnt * (k);
		iRowCnt2	= fv_iProcCnt * (k + 1);
		
		if(iDbGridCnt == 0) {
			ds_tmp.filter("currow < " + iRowCnt2);
			objDataset.copyData(ds_tmp, true);
			sLastGbn = "Y";
		} else {
			ds_tmp.filter("currow >= " + iRowCnt + " && currow < " + iRowCnt2);
			objDataset.copyData(ds_tmp, true);
			if(k == iDbGridCnt) sLastGbn = "Y";
		} 
	}
	
	// 기존 항목에 추가로 업로드시 체크
	fnc_dbproc("N", "dsRAW_0", dsRAW_0);	// 첫번째 디비등록은 여기서 부터시작...
	
	Tab00.tabpage1.Grid00.visible = true;
}

// 처리Row건수, 당월삭제여부(첫번째건),마지막건여부,데이터셋명
function fnc_dbproc(sLastGbn, strDsName, objDataSet) {
	// 타임아웃 설정 30분
	application.httptimeout = 1800;

    var wrkDate         = Tab00.tabpage1.div_search.cp_dayCal01.getData();   // 작업일자
	var delDate			= Tab00.tabpage1.cp_monthCal.getData(); // 업적년월
	insureCD			= Tab00.tabpage1.div_search.Combo00.value;
	dGubun				= Tab00.tabpage1.div_search.rdo_acceptGubun.value;
  
	var totCnt			= objDataSet.rowcount;
	fv_iRowDisplayCnt	= totCnt;
	
	fv_arg = "보험사코드="		+ insureCD;
	fv_arg += " 접수상태="		+ dGubun;
	fv_arg += " 등록사원코드="	+ gv_userId;
	fv_arg += " 작업일자="		+ wrkDate;
	fv_arg += " 업적년월="		+ delDate;
		
	
	fsp_clear();
	fsp_addMulti("10.metlife/contract:" + fv_fspName, "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=" + strDsName
		, ""						// outDs
		, fv_arg					// args 
		, fv_callBackfnc
		, false
	);
}

// 실제 데이터에 반영
function fnc_applyDB() {

    var wrkDate = Tab00.tabpage1.div_search.cp_dayCal01.getData();   // 작업일자
	var delDate = Tab00.tabpage1.cp_monthCal.getData(); // 업적년월
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;

	fv_arg = "작업일자="		+ wrkDate;
	fv_arg += " 업적년월="		+ delDate;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " 접수상태="		+ dGubun;
	fv_arg += " 반영구분="		+ Tab00.tabpage1.Div00.cbo_appOpt.value;
	fv_arg += " 수금반영="		+ Tab00.tabpage1.chk_AutoApp.value;  // Y/N
	fv_arg += " 등록사원코드="	+ gv_userId;

    //alert(fv_arg);
    //return;
    
    //ProgressBar.pos = e.status;
	//updateWindow();
   this.setWaitCursor(true);
   // this.setWaitCursor(false);

	fsp_clear();
	fsp_addSingle("10.metlife/contract:" + fv_fspName_app, "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=" + fv_targetDsTxt
		, ""							// outDs
		, fv_arg						// args 
		, fv_callBackfnc_app
		, false
	);
}

// 수금반영까지....자동으로 처리할때...수금 반영
function fnc_applyDB_suNap() {

    var wrkDate = Tab00.tabpage1.div_search.cp_dayCal01.getData();   // 작업일자
	var delDate = Tab00.tabpage1.cp_monthCal.getData(); // 업적년월
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;

	fv_arg = "작업일자="		+ wrkDate;
	fv_arg += " 업적년월="		+ delDate;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " 접수상태="		+ dGubun;
	fv_arg += " 반영구분="		+ Tab00.tabpage1.Div00.cbo_appOpt.value;
	fv_arg += " 수금반영="		+ Tab00.tabpage1.chk_AutoApp.value;  // Y/N
	fv_arg += " 등록사원코드="	+ gv_userId;

    //alert(fv_arg);
    //return;
    
    //ProgressBar.pos = e.status;
	//updateWindow();
   this.setWaitCursor(true);
   // this.setWaitCursor(false);

	fsp_clear();
	fsp_addSingle("10.metlife/contract:ContractUpload_keepLong_a_SuNap", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=" + fv_targetDsTxt
		, ""							// outDs
		, fv_arg						// args 
		, "fn_afterConApplySuNap"
		, false
	);
}

// 패턴 저장
function fnc_savePattern() {
	var confirmMSG = "현재 추출된 방식으로 패턴을 저장하시겠습니까?";
	
	if(ds_pattern.rowcount == 0) {
		comSys.showMsg("저장할 패턴이 없습니다.", "I");
		return;
	}
	
	if(comSys.isDsUpdateChk(ds_pattern)) {
		if(comSys.showMsg(confirmMSG, "Q")) {
			fsp_clear();
			fsp_addSave(
				  "10.metlife/contract:ContractUpload_pattern_i"	// insert
				, "10.metlife/contract:ContractUpload_pattern_i"	// update
				, "10.metlife/contract:ContractUpload_pattern_d"	// delete
				, ""												// flag column 명
				, ""												// key sql id
				, 0													// key 증가 값
				, "" 
				, 0 
				, "N"												// 실행타입
			);
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_pattern:U"							// inDs
				, ""												// outDs
				, "등록사원코드=" + gv_userId						// args
				, "fn_afterPatternSave"
				, false
			);
		}
	}
}

// 업로드 제거옵션 저장
function fnc_saveRemoveOpt() {
	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var confirmMSG = "업로드 필터 옵션을 변경(저장) 하시겠습니까?";

	if(comSys.showMsg(confirmMSG, "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/contract:ContractUpload_procOption_u"	// insert
			, "10.metlife/contract:ContractUpload_procOption_u"	// update
			, "10.metlife/contract:ContractUpload_procOption_d"	// delete
			, ""												// flag column 명
			, ""												// key sql id
			, 0													// key 증가 값
			, "" 
			, 0 
			, "N"												// 실행타입
		);
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_removeOption:U"						// inDs
			, ""												// outDs
			, "등록사원코드=" + gv_userId						// args
			, "fn_afterRemoveOptSave"
			, false
		);
	}
}

// 업로드 옵션 저장
function fnc_saveOpt() {
	insureCD = Tab00.tabpage1.div_search.Combo00.value;

	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var confirmMSG = "업로드 추출 옵션을 변경(저장) 하시겠습니까?";

	if(comSys.showMsg(confirmMSG, "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/contract:ContractUpload_option_u"	// insert
			, "10.metlife/contract:ContractUpload_option_u"	// update
			, "10.metlife/contract:ContractUpload_option_d"	// delete
			, ""											// flag column 명
			, ""											// key sql id
			, 0												// key 증가 값
			, "" 
			, 0 
			, "N"											// 실행타입
		);
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_option:U"		// inDs
			, ""							// outDs
			, "등록사원코드=" + gv_userId	// args
			, "fn_afterOptSave"
			, false
		);
	}
}


// 기자료삭제 기준 날짜 상단 계약일자(시작일자) 기준값으로 강제 변경
function chgDelMonth() {
	var delPosDate = Tab00.tabpage1.div_search.cp_periodConDate.getData()[0];
	delPosDate = String(delPosDate).substring(0, 6);
	
	Tab00.tabpage1.cp_monthCal.setData(delPosDate);
}


// 추출 리스트 클릭 초기화
function fnc_outputClickReset() {
	fv_outHeadName = "";
	fv_outBodyName = "";

	for(var i = 0; i < fv_outputGrd.getCellCount("head"); i++) {
		fv_outputGrd.setCellProperty("body", i, "background", "");
		fv_outputGrd.setCellProperty("body", i, "background2", "");
	}
	
	Tab00.tabpage1.btn_delCol.enable = false;
}


// 반영할 항목 선택 옵션 보이기 / 감추기
function fn_chgUploadUI(gbn) {
	Tab00.tabpage1.Div00.stc_cdProgram04.visible = gbn;
	Tab00.tabpage1.Div00.stc_00.visible = gbn;
	Tab00.tabpage1.Div00.cbo_appOpt.visible = gbn;
	
	Tab00.tabpage1.Div00.stc_cdProgram00.visible = gbn;
	Tab00.tabpage1.Div00.stc_07.visible = gbn;
	Tab00.tabpage1.Div00.chk_optAll.visible = gbn;
	
	//Tab00.tabpage1.btn_openSelOpt.visible = gbn;
}

// 반영할 항목 선택 옵션 활성화 / 비활성화
function fn_setChgUploadChkEnableUI(gbn) {
	Tab00.tabpage1.Div00.chk_optAll.enable		= gbn;

	Tab00.tabpage1.Div00.chk_conState.enable	= gbn;
	Tab00.tabpage1.Div00.chk_endDate.enable		= gbn;
	Tab00.tabpage1.Div00.chk_Term.enable		= gbn;
	Tab00.tabpage1.Div00.chk_nmRtnFee.enable	= gbn;
	Tab00.tabpage1.Div00.chk_tmRtnFee.enable	= gbn;
	Tab00.tabpage1.Div00.chk_risenFee.enable	= gbn;
	
	Tab00.tabpage1.Div00.chk_conDate.enable		= gbn;
	Tab00.tabpage1.Div00.chk_recruitFP.enable	= gbn;
	Tab00.tabpage1.Div00.chk_collectFP.enable	= gbn;
	Tab00.tabpage1.Div00.chk_contractor.enable	= gbn;
	Tab00.tabpage1.Div00.chk_insured.enable		= gbn;
	Tab00.tabpage1.Div00.chk_prdName.enable		= gbn;
	Tab00.tabpage1.Div00.chk_payKind.enable		= gbn;
	Tab00.tabpage1.Div00.chk_insureFee.enable	= gbn;
	
}

// 반영할 항목 선택 옵션 전체 체크 / 해제
function fn_setChgUploadChkUI(val) {
	Tab00.tabpage1.Div00.chk_conState.value		= val;
	Tab00.tabpage1.Div00.chk_endDate.value		= val;
	Tab00.tabpage1.Div00.chk_Term.value			= val;
	Tab00.tabpage1.Div00.chk_nmRtnFee.value		= val;
	Tab00.tabpage1.Div00.chk_tmRtnFee.value		= val;
	Tab00.tabpage1.Div00.chk_risenFee.value		= val;
	
	Tab00.tabpage1.Div00.chk_conDate.value		= val;
	Tab00.tabpage1.Div00.chk_recruitFP.value	= val;
	Tab00.tabpage1.Div00.chk_collectFP.value	= val;
	Tab00.tabpage1.Div00.chk_contractor.value	= val;
	Tab00.tabpage1.Div00.chk_insured.value		= val;
	Tab00.tabpage1.Div00.chk_prdName.value		= val;
	Tab00.tabpage1.Div00.chk_payKind.value		= val;
	Tab00.tabpage1.Div00.chk_insureFee.value	= val;
}

// 반영할 항목 선택 옵션(계약상태 관련) 전체 체크 / 해제
function fn_setChgUploadConStateChkUI(val) {
	Tab00.tabpage1.Div00.chk_conState.value	= val;
	Tab00.tabpage1.Div00.chk_endDate.value	= val;
	Tab00.tabpage1.Div00.chk_Term.value		= val;
	Tab00.tabpage1.Div00.chk_nmRtnFee.value	= val;
	Tab00.tabpage1.Div00.chk_tmRtnFee.value	= val;
	Tab00.tabpage1.Div00.chk_risenFee.value	= val;
}
/* Tabpage 1 사용자 FUNCTION 영역 끝 */

/* Tabpage 3 사용자 FUNCTION 영역 시작 */
// 콤보에서 선택된 조직 맨 마지막값 가져오기.
function fn_ogranLastVal() {
	var aData = Tab00.tabpage3.div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
	
	return sDeptCd;
}


// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
	ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(ds_input.rowposition, inputCD, "");
	ds_input.setColumn(ds_input.rowposition, inputNM, "");
}


// 업로드 구분 및 계약구분 변경에 따라 Tabpage3 의 그리드 및 검색 조건 UI 변경
function fnc_chgGrid(dateChgYN) {
	if(Base.isEmpty(fv_schDs)) fv_schDs = ds_conNewLongList;
	if(Base.isEmpty(fv_schGrd)) fv_schGrd = Tab00.tabpage3.grd_conBasicList;
	
	// 이전 Dataset 초기화
	fv_schDs.clearData();
	fv_schDs.deleteAll();
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);

	uSchGubun = Tab00.tabpage3.div_search.cbo_conGubun.value;
	cSchGubun = Tab00.tabpage3.div_search.rdo_conGubun2.value;
	
	var rdoObj = Tab00.tabpage3.div_search.Radio00;
	
	switch(uSchGubun) {
		case "신계약" :
			// 조회일자 UI 셋팅
			//if(dateChgYN == "Y") {
			//	Tab00.tabpage3.div_search.cp_periodConDate.setData([bFirstDate, bLastDate]);
			//}
			
			// 작업일자 UI 보이기 / 감추기
			//Tab00.tabpage3.div_search.sta_workDate.visible = false;
			//Tab00.tabpage3.div_search.cp_workDate1.visible = false;
		
			// 계약구분 UI 셋팅
			Tab00.tabpage3.div_search.rdo_conGubun2.enable = true;
			Tab00.tabpage3.div_search.sta_conGubun2.visible = true;
			Tab00.tabpage3.div_search.rdo_conGubun2.visible = true;
			
			// 모집인, 수금인, 관리인 검색UI 보이기 / 감추기
			Tab00.tabpage3.div_search.sta_recruitFP.visible = true;
			Tab00.tabpage3.div_search.edt_recruitFP_cd.visible = true;
			Tab00.tabpage3.div_search.edt_recruitFP_nm.visible = true;
			Tab00.tabpage3.div_search.btn_schRecruitFP.visible = true;
			Tab00.tabpage3.div_search.btn_initRecruitFP.visible = true;
			
			Tab00.tabpage3.div_search.sta_collectFP.visible = false;
			Tab00.tabpage3.div_search.edt_collectFP_cd.visible = false;
			Tab00.tabpage3.div_search.edt_collectFP_nm.visible = false;
			Tab00.tabpage3.div_search.btn_schCollectFP.visible = false;
			Tab00.tabpage3.div_search.btn_initCollectFP.visible = false;
			
			/*Tab00.tabpage3.div_search.sta_manageFP.visible = false;
			Tab00.tabpage3.div_search.edt_manageFP_cd.visible = false;
			Tab00.tabpage3.div_search.edt_manageFP_nm.visible = false;
			Tab00.tabpage3.div_search.btn_schManageFP.visible = false;
			Tab00.tabpage3.div_search.btn_initManageFP.visible = false;
			*/
			switch(cSchGubun) {
				// 장기(접수), 장기(정산)
				case "0" :
				case "1" :
					//Tab00.tabpage3.div_search.sta_conDate.text = "계약일자";
					
					// 업로드구분 활성화 / 비활성화
					Tab00.tabpage3.div_search.cbo_conGubun.enable = true;
				
					// Grid 보이기 / 감추기
					Tab00.tabpage3.grd_conNewLongList.visible = true;
					Tab00.tabpage3.grd_conKeepLongList.visible = false;
					Tab00.tabpage3.grd_conBasicList.visible = false;
					Tab00.tabpage3.grd_conStateList.visible = false;
					
					rdoObj.index = 0;
					
					if(rdoObj.value <> "") {
						ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoObj.value + "'");
					} else {
						ds_insure2.filter("STR_RELATION2 != ''");
					}
					
					break;
					
				// 일반
				case "2" :
					Tab00.tabpage3.div_search.sta_conDate.text = "영수일자";
					
					// 업로드구분 활성화 / 비활성화
					Tab00.tabpage3.div_search.cbo_conGubun.enable = false;
				
					// Grid 보이기 / 감추기
					Tab00.tabpage3.grd_conNewLongList.visible = false;
					Tab00.tabpage3.grd_conKeepLongList.visible = false;
					Tab00.tabpage3.grd_conBasicList.visible = true;
					Tab00.tabpage3.grd_conStateList.visible = false;
					
					rdoObj.index = 2;
					ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == 'N'");
					break;
			}
			
			break
		
		case "보유계약" :
		//case "보유계약(선택)" :
			// 조회일자 UI 셋팅
			//Tab00.tabpage3.div_search.sta_conDate.text = "계약일자";
			//Tab00.tabpage3.div_search.cp_periodConDate.cal_from.value = "";
			//Tab00.tabpage3.div_search.cp_periodConDate.cal_to.value = "";
			
			// 작업일자 UI 보이기 / 감추기
			//Tab00.tabpage3.div_search.sta_workDate.visible = true;
			//Tab00.tabpage3.div_search.cp_workDate1.visible = true;
		
			// 계약구분 UI 셋팅
			Tab00.tabpage3.div_search.sta_conGubun2.visible = false;
			Tab00.tabpage3.div_search.rdo_conGubun2.visible = false;
			
			// 모집인, 수금인, 관리인 검색UI 보이기 / 감추기
			Tab00.tabpage3.div_search.sta_recruitFP.visible = true;
			Tab00.tabpage3.div_search.edt_recruitFP_cd.visible = true;
			Tab00.tabpage3.div_search.edt_recruitFP_nm.visible = true;
			Tab00.tabpage3.div_search.btn_schRecruitFP.visible = true;
			Tab00.tabpage3.div_search.btn_initRecruitFP.visible = true;
			
			Tab00.tabpage3.div_search.sta_collectFP.visible = true;
			Tab00.tabpage3.div_search.edt_collectFP_cd.visible = true;
			Tab00.tabpage3.div_search.edt_collectFP_nm.visible = true;
			Tab00.tabpage3.div_search.btn_schCollectFP.visible = true;
			Tab00.tabpage3.div_search.btn_initCollectFP.visible = true;
			
			//Tab00.tabpage3.div_search.sta_manageFP.visible = false;
			//Tab00.tabpage3.div_search.edt_manageFP_cd.visible = false;
			//Tab00.tabpage3.div_search.edt_manageFP_nm.visible = false;
			//Tab00.tabpage3.div_search.btn_schManageFP.visible = false;
			//Tab00.tabpage3.div_search.btn_initManageFP.visible = false;
		
			// Grid 보이기 / 감추기
			Tab00.tabpage3.grd_conNewLongList.visible = false;
			Tab00.tabpage3.grd_conKeepLongList.visible = true;
			Tab00.tabpage3.grd_conBasicList.visible = false;
			Tab00.tabpage3.grd_conStateList.visible = false;
			
			ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoObj.value + "'");
			break;
			
		case "계약상태변경" :
			// 조회일자 UI 셋팅
			Tab00.tabpage3.div_search.sta_conDate.text = "계약일자";
			Tab00.tabpage3.div_search.cp_periodConDate.setNullValue("F");
			
			// 작업일자 UI 보이기 / 감추기
			Tab00.tabpage3.div_search.sta_workDate.visible = true;
			Tab00.tabpage3.div_search.cp_workDate1.visible = true;
		
			// 계약구분 UI 셋팅
			Tab00.tabpage3.div_search.sta_conGubun2.visible = false;
			Tab00.tabpage3.div_search.rdo_conGubun2.visible = false;
			
			// 모집인, 수금인, 관리인 검색UI 보이기 / 감추기
			Tab00.tabpage3.div_search.sta_recruitFP.visible = true;
			Tab00.tabpage3.div_search.edt_recruitFP_cd.visible = true;
			Tab00.tabpage3.div_search.edt_recruitFP_nm.visible = true;
			Tab00.tabpage3.div_search.btn_schRecruitFP.visible = true;
			Tab00.tabpage3.div_search.btn_initRecruitFP.visible = true;
		
			Tab00.tabpage3.div_search.sta_collectFP.visible = true;
			Tab00.tabpage3.div_search.edt_collectFP_cd.visible = true;
			Tab00.tabpage3.div_search.edt_collectFP_nm.visible = true;
			Tab00.tabpage3.div_search.btn_schCollectFP.visible = true;
			Tab00.tabpage3.div_search.btn_initCollectFP.visible = true;
			
			Tab00.tabpage3.div_search.sta_manageFP.visible = true;
			Tab00.tabpage3.div_search.edt_manageFP_cd.visible = true;
			Tab00.tabpage3.div_search.edt_manageFP_nm.visible = true;
			Tab00.tabpage3.div_search.btn_schManageFP.visible = true;
			Tab00.tabpage3.div_search.btn_initManageFP.visible = false;
		
			// Grid 보이기 / 감추기
			Tab00.tabpage3.grd_conNewLongList.visible = false;
			Tab00.tabpage3.grd_conKeepLongList.visible = false;
			Tab00.tabpage3.grd_conBasicList.visible = false;
			Tab00.tabpage3.grd_conStateList.visible = true;
			
			ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoObj.value + "'");
			break;
	}
}


// 비매칭항목 조회
function fn_searchMatch() {
	var sCd_Dept = "";
	
	var sDate = "";
	var eDate = "";
	var tDateS = "";
	var tDateE = "";
	
	var matchYN = "";
	var schMatch = "";

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	uSchGubun = Tab00.tabpage3.div_search.cbo_conGubun.value;
	cSchGubun = Tab00.tabpage3.div_search.rdo_conGubun2.value;
	matchYN = Tab00.tabpage3.div_search.rdo_match.value;
	schMatch = Tab00.tabpage3.div_search00.cbo_match.value;
	
	switch(uSchGubun) {
		case "신계약" :
			switch(cSchGubun) {
				case "0" : // 장기(접수)
				case "1" : // 장기(정산)
					fspSchName = "ContractUpload_newLong_s";
					fspDelName = "ContractUpload_newLongResult_d";
					
					fv_schDs = ds_conNewLongList;
					fv_schDsTxt = "ds_conNewLongList";
					fv_schGrd = Tab00.tabpage3.grd_conNewLongList;
					break;
				
				case "2" : // 일반
					fspSchName = "ContractUpload_newBasic_s";
					fspDelName = "ContractUpload_newBasicResult_d";
					
					fv_schDs = ds_conBasicList;
					fv_schDsTxt = "ds_conBasicList";
					fv_schGrd = Tab00.tabpage3.grd_conBasicList;
					break;
			}
			
			break;
		
		case "보유계약" :
			fspSchName = "ContractUpload_keepLong_s";
			fspDelName = "ContractUpload_keepLongResult_d";
			
			fv_schDs = ds_conKeepLongList;
			fv_schDsTxt = "ds_conKeepLongList";
			fv_schGrd = Tab00.tabpage3.grd_conKeepLongList;
			break;
		
		case "보유계약(선택)" :
			fspSchName = "ContractUpload_keep_s";
			fspDelName = "ContractUpload_keep_d";
			
			fv_schDs = ds_conKeepLongList;
			fv_schDsTxt = "ds_conKeepLongList";
			fv_schGrd = Tab00.tabpage3.grd_conKeepLongList;
			break;
			
		case "계약상태변경" :
			fspSchName = "ContractUpload_conState_s";
			fspDelName = "ContractUpload_conStateResult_d";
			
			fv_schDs = ds_conStateList;
			fv_schDsTxt = "ds_conStateList";
			fv_schGrd = Tab00.tabpage3.grd_conStateList;
			break;
	}
	
	//sDate = Tab00.tabpage3.div_search.cp_periodConDate.getData()[0];
	//eDate = Tab00.tabpage3.div_search.cp_periodConDate.getData()[1];
	sDate = Tab00.tabpage3.div_search.cp_workDate1.getData()[0];
	eDate = Tab00.tabpage3.div_search.cp_workDate1.getData()[1];
	
	fv_schArg = "ACC_GUBUN="	+ cSchGubun;
	fv_schArg += " INSURE_CD="	+ Tab00.tabpage3.div_search.cbo_insure.value;
	fv_schArg += " SCHMATCHED=" + schMatch;
	
	ds_input.setColumn(0, "SHOP_CD", sCd_Dept);
	ds_input.setColumn(0, "CONT_SDATE", sDate);
	ds_input.setColumn(0, "CONT_EDATE", eDate);
	//ds_input.setColumn(0, "WORK_SDATE",	tDateS);
	//ds_input.setColumn(0, "WORK_EDATE",	tDateE);
	
	 //trace(fv_schArg);
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:" + fspSchName, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, fv_schDsTxt + "=ds_list"	// outDs
		, fv_schArg
		, "fn_afterSearch"
		, true
	);
}

// 매칭작업
function fn_workMatch() {
	var oArgs, rtn;
	var fpGbn;
	var sISR	= Tab00.tabpage3.div_search.cbo_insure.value;
	var rdoVal	= Tab00.tabpage3.div_search00.cbo_match.value;
		
	if(sISR == "" || sISR == "ISR100" || sISR == "ISR200") {
		comSys.showMsg("보험사를 선택하세요!", "E");
		return;
	}
	
	if(fv_schDs.rowcount == 0) {
		comSys.showMsg("매칭처리할 데이터가 없습니다.", "I");
		return;
	}
	 
	
	switch(rdoVal) {
		case "BJ" :	// 보종 매칭
			if(fv_schDs.rowcount > 0) {
				if(comSys.showMsg("보종 매칭처리를 하시겠습니까?","Q")) {
					fv_arg = "구분="				+ rdoVal;
					fv_arg += " 시작일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[0];
					fv_arg += " 종료일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[1];
					//fv_arg += " 계약시작일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[0];
					//fv_arg += " 계약종료일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[1];
					fv_arg += " 업로드구분="		+ Tab00.tabpage3.div_search.cbo_conGubun.value;
					fv_arg += " 계약구분="		+ Tab00.tabpage3.div_search.rdo_conGubun2.value;
					fv_arg += " 보험사코드="		+ Tab00.tabpage3.div_search.cbo_insure.value;
					fv_arg += " 등록사원코드="	+ gv_userId;
						
					fsp_clear();
					fsp_addSearch("10.metlife/contract:ContractUpload_match_00_u", false);
					// 서버 호출 
					fsp_callService(
						""
						, ""
						, ""
						, ""		// outDs
						, fv_arg	// args 
						, "fn_afterMatchUdate"
						, false
					);
				}
			}				
			
			break;
			
		case "HU" :	// 모집사원코드 매칭
			if(fv_schDs.rowcount > 0) {
				if(comSys.showMsg("사원 매칭처리를 하시겠습니까?","Q")) {
					fv_arg = "구분="			+ rdoVal;
					fv_arg += " 시작일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[0];
					fv_arg += " 종료일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[1];
					//fv_arg += " 계약시작일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[0];
					//fv_arg += " 계약종료일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[1];
					fv_arg += " 업로드구분="	+ Tab00.tabpage3.div_search.cbo_conGubun.value;
					fv_arg += " 계약구분="		+ Tab00.tabpage3.div_search.rdo_conGubun2.value;
					fv_arg += " 보험사코드="	+ Tab00.tabpage3.div_search.cbo_insure.value;
					fv_arg += " 등록사원코드="	+ gv_userId;
			
					fsp_clear();
					fsp_addSearch("10.metlife/contract:ContractUpload_match_01_u", false);
					// 서버 호출 
					fsp_callService(
						""
						, ""
						, ""
						, ""		// outDs
						, fv_arg	// args 
						, "fn_afterMatchUdate"
						, false
					);
				}
			}
			
			break;
			
		case "NB" :	// 납입방법 매칭
			if(fv_schDs.rowcount > 0) {
				if(comSys.showMsg("납입방법 매칭처리를 하시겠습니까?","Q")) {
					fv_arg = "구분="				+ rdoVal;
					fv_arg += " 시작일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[0];
					fv_arg += " 종료일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[1];
					//fv_arg += " 계약시작일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[0];
					//fv_arg += " 계약종료일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[1];
					fv_arg += " 업로드구분="		+ Tab00.tabpage3.div_search.cbo_conGubun.value;
					fv_arg += " 계약구분="		+ Tab00.tabpage3.div_search.rdo_conGubun2.value;
					fv_arg += " 보험사코드="		+ Tab00.tabpage3.div_search.cbo_insure.value;
					fv_arg += " 등록사원코드="	+ gv_userId;
			
					fsp_clear();
					fsp_addSearch("10.metlife/contract:ContractUpload_match_02_u", false);
					// 서버 호출 
					fsp_callService(
						""
						, ""
						, ""
						, ""		// outDs
						, fv_arg	// args 
						, "fn_afterMatchUdate"
						, false
					);
				}
			}
			
			break;
			
		case "CT" :	// 계약상태 매칭
			if(fv_schDs.rowcount > 0) {
				if(comSys.showMsg("계약상태 매칭처리를 하시겠습니까?","Q")) {
					fv_arg = "구분="				+ rdoVal;
					fv_arg += " 시작일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[0];
					fv_arg += " 종료일자="		+ Tab00.tabpage3.div_search.cp_workDate1.getData()[1];
					//fv_arg += " 계약시작일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[0];
					//fv_arg += " 계약종료일자="	+ Tab00.tabpage3.div_search.cp_periodConDate.getData()[1];
					fv_arg += " 업로드구분="		+ Tab00.tabpage3.div_search.cbo_conGubun.value;
					fv_arg += " 계약구분="		+ Tab00.tabpage3.div_search.rdo_conGubun2.value;
					fv_arg += " 보험사코드="	+ Tab00.tabpage3.div_search.cbo_insure.value;
					fv_arg += " 등록사원코드="	+ gv_userId;
			 
					fsp_clear();
					fsp_addSearch("10.metlife/contract:ContractUpload_match_03_u", false);
					// 서버 호출 
					fsp_callService(
						""
						, ""
						, ""
						, ""		// outDs
						, fv_arg	// args 
						, "fn_afterMatchUdate"
						, false
					);
				}
			}
			
			break;
	}
}

// 보종추가작업
function fn_workBoJongMatch() {
	var oArgs, rtn;
	var rdoVal, fpGbn, rdoGbn;
	var sISR = Tab00.tabpage3.div_search.cbo_insure.value;
	var theCheck = false;
	
	rdoVal = Tab00.tabpage3.div_search00.cbo_match.value;
			
	if(sISR == "" || sISR == "ISR100" || sISR == "ISR200") {
		comSys.showMsg("보험사를 선택하세요!","E");
		return;
	}
			
	if(BJMatchDone == false) {
		if(comSys.showMsg(" 보종 매칭 작업이 안되었습니다. 매칭을 한 후 보종작업을 진행하세요! \n\n " +
							" 매칭작업을 하지 않고 보종작업을 하는 경우 [상품보종관리] 의 값이 여기서 작업한 값으로 변경됩니다!! \n\n" +
							" 그래도 보종작업을 하시겠습니까?","Q")) {
			theCheck = true;
		}
	} else if(BJMatchDone == true) {
		theCheck = true;
	}
	
	rdoGbn = Tab00.tabpage3.div_search.Radio00.value;
	
	if(theCheck == true) {
		oArgs = {
				pv_sDataSet:fv_schDs
				, pv_sInsuCd:Tab00.tabpage3.div_search.cbo_insure.value
				, pv_sConGbn:Tab00.tabpage3.div_search.rdo_conGubun2.value
				, pv_sFPGbn:fpGbn
				, pv_rdoGbn:rdoGbn   // 생보,손보 구분...
			};
							
		rtn = comSys.openPopup("Contract::ContractUpload_BojongMatch.xfdl", "ContractUpload_BojongMatch", oArgs);
	}
}

// 반영할 항목 선택 옵션 저장 콜백
function fn_afterMatchUdate(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) { // 실패
		comSys.showMsg("E0002", "W", ["매칭저장"]);
		
	} else {
		comSys.showMsg("I0004", "I"); 
		//fn_search();
		if ( Tab00.tabpage3.div_search00.cbo_match.value == 'BJ') 
		{
			BJMatchDone = true;
		}
		
		fn_searchMatch();
	}
}

// DB에서 기존 데이터 삭제
/*
function fnc_delData() {
	var delDate = Tab00.tabpage3.div_search00.cp_monthCal.getData();
	var schInsureCD = Tab00.tabpage3.div_search.cbo_insure.value;

	fv_arg = "구분="				+ "d";
	fv_arg += " 작업일자="		+ delDate;
	fv_arg += " 등록사원코드="	+ gv_userId;
	fv_arg += " 보험사코드="		+ schInsureCD;
	
	fsp_clear();
	fsp_addSingle("10.metlife/contract:" + fv_fspName_del, "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""		// outDs
		, fv_arg	// args 
		, fv_callBackfnc_del
		, false
	);
}
*/
/* Tabpage 3 사용자 FUNCTION 영역 끝 */

/* Tabpage 4 사용자 FUNCTION 영역 시작 */
function fnc_chgUI() {
	// Dataset 초기화
	ds_uploadLog.deleteAll();
	ds_uploadLog.clearData();

	uSchGubun = Tab00.tabpage4.div_search.cbo_conGubun.value;
	cSchGubun = Tab00.tabpage4.div_search.rdo_conGubun2.value;
	
	var rdoObj = Tab00.tabpage4.div_search.Radio00;
	
	if(uSchGubun == "계약상태변경") {
		Tab00.tabpage4.div_search.sta_ynRetire01.text = "계약일자";
		Tab00.tabpage4.div_search.cp_periodConDate.setNullValue("F");
		
		Tab00.tabpage4.div_search.sta_ynRetire00.visible = true;
		Tab00.tabpage4.div_search.cp_workDate1.visible = true;
	
		Tab00.tabpage4.div_search.sta_conGubun2.visible = false;
		Tab00.tabpage4.div_search.rdo_conGubun2.visible = false;
		
		/*
		Tab00.tabpage4.div_search.sta_insure.position2 = "absolute l:335 w:85 t:36 h:21";
		Tab00.tabpage4.div_search.Radio00.position2 = "absolute l:431 w:135 t:36 h:21";
		Tab00.tabpage4.div_search.cbo_insure.position2 = "absolute l:574 w:122 t:36 h:21";
		*/
		
		Tab00.tabpage4.grd_conLongList.setCellProperty("Head", 0, "text", "작업일자");
		
	} else {
	
	    ds_tab4_dtl.clearData();
	    
		// 계약구분 UI 셋팅
		if(uSchGubun == "보유계약" || uSchGubun == "보유계약(선택)" ) {
			//Tab00.tabpage4.div_search.cp_periodConDate.setNullValue("F");
			
			//Tab00.tabpage4.div_search.sta_ynRetire00.visible = true;
			//Tab00.tabpage4.div_search.cp_workDate1.visible = true;
		
			Tab00.tabpage4.div_search.sta_conGubun2.visible = false;
			Tab00.tabpage4.div_search.rdo_conGubun2.visible = false;
			
			/*
			Tab00.tabpage4.div_search.sta_insure.position2 = "absolute l:335 w:85 t:36 h:21";
			Tab00.tabpage4.div_search.Radio00.position2 = "absolute l:431 w:135 t:36 h:21";
			Tab00.tabpage4.div_search.cbo_insure.position2 = "absolute l:574 w:122 t:36 h:21";
			*/
			
			//Tab00.tabpage4.grd_conLongList.setCellProperty("Head", 0, "text", "작업일자");
		} else { // 신계약
			Tab00.tabpage4.div_search.cp_periodConDate.setData([firstDate, today]);
			
			Tab00.tabpage4.div_search.sta_ynRetire00.visible = false;
			Tab00.tabpage4.div_search.cp_workDate1.visible = false;
			
			Tab00.tabpage4.div_search.sta_conGubun2.visible = true;
			Tab00.tabpage4.div_search.rdo_conGubun2.visible = true;
			
			/*
			Tab00.tabpage4.div_search.sta_insure.position2 = "absolute l:670 w:85 t:36 h:21";
			Tab00.tabpage4.div_search.Radio00.position2 = "absolute l:766 w:135 t:36 h:21";
			Tab00.tabpage4.div_search.cbo_insure.position2 = "absolute l:909 w:122 t:36 h:21";
			*/
			
			if(cSchGubun == "2") {
				Tab00.tabpage4.div_search.sta_ynRetire01.text = "영수일자";
			
				Tab00.tabpage4.div_search.cbo_conGubun.index = 0;
				Tab00.tabpage4.div_search.cbo_conGubun.enable = false;
			
				rdoObj.index = 2;
				ds_insure3.filter("STR_RELATION2 == '' || STR_RELATION2 == 'N'");
				
				Tab00.tabpage4.grd_conLongList.setCellProperty("Head", 0, "text", "영수일자");
			} else {
				//Tab00.tabpage4.div_search.sta_ynRetire01.text = "작업일자";
			
				Tab00.tabpage4.div_search.cbo_conGubun.enable = true;
			
				rdoObj.index = 0;
				
				if(rdoObj.value <> "") {
					ds_insure3.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoObj.value + "'");
				} else {
					ds_insure3.filter("STR_RELATION2 != ''");
				}
				
				Tab00.tabpage4.grd_conLongList.setCellProperty("Head", 0, "text", "계약일자");
			}
		}
	}
}
/* Tabpage 4 사용자 FUNCTION 영역 끝 */

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 탭 변경 시
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	if(obj.tabindex == 0) {
		fv_cntTxt = Tab00.tabpage1.sta_upGridListCnt;
	} else if(obj.tabindex == 1) {
		fv_cntTxt = Tab00.tabpage3.sta_gridListCnt1;
	} else if(obj.tabindex == 2) {
		fv_cntTxt = Tab00.tabpage4.sta_gridListCnt1;
	}
}


/* Tabpage 1 이벤트 영역 시작 */
// 기자료삭제 날짜가 제대로 되어지기 위해 기자료삭제 날짜 값 강제 변경
function Tab00_tabpage1_div_search_cp_periodConDate_onkillfocus(obj:cp_periodCal, e:KillFocusEventInfo) {
	chgDelMonth();
}


// 이전월
function div_search_btn_minus_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-1);
}

// 다음월
function div_search_btn_plus_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(1);
}


// 신계약/보유계약 에 따라 접수구분 활성화/비활성화
function Tab00_tabpage1_div_search_cbo_conGubun_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	
	
	Tab00.tabpage1.div_search.Combo00.index=0;
	
	fnc_setReload("");
	
	ds_pattern.clearData();
	ds_option.clearData();
	ds_removeOption.clearData();
	ds_his.clearData(); 
	 
	// 수금동시반영관련.... 
	if (obj.value == "신계약"){
	   Tab00.tabpage1.chk_AutoApp.value=false;
	   Tab00.tabpage1.chk_AutoApp.visible=false;
	}
	else {
	   Tab00.tabpage1.chk_AutoApp.value=false;
	   Tab00.tabpage1.chk_AutoApp.visible=true;
	}
}

// 계약구분 변경
function Tab00_tabpage1_div_search_rdo_conGubun2_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_setReload("");
	
	var cSchGubun = "장기";//Tab00.tabpage1.div_search.rdo_conGubun2.value;
	
	switch(cSchGubun) {
	
		case "장기" :
			Tab00.tabpage1.div_search.sta_ynRetire01.text = "계약일자";
			break;
		case "일반" :
			Tab00.tabpage1.div_search.sta_ynRetire01.text = "영수일자";
			break;
	}
	
	
	
	
}

// 패턴구분 변경
function Tab00_tabpage1_div_search_rdo_ptGubun_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_setReload("");
}


// 보험사 구분 선택
function Tab00_tabpage1_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	var rdoVal = obj.value;
	ds_insure1.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoVal + "'");
	Tab00.tabpage1.st_STitle00.text = "보험사";
}

// 보험사 선택
function Tab00_tabpage1_div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	var rdoVal = obj.value;
	var rdoTxt = obj.text;


	if(!Base.isEmpty(rdoVal)) {
		Tab00.tabpage1.st_STitle00.text = rdoTxt;
	} else {
		Tab00.tabpage1.st_STitle00.text = "보험사";
	}
	
	fnc_setReload("Insure");
	
	
}

// 접수정산 구분 선택
function Tab00_tabpage1_div_search_rdo_acceptGubun_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_setReload("");
}


// 엑셀 업로드
function Tab00_tabpage1_div_search00_btn_loadFile_onclick(obj:Button,  e:ClickEventInfo) {
	if(Base.isEmpty(insureCD)) {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		Tab00.tabpage1.div_search.Combo00.setFocus();
		return false;
	}
	
	fnc_init();
	
	fnc_setReload("Insure");
	
	fnc_exUpload();
}

// 패턴 추출
function Tab00_tabpage1_div_search00_btn_13_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_patternOutput("N");
}

// 패턴 추출(일괄)
function Tab00_tabpage1_div_search00_btn_00_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_patternOutput("Y");
}

// 클릭한 셀이 이동
// Shift Key를 누르고 있는 상태에서는 여러개의 항목을 선택할 수 있음
function Tab00_tabpage1_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var thisCol = e.col;
	
	if(!fv_chkShift) {
		fv_ePos = thisCol - 1; // 위치값.
	} else {
		if(comSys.transNullToEmpty(fv_ePos) == "") {
			fv_ePos = String(thisCol - 1); // 위치값.
		} else {
			fv_ePos = String(fv_ePos) + "|" + String(thisCol - 1); // 위치값.
		}
	}
	
	if(thisCol > 0) {
		if(!fv_chkShift) {
			fv_fName 	= ds_RAW_data.getColumn(0, thisCol - 1);
			fv_fColName	= obj.getCellProperty("head", thisCol, "text");
		} else {
			if(comSys.transNullToEmpty(fv_fName) == "") {
				fv_fName 	= ds_RAW_data.getColumn(0, thisCol - 1);
				fv_fColName	= obj.getCellProperty("head", thisCol, "text");
			} else {
				fv_fName 	= fv_fName + "|" + ds_RAW_data.getColumn(0, thisCol - 1);
				fv_fColName	= fv_fColName + "|" + obj.getCellProperty("head", thisCol, "text");
			}
		}
		
		obj.setCellProperty("body", thisCol, "background", "papayawhip");
		obj.setCellProperty("body", thisCol, "background2", "papayawhip");
		 
	}
	
	if(!fv_chkShift) {
		if(e.oldcol > -1) {
			obj.setCellProperty("body", e.oldcol, "background", "");
			obj.setCellProperty("body", e.oldcol, "background2", "");
		}
	}
}

// 클릭한 셀 내용을 복사
function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	uGubun			= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun			= "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;

	var x			= fv_ePos;	// 엑셀에서 클릭한 col
	var y			= e.col;	// 표준포맷에서 클릭한 col
	var xNam		= fv_fName;	// 엑셀에서 클릭한 col head 명
	var exceptNum	= 0;
	
	// 추출 리스트에서 몇 번째 컬럼부터 상단 엑셀 리스트에서 내려받을 것인지 설정(그 외에는 내려도 추출 리스트에 적용안됨)
	exceptNum = 1;
	
	
	//trace(xNam);
	//trace("Y:"+y);
	//trace("x:"+x);
	 
	if(xNam != "") {
		//if(y > exceptNum) {
			fnc_moveExcelRow(x, y);
			fnc_setPattern(x, y, xNam);	// 패턴셋팅
		//} else {
		//	comSys.showMsg("해당 항목의 데이터는 변경할 수 없습니다.", "I");
		//}
		
		if(String(x).indexOf("|") > -1) {
			xArr = String(x).split("|");
			
			for(var txtNum = 0; txtNum < xArr.length; txtNum++) {
				Tab00.tabpage1.exGrid01.setCellProperty("body", parseInt(xArr[txtNum]) + 1, "background", "");
				Tab00.tabpage1.exGrid01.setCellProperty("body", parseInt(xArr[txtNum]) + 1, "background2", "");
			}
		} else {
			Tab00.tabpage1.exGrid01.setCellProperty("body", x + 1, "background", "");
			Tab00.tabpage1.exGrid01.setCellProperty("body", x + 1, "background2", "");
		}
		
		fv_fName = "";
	} else {
		if(e.oldcol > -1) {
			obj.setCellProperty("body", e.oldcol, "background", "");
			obj.setCellProperty("body", e.oldcol, "background2", "");
		}
		
		if(y > exceptNum) {
			obj.setCellProperty("body", y, "background", "papayawhip");
			obj.setCellProperty("body", y, "background2", "papayawhip");
			
			fv_outHeadName = obj.getCellProperty("head", y, "text");
			fv_outBodyName = obj.getCellProperty("body", y, "text");
			fv_outBodyName = fv_outBodyName.replace("bind:", "");
			
			if(fv_outBodyName != "") {
				Tab00.tabpage1.btn_delCol.enable = true;
			}
		}
	}
}


// DB저장
function Tab00_tabpage1_div_search00_btn_saveDB_onclick(obj:Button,  e:ClickEventInfo) {
	
	uGubun			= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun			= "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD		= Tab00.tabpage1.div_search.Combo00.value;
	insureNM		= Tab00.tabpage1.div_search.Combo00.text;
 
    // 접수 / 정산구분 ...
    var NWgbn = Tab00.tabpage1.div_search.rdo_acceptGubun.value;
    
	var confirmMSG	= insureNM + " " + uGubun;
	var delChk		= Tab00.tabpage1.delChk.value;
	var delMonth	= Tab00.tabpage1.cp_monthCal.getData();
	
	var objNM		= obj.name;
	
	if (NWgbn == "정산"){
	    // 작업년월 > 신계약기준년월 보다 커야... 정산으로 본다...
	    // 신계약기준년월 < 작업일자
	   
	    var chkMM = Tab00.tabpage1.cp_monthCal.getData(); // 신계약 기준년월
	    var nowMM = Tab00.tabpage1.div_search.cp_dayCal01.getData();  // 현재작업년월 
	    //alert(chkMM +"--nowMM:"+nowMM);
	    if ( chkMM >= nowMM.substring(0,6) ){
	       alert(" 신계약[정산] 작업은 신계약기준년월 이후 부터 가능합니다. !!  ");
	       return;
	    }
	    
	}
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(fv_targetDs)) {
		comSys.showMsg("I0010","I");
		return;
	}
	
	if(!comValid.isValid(fv_outputGrd)) return;
	
	if(uGubun == "신계약") {
		confirmMSG += "(" + cGubun + ")";
	}
	
	confirmMSG += " 데이터 업로드를 진행합니다.";
	
	if( (uGubun != "보유계약" && uGubun != "보유계약(선택)") && delChk == "Y" ) {
		confirmMSG += "\n" + delMonth.substring(0, 4) + "년 " + delMonth.substring(4, 6) + "월";
	
		if(objNM == "btn_10") {
			confirmMSG += " 업로드한 자료가 삭제된 후 저장됩니다.";
		} else {
			confirmMSG += " 자료 중에 업로드한 사원이 소속된 지사의 자료만 삭제된 후 저장됩니다.";
		}
	}
	
	confirmMSG += "\n\n계속하시겠습니까?";
	
	if(!comSys.showMsg(confirmMSG, "Q")) return;
		
	
	//대량 작업 체크 후 저장
	fsp_clear();
	fsp_addSearch("common:COMM_WORK_CONTROL_S", false);
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""
		, ""		// outDs
		, ""	// args 
		, "fn_afterWorkControl"
		, true
		, false
		, false
		, objNM
	);
	
}

//대량 작업 체크 후처리
function fn_afterWorkControl(ErrorCode, ErrorMsg, TrId){
	
	if(ErrorCode <> 0) return;
	
	var delChk		= Tab00.tabpage1.delChk.value;
	if(delChk == "Y") {
		fnc_delDB(TrId);
	} else {
		fnc_saveDB();
	}

}


// 추출 패턴 UI 펼치기 / 줄이기
function Tab00_tabpage1_div_search00_Div01_btn_ptOpenClose_onclick(obj:Button,  e:ClickEventInfo) {
	var ptOCVal = Tab00.tabpage1.div_search00.Div01.edt_ptOpenClose;
	
	if(ptOCVal.value == "N") {
		Tab00.tabpage1.div_search00.Div00.visible = false;
		Tab00.tabpage1.div_search00.Div02.visible = false;
		Tab00.tabpage1.div_search00.Div01.btn_ptOpenClose.text = "좁게";
		Tab00.tabpage1.div_search00.Div01.position2 = "absolute r:1 l:0 t:0 h:84.54%";  // "absolute  l:0 t:0 w:22.81% h:64.54%";  //
		ptOCVal.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.Div00.visible = true;
		Tab00.tabpage1.div_search00.Div02.visible = true;
		Tab00.tabpage1.div_search00.Div01.btn_ptOpenClose.text = "넓게";
		Tab00.tabpage1.div_search00.Div01.position2 = "absolute l:0 w:22.81% t:0 h:84.54%";
		ptOCVal.value = "N";
	}
}

// 추출 패턴 저장
function Tab00_tabpage1_div_search00_btn_savePattern_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_savePattern();
}

// 추출 패턴 행 삭제
function Tab00_tabpage1_div_search00_btn_delPatternList_onclick(obj:Button,  e:ClickEventInfo) {
	ds_pattern.deleteRow(ds_pattern.rowposition);
}


// 필터 옵션 UI 펼치기 / 줄이기
function Tab00_tabpage1_div_search00_Div02_btn_ftOpenClose_onclick(obj:Button,  e:ClickEventInfo) {
	var ftOCVal = Tab00.tabpage1.div_search00.Div02.edt_ftOpenClose;
	
	if(ftOCVal.value == "N") {
		Tab00.tabpage1.div_search00.Div00.visible = false;
		Tab00.tabpage1.div_search00.Div01.visible = false;
		Tab00.tabpage1.div_search00.Div02.btn_ftOpenClose.text = "좁게";
		Tab00.tabpage1.div_search00.Div02.position2 = "absolute r:1 l:1 t:0 h:84.54%";
		ftOCVal.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.Div00.visible = true;
		Tab00.tabpage1.div_search00.Div01.visible = true;
		Tab00.tabpage1.div_search00.Div02.btn_ftOpenClose.text = "넓게";
		Tab00.tabpage1.div_search00.Div02.position2 = "absolute r:46.51% w:30.39% t:0 h:84.54%";
		ftOCVal.value = "N";
	}
}

// 필터 옵션 저장
function Tab00_tabpage1_div_search00_Div02_btn_saveRemoveOption_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_saveRemoveOpt();
}

// 필터 옵션 리스트 행 추가
function Tab00_tabpage1_div_search00_Div02_btn_addRemoveOpt_onclick(obj:Button,  e:ClickEventInfo) {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;
	dGubun		= Tab00.tabpage1.div_search.rdo_acceptGubun.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;
	
	if(uGubun == "신계약") {
		cGubun += "(" + dGubun + ")";
	}

	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var nRow = ds_removeOption.addRow();
	ds_removeOption.setColumn(nRow, "업로드구분",	uGubun);
	ds_removeOption.setColumn(nRow, "계약구분",	cGubun);
	ds_removeOption.setColumn(nRow, "처리구분",	"제거");
	ds_removeOption.setColumn(nRow, "보험사코드",	insureCD);
}

// 필터 옵션 리스트 행 삭제
function Tab00_tabpage1_div_search00_Div02_btn_delRemoveOpt_onclick(obj:Button,  e:ClickEventInfo) {
	ds_removeOption.deleteRow(ds_removeOption.rowposition);
}


// 추출 옵션 UI 펼치기 / 줄이기
function Tab00_tabpage1_div_search00_Div00_btn_optOpenClose_onclick(obj:Button,  e:ClickEventInfo) {
	var optOCVal = Tab00.tabpage1.div_search00.Div00.edt_optOpenClose;
	
	if(optOCVal.value == "N") {
		Tab00.tabpage1.div_search00.Div01.visible = false;
		Tab00.tabpage1.div_search00.Div02.visible = false;
		Tab00.tabpage1.div_search00.Div00.btn_optOpenClose.text = "원래대로";
		Tab00.tabpage1.div_search00.Div00.position2 = "absolute r:0 l:1 t:0 h:84.54%";
		optOCVal.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.Div01.visible = true;
		Tab00.tabpage1.div_search00.Div02.visible = true;
		Tab00.tabpage1.div_search00.Div00.btn_optOpenClose.text = "넓게보기";
		Tab00.tabpage1.div_search00.Div00.position2 = "absolute r:0 w:46.22% t:0 h:84.54%";
		optOCVal.value = "N";
	}
}

// 추출 옵션 저장
function Tab00_tabpage1_div_search00_btn_saveOption_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_saveOpt();
}

// 추출 옵션 리스트 행 추가
function Tab00_tabpage1_div_search00_btn_addOpt_onclick(obj:Button,  e:ClickEventInfo) {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var nRow = ds_option.addRow();
	ds_option.setColumn(nRow, "업로드구분",	uGubun);
	ds_option.setColumn(nRow, "계약구분",		cGubun);
	ds_option.setColumn(nRow, "보험사코드",	insureCD);
	ds_option.setColumn(nRow, "자릿수",		0);
}

// 추출 옵션 리스트 행 삭제
function Tab00_tabpage1_div_search00_btn_delOpt_onclick(obj:Button,  e:ClickEventInfo) {
	ds_option.deleteRow(ds_option.rowposition);
}


// 엑셀 리스트에서 필터 옵션에 해당하는 건만 가져오기
function Tab00_tabpage1_btn_delConDate03_onclick(obj:Button,  e:ClickEventInfo) {
	Tab00.tabpage1.exGrid01.redraw(false);
	ds_RAW_data.enableevent = false;
	
	chkFilterApply = false;

	var colTit = "";
	var colMatchTit = "";
	
	var colID = "";
	var colID2 = "";
	var colIDVal2 = "";
	
	var opSign = "";
	var filterStr = "";
	
	var rYN, rType, rCol, rCal, rVal, rGbn, rBAGbn, rNum;
	
	var cnt = 0;

	/*
	 * 1) 적용 조건
	 * 1. 문자 : 공식 - 필터공식/값에 해당하는 공식만 적용, 구분자 "^"가 들어갈 경우 배열로 잘라서 배열 만큼 대상값을 비교
	 * 2. 숫자 : 공식 - 필터공식/값에 해당하는 공식만 적용
	 * 3. 날짜 : 공식 모두를 사용
	 * -> 구분자 "^"가 들어갈 경우 입력된 2개의 대상값만 사용하고, 이 때는 공식 0, 1만 사용
	 *    0인 경우는 대상값 첫 번째와 두 번째 값에 포함된 값을 제거
	 *    1인 경우는 대상값 첫 번째와 두 번째 값에 포함되지 않은 값을 제거
	 * 4. 값비교 : 숫자나 날짜 유형의 값에만 적용되고, 공식 모두를 사용.
	 * -> 대상값에는 컬럼명에 해당하는 값과 비교할 컬럼명을 넣는다. 구분자 "^"값은 사용하지 않는다.
	 * 
	 * 2) 적용 조건(컬럼자릿수)
	 * 구분(사용, 제거), 앞/뒤(앞, 뒤), 숫자(문자 자릿수)
	 * 1. 사용 : 앞 -> 컬럼의 값을 앞에서 자릿수 만큼만 가져옴
	 *            뒤 -> 컬럼의 값을 뒤에서 자릿수 만큼 가져옴
	 * 2. 제거 : 앞 -> 컬럼의 값을 앞에서 자릿수 만큼만 빼고 가져옴
	 *            뒤 -> 컬럼의 값을 뒤에서 자릿수 만큼만 빼고 가져옴
	 */
	// 제거옵션에 따라 엑셀 리스트 제거
	for(var opt = 0; opt < ds_removeOption.rowcount; opt++) {
		rYN		= ds_removeOption.getColumn(opt, "사용여부");
		rType	= ds_removeOption.getColumn(opt, "제거유형");
		rCol	= ds_removeOption.getColumn(opt, "컬럼명");
		rCal	= ds_removeOption.getColumn(opt, "제거공식");
		rVal	= ds_removeOption.getColumn(opt, "제거값");
		
		// 해당 옵션은 한 컬럼에서 필요한 값만 가져오고자 할 때 사용됨
		rGbn	= ds_removeOption.getColumn(opt, "자릿수구분");
		rBAGbn	= ds_removeOption.getColumn(opt, "자릿수앞뒤구분");
		rNum	= ds_removeOption.getColumn(opt, "자릿수");
		 
		//trace(rYN + ' ' + rType + ' ' + rCol + ' ' + rCal + ' ' + rVal + ' ' + rGbn + ' ' + rBAGbn + ' ' + rNum);
	
		if(rYN == "1") {
			chkFilterApply = true;
		
			for(var j = 0; j < ds_RAW_data.colcount; j++) {
				// 2019.05.31 첫번째 타이틀 영역이 띄어쓰기가 있는 경우가 존재하여 강제 공백 제거
				ds_RAW_data.setColumn(0, "Column" + j, String(ds_RAW_data.getColumn(0, "Column" + j)).trim());
			
				colTit = String(ds_RAW_data.getColumn(0, "Column" + j));
				colTit = colTit.trim();
				
				//trace(colTit);
			
				if(colTit == rCol) {
					colID = "Column" + j;
					
					if(cnt == 0) {
						filterStr += "(" + colID + " == '" + rCol + "') || ";
					} else {
						filterStr += " && ";
					}
					
					filterStr += "(";
										
					switch(rType) {
						case "문자" :
							if(rVal.indexOf("^") > -1) {
								arrRval = rVal.split("^");
								
								for(var arr = 0; arr < arrRval.length; arr++) {
									switch(rCal) {
										case "==" : opSign = "||"; break;
										case "!=" : opSign = "&&"; break;
									}
								
									if(arr > 0) {
										filterStr += " " + opSign + " ";
									}
									
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + arrRval[arr] + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + arrRval[arr] + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + arrRval[arr] + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + arrRval[arr] + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " '" + arrRval[arr] + "'";
									}
								}
							} else {
								if(rVal == "공란" || rVal == "공백") {
									switch(rCal) {
										case "==" : opSign = "||"; break;
										case "!=" : opSign = "&&"; break;
									}
									
									filterStr += "String(" + colID + ").trim() " + rCal + " '' " + opSign + " " + colID + " " + rCal + " null";
								} else {
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " '" + rVal + "'";
									}
								}
							}
							
							break;
							
						case "숫자" :
							filterStr += colID + " " + rCal + " " + rVal;
							break;
							
						case "날짜" :
							if(rVal.indexOf("^") > -1) { // 날짜는 콤마(,)가 들어갈 경우 2개의 날짜만 입력받아 비교처리
								arrRval = rVal.split("^");
								
								if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
									if(rGbn == "사용") {
										if(rBAGbn == "앞") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(0, " + rNum + ").trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(0, " + rNum + ").trim() > '" + arrRval[1] + "'";
													break;
											}
										} else if(rBAGbn == "뒤") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() > '" + arrRval[1] + "'";
													break;
											}
										}
									} else if(rGbn == "제거") {
										if(rBAGbn == "앞") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() > '" + arrRval[1] + "'";
													break;
											}
										} else if(rBAGbn == "뒤") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() > '" + arrRval[1] + "'";
													break;
											}
										}
									}
								} else {
									switch(rCal) {
										case "==" : filterStr += "String(" + colID + ").trim() >= '" + arrRval[0] + "' && " + colID + " <= '" + arrRval[1] + "'"; break;
										case "!=" : filterStr += "String(" + colID + ").trim() < '" + arrRval[0] + "' || " + colID + " > '" + arrRval[1] + "'"; break;
									}
								}
							} else {
								if(rVal == "공란" || rVal == "공백") {
									switch(rCal) {
										case "==" : opSign = "||"; break;
										case "!=" : opSign = "&&"; break;
									}
									
									filterStr += "String(" + colID + ").trim() " + rCal + " '' " + opSign + " " + colID + " " + rCal + " null";
								} else {
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " '" + rVal + "'";
									}
								}
							}
						
							break;
							
						case "값비교" :
							for(var eCol = 0; eCol < ds_RAW_data.colcount; eCol++) {
								colMatchTit = String(ds_RAW_data.getColumn(0, "Column" + eCol));
								colMatchTit = colMatchTit.trim();
							
								if(colMatchTit == rVal) {
									colID2 = "Column" + eCol;
									
									filterStr += "(String(" + colID + ").trim() == '' || String(" + colID + ").trim() == null || String(" + colID + ").trim() == '0' || String(" + colID + ").trim() == '00000000' || String(" + colID + ").trim() == '0000-00-00') || ";
									
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + colID2 + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + colID2 + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + colID2 + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + colID2 + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " " + colID2;
									}
								}
							}
							
							break;
					}
					
					filterStr += ")";
					
					//trace(filterStr);
					
					cnt = cnt + 1;
				}
			}
		} else { // end of if(rYN == "1")
			//chkFilterApply = false;
		} // end of if(rYN == "1") 의 else
	} // end of for
	
	//trace(filterStr);
	
	ds_RAW_data.filterstr = filterStr;
	
	Tab00.tabpage1.exGrid01.redraw(true);
	ds_RAW_data.enableevent = true;
}

// 엑셀 리스트에서 선택 값 입력한 값으로 변경
function Tab00_tabpage1_btn_setVal_onclick(obj:Button,  e:ClickEventInfo) {
	var setTxt = Tab00.tabpage1.edt_setVal;
	
	Tab00.tabpage1.exGrid01.redraw(false);
	ds_RAW_data.enableevent = false;
	
	if(comSys.transNullToEmpty(fv_fColName) != "") {
		if(comSys.transNullToEmpty(setTxt.value) != "") {
			for(var i = 1; i < ds_RAW_data.rowcount; i++) {
				ds_RAW_data.setColumn(i, fv_fColName, setTxt.value);
			}
			
			for(var i = 0; i < Tab00.tabpage1.exGrid01.getCellCount("head"); i++) {
				if(Tab00.tabpage1.exGrid01.getCellProperty("head", i, "text") == fv_fColName) {
					Tab00.tabpage1.exGrid01.setCellProperty("body", i, "background", "");
					Tab00.tabpage1.exGrid01.setCellProperty("body", i, "background2", "");
				}
			}
			
			fv_fName	= "";
			fv_fColName = "";
		} else {
			comSys.showMsg("변경할 값을 입력하세요.", "I");
			setTxt.setFocus();
		}
	} else {
		comSys.showMsg("변경할 데이터를 선택하세요.", "I");
	}
	
	Tab00.tabpage1.exGrid01.redraw(true);
	ds_RAW_data.enableevent = true;
}

// 추출클릭 초기화
function Tab00_tabpage1_btn_resetClick_onclick(obj:Button,  e:ClickEventInfo) {
	fv_fName	= "";
	fv_fColName = "";
	
	for(var i = 0; i < Tab00.tabpage1.exGrid01.getCellCount("head"); i++) {
		Tab00.tabpage1.exGrid01.setCellProperty("body", i, "background", "");
		Tab00.tabpage1.exGrid01.setCellProperty("body", i, "background2", "");
	}
}

// 엑셀 업로드 체크된 것만 삭제
function Tab00_tabpage1_btn_delExcelList_onclick(obj:Button,  e:ClickEventInfo) {
	Tab00.tabpage1.exGrid01.redraw(false);
	ds_RAW_data.enableevent = false;

	for(var i = ds_RAW_data.rowcount; i >= 0; i--) {
		if(ds_RAW_data.getColumn(i, "Column99") == "1") {
			ds_RAW_data.deleteRow(i);
		}
	}
	
	Tab00.tabpage1.exGrid01.redraw(true);
	ds_RAW_data.enableevent = true;
}


// 엑셀 리스트 전체 체크 및 해제
function Tab00_tabpage1_exGrid01_onheadclick(obj:Grid, e:GridClickEventInfo) {
	if(e.cell == 0) { // 전체 체크
		var chkVal = obj.getCellProperty("Head", 0, "text");
		var setVal = "";
		
		if(chkVal == "1") {
			setVal = "1";
		} else {
			setVal = "0";
		}
		
		var ds = obj.binddataset;
		
		obj.redraw(false);
		ds.enableevent = false;
		
		for(var i = 0; i < ds.rowcount; i++) {
			ds.setColumn(i, "Column99", setVal);
		}
		
		obj.redraw(true);
		ds.enableevent = true;
	}
}

// Shift Key 누른 상태일 때
function Tab00_tabpage1_exGrid01_onkeydown(obj:exGrid, e:KeyEventInfo) {
	fv_chkShift = e.shiftKey;
}

// Shift Key 땐 상태일 때
function Tab00_tabpage1_exGrid01_onkeyup(obj:exGrid, e:KeyEventInfo) {
	fv_chkShift = e.shiftKey;
}


// 반영 선택 옵션 열기
function Tab00_tabpage1_btn_openSelOpt_onclick(obj:Button,  e:ClickEventInfo) {
	var nVisible = Tab00.tabpage1.Div00.visible;

	Tab00.tabpage1.Div00.visible = !nVisible;
	//Tab00.tabpage1.btn_openSelOpt.enable = nVisible;
}

// 계약일자 기간 외 삭제
function Tab00_tabpage1_btn_delConDate_onclick(obj:Button,  e:ClickEventInfo) {
	//var conSDate = Tab00.tabpage1.div_search.cp_periodConDate.getData()[0];
	//var conEDate = Tab00.tabpage1.div_search.cp_periodConDate.getData()[1];
	
	var conMonth = Tab00.tabpage1.cp_monthCal.getData();
	var rowConDate = "";
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;

	for(var i = fv_targetDs.rowcount; i >= 0; i--) {
		if(fv_targetDsTxt == "ds_basicNewCon") {
			rowConDate = String(fv_targetDs.getColumn(i, "영수일"));
		} else {
			rowConDate = String(fv_targetDs.getColumn(i, "계약일자"));
		}
		
		if(comSys.transNullToEmpty(rowConDate) != "") {
			rowConDate = rowConDate.replace("-", "");
			rowConDate = rowConDate.replace(".", "");
			rowConDate = rowConDate.replace("/", "");
			rowConDate = rowConDate.substring(0, 6);
		}
	
		if( conMonth != rowConDate 
			|| comSys.transNullToEmpty(rowConDate) == ""
			|| rowConDate == "000000") {
			fv_targetDs.deleteRow(i);
		}
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
}

// 보험료가 "-"인건 삭제
function Tab00_tabpage1_btn_delMinus_onclick(obj:Button,  e:ClickEventInfo) {
	var icnt = fv_targetDs.getRowCount();

	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
	
	for(var i = icnt; i >= 0; i--) {
		if(fv_targetDs.getColumn(i, "보험료") < 0) {
			fv_targetDs.deleteRow(i);
		}
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
}


// 증권번호 중복체크
function Tab00_tabpage1_btn_chkConNum_onclick(obj:Button,  e:ClickEventInfo) {
	cGubun = "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;

	var icnt = fv_targetDs.getRowCount();
	var sTmp = "";
	var sameVal = "N";
	var chkVal = "0";
	var chkCnt = 0;
	var chkCan = false;
	
	var conNumPos = 2;
	
	var schTxt = fv_outputGrd.getCellProperty("Head", conNumPos, "text");
	
	if(schTxt.indexOf("▲") > -1 || schTxt.indexOf("▼") > -1) {
		chkCan = true;
	}
	
	if(!chkCan) {
		comSys.showMsg("증권번호를 먼저 정렬해주세요.", "I");
		return;
	}
	
	for(var i = 0; i < icnt; i++) {
		if(sTmp == fv_targetDs.getColumn(i, "증권번호")) {
			sameVal = "Y";
			chkVal = "1";
			
			fv_targetDs.setColumn(i - 1, "체크", chkVal);
			
			chkCnt = chkCnt + 1;
		} else {
			sameVal = "N";
			chkVal = "0";
		}
		
		sTmp = fv_targetDs.getColumn(i, "증권번호");
		fv_targetDs.setColumn(i, "체크", chkVal);
		fv_targetDs.setColumn(i, "증권번호중복여부", sameVal);
	}
	
	if(chkCnt == 0) {
		comSys.showMsg("중복된 증권번호가 없습니다.", "I");
	} else {
		comSys.showMsg("중복된 증권번호가 " + chkCnt + "건 발견되었습니다.", "I");
	}
}

// 증권번호 합산 처리
/*
	증권번호 중복되는 값 끼리 보험료 및 월납환산P, 환산성적, 보험가입금액을 합산 처리한다.
	증권번호 2건의 보험료가 각각 10000, -10000 인 경우 합산해서 0으로 처리하기 위함
	합산 처리된 후에 값이 보험료가 0이 되고, 사실상 계약이 되지 않은 것이므로, 해당 계약건은 제거 처리한다.
*/
function Tab00_tabpage1_btn_chkPlusDel_onclick(obj:Button,  e:ClickEventInfo) {
	var icnt = fv_targetDs.getRowCount();
	var chkCnt = 0;
	
	var price1 = 0;
	var price2 = 0;
	var price3 = 0;
	var price4 = 0;
	var price5 = 0;
	var tmpConNumF = "";
	var tmpConNum = "";
	
	var tmpReceiptDate = "";
	var tmpPrice1 = 0;
	var tmpPrice2 = 0;
	var tmpPrice3 = 0;
	var tmpPrice4 = 0;
	var tmpPrice5 = 0;
	var tmpNapbang = '';
	
	var chkCnt = 0;
	var sameCnt = 0;
	var maxDate = "";
	
	var sISRcode = Tab00.tabpage1.div_search.Combo00.value;
		
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
	
	for(var i = 0; i < icnt; i++) {
		if(fv_targetDs.getColumn(i, "체크") == "1") {
			chkCnt = chkCnt + 1;
			
			if(chkCnt == 1) { // 처음 체크박스 발견 시
				// 증권번호를 일단 저장
				tmpConNum = fv_targetDs.getColumn(i, "증권번호");
			}
			
			if(chkCnt > 1) { // 체크박스가 1개 이상 발견일 때
				if(tmpConNum == fv_targetDs.getColumn(i, "증권번호")) { // 처음 체크박스 발견 때의 증권번호와 동일한지 확인
					sameCnt = sameCnt + 1;
				} else {
					// 같지 않으면, 합산 금액 초기화 및 증권번호 변수 다시 설정
					sameCnt = 0;
					
					tmpPrice1 = 0;
					tmpPrice2 = 0;
					tmpPrice3 = 0;
					tmpPrice4 = 0;
					tmpPrice5 = 0;
					tmpConNum = fv_targetDs.getColumn(i, "증권번호");
				}
			}
			
			if(fv_targetDsTxt == "ds_longNewCon") {   /// 신계약
				price1 = parseInt(fv_targetDs.getColumn(i, "보험료"));
				price2 = parseInt(fv_targetDs.getColumn(i, "월납환산P"));
				price3 = parseInt(Math.round(fv_targetDs.getColumn(i, "환산성적"), 1));
				price4 = parseInt(fv_targetDs.getColumn(i, "보험가입금액"));			
				price5 = parseInt(fv_targetDs.getColumn(i, "실보험료"));
				
				if(Base.isNumber(price1)) {
					tmpPrice1 = tmpPrice1 + price1;
				}
				
				if(Base.isNumber(price2)) {
					tmpPrice2 = tmpPrice2 + price2;
				}
				
				if(Base.isNumber(price3)) {
					tmpPrice3 = tmpPrice3 + price3;
				}
				
				if(Base.isNumber(price4)) {
					tmpPrice4 = tmpPrice4 + price4;
				}
				
				if(Base.isNumber(price5)) {
					tmpPrice5 = tmpPrice5 + price5;
				}
				
				if(sameCnt > 0) {
					if(chkCnt > 1) {
					
						// KB손보 납입방법 중복건에 대해 보험료가 큰쪽의 값을 설정
						if ( sISRcode == 'ISR201'){
							if(price1 > (price1 - tmpPrice1)) {
								tmpNapbang = fv_targetDs.getColumn(i - 1, "납입방법");
							} else {
								tmpNapbang = fv_targetDs.getColumn(i, "납입방법");
							}
					
							fv_targetDs.setColumn(i - 1, "납입방법", tmpNapbang);
							fv_targetDs.setColumn(i, "납입방법", tmpNapbang);
						}
						
						
						fv_targetDs.setColumn(i - 1, "보험료", 0);
						fv_targetDs.setColumn(i, "보험료", tmpPrice1);
						
						fv_targetDs.setColumn(i - 1, "월납환산P", 0);
						fv_targetDs.setColumn(i, "월납환산P", tmpPrice2);
						
						fv_targetDs.setColumn(i - 1, "환산성적", 0);
						fv_targetDs.setColumn(i, "환산성적", tmpPrice3);
						
						fv_targetDs.setColumn(i - 1, "보험가입금액", 0);
						fv_targetDs.setColumn(i, "보험가입금액", tmpPrice4);
						
						fv_targetDs.setColumn(i - 1, "실보험료", 0);
						fv_targetDs.setColumn(i, "실보험료", tmpPrice5);
					} else {
						fv_targetDs.setColumn(i, "보험료", 0);
						fv_targetDs.setColumn(i, "월납환산P", 0);
						fv_targetDs.setColumn(i, "환산성적", 0);
						fv_targetDs.setColumn(i, "보험가입금액", 0);
						fv_targetDs.setColumn(i, "실보험료", 0);
					}
				} else {
					fv_targetDs.setColumn(i, "보험료", 0);
					fv_targetDs.setColumn(i, "월납환산P", 0);
					fv_targetDs.setColumn(i, "환산성적", 0);
					fv_targetDs.setColumn(i, "보험가입금액", 0);
					fv_targetDs.setColumn(i, "실보험료", 0);
				}
			} else {
				price1 = parseInt(fv_targetDs.getColumn(i, "보험료"));
				price5 = parseInt(fv_targetDs.getColumn(i, "실보험료"));
				
				if(Base.isNumber(price1)) {
					tmpPrice1 = tmpPrice1 + price1;
				}
				if(Base.isNumber(price5)) {
					tmpPrice5 = tmpPrice5 + price5;
				}
				
				if(sameCnt > 0) {
					if(chkCnt > 1) {
											
						fv_targetDs.setColumn(i - 1, "보험료", 0);
						fv_targetDs.setColumn(i, "보험료", tmpPrice1);
						
						fv_targetDs.setColumn(i - 1, "실보험료", 0);
						fv_targetDs.setColumn(i, "실보험료", tmpPrice5);
						
						/*
							영수일을 가장 최근것으로 셋팅하기 위해
							현재 열의 바로 윗 열에 있는 영수일과 현재 열의 영수일을 비교하여
							영수일이 제일 큰 값으로 셋팅
						*/
						if(fv_targetDs.getColumn(i - 1, "영수일") > fv_targetDs.getColumn(i, "영수일")) {
							tmpReceiptDate = fv_targetDs.getColumn(i - 1, "영수일");
						} else {
							tmpReceiptDate = fv_targetDs.getColumn(i, "영수일");
						}
					} else {
						fv_targetDs.setColumn(i, "보험료", 0);
						fv_targetDs.setColumn(i, "실보험료", 0);
					}
					
					fv_targetDs.setColumn(i, "영수일", tmpReceiptDate);
				} else {
					fv_targetDs.setColumn(i, "보험료", 0);
					fv_targetDs.setColumn(i, "실보험료", 0);
				}
			}
		} else {
			sameCnt = 0;
			chkCnt = 0;
			tmpReceiptDate = "";
			
			tmpPrice1 = 0;
			tmpPrice2 = 0;
			tmpPrice3 = 0;
			tmpPrice4 = 0;
			tmpPrice5 = 0;
		}
	}
	
	// 합산 처리 후 데이터의 체크를 없앰
	for(var i = 0; i < icnt; i++) {
		if(fv_targetDs.getColumn(i, "체크") == "1") {
			fv_targetDs.setColumn(i, "체크", "0");
			fv_targetDs.setColumn(i, "증권번호중복여부", "N");
		}
	}
	
	// 보험료가 0으로 된 계약건은 삭제(사실상 계약취소된 건을 삭제하는 것)
	for(var i = icnt; i >= 0; i--) {
		if(fv_targetDs.getColumn(i, "보험료") == "0") {
			fv_targetDs.deleteRow(i);
		}
		
	}
	
	//trace(fv_targetDs.saveXML());
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
}

// 증권번호 중복체크 표시 제거
function Tab00_tabpage1_btn_chkConNumDel_onclick(obj:Button,  e:ClickEventInfo) {
	var icnt = fv_targetDs.getRowCount();
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
	
	for(var i = 0; i < icnt; i++) {
		fv_targetDs.setColumn(i, "체크", "0");
		fv_targetDs.setColumn(i, "증권번호중복여부", "N");
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
}


// 추출 리스트 선택한 Column 내용 삭제
function Tab00_tabpage1_btn_delCol_onclick(obj:Button,  e:ClickEventInfo) {
	if(comSys.showMsg("'" + fv_outHeadName + "' 항목의 데이터를 삭제하시겠습니까?", "Q")) {
		fv_outputGrd.redraw(false);
		fv_targetDs.enableevent = false;
	
		for(var i = 0; i < fv_targetDs.rowcount; i++) {
			fv_targetDs.setColumn(i, fv_outBodyName, "");
		}
		
		fv_outputGrd.redraw(true);
		fv_targetDs.enableevent = true;
		
		fnc_outputClickReset();
	}
}

// 추출 리스트 선택 초기화
function Tab00_tabpage1_btn_selectReset_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_outputClickReset();
}

// 추출 리스트에서 체크한 건만 삭제
function Tab00_tabpage1_btn_delChkOutList_onclick(obj:Button,  e:ClickEventInfo) {
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;

	for(var i = fv_targetDs.rowcount; i >= 0; i--) {
		if(fv_targetDs.getColumn(i, "체크") == "1") {
			fv_targetDs.deleteRow(i);
		}
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
}

// 추출 리스트 전체 체크 및 해제
function exGrid_longNewCon_onheadclick(obj:Grid, e:GridClickEventInfo) {
	var chkVal, ds;
	var setVal = "";
	
	if(e.cell == 0 && e.col == 0) {
		chkVal = obj.getCellProperty("Head", 0, "text");
	
		if(chkVal == "1") {
			setVal = "1";
		} else {
			setVal = "0";
		}
		
		ds = obj.binddataset;
		
		obj.redraw(false);
		ds.enableevent = false;
		
		for(var i = 0; i < ds.rowcount; i++) {
			ds.setColumn(i, "체크", setVal);
		}
		
		obj.redraw(true);
		ds.enableevent = true;
	}
}


// 추출 리스트 확대 / 축소
function Tab00_tabpage1_btn_zoom_onclick(obj:Button,  e:ClickEventInfo) {
	var edtZoom = Tab00.tabpage1.edt_zoom;
	
	if(edtZoom.value == "N") {
		Tab00.tabpage1.div_search00.visible = false;
		Tab00.tabpage1.btn_openSelOpt.visible = false;
	
		Tab00.tabpage1.st_STitle.position2 = "absolute l:0 w:190 t:9.9% h:19";
		Tab00.tabpage1.sta_upGridListCnt.position2 = "absolute l:87 w:111 t:9.9% h:19";
		Tab00.tabpage1.btn_zoom.position2 = "absolute r:0 w:75 t:9.9% h:19";
		Tab00.tabpage1.btn_zoom.text = "원래대로";
		fv_outputGrd.position2 = "absolute l:0 r:0 t:12.84% h:86.8%";
		
		edtZoom.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.visible = true;
		Tab00.tabpage1.btn_openSelOpt.visible = true;
	
		Tab00.tabpage1.st_STitle.position2 = "absolute l:0 w:190 t:66.87% h:19";
		Tab00.tabpage1.sta_upGridListCnt.position2 = "absolute l:87 w:111 t:66.87% h:19";
		Tab00.tabpage1.btn_zoom.position2 = "absolute r:0 w:44 t:63.45% h:48";
		Tab00.tabpage1.btn_zoom.text = "크게\n보기";
		fv_outputGrd.position2 = "absolute l:0 r:0 t:70.17% h:29.46%";
		
		edtZoom.value = "N";
	}
}


// 보유계약 업로드 선택 체크
function Tab00_tabpage1_Div00_chk_optAll_onclick(obj:CheckBox,  e:ClickEventInfo) {
	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

	fn_setChgUploadChkUI(obj.value);

	fv_arg = "업로드구분="		+ uGubun;
	fv_arg += " 계약구분="		+ cGubun;
	fv_arg += " 보험사코드="		+ insureCD;
	fv_arg += " 반영여부="		+ obj.value;
	fv_arg += " 등록사원코드="	+ gv_userId;

	fsp_clear();
	fsp_addSingle("10.metlife/contract:ContractUpload_conKeepAppOption_u", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""					// outDs
		, fv_arg				// args 
		, ""
		, false
	);
}

// 보유계약 업로드 선택 옵션 (계약상태 관련) onclick Event
function Tab00_tabpage1_Div00_chk_conStateOpt_onclick(obj:CheckBox,  e:ClickEventInfo) {
	var chkTxt = obj.text;
	var chkVal = obj.value;
	
	fn_setChgUploadConStateChkUI(obj.value);
	
	fv_arg = "업로드구분="		+ uGubun;
	fv_arg += " 계약구분="		+ cGubun;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " 반영여부="		+ chkVal;
	fv_arg += " 등록사원코드="	+ gv_userId;

	fsp_clear();
	fsp_addSingle("10.metlife/contract:ContractUpload_conKeepAppOption_i2", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""					// outDs
		, fv_arg				// args 
		, ""
		, false
	);
}

// 보유계약 업로드 선택 옵션 onclick Event
function Tab00_tabpage1_Div00_chk_opt_onclick(obj:CheckBox,  e:ClickEventInfo) {
	var chkTxt = obj.text;
	var chkVal = obj.value;

	uGubun		= Tab00.tabpage1.div_search.cbo_conGubun.value;
	cGubun		= "장기";////Tab00.tabpage1.div_search.rdo_conGubun2.value;
	insureCD	= Tab00.tabpage1.div_search.Combo00.value;

	fv_arg = "업로드구분="		+ uGubun;
	fv_arg += " 계약구분="		+ cGubun;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " 컬럼명="		+ chkTxt;
	fv_arg += " 반영여부="		+ chkVal;
	fv_arg += " 등록사원코드="	+ gv_userId;

	fsp_clear();
	fsp_addSingle("10.metlife/contract:ContractUpload_conKeepAppOption_i", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""					// outDs
		, fv_arg				// args 
		, ""
		, false
	);
}


// 엑셀 Dataset 변경 시
function ds_RAW_data_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	var chaRowCnt;
	var chkEvent = false;

	Tab00.tabpage1.sta_exGridListCnt.text = comSys.getGridRowCntText(obj);
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
	
	if(e.reason == "20") { // 행 삭제 액션일 경우
		fv_targetDs.deleteRow(fv_targetDs.rowcount);
		
		chkEvent = true;
	} else if(e.reason == "31" || e.reason == "41") { // 필터 액션일 경우
		if(obj.rowcount == 0 || fv_targetDs.rowcount == obj.rowcount - 1) {
			chkEvent = false;
		} else {
			fv_targetDs.filter("");
			chkEvent = true;
		
			if(fv_targetDs.rowcount < obj.rowcount - 1) {
				chaRowCnt = obj.rowcount - fv_targetDs.rowcount;
				
				for(var i = chaRowCnt; i >= 0; i--) {
					fv_targetDs.filterRow(i);
				}
			} else if(fv_targetDs.rowcount > obj.rowcount - 1) {
				chaRowCnt = fv_targetDs.rowcount - obj.rowcount;
			
				for(var i = chaRowCnt; i >= 0; i--) {
					fv_targetDs.filterRow(i);
				}
			}
		}
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	// 데이터 추출을 이미 한 상태에서 엑셀(원본) 데이터에 Row 변경 사항 발생 시 안내 메시지 띄우기
	// 업로드 저장 버튼 활성화 여부로 체크
	if(chkEvent == true) {
		// 패턴 추출한 상태일 때만..
		if(fv_outPutPattern) {
			comSys.showMsg("엑셀(원본) 데이터에 변경 사항이 발생하였습니다. 패턴 추출을 다시 진행해주세요.", "I");
		}
	}
}

// 장기신계약 Dataset 변경 시
function ds_longNewCon_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

// 장기보유계약 Dataset 변경 시
function ds_longKeepCon_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

// 장기보유계약(선택) Dataset 변경 시
function ds_longSelKeepCon_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

// 일반신계약 Dataset 변경 시
function ds_basicNewCon_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

// 계약상태변경 Dataset 변경 시
function ds_conState_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 1 이벤트 영역 끝 */

/* Tabpage 3 이벤트 영역 시작 */
// 업로드 구분 변경 시 (계약일자 조회 조건 변경함 -> 보유계약 선택 시 계약시작일자(From) 부분 공백 만드는 것 때문)
function Tab00_tabpage3_div_search_cbo_conGubun_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fnc_chgGrid("Y");
}

// 계약 구분 변경 시 (계약일자 조회 조건 변경 안함)
function Tab00_tabpage3_div_search_rdo_conGubun2_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_chgGrid("N");
}

// 모집인 조회
function div_search_btn_09_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("RECSAWON_CD", "RECSAWON_NM");
}

// 모집인 조회 입력 초기화
function Tab00_tabpage3_div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("RECSAWON_CD", "RECSAWON_NM");
}

// 수금인 조회
function div_search_btn_00_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("COLSAWON_CD", "COLSAWON_NM");
}

// 수금인 조회 입력 초기화
function Tab00_tabpage3_div_search_btn_initCollectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("COLSAWON_CD", "COLSAWON_NM");
}

// 관리인 조회
function Tab00_tabpage3_div_search_btn_schManageFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("MNGSAWON_CD", "MNGSAWON_NM");
}

// 관리인 조회 입력 초기화
function Tab00_tabpage3_div_search_btn_initManageFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("MNGSAWON_CD", "MNGSAWON_NM");
}

// 보험사 구분 선택
function Tab00_tabpage3_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	if(obj.value <> "") {
		ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + obj.value + "'");
	} else {
		ds_insure2.filter("STR_RELATION2 != ''");
	}
}

// 보험사 콤보 변경 시
function Tab00_tabpage3_div_search_cbo_insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	var matchNM = Tab00.tabpage3.div_search00.cbo_match.value;
	
	    Tab00.tabpage3.div_search00.cbo_match.index=0;
	
    	Tab00.tabpage3.div_search00.btn_openBJ.enable = false;
		Tab00.tabpage3.div_search00.btn_openSA.enable = false; 
		Tab00.tabpage3.div_search00.btn_openCT.enable = false;
		Tab00.tabpage3.div_search00.btn_openMatch.enable = false;
		
	
	if(matchNM == 'BJ') {
		Tab00.tabpage3.div_search00.btn_openBJ.enable = true;
	} else {
		Tab00.tabpage3.div_search00.btn_openBJ.enable = false;
	}
}


// 비매칭항목 선택 시
function Tab00_tabpage3_div_search00_cbo_match_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	var matchNM = Tab00.tabpage3.div_search00.cbo_match.value;
	
	fn_searchMatch();
	
	if(matchNM == "BJ") {
		Tab00.tabpage3.div_search00.btn_openBJ.enable = true;
		Tab00.tabpage3.div_search00.btn_openSA.enable = false; 
		Tab00.tabpage3.div_search00.btn_openCT.enable = false;
		Tab00.tabpage3.div_search00.btn_openMatch.enable = false;
	}
	
	else if (matchNM == "HU"){
	     Tab00.tabpage3.div_search00.btn_openSA.enable = true;
	     Tab00.tabpage3.div_search00.btn_openBJ.enable = false;
	     Tab00.tabpage3.div_search00.btn_openCT.enable = false;
	     Tab00.tabpage3.div_search00.btn_openMatch.enable = false;
	} else if (matchNM == "CT"){  // 계약상태
	     Tab00.tabpage3.div_search00.btn_openSA.enable = false;
	     Tab00.tabpage3.div_search00.btn_openBJ.enable = false;
	     Tab00.tabpage3.div_search00.btn_openCT.enable = true;
	     Tab00.tabpage3.div_search00.btn_openMatch.enable = false;
	     
	} else if (matchNM == "NB") { // 납입방법
		Tab00.tabpage3.div_search00.btn_openBJ.enable = false;
		Tab00.tabpage3.div_search00.btn_openSA.enable = false; 
		Tab00.tabpage3.div_search00.btn_openCT.enable = false;
		Tab00.tabpage3.div_search00.btn_openMatch.enable = true;
 
	} else  { 
		Tab00.tabpage3.div_search00.btn_openBJ.enable = false;
		Tab00.tabpage3.div_search00.btn_openSA.enable = false; 
		Tab00.tabpage3.div_search00.btn_openCT.enable = false;
		Tab00.tabpage3.div_search00.btn_openMatch.enable = false;
	}
}

// 해당 선택 값 매칭 안되는 것 조회
function Tab00_tabpage3_div_search00_btn_searchMatch_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchMatch();
}

// 매칭작업
function Tab00_tabpage3_div_search00_btn_openMatch_onclick(obj:Button,  e:ClickEventInfo) {
	fn_workMatch();
}


// 체크
function Tab00_tabpage3_grd_onheadclick(obj:Grid, e:GridClickEventInfo) {
	var chkVal = obj.getCellProperty("Head", 0, "text");
	var setVal = "";
	
	if(chkVal == "1") {
		setVal = "1";
	} else {
		setVal = "0";
	}
	
	var ds = obj.binddataset;
	
	obj.redraw(false);
	ds.enableevent = false;
	
	for(var i = 0; i < ds.rowcount; i++) {
		ds.setColumn(i, "체크", setVal);
	}
	
	obj.redraw(true);
	ds.enableevent = true;
}

// 체크된 리스트만 삭제
function Tab00_tabpage3_btn_delList_onclick(obj:Button,  e:ClickEventInfo) {
	fv_schGrd.redraw(false);
	fv_schDs.enableevent = false;

	for(var i = fv_schDs.rowcount; i >= 0; i--) {
		if(fv_schDs.getColumn(i, "체크") == "1") {
			fv_schDs.deleteRow(i);
		}
	}
	
	fv_schGrd.redraw(true);
	fv_schDs.enableevent = true;
}

// 전체 삭제
function Tab00_tabpage3_btn_delListAll_onclick(obj:Button,  e:ClickEventInfo) {
	fv_schDs.deleteAll();
}


// 장기신계약 업로드 결과 조회 리스트 변경 시
function ds_conNewLongList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

function ds_conNewLongList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage3.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 장기보유계약 업로드 결과 조회 리스트 변경 시
function ds_conKeepLongList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

function ds_conKeepLongList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage3.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 일반계약 업로드 결과 조회 리스트 변경 시
function ds_conBasicList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

function ds_conBasicList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage3.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 계약상태 업로드 결과 조회 리스트 변경 시
function ds_conStateList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

function ds_conStateList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage3.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 3 이벤트 영역 끝 */


/* Tabpage 4 이벤트 영역 시작 */
// 보험사 구분 선택
function Tab00_tabpage4_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	if(obj.value <> "") {
		ds_insure3.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + obj.value + "'");
	} else {
		ds_insure3.filter("STR_RELATION2 != ''");
	}
}

// 업로드 구분 변경 시
function Tab00_tabpage4_div_search_cbo_conGubun_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fnc_chgUI();
}

// 계약 구분 변경 시
function Tab00_tabpage4_div_search_rdo_conGubun2_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_chgUI();
}


// 업로드통계조회 Dataset 변경 시
function ds_uploadLog_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 4 이벤트 영역 끝 */

function Tab00_tabpage3_div_search00_btn_openSA_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs, rtn;
	var rdoVal, fpGbn;
	var sISR = Tab00.tabpage3.div_search.cbo_insure.value;
	var theCheck = true;
	
	rdoVal = Tab00.tabpage3.div_search00.cbo_match.value;
			
	if(sISR == "" || sISR == "ISR100" || sISR == "ISR200") {
		comSys.showMsg("보험사를 선택하세요!","E");
		return;
	}
	/*		
	if(BJMatchDone == false) {
		if(comSys.showMsg(" 보종 매칭 작업이 안되었습니다. 매칭을 한 후 보종작업을 진행하세요! \n\n " +
							" 매칭작업을 하지 않고 보종작업을 하는 경우 [상품보종관리] 의 값이 여기서 작업한 값으로 변경됩니다!! \n\n" +
							" 그래도 보종작업을 하시겠습니까?","Q")) {
			theCheck = true;
		}
	} else if(BJMatchDone == true) {
		theCheck = true;
	}
	*/
	if(theCheck == true) {
		oArgs = {
				pv_sDataSet:fv_schDs
				, pv_sInsuCd:Tab00.tabpage3.div_search.cbo_insure.value
				, pv_sConGbn:Tab00.tabpage3.div_search.rdo_conGubun2.value
				, pv_uplGbn:Tab00.tabpage3.div_search.cbo_conGubun.value  // 업로드 구분, 신계약 / 보유계약..
				, pv_sFPGbn:fpGbn
			};
							
		rtn = comSys.openPopup("Contract::ContractUpload_SayounginMatch.xfdl", "ContractUpload_SayounginMatch", oArgs);
	}
}

function Tab00_tabpage1_div_search_btn_minus_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_setDay(-1);
}

function Tab00_tabpage1_div_search_btn_plus_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_setDay(1);
}

function Tab00_tabpage4_grd_conLongList_oncellclick(obj:Grid, e:GridClickEventInfo)
{
 
	             
			var wrkDate  = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"기준일자");
			var upGbn    = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분");
			var chGbn    = Tab00.tabpage4.div_search.rdo_conGubun2.value;  // 접수상태
			var conYN    = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"계약반영여부");
			var insureCD = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"보험사코드");
			        
			 
				
	if (e.col == 6){ // 초기화,....
	
	    var delGbn = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분");
	       // 신계약 , 보유  => 둘다 삭제처리 
	   // if(ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분")!="신계약")
	   // { 
	       // 초기화...
	       if(comSys.showMsg(" ["+delGbn+ "] 업로드된 계약을  초기화(삭제) 하시겠습니까?", "Q")) { 
			     
			    ds_tab4_dtl.clearData();
			     
			    fv_arg = "구분=d";	 
				fv_arg += " 작업일자="		+ wrkDate;
				fv_arg += " 업로드구분="	+ upGbn;
				fv_arg += " 접수상태="		+ chGbn;
				fv_arg += " 계약반영여부="	+ comSys.transNullToEmpty(conYN);
				fv_arg += " 보험사코드="	+ insureCD;
				
				//trace(fv_arg);  // 구분=d 작업일자=20200417 업로드구분=보유계약 접수상태=0 계약반영여부=N 보험사코드=ISR103
				 
				
				 fsp_clear();
				 fsp_addSingle("10.metlife/contract:ContractUpload_log_d", "", 0, "N");
				 // 서버 호출 
				 fsp_callService(
					""
					, ""
					, "ds_input="
					, ""		// outDs
					, fv_arg 
					, "fn_afterSearchTab4_del"
					, false
				 );
			   }
	   // }
	}
	else if (e.col == 7){   
	
	  if( upGbn =='보유계약'){
	    if(ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분")!="신계약")
	    { 
	        ds_tab4_dtl.clearData(); 
			
	            fv_arg = "구분=c";	 
				fv_arg += " 작업일자="		+ wrkDate;
				fv_arg += " 업로드구분="	+ upGbn;
				fv_arg += " 접수상태="		+ chGbn;
				fv_arg += " 계약반영여부="	+ conYN;
				fv_arg += " 보험사코드="	+ insureCD;
	 
	            fsp_clear();
				fsp_addSearch("10.metlife/contract:ContractUpload_log_s2", false);
				// connect the server 
				fsp_callService(
					""
					, ""
					, "ds_input="						// inDs
					, "ds_tab4_dtl=ds_output"				// outDs
					, fv_arg 
					, "fn_afterSearchTab4"			    // callback
					, false
					, false
					, false 
				);
	    }
	   }
	}
	else if (e.col == 8){  // 원수사미매칭건 삭제버튼..
	
	    if(ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분")!="신계약")
	    { 
	         // 초기화...
	       if(comSys.showMsg(" 미매칭된 보유계약을  [삭제] 하시겠습니까?", "Q")) { 
			     
			    ds_tab4_dtl.clearData();
			     
			    fv_arg = "구분=e";	 
				fv_arg += " 작업일자="		+ wrkDate;
				fv_arg += " 업로드구분="	+ upGbn;
				fv_arg += " 접수상태="		+ chGbn;
				fv_arg += " 계약반영여부="	+ conYN;
				fv_arg += " 보험사코드="	+ insureCD;
				
				 fsp_clear();
				 fsp_addSingle("10.metlife/contract:ContractUpload_log_d", "", 0, "N");
				 // 서버 호출 
				 fsp_callService(
					""
					, ""
					, "ds_input="
					, ""		// outDs
					, fv_arg 
					, "fn_afterSearchTab4_del2"
					, false
				 );
			   }
	    } 
	}
	 else  { // 업로드 상세리스트 불러오기...
	         
	           ds_tab4_dtl.clearData(); 
			
	            fv_arg = "구분=s";	 
				fv_arg += " 작업일자="		+ wrkDate;
				fv_arg += " 업로드구분="	+ upGbn;
				fv_arg += " 접수상태="		+ chGbn;
				fv_arg += " 계약반영여부="	+ conYN;
				fv_arg += " 보험사코드="	+ insureCD;
	
	            fsp_clear();
				fsp_addSearch("10.metlife/contract:ContractUpload_log_s2", false);
				// connect the server 
				fsp_callService(
					""
					, ""
					, "ds_input="						// inDs
					, "ds_tab4_dtl=ds_output"				// outDs
					, fv_arg 
					, "fn_afterSearchTab4"			    // callback
					, false
					, false
					, false 
				);
	}
	 
}
function fn_afterSearchTab4(ErrorCode, ErrorMsg) {
	Tab00.tabpage4.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab4_dtl);
	ds_tab4_dtl.rowposition = -1;
}

function fn_afterSearchTab4_del(ErrorCode, ErrorMsg) {
	Tab00.tabpage4.sta_gridListCnt00.text = 0
	
	if(ErrorCode > 0) {
		comSys.showMsg(" 계약 삭제(초기화)시 오류가 발생 되었습니다 !", "W", ["저장"]);
	} else {
		comSys.showMsg("요청하신 계약이 삭제(초기화) 되었습니다 !", "I");
		fn_search();
	}
		
}
function fn_after_ds_his(ErrorCode, ErrorMsg) { 
	ds_his.rowposition = -1;
}
 
function Tab00_tabpage4_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	    tagetGrid = Tab00.tabpage4.exGrid00;
		targetTitle = "계약업로드 리스트"; 
		
		comSys.exportExcel2(tagetGrid, targetTitle, "Sheet1", false);
}

function Tab00_tabpage1_div_search00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	 var conMonth = Tab00.tabpage1.cp_monthCal.getData();
	var rowConDate = "";
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;

	for(var i = fv_targetDs.rowcount; i >= 0; i--) {
		if(fv_targetDsTxt == "ds_basicNewCon") {
			rowConDate = String(fv_targetDs.getColumn(i, "영수일"));
		} else {
			rowConDate = String(fv_targetDs.getColumn(i, "계약일자"));
		}
		
		if(comSys.transNullToEmpty(rowConDate) != "") {
			rowConDate = rowConDate.replace("-", "");
			rowConDate = rowConDate.replace(".", "");
			rowConDate = rowConDate.replace("/", "");
			rowConDate = rowConDate.substring(0, 6);
		}
	
		if( conMonth != rowConDate 
			|| comSys.transNullToEmpty(rowConDate) == ""
			|| rowConDate == "000000") {
			fv_targetDs.deleteRow(i);
		}
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	alert( "[ " +conMonth+ " ] 년월의 신계약 자료만 추출되었습니다. => 업로드 저장 을 눌러 업로드 하세요! " );
	
}


// 엑셀 리스트에서 => 계약당월자료만 가져오기....
function fnc_getFilterThisMonth() {

	Tab00.tabpage1.exGrid01.redraw(false);
	ds_RAW_data.enableevent = false;
	
	chkFilterApply = false;

	var colTit = "";
	var colMatchTit = "";
	
	var colID = "";
	var colID2 = "";
	var colIDVal2 = "";
	
	var opSign = "";
	var filterStr = "";
	
	var rYN, rType, rCol, rCal, rVal, rGbn, rBAGbn, rNum;
	
	var cnt = 0;

	/*
	 * 1) 적용 조건 
	 * 3. 날짜 : 공식 모두를 사용
	 * -> 구분자 "^"가 들어갈 경우 입력된 2개의 대상값만 사용하고, 이 때는 공식 0, 1만 사용
	 *    0인 경우는 대상값 첫 번째와 두 번째 값에 포함된 값을 제거
	 *    1인 경우는 대상값 첫 번째와 두 번째 값에 포함되지 않은 값을 제거
	 * 4. 값비교 : 숫자나 날짜 유형의 값에만 적용되고, 공식 모두를 사용.
	 * -> 대상값에는 컬럼명에 해당하는 값과 비교할 컬럼명을 넣는다. 구분자 "^"값은 사용하지 않는다.
	 
	 */
	// 제거옵션에 따라 엑셀 리스트 제거
	for(var opt = 0; opt < ds_removeOption.rowcount; opt++) {
		rYN		= ds_removeOption.getColumn(opt, "사용여부");
		rType	= ds_removeOption.getColumn(opt, "제거유형");
		rCol	= ds_removeOption.getColumn(opt, "컬럼명");
		rCal	= ds_removeOption.getColumn(opt, "제거공식");
		rVal	= ds_removeOption.getColumn(opt, "제거값");
		
		// 해당 옵션은 한 컬럼에서 필요한 값만 가져오고자 할 때 사용됨
		rGbn	= ds_removeOption.getColumn(opt, "자릿수구분");
		rBAGbn	= ds_removeOption.getColumn(opt, "자릿수앞뒤구분");
		rNum	= ds_removeOption.getColumn(opt, "자릿수");
		
		//trace(rYN + ' ' + rType + ' ' + rCol + ' ' + rCal + ' ' + rVal + ' ' + rGbn + ' ' + rBAGbn + ' ' + rNum);
	
		if(rYN == "1") {
			chkFilterApply = true;
		
			for(var j = 0; j < ds_RAW_data.colcount; j++) {
				// 2019.05.31 첫번째 타이틀 영역이 띄어쓰기가 있는 경우가 존재하여 강제 공백 제거
				ds_RAW_data.setColumn(0, "Column" + j, String(ds_RAW_data.getColumn(0, "Column" + j)).trim());
			
				colTit = String(ds_RAW_data.getColumn(0, "Column" + j));
				colTit = colTit.trim();
				
				//trace(colTit);
			
				if(colTit == rCol) {
					colID = "Column" + j;
					
					if(cnt == 0) {
						filterStr += "(" + colID + " == '" + rCol + "') || ";
					} else {
						filterStr += " && ";
					}
					
					filterStr += "(";
										
					switch(rType) {
						case "문자" :
							if(rVal.indexOf("^") > -1) {
								arrRval = rVal.split("^");
								
								for(var arr = 0; arr < arrRval.length; arr++) {
									switch(rCal) {
										case "==" : opSign = "||"; break;
										case "!=" : opSign = "&&"; break;
									}
								
									if(arr > 0) {
										filterStr += " " + opSign + " ";
									}
									
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + arrRval[arr] + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + arrRval[arr] + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + arrRval[arr] + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + arrRval[arr] + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " '" + arrRval[arr] + "'";
									}
								}
							} else {
								if(rVal == "공란" || rVal == "공백") {
									switch(rCal) {
										case "==" : opSign = "||"; break;
										case "!=" : opSign = "&&"; break;
									}
									
									filterStr += "String(" + colID + ").trim() " + rCal + " '' " + opSign + " " + colID + " " + rCal + " null";
								} else {
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " '" + rVal + "'";
									}
								}
							}
							
							break;
							
						case "숫자" :
							filterStr += colID + " " + rCal + " " + rVal;
							break;
							
						case "날짜" :
							if(rVal.indexOf("^") > -1) { // 날짜는 콤마(,)가 들어갈 경우 2개의 날짜만 입력받아 비교처리
								arrRval = rVal.split("^");
								
								if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
									if(rGbn == "사용") {
										if(rBAGbn == "앞") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(0, " + rNum + ").trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(0, " + rNum + ").trim() > '" + arrRval[1] + "'";
													break;
											}
										} else if(rBAGbn == "뒤") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() > '" + arrRval[1] + "'";
													break;
											}
										}
									} else if(rGbn == "제거") {
										if(rBAGbn == "앞") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() > '" + arrRval[1] + "'";
													break;
											}
										} else if(rBAGbn == "뒤") {
											switch(rCal) {
												case "==" :
													filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() >= '" + arrRval[0] + "' && String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() <= '" + arrRval[1] + "'";
													break;
												case "!=" :
													filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() < '" + arrRval[0] + "' || String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() > '" + arrRval[1] + "'";
													break;
											}
										}
									}
								} else {
									switch(rCal) {
										case "==" : filterStr += "String(" + colID + ").trim() >= '" + arrRval[0] + "' && " + colID + " <= '" + arrRval[1] + "'"; break;
										case "!=" : filterStr += "String(" + colID + ").trim() < '" + arrRval[0] + "' || " + colID + " > '" + arrRval[1] + "'"; break;
									}
								}
							} else {
								if(rVal == "공란" || rVal == "공백") {
									switch(rCal) {
										case "==" : opSign = "||"; break;
										case "!=" : opSign = "&&"; break;
									}
									
									filterStr += "String(" + colID + ").trim() " + rCal + " '' " + opSign + " " + colID + " " + rCal + " null";
								} else {
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + rVal + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + rVal + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " '" + rVal + "'";
									}
								}
							}
						
							break;
							
						case "값비교" :
							for(var eCol = 0; eCol < ds_RAW_data.colcount; eCol++) {
								colMatchTit = String(ds_RAW_data.getColumn(0, "Column" + eCol));
								colMatchTit = colMatchTit.trim();
							
								if(colMatchTit == rVal) {
									colID2 = "Column" + eCol;
									
									filterStr += "(String(" + colID + ").trim() == '' || String(" + colID + ").trim() == null || String(" + colID + ").trim() == '0' || String(" + colID + ").trim() == '00000000' || String(" + colID + ").trim() == '0000-00-00') || ";
									
									if(comSys.transNullToEmpty(rGbn) != "" && comSys.transNullToEmpty(rBAGbn) != "" && rNum > 0) {
										if(rGbn == "사용") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(0, " + rNum + ").trim() " + rCal + " '" + colID2 + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(String(" + colID + ").length - " + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + colID2 + "'";
											}
										} else if(rGbn == "제거") {
											if(rBAGbn == "앞") {
												filterStr += "String(" + colID + ").substring(" + rNum + ", String(" + colID + ").length).trim() " + rCal + " '" + colID2 + "'";
											} else if(rBAGbn == "뒤") {
												filterStr += "String(" + colID + ").substring(0, String(" + colID + ").length - " + rNum + ").trim() " + rCal + " '" + colID2 + "'";
											}
										}
									} else {
										filterStr += "String(" + colID + ").trim() " + rCal + " " + colID2;
									}
								}
							}
							
							break;
					}
					
					filterStr += ")";
					
					//trace(filterStr);
					
					cnt = cnt + 1;
				}
			}
		} else { // end of if(rYN == "1")
			//chkFilterApply = false;
		} // end of if(rYN == "1") 의 else
	} // end of for
	
	//trace(filterStr);
	
	ds_RAW_data.filterstr = filterStr;
	
	Tab00.tabpage1.exGrid01.redraw(true);
	ds_RAW_data.enableevent = true;
}

function Tab00_tabpage3_div_search00_btn_openMatch00_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var oArgs, rtn;
	var rdoVal, fpGbn;
	var sISR = Tab00.tabpage3.div_search.cbo_insure.value;
	var theCheck = true;
	
	rdoVal = Tab00.tabpage3.div_search00.cbo_match.value;
			
	if(sISR == "" || sISR == "ISR100" || sISR == "ISR200") {
		comSys.showMsg("보험사를 선택하세요!","E");
		return;
	}
	/*		
	if(BJMatchDone == false) {
		if(comSys.showMsg(" 보종 매칭 작업이 안되었습니다. 매칭을 한 후 보종작업을 진행하세요! \n\n " +
							" 매칭작업을 하지 않고 보종작업을 하는 경우 [상품보종관리] 의 값이 여기서 작업한 값으로 변경됩니다!! \n\n" +
							" 그래도 보종작업을 하시겠습니까?","Q")) {
			theCheck = true;
		}
	} else if(BJMatchDone == true) {
		theCheck = true;
	}
	*/
	if(theCheck == true) {
		oArgs = {
				pv_sDataSet:fv_schDs
				, pv_sInsuCd:Tab00.tabpage3.div_search.cbo_insure.value
				, pv_sConGbn:Tab00.tabpage3.div_search.rdo_conGubun2.value
				, pv_uplGbn:Tab00.tabpage3.div_search.cbo_conGubun.value  // 업로드 구분, 신계약 / 보유계약..
				, pv_sFPGbn:fpGbn
			};
							
		rtn = comSys.openPopup("Contract::ContractUpload_ConStatMatch.xfdl", "ContractUpload_ConStatMatch", oArgs);
	}
}

function fn_getGS(){
    
    var insuCode = Tab00.tabpage1.div_search.Combo00.value; 
    
	fsp_clear();
	fsp_addSearch("contract:ContractUpload_pattern_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_GS_gbn=ds_patternList2"	// outDs
		, "업로드구분=계약수금동시반영 보험사코드="	+ insureCD
		, ""
		, true
	);
	
}
function Tab00_tabpage1_div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var confirmMSG = "계약과 수금자료 동시반영을 저장하시겠습니까?";
	 
	
	if(comSys.isDsUpdateChk(ds_GS_gbn)) {
		if(comSys.showMsg(confirmMSG, "Q")) {
			fsp_clear();
			fsp_addSave(
				  "10.metlife/contract:ContractUpload_pattern_i"	// insert
				, "10.metlife/contract:ContractUpload_pattern_i"	// update
				, ""	// delete
				, ""												// flag column 명
				, ""												// key sql id
				, 0													// key 증가 값
				, "" 
				, 0 
				, "N"												// 실행타입
			);
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_GS_gbn:U"							// inDs
				, ""												// outDs
				, "등록사원코드=" + gv_userId						// args
				, "fn_afterPatternSave"
				, false
			);
		}
	}
}
function fnc_payApplyDB() {
	var nMsg		= "";
	var stdMonth	= Tab00.tabpage2.div_search.cp_dayCal00.getData();
	var stdInsureNM	= Tab00.tabpage2.div_search.cbo_insure.text;
	var stdInsureCD	= Tab00.tabpage2.div_search.cbo_insure.value;
	
	if(stdInsureCD == "") {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		return;
	}

	fv_arg = "수금반영일자="		+ stdMonth;
	fv_arg += " 보험사코드="		+ stdInsureCD;
	fv_arg += " 등록사원코드="	+ gv_userId;
	
	nMsg += stdInsureNM + "의 " + stdMonth.substring(0, 4) + "년 " + stdMonth.substring(4, 6) + "월";
	nMsg += "\n수금 업로드 자료를 최종반영하시겠습니까?";

    
	if(comSys.showMsg(nMsg, "Q")) {
		fsp_clear();
		fsp_addMulti("10.metlife/contract:ContractUpload_pay_a", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"
			, ""		// outDs
			, fv_arg	// args 
			, "fn_afterPayApply"
			, false
		);
	}
} 

function Tab00_tabpage3_btn_excel_onclick(obj:Button,  e:ClickEventInfo)
{
   
   if (fv_schDs.rowcount == 0){
      alert("  리스트가 없습니다");
      return;
   }
   else {
     if(comSys.showMsg(" 엑셀 다운로드 하시겠습니까?", "Q")) {
 	   comSys.exportExcel2(fv_schGrd, "업로드리스트", "계약업로드_리스트", false);
 	 }
   }
}
