/********************************************************************************
 * Name			: CollectionUpload.xfdl
 * Title		: 업로드(수금)
 * Desc			: 수금 데이터 업로드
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
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 엑셀항목추가로, 추출자릿수가 맞지 않을경우. 체크값.
var fv_chkExcelNewColumn = true;
var fv_ePos = ""; 
var fv_fName = "";
var fv_outHeadName, fv_outBodyName;

// Shift Key 누른 상태인지, 아닌지를 체크하는 변수
var fv_chkShift = false;

// 탭 변경 시 조회 건수 대상 Text Obj 변수 설정
var fv_cntTxt;

// Tabpage 1(계약업로드)에 사용되는 전역변수 설정 - 구분 및 계약구분 변수 설정
var dGubun, insureCD, insureNM;
var fv_fspName, fv_fspName_del, fv_fspName_app;
var fv_arg, fv_targetDs, fv_targetDsTxt, fv_outputGrd;
var fv_callBackfnc, fv_callBackfnc_del, fv_callBackfnc_app;

// 필터옵션 적용 버튼을 눌렀는지 확인 여부
var chkFilterApply = false;

// Tabpage 3 및 4 (업로드결과조회 및 업로드통계조회)에 사용되는 전역변수 설정
var uSchGubun, cSchGubun;
var fv_schArg, fv_schDs, fv_schDsTxt;

var fv_iDatsetCnt_org = 0;
var fv_iDatsetCnt = 0;
var fv_iRowDisplayCnt = 0;
var fv_iProcCnt = 5000;		// DB에 한번에 올리는 처리건수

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
		{code:"IS01",	dsName:"ds_insure1",	selecttype:"S", targetObj:Tab00.tabpage1.div_search.Combo00}			// Tab page1 - 보험사
		,{code:"IS01",	dsName:"ds_insure4",	selecttype:"",	targetObj:Tab00.tabpage2.div_search.cbo_insure}			// Tab page2 - 보험사
		,{code:"IS139", dsName:"ds_IS139",      targetObj:Tab00.tabpage2.exGrid02, bindcolumn:"계약상태" ,edit:false}
		//,{code:"OG25",	dsName:"ds_org",		selecttype:"A", targetObj:Tab00.tabpage3.div_search.cbo_cdAuthority}	// Tab page3 - 조직
		//,{code:"IS01",	dsName:"ds_insure2",	selecttype:"A", targetObj:Tab00.tabpage3.div_search.cbo_insure}			// Tab page3 - 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode2(param);

	// 동적으로 조직콤보 갯수가 변경될때
	//Tab00.tabpage3.div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	//Tab00.tabpage3.div_search.exOrg_dept.SetDeptCode = fv_deptCode;		// 소속상위코드
	//Tab00.tabpage3.div_search.exOrg_dept.exFn_compoClear();				// 조직콤포넌트 초기화
	
	// 보험사코드 구분 필터 처리
	ds_insure1.filter("STR_RELATION2 == '' || STR_RELATION2 == 'L'");
	ds_insure4.filter("STR_RELATION2 == 'L'");
	
	/*
	if(Tab00.tabpage3.div_search.Radio00.value <> "") {
		ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + Tab00.tabpage3.div_search.Radio00.value + "'");
	} else {
		ds_insure2.filter("STR_RELATION2 != ''");
	}
	*/
	// 보험사정렬
	ds_insure1.updateSortGroup("S:+NO_SORT");
	//ds_insure2.updateSortGroup("S:+NO_SORT");
	ds_insure4.updateSortGroup("S:+NO_SORT");
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 전역 변수 설정
	dGubun = Tab00.tabpage1.div_search.rdo_ptGubun.value;
	insureCD = Tab00.tabpage1.div_search.Combo00.value;
	insureNM = Tab00.tabpage1.div_search.Combo00.text;
	
	fv_fspName = "ContractUpload_payUpload_i";
	fv_fspName_del = "ContractUpload_payUpload_d";
	fv_fspName_app = "ContractUpload_payUpload_a";

	fv_targetDs = ds_upload;
	fv_targetDsTxt = "ds_upload";
	
	fv_callBackfnc = "fn_afterPaySave";
	fv_callBackfnc_del = "fn_afterPayDelete";
	fv_callBackfnc_app = "fn_afterPayLogicApply";
	
	fv_cntTxt = Tab00.tabpage1.sta_upGridListCnt;
	fv_outputGrd = Tab00.tabpage1.exGrid_longPay;
	
	/* 2019.03.21 MetLife 맞춤 설정 부분 */
	// 수금마감일자 및 불필요한 인터페이스 정리 위해 컴포넌트 위치 변경
	//Tab00.tabpage1.div_search.sta_conGubun01.position2 = "absolute l:223 w:85 t:10 h:21";
	//Tab00.tabpage1.div_search.Radio00.position2 = "absolute l:319 w:92 t:10 h:21";
	//Tab00.tabpage1.div_search.Combo00.position2 = "absolute l:420 w:112 t:10 h:21";
	/* 2019.03.21 MetLife 맞춤 설정 부분 */
	
	// Tabpage 1
	//Tab00.tabpage1.div_search.cp_monthCal.setData(today);
	Tab00.tabpage1.div_search.cp_dayCal.setData(today);
	
	Tab00.tabpage1.div_search00.Div01.btn_ptOpenClose.position2 = "absolute r:148 w:75 t:3.92% h:18";
	Tab00.tabpage1.div_search00.Div01.btn_savePattern.position2 = "absolute r:64 w:83 t:3.92% h:18";
	
	Tab00.tabpage1.div_search00.Div02.btn_ftOpenClose.position2 = "absolute r:239 w:75 t:3.92% h:18";
	Tab00.tabpage1.div_search00.Div02.btn_saveRemoveOption.position2 = "absolute r:128 w:110 t:3.92% h:18";
	
	// 추출 리스트 증권번호 중복 처리 옵션 위치 정렬 => 신한생명만 반영...
		Tab00.tabpage1.stc_cdProgram02.position2 = "absolute r:987 w:142 t:65.14% h:18";
		Tab00.tabpage1.stc_09.position2 =          "absolute r:987 w:142 t:67.22% h:31";
		Tab00.tabpage1.btn_chkConNum.position2 =   "absolute r:993 w:130 t:67.95% h:19";
		  
		
	/* 2019.03.21 MetLife 맞춤 설정 부분 */
	// 추출 리스트에서 "모집인코드"는 감춤
	//Tab00.tabpage1.exGrid_longPay.setFormatColProperty(5, "size", 0);
	
	// Tabpage 2
	Tab00.tabpage2.div_search.cp_dayCal00.setData(today);
	Tab00.tabpage2.div_search.cbo_insure.index = 0;
	//Tab00.tabpage2.Div00.cp_dayCal.setNullValue();
	
	/* 2019.03.21 MetLife 맞춤 설정 부분 */
	// 수금 최종반영 옵션 감추고, 예상 반영결과 Grid 사이즈 및 위치 조정
	//Tab00.tabpage2.st_STitle.position2 = "absolute l:0 w:190 t:115 h:22";
	//Tab00.tabpage2.sta_gridListCnt1.position2 = "absolute l:127 w:115 t:115 h:19";
	//Tab00.tabpage2.exGrid00.position2 = "absolute l:0 r:0 t:137 b:30.2%";
	
	// Tabpage 3
	//Tab00.tabpage3.div_search.cp_dayCal00.setData(today);
	
	/* 2019.03.21 MetLife 맞춤 설정 부분 */
	// 수금리스트 항목 감춤 처리
	//Tab00.tabpage3.grd_payList.setFormatColProperty(2, "size", 0);
	/*Tab00.tabpage3.grd_payList.setFormatColProperty(12, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(13, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(14, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(19, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(21, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(22, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(23, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(25, "size", 0);
	Tab00.tabpage3.grd_payList.setFormatColProperty(28, "size", 0);
	*/
	/* 2019.03.21 MetLife 맞춤 설정 부분 */
	
	fnc_setReload();
    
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
/* Tabpage 2 FORM 공통 FUNCTION 영역 시작 */
/**
 * 사용자정보 조회
 */ 
function fn_search(nw) {
	var tIndex			= Tab00.tabindex;
	var sCd_Dept		= "";
	var sDate			= "";
	var eDate			= "";
	
	var matchYN			= "";
	var dateGbn			= "";
	
	var schInputDs;
	var schInputDsTxt	= "";
	var schCallBack		= "";
	 
	
	if(tIndex == 1) {
		// 필터 초기화를 위해 Grid 초기화
		/*
		Tab00.tabpage2.exGrid00.clear();
		Tab00.tabpage2.exGrid01.clear();
		*/
		
		ds_payTmpList.clearData();
		ds_payTmpListDetail.clearData();
	
		sDate = Tab00.tabpage2.div_search.cp_dayCal00.getData();
		
		fspSchName = "ContractUpload_payUpload_s";
		fv_schDs = ds_payTmpList;
		fv_schDsTxt = "ds_payTmpList";
		
		schInputDs = ds_input;
		schInputDsTxt = "ds_input";
		
		schCallBack = "fn_afterSearch";
		 
		var insuCode = Tab00.tabpage2.div_search.cbo_insure.value;
		var crtNum   = Tab00.tabpage2.div_search.edt_insureNum.value;
		//fv_schArg = "납입회차계산여부="		+ Tab00.tabpage2.Div00.chk_payNum.value;
		//fv_schArg += " 입금보험료계산여부="	+ Tab00.tabpage2.Div00.chk_payPrice.value;
		//fv_schArg += " 최종월도계산여부="		+ Tab00.tabpage2.Div00.chk_payNum01.value;
		fv_schArg = "누락계약여부=1"; 
		
		schInputDs.setColumn(0, "누락계약여부",	"0");
		schInputDs.setColumn(0, "INSURE_CD",	insuCode);
		schInputDs.setColumn(0, "INSURE_NUM",	crtNum);
		//		fv_schArg += " 수금마감계산여부="		+ Tab00.tabpage2.Div00.chk_payNum02.value;
//		fv_schArg += " 수금마감일자="		+ Tab00.tabpage2.Div00.cp_dayCal.getData();
//		fv_schArg += " 당월수금마감계산여부="	+ Tab00.tabpage2.Div00.chk_payNum00.value;
//		fv_schArg += " 당월수금마감일자="		+ Tab00.tabpage2.Div00.cp_dayCal00.getData();
		
 //	} else if(tIndex == 2) {
		// 필터 초기화를 위해 Grid 초기화
		/*
		Tab00.tabpage3.grd_payList.clear();
		Tab00.tabpage3.Div00.exGrid00.clear();
		*/
/*		
		ds_payList.clearData();
		ds_payListDetail.clearData();
	
		sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
		if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
		
		matchYN = Tab00.tabpage3.div_search.rdo_match.value;
		
		fspSchName = "ContractUpload_pay_s";
		fv_schDs = ds_payList;
		fv_schDsTxt = "ds_payList";
		
		schInputDs = ds_input2;
		schInputDsTxt = "ds_input2";
		
		schCallBack = "fn_afterSearchPay";
		
		sDate = Tab00.tabpage3.div_search.cp_dayCal00.getData();
		
		fv_schArg = "UPLOAD_GUBUN="	+ "수금";
		fv_schArg += " INSURE_GBN="	+ Tab00.tabpage3.div_search.Radio00.value;
		fv_schArg += " MATCHED="	+ matchYN;
		fv_schArg += " DATEGBN="	+ dateGbn;
		
		trace(fv_schArg);
 */
	} else if(tIndex == 2) {  // 로그조회.... 
		
		ds_tab4.clearData();  
		
		fspSchName = "ContractUpload_pay_s4";
		fv_schDs = ds_tab4;
		fv_schDsTxt = "ds_tab4";
		
		schInputDs = ds_input2;
		schInputDsTxt =  "ds_input2"; 
		schCallBack = "fn_afterSearchPay4";
		  
		fv_schArg = "시작일자="	+ Tab00.tabpage4.div_search.cp_periodCal00.getData()[0]
		fv_schArg += " 종료일자="	+ Tab00.tabpage4.div_search.cp_periodCal00.getData()[1]; 
		 
	    fv_cntTxt = Tab00.tabpage4.sta_exGridListCnt;
	 
	    ds_tab4_dtl.clearData();
	}
	
	
	if(schInputDsTxt != "") {
		schInputDs.setColumn(0, "SHOP_CD",		sCd_Dept);
		schInputDs.setColumn(0, "WORK_SDATE",	sDate);		
		
		
		fsp_clear();
		fsp_addSearch("10.metlife/contract:" + fspSchName, false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=" + schInputDsTxt	// inDs
			, fv_schDsTxt + "=ds_list"		// outDs
			, fv_schArg
			, schCallBack
			, false
			, false
			, false
		);
	}
}

/**
 * 저장 호출
 */
function fn_save() {
	var tIdx = Tab00.tabindex;
	
	switch(tIdx) {
		case 0 :
			break;
			
		case 1 :
			// 저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_payTmpList)) {
				comSys.showMsg("I0010","I");
				return;
			}
			
			// 밸리데이션 체크
			//if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
		   
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"10.metlife/contract:ContractUpload_pay_i"	// insert
					,"10.metlife/contract:ContractUpload_pay_i"	// update
					,"10.metlife/contract:ContractUpload_pay_d"	// delete
					,""											// flag column 명
					,""											// key sql id
					,0											// key 증가 값
					,"" 
					,0 
					,"N"										// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_payTmpList:U"					// inDs
					,""											// outDs
					,"등록사원코드=" + gv_userId				// args
					,"fn_afterSave"
					,false
				);
			}
			
			break;
	}
}

/**
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var tIdx = Tab00.tabindex;
	var tagetGrid, targetTitle, tagetDS;
	
	if(tIdx > 0) {
		if(tIdx == 1) {
			tagetGrid = Tab00.tabpage2.exGrid00;
			targetTitle = "수금업로드리스트";
			tagetDS = ds_payTmpList;
		} else if(tIdx == 2) {
			tagetGrid = Tab00.tabpage3.grd_payList;
			targetTitle = "수금리스트";
			tagetDS = ds_payList;
		}
		
		var sPop = "Pay::excel_csv_popup.xfdl";
		var result = comSys.openPopup(sPop, "excel_csv_popup", "", "");
		
		if(result == "CSV") {
			excel_down_csv(targetTitle, tagetDS);
		} else if(result == "EXCEL") {
			comSys.exportExcel2(tagetGrid, targetTitle, "Sheet1", false);
		}
	}
}

/**
 * 증번 없음 보유계약 반영
 */
function Tab00_tabpage2_Div00_btn_saveCont_onclick(obj:Button,  e:ClickEventInfo) {
	//ContractUpload_pay_add_master
	var stdMonth    = Tab00.tabpage2.div_search.cp_dayCal00.getData();
	var stdInsureCD = Tab00.tabpage2.div_search.cbo_insure.value;
	
	if(stdInsureCD == "") {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		return;
	}
	
	ds_input3.setColumn(0, "수금반영일자", stdMonth);
	ds_input3.setColumn(0, "보험사코드", stdInsureCD);
	ds_input3.setColumn(0, "등록사원코드", gv_userId);

	if(comSys.showMsg("증번없음 데이터를 보유계약 데이터로 생성하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addMulti("10.metlife/contract:ContractUpload_pay_add_master", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input3"
			, ""					// outDs
			, ""					// args 
			, "fn_afterMasterApply"
			, false
			, false
			, true
			, ""
		);
	}
}
/* Tabpage 2 FORM 공통 FUNCTION 영역 끝 */

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/* Tabpage 1 CALLBACK FUNCTION 영역 시작 */
// 업로드 패턴 저장 콜백
function fn_afterPatternSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fnc_searchPattern();
	}
}

// 업로드 제거옵션 저장 콜백
function fn_afterRemoveOptSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fnc_searchFilterOpt();
	}
}

// 업로드 옵션 저장 콜백
function fn_afterOptSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fnc_searchOpt();
	}
}


// 수금 Excel Upload 삭제 콜백
function fn_afterPayDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("수금 업로드 데이터 삭제가 실패하였습니다.", "W", ["삭제"]);
	} else {
		fnc_saveDB();
	}
}

// 수금 Excel Upload 저장 콜백
function fn_callback_upload(strSvcId, nErrorCode, strErrorMsg) {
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
			
		if(fv_iDatsetCnt < 0) {	// 완료...
			Tab00.tabpage1.Grid00.visible = false;
			ds_result_txt.clearData();
			
			for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
				strDsName = "dsRAW_" + i;
				var v_rtnObj = this.removeChild(strDsName);
			}
			
			fnc_LogicApply();
			return;
		}
		
		// DB처리..  
		if(fv_iDatsetCnt >= 0) {		  
			fnc_dbproc("", strDsName, oDs);
		}
	}
}

// 수금 Excel Upload 로직 반영 콜백
function fn_afterPayLogicApply(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("수금 데이터 업로드 및 계약반영이 실패하였습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("수금 데이터 업로드 및 계약반영가 완료되었습니다.", "I");
		fnc_init();
		
		var sDate = Tab00.tabpage1.div_search.cp_dayCal.getData();
		
		// 업로드 후 해당 업적년월, 보험사 기준 값을 수금업로드 리스트의 조건으로 자동 셋팅
		Tab00.tabpage2.div_search.cp_dayCal00.setData(sDate);
		Tab00.tabpage2.div_search.Radio00.value = Tab00.tabpage1.div_search.Radio00.value;
		ds_insure4.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + Tab00.tabpage2.div_search.Radio00.value + "'");
		Tab00.tabpage2.div_search.cbo_insure.value = Tab00.tabpage1.div_search.Combo00.value;
		
		fnc_searchProcOpt("tab1");
	}
}
/* Tabpage 1 CALLBACK FUNCTION 영역 끝 */

/* Tabpage 2 CALLBACK FUNCTION 영역 시작 */
// 수금 업로드 리스트 조회 Callback
function fn_afterSearch(ErrorCode, ErrorMsg) {

	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	
	if(fv_schDs.rowcount == 0) {
		comSys.showMsg("I0011", "I");
	} else {
		//comSys.showMsg("조회 완료 하였습니다.", "I");
	}
	
}

// 수금 최종반영 옵션 조회 콜백
function fn_afterProcOptSearch() {
	var stdMonth = Tab00.tabpage2.div_search.cp_dayCal00.getData();
	var realCloseDate = "";
	var realThisCloseDate = "";

	/*if(comSys.transNullToEmpty(ds_saveOption.getColumn(0, "수금마감일자")) != "") {
		realCloseDate = ds_saveOption.getColumn(0, "수금마감일자");
	
		Tab00.tabpage2.Div00.cp_dayCal.setData(realCloseDate);
		Tab00.tabpage1.div_search.Div00.cp_dayCal00.setData(realCloseDate);
	} else {
	*/
		//Tab00.tabpage2.Div00.cp_dayCal.setNullValue();
		Tab00.tabpage1.div_search.Div00.cp_dayCal00.setNullValue();
	//}
	
	//if(comSys.transNullToEmpty(ds_saveOption.getColumn(0, "당월수금마감일자")) != "") {
	//	realThisCloseDate = ds_saveOption.getColumn(0, "당월수금마감일자");
	
	//	Tab00.tabpage2.Div00.cp_dayCal00.setData(realThisCloseDate);
	//} else {
		//Tab00.tabpage2.Div00.cp_dayCal00.setNullValue();
	//}
	
	//trace(ds_saveOption.saveXML());
	
	//재조회
	//fn_search();
}


// 수금 최종반영 옵션 저장 콜백
function fn_afterProcOptSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		//fnc_searchProcOpt("tab2");
	}
}

// 수금 업로드 리스트 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 증번없음 보유계약생성 콜백
function fn_afterMasterApply(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("보유계약 생성에 실패하였습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("보유계약 생성이 완료되었습니다.", "I");
		fn_search();
	}
}

// 수금 최종반영 콜백
function fn_afterPayApply(ErrorCode, ErrorMsg) {
	var sDate = Tab00.tabpage2.div_search.cp_dayCal00.getData();
	var insuGbn = Tab00.tabpage2.div_search.Radio00.value;
	var insuCode = Tab00.tabpage2.div_search.cbo_insure.value;

	if(ErrorCode > 0) {
		comSys.showMsg("수금 최종반영을 실패하였습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("수금 최종반영이 완료되었습니다.", "I");
		
		// 최종반영 후 해당 업적년월, 보험사 기준 값을 수금리스트의 조건으로 자동 셋팅
		//Tab00.tabpage3.div_search.cp_dayCal00.setData(sDate);
		//Tab00.tabpage3.div_search.Radio00.value = insuGbn;
		//ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + insuGbn + "'");
		//Tab00.tabpage3.div_search.cbo_insure.value = insuCode;
	}
}
/* Tabpage 2 CALLBACK FUNCTION 영역 끝 */

/* Tabpage 3 CALLBACK FUNCTION 영역 시작 */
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


// 조회 Callback
function fn_afterSearchPay(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	fnc_searchDetail();
}

// 조회 Callback
function fn_afterSearchPay4(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	ds_tab4.rowposition=-1;
	//fnc_searchDetail();
}
// 상세조회 Callback
function fn_afterSearchPayDetail(ErrorCode, ErrorMsg, TrId) {
	if(TrId == "PRE") {
		Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_payTmpListDetail);
	} else {
		Tab00.tabpage3.Div00.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_payListDetail);
	}
}

// 수금 데이터 삭제 Callback
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("삭제가 실패하였습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("삭제가 완료되었습니다.", "I");
		fn_search();
	}
}
/* Tabpage 3 CALLBACK FUNCTION 영역 끝 */

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 계약상세
function fn_openContractDetail(nInsureCD, nInsureNum) {
	var oArgs	= {pv_insuCode:nInsureCD, pv_conNo:nInsureNum};
	var rtn		= comSys.openPopup("Contract::ContractReg_p01.xfdl", "ContractReg_p01", oArgs);
}

/* Tabpage 1 사용자 FUNCTION 영역 시작 */
// 전역 변수 및 Dataset 재설정, 패턴 조회 함수 모음
function fnc_setReload() {
	fnc_init();
	fnc_searchPatternRemoveOpt();
	
	// Tabpage 2의 수금 최종반영 옵션 조회
	//fnc_searchProcOpt("tab2");
	
	// 신한생명 - 증권번호 중복체크 옵션 enable
	var sISR = Tab00.tabpage1.div_search.Combo00.value;
	
	if(sISR == "ISR111") {
		Tab00.tabpage1.stc_cdProgram02.visible = true;
		Tab00.tabpage1.stc_09.visible = true;
		Tab00.tabpage1.btn_chkConNum.visible = true;
		
	} else {
		Tab00.tabpage1.stc_cdProgram02.visible = false;
		Tab00.tabpage1.stc_09.visible = false;
		Tab00.tabpage1.btn_chkConNum.visible = false;
	}
}


// 작업창 초기화
function fnc_init() {
	// 패턴 추출 상태 : false
	fv_outPutPattern = false;

	dGubun = Tab00.tabpage1.div_search.rdo_ptGubun.value;
	insureCD = Tab00.tabpage1.div_search.Combo00.value;
	insureNM = Tab00.tabpage1.div_search.Combo00.text;

	ds_RAW_data.clearData();
	ds_RAW_data.deleteAll();
	ds_RAW_data.filter("");
	
	ds_upload.clearData();
	ds_upload.deleteAll();
	ds_upload.filter("");
	
	Tab00.tabpage1.sta_exGridListCnt.text = comSys.getGridRowCntText(ds_RAW_data);
	Tab00.tabpage1.sta_upGridListCnt.text = comSys.getGridRowCntText(ds_upload);
	Tab00.tabpage1.div_search00.btn_saveDB.enable = false;
	
	// 추출옵션 컬럼명 Dataset 셋팅
	var nCellCnt = fv_outputGrd.getCellCount("Head");
	var sText = "";
	var nRow;
	
	ds_optColumn.deleteAll();
	ds_optColumn.clearData();
	
	for(var i = 1; i < nCellCnt; i++) {
		sText = fv_outputGrd.getCellProperty("Head", i, "text");
		sText = sText.replace("▲", "");
		sText = sText.replace("▼", "");
		
		if(sText != "체크") {
			nRow = ds_optColumn.addRow();
			ds_optColumn.setColumn(nRow, "COL_CD", sText);
			ds_optColumn.setColumn(nRow, "COL_NM", sText);
		}
	}
	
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
	
	
	// 패턴구분이 "기타"일 때만 "업적년월 이후 계약 건 제거" 버튼 활성화
	/*
	if(dGubun == "기타") {
		Tab00.tabpage1.stc_cdProgram00.position2 = "absolute r:253 w:733 t:66.14% h:18";
		Tab00.tabpage1.stc_08.position2 = "absolute r:253 w:733 t:68.22% h:31";
		Tab00.tabpage1.btn_afterConDel.position2 = "absolute r:804 w:175 t:68.95% h:19";
		Tab00.tabpage1.btn_advPayDel.position2 = "absolute r:708 w:95 t:68.95% h:19";
		Tab00.tabpage1.btn_extDel.position2 = "absolute r:544 w:163 t:68.95% h:19";
	
		Tab00.tabpage1.btn_notEqualDel.visible = true;
		
		// 추출 리스트 증권번호 중복 처리 옵션 위치 정렬
		Tab00.tabpage1.stc_cdProgram02.position2 = "absolute r:987 w:142 t:66.14% h:18";
		Tab00.tabpage1.stc_09.position2 = "absolute r:987 w:142 t:68.22% h:31";
		Tab00.tabpage1.btn_chkConNum.position2 = "absolute r:993 w:130 t:68.95% h:19";
		
	} else {
		Tab00.tabpage1.stc_cdProgram00.position2 = "absolute r:253 w:520 t:66.14% h:18";
		Tab00.tabpage1.stc_08.position2 = "absolute r:253 w:520 t:68.22% h:31";
		Tab00.tabpage1.btn_afterConDel.position2 = "absolute r:591 w:175 t:68.95% h:19";
		Tab00.tabpage1.btn_advPayDel.position2 = "absolute r:495 w:95 t:68.95% h:19";
		Tab00.tabpage1.btn_extDel.position2 = "absolute r:331 w:163 t:68.95% h:19";
		
		Tab00.tabpage1.btn_notEqualDel.visible = false;
		
		// 추출 리스트 증권번호 중복 처리 옵션 위치 정렬
		Tab00.tabpage1.stc_cdProgram02.position2 = "absolute r:774 w:142 t:66.14% h:18";
		Tab00.tabpage1.stc_09.position2 = "absolute r:774 w:142 t:68.22% h:31";
		Tab00.tabpage1.btn_chkConNum.position2 = "absolute r:780 w:130 t:68.95% h:19";
	}
	*/
}

// 추출 패턴 / 필터 옵션 / 추출 옵션 조회
function fnc_searchPatternRemoveOpt() {
	fnc_searchPattern();
	fnc_searchFilterOpt();
	fnc_searchOpt();
}

// 추출 패턴 조회
function fnc_searchPattern() {
	insureCD = Tab00.tabpage1.div_search.Combo00.value;
	dGubun = Tab00.tabpage1.div_search.rdo_ptGubun.value;

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_pattern_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_pattern=ds_patternList"	// outDs
		, "업로드구분="	+ "수금"
		  + " 보험사코드="	+ insureCD
		  + " 상세구분="	+ dGubun
		, ""
		, true
	);
}

// 필터 옵션 조회
function fnc_searchFilterOpt() {
	dGubun = Tab00.tabpage1.div_search.rdo_ptGubun.value;
	insureCD = Tab00.tabpage1.div_search.Combo00.value;

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_procOption_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""									// inDs
		, "ds_removeOption=ds_procOptionList"	// outDs
		, "업로드구분="	+ "수금"
		  + " 계약구분="	+ dGubun
		  + " 처리구분="	+ "제거"
		  + " 보험사코드="	+ insureCD
		, ""
		, true
	);
}

// 추출 옵션 조회
function fnc_searchOpt() {
	insureCD = Tab00.tabpage1.div_search.Combo00.value;

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_option_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_option=ds_optionList"		// outDs
		, "업로드구분="	+ "수금"
		  + " 계약구분="	+ ""
		  + " 보험사코드="	+ insureCD
		, ""
		, true
	);
}


// Excel Upload 함수
function fnc_exUpload() {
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
	
	if(bSucc < 0) {
		fv_chkExcelNewColumn = true;
    } else {
		fnc_chkExcelNewColumn();
    }
	
	Tab00.tabpage1.sta_exGridListCnt.text = comSys.getGridRowCntText(ds_RAW_data);
	
	for(var i = 1; i < ds_RAW_data.rowcount; i++) {
		var nRow = fv_targetDs.addRow();
	
		//fv_targetDs.setColumn(nRow, "업적년월",		Tab00.tabpage1.div_search.cp_monthCal.getData());
		//fv_targetDs.setColumn(nRow, "보험사코드",	insureCD);
		//fv_targetDs.setColumn(nRow, "보험사명",		insureNM);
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
       
				sDbFieldNm	= String(sDbFieldNmArr[iPosNum]).trim();			// 디비에 저장된 패턴..
				sExcelNm	= String(ds_RAW_data.getColumn(0, iPosFnm)).trim();	// 실제 엑셀 파일, 필드명...
			   
				if(sDbFieldNm != "undefined") {
					if(sExcelNm != sDbFieldNm) {
						Tab00.tabpage1.exGrid01.setCellProperty("head", iPosFnmArr[iPosNum], "background", "yellow");
						fv_chkExcelNewColumn = false;
					}
				}
			}
		} else {
			iPosFnm = "Column" + iPos;
       
			sDbFieldNm	= String(ds_pattern.getColumn(j, "엑셀항목명")).trim();	// 디비에 저장된 패턴..
			sExcelNm	= String(ds_RAW_data.getColumn(0, iPosFnm)).trim();			// 실제 엑셀 파일, 필드명...
		   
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
	var conNumPos = "4";
	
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
		*/
		if(String(x).indexOf("|") > -1) {
			xArr = String(x).split("|");
			
			// "|" 기준 배열로 Loop하여, 문자 타입이 존재하는지 먼저 판별
			for(var txtNum = 0; txtNum < xArr.length; txtNum++) {
				// 데이터 타입이 숫자가 아닌게 존재할 경우 문자가 있는 수에 + 처리
				if( !Base.isNumber( parseInt(ds_RAW_data.getColumn(j, parseInt(xArr[txtNum]))) ) ) {
					txtCnt = txtCnt + 1;
				}
			}
			
			// "|" 기준 배열로 한 번 더 Loop하여, 문자 타입이 존재 여부에 따라 합산 기준 방식 결정
			for(var txtNum = 0; txtNum < xArr.length; txtNum++) {
				if(txtCnt == 0) { // 합산 시키려는 Data에 
					outputNum = outputNum + parseInt( ds_RAW_data.getColumn(j, parseInt(xArr[txtNum])) );
				} else {
					outputTxt = outputTxt + comSys.transNullToEmpty( String(ds_RAW_data.getColumn(j, parseInt(xArr[txtNum]))) ).trim();
				}
			}
			
			if(comSys.transNullToEmpty(outputTxt) <> "") {
				strText = outputTxt;
			} else {
				strText = String(outputNum);
			}
		} else {
			strText = comSys.transNullToEmpty(ds_RAW_data.getColumn(j, x));
			strText = strText.trim();
		}
		
		if(strText == null || strText == "") {
		
		           //     v_ret = '';
					//	if ( y==12 || y == 13 ){  // 보험료 , 환산보험료 => '' 일때, 0 으로 넣어주게 처리.
					//		v_ret = '0';					     
					//	}	
		
		} else {
		
			strText	= comSys.transNullToEmpty(strText); // 공백제거...
			v_ret	= strText.replace(v_regExp, "");
			v_ret	= v_ret.replace("[", "");
			v_ret	= v_ret.replace("]", "");
			v_ret	= v_ret.replace(',', "");
			
			
			        if (y == 2 || y == 3){	  // 사용인코드...처리...숫자만...			 한화손보, AIA	    
								if(insuCode=='ISR107' || insuCode == 'ISR109'){ // 8번 사용인코드 => 문자제거하고 숫자만 남게처리,  
								  v_ret = trimAllChar(v_ret);
						}
					}					
			    	if (y == 4){ //  납입회차 => 문자제거하고 숫자만 남게처리
					    v_ret = trimAllChar(v_ret);
					    //v_ret = toNumber(v_ret);
					}		 
					if (y == 5 ){  //  최종납입월도...
					   v_ret = trimAllChar(v_ret);
					   if(!IsDateMonth(v_ret)){ 
					      v_ret = "";
					   }
					}	
					if (y == 6){// || y == 18){  //  최종입금일자.., 소멸일자 
					   v_ret = trimAllChar(v_ret); 
					   if(!IsDate(v_ret)){ 
					      v_ret = "";
					   }
					}
					if ( y==12 || y == 13  ){ // 보험료, 환산보험료.
					    v_ret = trimAllChar(v_ret);
					   // v_ret = toNumber(v_ret);
					}
					if (y == 15 || y == 17 || y == 19){	  // 납입기간, 이체일자, 생년월일   문자제거,숫자만 받게 처리..    
								  v_ret = trimAllChar(v_ret);
					}
					
					
			// 추출옵션에 따라 내리기 -> 지정한 옵션에서 왼쪽에서 오른쪽 순으로 적용되게끔 개발함
			/*
			 * 1) 적용 조건
			 * 1. 문자제거1,2,3 : 원본(엑셀)데이터의 선택한 값에서 지정한 문자만 제거(replace)해서 추출함
			 * 2. 수식 : 원본(엑셀)데이터의 선택한 값에서 계산값 만큼 계산하여 추출함
			 * 3. 자릿수 : 원본(엑셀)데이터의 선택한 값에서 지정한 자릿수 또는 만큼 제거(substring)해서 추출함
			 *    자릿수 적용 조건
			 *	  -> 구분(사용, 제거, 기준), 앞/뒤(앞, 뒤), 숫자(문자 자릿수), 문자
			 *    -> 사용 : 앞 -> 값을 앞에서 자릿수 만큼만 추출함
			 *               뒤 -> 값을 뒤에서 자릿수 만큼 추출함
			 *               앞뒤 -> 값을 앞에서 몇자릿수 그리고 뒤에서 몇자리수 만큼만 사용함
			 *    -> 제거 : 앞 -> 값을 앞에서 자릿수 만큼만 빼고 추출함
			 *               뒤 -> 값을 뒤에서 자릿수 만큼만 빼고 추출함
			 *               앞뒤 -> 값을 앞에서 몇자릿수 그리고 뒤에서 몇자리수 만큼만 제거함
			 *    -> 특정문자기준사용 : 문자 란에 입력한 문자의 기준으로 값을 분리시키고, 숫자에 지정한 순서의 값을 가져온다.
			 *       예) "25 / 14" 라는 값이 존재하고, 25만 가져오고자 할 때
			 *           -> 문자 : " / ", 숫자 : 1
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
								
									//trace(v_ret.length);
									
									if (v_ret.length < digitNum){
										var ii = digitNum - v_ret.length;
										var sZro = '';
										
										for (var i = 0; i < ii; i++){
												sZro = sZro + '0';
										}
										
										v_ret = sZro + v_ret;
										
									} else {
										v_ret = v_ret.substring(0, digitNum);
									}
								 
									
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
				

			// 2016.11.03 농협생명 부분 처리 (증권번호가 케이스별로 다 달라서 변환처리 불가피)
			if(insuCode == "ISR116") {
				if(y == conNumPos) {
					// 증권번호 앞자리에 00을 없애기 위해 곱셈으로 계산 후 다시 문자열로 치환
					v_ret = parseFloat(v_ret) * 1;
					v_ret = String(v_ret);
					
					// 증권번호 맨 앞자리에 8이 들어갈 경우 5번째 있는 "0"을 제거
					if(v_ret.substring(0, 1) == "8") {
						v_ret = v_ret.substring(0, 4) + v_ret.substring(5, v_ret.length);
					}
				}
			}
			
	
			
			// 20170522 s 메리츠화재
			if(insuCode == "ISR205"){
				if(y == 17){
					v_ret = String(v_ret);
					//trace(">>>>>>>>>>>>>>>>>>>>>>>>>>>" + v_ret.substring(v_ret.indexOf("/")+1, 100));
					v_ret = v_ret.substring(v_ret.indexOf("/")+1, 100);
				}
			}
			
			fv_targetDs.setColumn(j - 1, y, v_ret);
			
			outputTxt = "";
			outputNum = 0;
			strText = "";
		}
	} // end of for
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
	
	Tab00.tabpage1.div_search00.btn_saveDB.enable = true;
	
	Tab00.tabpage1.btn_afterConDel.enable = true;
	Tab00.tabpage1.btn_advPayDel.enable = true;
	Tab00.tabpage1.btn_extDel.enable = true;
	Tab00.tabpage1.btn_notEqualDel.enable = true;
	Tab00.tabpage1.btn_delOutList.enable = true;
	Tab00.tabpage1.btn_chkConNum.enable = true;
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
    var colName = fv_outputGrd.getCellProperty("head", y, "text");
    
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
		ds_pattern.setColumn(nRow, "업로드구분",	"수금");	// 업로드구분
		ds_pattern.setColumn(nRow, "계약구분",		"");		// 계약구분
		ds_pattern.setColumn(nRow, "상세구분",		dGubun);	// 상세구분
		ds_pattern.setColumn(nRow, "항목명",		colName);	// 추출항목명
		ds_pattern.setColumn(nRow, "엑셀위치",		x);			// 엑셀좌표
		ds_pattern.setColumn(nRow, "위치",			y);			// 추출좌표
		ds_pattern.setColumn(nRow, "엑셀항목명",	xNam);		// 엑셀추출항목명
	}
}


// DB에서 기존 데이터 삭제
function fnc_delDB() { 
    var stdDay   = Tab00.tabpage1.div_search.cp_dayCal.getData(); 
    var insuCode = Tab00.tabpage1.div_search.Combo00.value;
    
	fv_arg = "수금반영일자="		+ stdDay; 
	fv_arg += " 보험사코드="		+ insureCD;
	//fv_arg += " 등록사원코드="   	+ gv_userId;
	 
	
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
		, true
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
		
		/*
		objDataset.addColumn("체크",				"STRING",		"256");
		objDataset.addColumn("업적년월",			"STRING",		"256");
		objDataset.addColumn("수금반영일자",		"STRING",		"256");
		objDataset.addColumn("증권번호",			"STRING",		"256");
		objDataset.addColumn("수금인FP코드",		"STRING",		"256");
		objDataset.addColumn("계약일",				"STRING",		"256");
		objDataset.addColumn("계약자",				"STRING",		"256");
		objDataset.addColumn("보험료",				"BIGDECIMAL",	"256");
		objDataset.addColumn("입금보험료",			"BIGDECIMAL",	"256");

		objDataset.addColumn("최종월도",			"STRING",		"256");
		objDataset.addColumn("납입회차",			"STRING",		"256");
		objDataset.addColumn("계약상태",			"STRING",		"256");
		objDataset.addColumn("최종입금일",			"STRING",		"256");
		objDataset.addColumn("수금방법",			"STRING",		"256");
		objDataset.addColumn("납입방법",			"STRING",		"256");
		objDataset.addColumn("이체일",				"STRING",		"256");
		objDataset.addColumn("계약자연락처",		"STRING",		"256");
		objDataset.addColumn("보험사코드",			"STRING",		"256");
		objDataset.addColumn("증권번호중복여부",	"STRING",		"256");
		objDataset.addColumn("상품명",				"STRING",		"256");
		 */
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

	var totCnt			= objDataSet.rowcount;
	fv_iRowDisplayCnt	= totCnt;
	
	 var stdDay   = Tab00.tabpage1.div_search.cp_dayCal.getData(); 
     var insuCode = Tab00.tabpage1.div_search.Combo00.value;
     var suNum    = ds_suNum.getColumn(ds_suNum.rowposition,"suNum");
     
	fv_arg = "수금반영일자="		+ stdDay; 
	fv_arg += " 보험사코드="		+ insureCD;
	fv_arg += " 수금번호="		    + suNum;
     
	fsp_clear();
	fsp_addMulti("10.metlife/contract:" + fv_fspName, "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=" + strDsName
		, ""						// outDs
		, fv_arg					// args 
		, "fn_callback_upload"
		, true
	);
}

// 수금 로직 반영 처리
function fnc_LogicApply() {
	 var stdDay   = Tab00.tabpage1.div_search.cp_dayCal.getData(); 
     var suNum    = ds_suNum.getColumn(ds_suNum.rowposition,"suNum");
     
	fv_arg = "수금반영일자="		+ stdDay;
	fv_arg += " 보험사코드="		+ insureCD;
	fv_arg += " 패턴구분="			+ dGubun; 
	fv_arg += " 수금번호="		    + suNum;
	//trace(fv_arg);
	
	fsp_clear();
	fsp_addSingle("10.metlife/contract:" + fv_fspName_app, "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""		// outDs
		, fv_arg	// args 
		, fv_callBackfnc_app
		, false
	);
}


// 패턴 저장
function fnc_savePattern() {
	var confirmMSG = "현재 추출된 방식으로 패턴을 저장하시겠습니까?";
	
	//if(ds_pattern.rowcount == 0) {
	//	comSys.showMsg("저장할 패턴이 없습니다.", "I");
	//	return;
	//}
	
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
	
	var confirmMSG = "업로드 필터옵션을 변경(저장) 하시겠습니까?";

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
	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var confirmMSG = "업로드 옵션을 변경(저장) 하시겠습니까?";

	if(comSys.showMsg(confirmMSG, "Q")) {
		fsp_clear();
		fsp_addSave(
			  "contract:ContractUpload_option_u"	// insert
			, "contract:ContractUpload_option_u"	// update
			, "contract:ContractUpload_option_d"	// delete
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
			, "ds_input=ds_option:U"				// inDs
			, ""									// outDs
			, "등록사원코드=" + gv_userId			// args
			, "fn_afterOptSave"
			, false
		);
	}
}


// 추출 리스트 제거 옵션
function fnc_outputDataDel(gbn) {

//////////////////////***///////////////////////////////////////////////////////////***///////////////////////////////////////////////////////////***/////////////////////////////////////


	var posiDate = Tab00.tabpage1.div_search.cp_monthCal.getData();
	var chkCan = false;
	var chkMsg = "";
	
	var chkVal = "";
	var conDate = "";
	var lastMonth = "";
	var lastPayDate = "";
	var expireDate = "";
	var payPrice = 0;
	var tStatus = "";
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
	
	var totalCnt = fv_targetDs.rowcount;
	var delCnt = 0;

	for(var i = fv_targetDs.rowcount; i >= 0; i--) {
		chkVal = fv_targetDs.getColumn(i, "체크");
		conDate = String(fv_targetDs.getColumn(i, "계약일"));
		lastMonth = String(fv_targetDs.getColumn(i, "최종월도"));
		lastPayDate = String(fv_targetDs.getColumn(i, "최종입금일"));
		expireDate = String(fv_targetDs.getColumn(i, "소멸일"));
		payPrice = parseInt(fv_targetDs.getColumn(i, "입금보험료"));
		tStatus = String(fv_targetDs.getColumn(i,"원수사계약상태"));
	
		switch(gbn) {
			// 업적년월 이후 계약 건 처리
			// 공식 : 계약일 >=  업적년월 + "01"
			case "afterConDate" :
				chkMsg = "계약일의 값이 없습니다.";
			
				if( !Base.isEmpty(conDate) ) {
					chkCan = true;
					
					if( conDate.replace("-", "").substring(0, 8) >= posiDate + "01" ) {
						fv_targetDs.deleteRow(i);
					}
				}
				
				break;
			
			// 선납 건 처리
			/*
				공식
				- 최종입금일(년월) != 업적년월
				- 당월수금마감계산여부 체크시 달이 틀린경우, 해가 틀린 경우
				  (교보생명의 경우 최종월도가 (업적년월 + 1) 인건 삭제하지 않음)
			*/
			case "AdvPay" :
				
				var preMonthClose = ds_saveOption.getColumn(0,'수금마감계산여부');
				var preMonthCloseDate = ds_saveOption.getColumn(0,'수금마감일자');
								
				//trace(preMonthCloseDate);
								
				chkMsg = "최종입금일 또는 최종월도의 값이 없습니다.";
				
				if( !Base.isEmpty(lastPayDate) || !Base.isEmpty(lastMonth) ) {
					
					chkCan = true;
					
					//업적월
					var posiY = parseInt(posiDate.substring(0, 4));
					var posiM = parseInt(posiDate.substring(4, 6));
					
					//입금일
					var lastY = parseInt(lastPayDate.replace("-", "").substring(0, 4));
					var lastM = parseInt(lastPayDate.replace("-", "").substring(4, 6));
					var lastD = parseInt(lastPayDate.replace("-", "").substring(6, 8));
					
					//마감일
					var closeY = parseInt(preMonthCloseDate.replace("-", "").substring(0, 4));
					var closeM = parseInt(preMonthCloseDate.replace("-", "").substring(4, 6));
					var closeD = parseInt(preMonthCloseDate.replace("-", "").substring(6, 8));
					
					//최종월도
					var finalY = parseInt(lastMonth.replace("-", "").substring(0, 4));
					var finalM = parseInt(lastMonth.replace("-", "").substring(4, 6));
															
					//수금마감 계산처리 X
					//업적월과 비교
					//전년도 삭제
					//해당년도 이전달 삭제
					if( preMonthClose == '0' )
					{						
						if( lastY < posiY )		// 입금 년도가 업적년도보다 과거
						{
							if ( finalY > posiY ) {		// 최종 년도가 업적년도보다 미래
							
								fv_targetDs.deleteRow(i);
								
							} else if ( finalY == posiY ) {
							
								if ( finalM > posiM ) {		// 최종 년도 = 업적년도, 최종 월 이 업적월 보다 미래
								
									fv_targetDs.deleteRow(i);
									
								}							
							}							
							
						} else if( lastY == posiY)  {			// 입금년도 = 업적년도
						
							if( lastM < posiM )  
							{							
								if ( finalY > posiY ) {		// 최종 년도가 업적년도보다 미래
							
									fv_targetDs.deleteRow(i);
									
								} else if ( finalY == posiY ) {
								
									if ( finalM > posiM ) {		// 최종 년도 = 업적년도, 최종 월 이 업적월 보다 미래
									
										fv_targetDs.deleteRow(i);
										
									}							
								}								
							}						
						}
					//수금마감 계산처리 O
					//마감일자와 비교
					//전년도 삭제
					//해당년도 이전달 삭제
					//해당년도 같은달 해당일 포함 이전 삭제
					} else if ( preMonthClose == '1' ) {								
						if( lastY < closeY)  
						{							
							if ( finalY > posiY ) {		// 최종 년도가 업적년도보다 미래
							
								fv_targetDs.deleteRow(i);
								//trace('1' + posiY + ' ' + posiM + ' ' + lastY + ' ' + lastM + ' ' + lastD + ' ' + closeY + ' ' + closeM + ' ' + closeD + ' ' + finalY + ' ' + finalM);
								
							} else if ( finalY == posiY ) {
							
								if ( finalM > posiM ) {		// 최종 년도 = 업적년도, 최종 월 이 업적월 보다 미래
								
									fv_targetDs.deleteRow(i);
									//trace('2' + posiY + ' ' + posiM + ' ' + lastY + ' ' + lastM + ' ' + lastD + ' ' + closeY + ' ' + closeM + ' ' + closeD + ' ' + finalY + ' ' + finalM);
									
								}							
							}
							
						} else if( lastY == closeY)  {
						
							if( lastM < closeM )  //입금일 < 마감일
							{							
								if ( finalY > posiY ) {		// 최종 년도가 업적년도보다 미래
							
									fv_targetDs.deleteRow(i);
									//trace('3' + posiY + ' ' + posiM + ' ' + lastY + ' ' + lastM + ' ' + lastD + ' ' + closeY + ' ' + closeM + ' ' + closeD + ' ' + finalY + ' ' + finalM);
									
								} else if ( finalY == posiY ) {
								
									if ( finalM > posiM ) {		// 최종 년도 = 업적년도, 최종 월 이 업적월 보다 미래
									
										fv_targetDs.deleteRow(i);
										//trace('4' + posiY + ' ' + posiM + ' ' + lastY + ' ' + lastM + ' ' + lastD + ' ' + closeY + ' ' + closeM + ' ' + closeD + ' ' + finalY + ' ' + finalM);
										
									}							
								}	
															
							} else if ( lastM == closeM ) {		//입금일
													
								if ( lastD <= closeD ){
								
									if ( finalY > posiY ) {		// 최종 년도가 업적년도보다 미래
							
										fv_targetDs.deleteRow(i);
										//trace('5' + posiY + ' ' + posiM + ' ' + lastY + ' ' + lastM + ' ' + lastD + ' ' + closeY + ' ' + closeM + ' ' + closeD + ' ' + finalY + ' ' + finalM);
										
									} else if ( finalY == posiY ) {
									
										if ( finalM > posiM ) {		// 최종 년도 = 업적년도, 최종 월 이 업적월 보다 미래
										
											fv_targetDs.deleteRow(i);
											//trace('6' + posiY + ' ' + posiM + ' ' + lastY + ' ' + lastM + ' ' + lastD + ' ' + closeY + ' ' + closeM + ' ' + closeD + ' ' + finalY + ' ' + finalM);
											
										}							
									}	
								}
							}
						}				
					}					
				}
				
				break;
				
			// 소멸일 이전 납입 건 처리
			case "extDate" :
				chkMsg = "소멸일의 값이 없습니다.";
			
				if( !Base.isUndefined(expireDate) && !Base.isEmpty(expireDate) && !Base.isDate(expireDate)
					&& expireDate <> "" && expireDate <> "0" && expireDate !="undefined") {
					chkCan = true;
					
					//trace("expireDate:=="+expireDate)
					// 소멸일자가 있을 때의 처리..
					// 공식 : 최종입금일(년월) < 업적년월(12월) or 소멸일(년월) < 업적년월(12월)
					if ( insureCD == 'ISR119' ) {
						if ( tStatus != '당월실효' && tStatus != '기실효' && tStatus != '부활청약') {
							if( lastPayDate.replace("-", "").substring(0, 6) < posiDate
								|| expireDate.replace("-", "").substring(0, 6) < posiDate ) {
								fv_targetDs.deleteRow(i);
							}
						}
					} else {
						if( lastPayDate.replace("-", "").substring(0, 6) < posiDate
							|| expireDate.replace("-", "").substring(0, 6) < posiDate ) {
							fv_targetDs.deleteRow(i);
						}
					}
					
				}
				
				break;
				
			// 업적년월 최종월도 불일치 건(선택한 패턴구분이 "기타"일 때 기능 활성화
			// 공식 : 업적년월 != 최종월도
			case "NotEqual" :
				chkMsg = "최종월도의 값이 없습니다.";
			
				if( !Base.isEmpty(lastMonth) ) {
					chkCan = true;
				
					if( lastMonth.replace("-", "") != posiDate ) {
						fv_targetDs.deleteRow(i);
					}
				}
				
				break;
				
			// 체크된 건만 삭제
			case "chk" :
				chkMsg = "삭제할 항목을 먼저 체크해주세요.";
			
				if(chkVal == "1") {
					chkCan = true;
					
					fv_targetDs.deleteRow(i);
				}
				
				break;
		}
	}
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	if(!chkCan) {
		comSys.showMsg(chkMsg, "I");
	}
	
	
	//////////////////////***///////////////////////////////////////////////////////////***///////////////////////////////////////////////////////////***/////////////////////////////////////
}


// 추출 리스트 클릭 초기화
function fnc_outputClickReset() {
	fv_outHeadName = "";
	fv_outBodyName = "";

	for(var i = 0; i < Tab00.tabpage1.exGrid_longPay.getCellCount("head"); i++) {
		Tab00.tabpage1.exGrid_longPay.setCellProperty("body", i, "background", "");
		Tab00.tabpage1.exGrid_longPay.setCellProperty("body", i, "background2", "");
	}
	
	Tab00.tabpage1.btn_delCol.enable = true; //false;
}
/* Tabpage 1 사용자 FUNCTION 영역 끝 */

/* Tabpage 2 사용자 FUNCTION 영역 시작 */
// 수금 최종반영 옵션 조회
function fnc_searchProcOpt(str) {
	var afterInsureCD = ""; 
	
	if(str == "tab1") {
		afterInsureCD = Tab00.tabpage1.div_search.Combo00.value; 
	} else if(str = "tab2") {
		afterInsureCD = Tab00.tabpage2.div_search.cbo_insure.value;
	} else {
		afterInsureCD = Tab00.tabpage2.div_search.cbo_insure.value; 
	}

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_appOption_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""						// inDs
		, "ds_saveOption=ds_list"	// outDs
		, "보험사코드=" + afterInsureCD
		, "fn_afterProcOptSearch"
		, true
	);
}


// 수금 최종반영 옵션 저장
function fnc_saveProcOpt() {
	var afterInsureCD = Tab00.tabpage2.div_search.cbo_insure.value; 

	if(afterInsureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var confirmMSG = "수금 최종반영 옵션을 변경(저장) 하시겠습니까?";
 
	if(comSys.showMsg(confirmMSG, "Q")) {
		ds_saveOption.setColumn(0, "수금마감일자",		 Tab00.tabpage2.div_search.cp_dayCal00.getData());
		ds_saveOption.setColumn(0, "당월수금마감일자",	 Tab00.tabpage2.div_search.cp_dayCal00.getData());
	
		fsp_clear();
		fsp_addSave(
			  "10.metlife/contract:ContractUpload_appOption_i"	// insert
			, "10.metlife/contract:ContractUpload_appOption_i" // update
			, "10.metlife/contract:ContractUpload_appOption_d"	// delete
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
			, ""
			, "ds_input=ds_saveOption:U"	// inDs
			, ""							// outDs
			, "등록사원코드=" + gv_userId	// args
			, "fn_afterProcOptSave"
			, false
		);
	}
}

// 실제 수금 데이터에 반영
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
/* Tabpage 2 사용자 FUNCTION 영역 끝 */

/* Tabpage 3 사용자 FUNCTION 영역 시작 */
// 콤보에서 선택된 조직 맨 마지막값가져오기.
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
    
    ds_input2.setColumn(ds_input2.rowposition, inputCD, rtn[0]);
	ds_input2.setColumn(ds_input2.rowposition, inputNM, rtn[1]);
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input2.setColumn(ds_input2.rowposition, inputCD, "");
	ds_input2.setColumn(ds_input2.rowposition, inputNM, "");
}


// 수금 데이터 삭제
function fn_removeData(delDate, delInsure) {
	fsp_clear();
	fsp_addSingle("10.metlife/contract:ContractUpload_pay_ad", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""							// outDs
		, "업적년월="		+ delDate
		  + " 보험사코드="	+ delInsure	// args
		, "fn_afterDelete"
		, false
	);
}


// 수금 리스트 상세조회
function fnc_searchDetail(str) {
	var sDsNm 			= "";
	var nRow			= "";
	var schDate			= "";
	var schInsureCD		= "";
	var schInsureNum	= "";
	var schNumTerm		= "";

	if(str == "PRE") {
		sDsNm 			= "ds_payTmpListDetail";
		nRow			= ds_payTmpList.rowposition;
		schDate			= ds_payTmpList.getColumn(nRow, "수금반영일자");
		schInsureCD		= ds_payTmpList.getColumn(nRow, "보험사코드");
		schInsureNum	= ds_payTmpList.getColumn(nRow, "증권번호");
		schNumTerm		= ds_payTmpList.getColumn(nRow, "납입회차");
	} else {
		sDsNm 			= "ds_payListDetail";
		nRow			= ds_payList.rowposition;
		schDate			= ds_payList.getColumn(nRow, "수금반영일자");
		schInsureCD		= ds_payList.getColumn(nRow, "보험사코드");
		schInsureNum	= ds_payList.getColumn(nRow, "증권번호");
		schNumTerm		= ds_payList.getColumn(nRow, "납입회차");
	}
	
	if(!Base.isEmpty(schNumTerm)) {
		fsp_clear();
		fsp_addSearch("10.metlife/contract:ContractUpload_payDetail_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="						// inDs
			, sDsNm + "=ds_list"				// outDs
			, "WORK_SDATE="		+ schDate
			+ " INSURE_CD="		+ schInsureCD
			+ " INSURE_NUM="	+ schInsureNum
			+ " PAY_TERM="		+ schNumTerm	// args
			, "fn_afterSearchPayDetail"			// callback
			, false
			, false
			, false
			, str
		);
	}
}
/* Tabpage 3 사용자 FUNCTION 영역 끝 */

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 탭 변경 시
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	if(obj.tabindex == 0) {
		fv_cntTxt = Tab00.tabpage1.sta_upGridListCnt;
	} else if(obj.tabindex == 1) {
		fv_cntTxt = Tab00.tabpage2.sta_gridListCnt1;
	} else if(obj.tabindex == 2) {
		fv_cntTxt = Tab00.tabpage4.sta_gridListCnt1;
	}
}

// Grid 내용 Copy and Paste 기능
function CopyPaste_onkeydown(obj:exGrid, e:KeyEventInfo) {
	//복사(Ctrl + C), 붙여넣기(Ctrl + V) 키입력처리 공통함수 호출
	utlf_grdCopy_Paste(obj, e);
}

/**
* Grid/Excel간 Copy & Paste
* @param : obj	- Grid Object
* @param e		- Event Info
* @return : N/A
* @example : utlf_grdCopy_Paste(obj, e)
*/
function utlf_grdCopy_Paste(obj, e) {
	if(e.ctrlKey) {
		if(e.keycode == 67) {
			// Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			var v_clip = "";
			var strSeperate = "	";
			
			for(var i = obj.selectstartrow; i <= obj.selectendrow; i++) {
				for(var j = obj.selectstartcol; j <= obj.selectendcol; j++) {
					if(j < obj.selectendcol) {
						v_clip += obj.getCellValue(i,j) + strSeperate;
					} else {
						v_clip += obj.getCellValue(i,j);
					}
				}
				
				if(i < obj.selectendrow) {
					v_clip += "\r\n";
				}
			}
			
			v_clip += "\r\n";
			system.clearClipboard();
			system.setClipboard("CF_UNICODETEXT", v_clip);
		} else if(e.keycode == 86) {
			var bAddrow = true;
			
			if(!utlf_IsNull(utlf_grdCopy_Paste.arguments[2])) {
				bAddrow = utlf_grdCopy_Paste.arguments[2];
			}
			
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			//cell count
			var nGrdCellCnt = obj.getCellCount("body");
			//cell position
			var nGrdCellPos = obj.getCellPos();
			//row position
			var nRowPos = eval(strGrdDsNm).rowposition;
			//arrText2 index
			var k = 0;
			//Dataset rowcount
			var nDsRowCnt = eval(strGrdDsNm).getRowCount();
			
			var t_clip = system.getClipboard("CF_UNICODETEXT");
			var strText = new String(t_clip);
			var arrText = new Array();
			var arrText2 = new Array();
			arrText = strText.split("\r\n");
			
			if(nDsRowCnt < (arrText.length + nRowPos -1)) {
				if(bAddrow) {
					
				} else {
					return false;
				}
			}
			
			//복사한 Row만큼
			for(var i = 0; i < arrText.length; i++) {
				if(utlf_IsNull(arrText[i])) {
					return;
				}
				
				arrText2 = arrText[i].split("	");

				//기존 dataset갯수보다 많은 경우
				if(nDsRowCnt <= nRowPos) {
					var nAddrow = eval(strGrdDsNm).addRow();
				}
				
				var nLoopCnt = (nGrdCellPos + arrText2.length);
				
				if(nLoopCnt > nGrdCellCnt) {
					nLoopCnt = nGrdCellCnt;
				}
				
				//Dataset setcolumn
				for(var j = nGrdCellPos; j < nLoopCnt; j++) {
					obj.setCellPos(j);
					obj.showEditor(true);
					obj.setEditText(arrText2[k]);
					k++;
					obj.showEditor(false);
				}
				
				nRowPos++;
				eval(strGrdDsNm).rowposition = nRowPos;
				k = 0;
			}
			
			return true;
		}
	}
}

/* Tabpage 1 이벤트 영역 시작 */
// 패턴구분 변경
function Tab00_tabpage1_div_search_rdo_ptGubun_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_setReload();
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

	if(Base.isEmpty(rdoVal) == false) {
		Tab00.tabpage1.st_STitle00.text = rdoTxt;
	} else {
		Tab00.tabpage1.st_STitle00.text = "보험사";
	}
	
	fnc_setReload();
	
	Tab00.tabpage2.div_search.cbo_insure.value = Tab00.tabpage1.div_search.Combo00.value;
	//Tab00.tabpage3.div_search.cbo_insure.value = Tab00.tabpage1.div_search.Combo00.value;
	fnc_searchProcOpt("tab1");
	
	fn_getHis();
}

function fn_getHis(){
	 // 작업이력 가져오기....
    var insureCD = Tab00.tabpage1.div_search.Combo00.value;
       
    fsp_clear();
	fsp_addSearch("contract:CollectionUpload_procOption_his", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""									// inDs
		, "ds_his=ds_output_his"	// outDs
		, "보험사코드="+ insureCD
		, ""
		, true
	);
}

// 엑셀 업로드
function Tab00_tabpage1_div_search00_btn_loadFile_onclick(obj:Button,  e:ClickEventInfo) {
	if(Base.isEmpty(insureCD)) {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		Tab00.tabpage1.div_search.Combo00.setFocus();
		return false;
	}
	
	fnc_init();
	fnc_exUpload();
	fnc_getSuNum();  // 수납번호 생성.
}
// 수납번호 생성
function fnc_getSuNum(){
 
 
  fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_suNum", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""						// inDs
		, "ds_suNum=ds_outputSuNum"	// outDs
		, "NumGbn=수납"
		, ""
		, true
	);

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
		} else {
			if(comSys.transNullToEmpty(fv_fName) == "") {
				fv_fName 	= ds_RAW_data.getColumn(0, thisCol - 1);
			} else {
				fv_fName 	= fv_fName + "|" + ds_RAW_data.getColumn(0, thisCol - 1);
			}
		}
		
		obj.setCellProperty("body", thisCol, "background", "papayawhip");
		obj.setCellProperty("body", thisCol, "background2", "papayawhip");
		
		//trace("fv_fName : " + fv_fName);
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
	var x			= fv_ePos;	// 엑셀에서 클릭한 col
	var y			= e.col;	// 표준포맷에서 클릭한 col
	var xNam		= fv_fName;	// 엑셀에서 클릭한 col head 명
	var exceptNum	= 0;
	
	if(xNam != "") {
		// 추출 리스트에서 체크, 보험사명, 업적년월, 수금반영일자 외 컬럼만 상단 엑셀 항목에서 내리는 거 가능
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
	var confirmMSG = insureNM;
	var delChk = Tab00.tabpage1.div_search00.delChk.value;
	var delMonth = Tab00.tabpage1.div_search.cp_dayCal.getData();
	
	confirmMSG += " 수금 데이터 업로드를 진행합니다.";
	
	if(delChk == "Y") {
		confirmMSG += "\n" + delMonth.substring(0, 4) + "년 " + delMonth.substring(4, 6) + "월 업로드한 자료가 삭제된 후 저장됩니다.";
	}
	
	confirmMSG += "\n\n계속하시겠습니까?";
	
	if(!comSys.showMsg(confirmMSG, "Q"))  return;
	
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
	);
		
}

//대량 작업 체크 후처리
function fn_afterWorkControl(ErrorCode, ErrorMsg, TrId){
	
	if(ErrorCode <> 0) return;
	
	var delChk = Tab00.tabpage1.div_search00.delChk.value;
	if(delChk == "Y") {
		fnc_delDB();
	} else {
		fnc_saveDB();
	}

}


// 패턴 옵션 창 펼치기 / 줄이기
function Tab00_tabpage1_div_search00_Div01_btn_ptOpenClose_onclick(obj:Button,  e:ClickEventInfo) {
	var ptOCVal = Tab00.tabpage1.div_search00.Div01.edt_ptOpenClose;
	
	if(ptOCVal.value == "N") {
		Tab00.tabpage1.div_search00.Div00.visible = false;
		Tab00.tabpage1.div_search00.Div02.visible = false;
		Tab00.tabpage1.div_search00.Div01.btn_ptOpenClose.text = "원래대로";
		Tab00.tabpage1.div_search00.Div01.position2 = "absolute r:1 l:0 t:0 h:87.39%";
		ptOCVal.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.Div00.visible = true;
		Tab00.tabpage1.div_search00.Div02.visible = true;
		Tab00.tabpage1.div_search00.Div01.btn_ptOpenClose.text = "넓게보기";
		Tab00.tabpage1.div_search00.Div01.position2 = "absolute l:0 w:22.81% t:0 h:87.39%";
		ptOCVal.value = "N";
	}
}

// 패턴 저장
function Tab00_tabpage1_div_search00_btn_savePattern_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_savePattern();
}

// 패턴 행 삭제
function Tab00_tabpage1_div_search00_btn_delPatternList_onclick(obj:Button,  e:ClickEventInfo) {
	ds_pattern.deleteRow(ds_pattern.rowposition);
}


// 필터 옵션 1번째, 2번째 선택
function Tab00_tabpage1_div_search00_Div02_cbo_filterGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fnc_searchFilterOpt();
}

// 필터 옵션 창 펼치기 / 줄이기
function Tab00_tabpage1_div_search00_Div02_btn_ftOpenClose_onclick(obj:Button,  e:ClickEventInfo) {
	var ftOCVal = Tab00.tabpage1.div_search00.Div02.edt_ftOpenClose;
	
	if(ftOCVal.value == "N") {
		Tab00.tabpage1.div_search00.Div00.visible = false;
		Tab00.tabpage1.div_search00.Div01.visible = false;
		Tab00.tabpage1.div_search00.Div02.btn_ftOpenClose.text = "원래대로";
		Tab00.tabpage1.div_search00.Div02.position2 = "absolute r:1 l:1 t:0 h:87.39%";
		ftOCVal.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.Div00.visible = true;
		Tab00.tabpage1.div_search00.Div01.visible = true;
		Tab00.tabpage1.div_search00.Div02.btn_ftOpenClose.text = "넓게보기";
		Tab00.tabpage1.div_search00.Div02.position2 = "absolute r:46.51% w:30.39% t:0 h:87.39%";
		ftOCVal.value = "N";
	}
}

// 필터 옵션 저장
function Tab00_tabpage1_div_search00_Div02_btn_saveRemoveOption_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_saveRemoveOpt();
}

// 필터 옵션 리스트 행 추가
function Tab00_tabpage1_div_search00_Div02_btn_addRemoveOpt_onclick(obj:Button,  e:ClickEventInfo) {
	dGubun = Tab00.tabpage1.div_search.rdo_ptGubun.value;

	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var nRow = ds_removeOption.addRow();
	ds_removeOption.setColumn(nRow, "업로드구분",	"수금");
	ds_removeOption.setColumn(nRow, "계약구분",	dGubun);
	ds_removeOption.setColumn(nRow, "처리구분",	"제거");
	ds_removeOption.setColumn(nRow, "보험사코드",	insureCD);
}

// 필터 옵션 리스트 행 삭제
function Tab00_tabpage1_div_search00_Div02_btn_delRemoveOpt_onclick(obj:Button,  e:ClickEventInfo) {
	ds_removeOption.deleteRow(ds_removeOption.rowposition);
}


// 추출 옵션 창 펼치기 / 줄이기
function Tab00_tabpage1_div_search00_Div00_btn_optOpenClose_onclick(obj:Button,  e:ClickEventInfo) {
	var optOCVal = Tab00.tabpage1.div_search00.Div00.edt_optOpenClose;
	
	if(optOCVal.value == "N") {
		Tab00.tabpage1.div_search00.Div01.visible = false;
		Tab00.tabpage1.div_search00.Div02.visible = false;
		Tab00.tabpage1.div_search00.Div00.btn_optOpenClose.text = "원래대로";
		Tab00.tabpage1.div_search00.Div00.position2 = "absolute r:0 l:1 t:0 h:87.39%";
		optOCVal.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.Div01.visible = true;
		Tab00.tabpage1.div_search00.Div02.visible = true;
		Tab00.tabpage1.div_search00.Div00.btn_optOpenClose.text = "넓게보기";
		Tab00.tabpage1.div_search00.Div00.position2 = "absolute r:0 w:46.22% t:0 h:87.39%";
		optOCVal.value = "N";
	}
}

// 추출 옵션 저장
function Tab00_tabpage1_div_search00_btn_saveOption_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_saveOpt();
}

// 추출 옵션 리스트 행 추가
function Tab00_tabpage1_div_search00_btn_addOpt_onclick(obj:Button,  e:ClickEventInfo) {
	if(insureCD == "") {
		comSys.showMsg("보험사를 선택하세요.", "I");
		return false;
	}
	
	var nRow = ds_option.addRow();
	ds_option.setColumn(nRow, "업로드구분",	"수금");
	ds_option.setColumn(nRow, "계약구분",		"");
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
		
		if(rYN == "1") {
			chkFilterApply = true;
		
			for(var j = 0; j < ds_RAW_data.colcount; j++) {
				// 2019.05.31 첫번째 타이틀 영역이 띄어쓰기가 있는 경우가 존재하여 강제 공백 제거
				ds_RAW_data.setColumn(0, "Column" + j, String(ds_RAW_data.getColumn(0, "Column" + j)).trim());
			
				colTit = String(ds_RAW_data.getColumn(0, "Column" + j));
				colTit = colTit.trim();
			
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
										//trace(filterStr);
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
		
	ds_RAW_data.filterstr = filterStr;
	
	Tab00.tabpage1.exGrid01.redraw(true);
	ds_RAW_data.enableevent = true;
}

// 추출클릭 초기화
function Tab00_tabpage1_btn_resetClick_onclick(obj:Button,  e:ClickEventInfo) {
	fv_fName = "";
	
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
	
	utlf_grdCopy_Paste(obj, e);
}

// Shift Key 땐 상태일 때
function Tab00_tabpage1_exGrid01_onkeyup(obj:exGrid, e:KeyEventInfo) {
	fv_chkShift = e.shiftKey;
	
	utlf_grdCopy_Paste(obj, e);
}


// 추출 리스트에서 증권번호 중복체크 (현재 감춘 기능)
function Tab00_tabpage1_btn_chkConNum_onclick(obj:Button,  e:ClickEventInfo) {
	var icnt = fv_targetDs.getRowCount();
	var sTmp = "";
	var sameVal = "N";
	var chkVal = "0";
	var chkCnt = 0;
	var chkCan = false;
	var chkCan1 = false;
	
	var conNumPos = 0;
	
	var schTxt = fv_outputGrd.getCellProperty("Head", 4, "text");
	var schTxt1 = fv_outputGrd.getCellProperty("Head", 14, "text");
	
	if(schTxt.indexOf("▲") > -1 || schTxt.indexOf("▼") > -1) {
		chkCan = true;
	}
	
	if(schTxt1.indexOf("▼") > -1) {
		chkCan1 = true;
	}
	
	if(!chkCan) {
		comSys.showMsg("증권번호를 먼저 정렬해주세요.", "I");
		return;
	}
	
	if(!chkCan1) {
		comSys.showMsg("최종입금일을 내림차순으로 정렬해주세요.", "I");
		return;
	}
	
	// 체크 초기화
	Tab00.tabpage1.exGrid_longPay.redraw(false);
	fv_targetDs.enableevent = false;
	
	for(var i = 0; i < icnt; i++) {
		fv_targetDs.setColumn(i, "체크", "0");
	}
	
	fv_targetDs.enableevent = true;
	Tab00.tabpage1.exGrid_longPay.redraw(true);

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
		//fv_targetDs.setColumn(i, "체크", chkVal);
		fv_targetDs.setColumn(i, "증권번호중복여부", sameVal);
	}
	
	if(chkCnt == 0) {
		comSys.showMsg("중복된 증권번호가 없습니다.", "I");
	} else {
		comSys.showMsg("중복된 증권번호가 " + chkCnt + "건 발견되었습니다.", "I");
	}
}

// 추출 리스트에서 업적년월 이후 계약건 제거
function Tab00_tabpage1_btn_afterConDel_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_outputDataDel("afterConDate");
}

// 추출 리스트에서 선납 건 제거
// 최종입금일자가 업적년월이랑 같은 년월에 입금되었고, 최종월도가 업적년월 보다 큰 것
function Tab00_tabpage1_btn_advPayDel_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_outputDataDel("AdvPay");
}

// 추출 리스트에서 소멸일 이전 납입 건 제거
function Tab00_tabpage1_btn_extDel_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_outputDataDel("extDate");
}

// 추출 리스트에서 업적년월 최종월도가 일치하지 않은 건 삭제 (패턴구분이 기타 일 때만..)
function Tab00_tabpage1_btn_notEqualDel_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_outputDataDel("NotEqual");
}

// 추출 리스트에서 체크된 것만 삭제
function Tab00_tabpage1_btn_delOutList_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_outputDataDel("chk");
}

// 추출 리스트에서 선택한 Column 내용 삭제
function Tab00_tabpage1_btn_delCol_onclick(obj:Button,  e:ClickEventInfo) {


	//fv_outHeadName = obj.getCellProperty("head", y, "text");
	//fv_outBodyName = obj.getCellProperty("body", y, "text");
	
	 
			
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

// 추출 리스트 확대 / 축소
function Tab00_tabpage1_btn_zoom_onclick(obj:Button,  e:ClickEventInfo) {
	var edtZoom = Tab00.tabpage1.edt_zoom;
	
	if(edtZoom.value == "N") {
		Tab00.tabpage1.div_search00.visible = false;
	
		Tab00.tabpage1.st_STitle.position2 = "absolute l:0 w:190 t:8.6% h:19";
		Tab00.tabpage1.sta_upGridListCnt.position2 = "absolute l:87 w:111 t:8.6% h:19";
		Tab00.tabpage1.btn_zoom.position2 = "absolute r:0 w:75 t:8.6% h:19";
		Tab00.tabpage1.btn_zoom.text = "원래대로";
		
		fv_outputGrd.position2 = "absolute l:0 r:0 t:11.66% h:89.98%";
		
		edtZoom.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.visible = true;
	
		Tab00.tabpage1.st_STitle.position2 = "absolute l:0 w:190 t:69.68% h:19";
		Tab00.tabpage1.sta_upGridListCnt.position2 = "absolute l:87 w:111 t:69.68% h:19";
		Tab00.tabpage1.btn_zoom.position2 = "absolute r:0 w:44 t:66.14% h:48";
		Tab00.tabpage1.btn_zoom.text = "크게\n보기";
		
		fv_outputGrd.position2 = "absolute l:0 r:0 t:72.94% h:28.97%";
		
		edtZoom.value = "N";
	}
}

// 추출 리스트 전체 체크 및 해제
function Tab00_tabpage1_exGrid_longPay_onheadclick(obj:Grid, e:GridClickEventInfo) {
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


// 엑셀 Dataset 변경 시
function ds_RAW_data_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	var chaRowCnt;
	var chkEvent = false;

	Tab00.tabpage1.sta_exGridListCnt.text = comSys.getGridRowCntText(obj);
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
	
	if(e.reason == "20") { // 행 삭제 처리일 경우
		fv_targetDs.deleteRow(fv_targetDs.rowcount);
		
		chkEvent = true;
	} else if(e.reason == "31" || e.reason == "41") { // 필터 처리일 경우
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
		if(Tab00.tabpage1.div_search00.btn_saveDB.enable == true) {
			comSys.showMsg("엑셀(원본) 데이터에 변경 사항이 발생하였습니다. 해당 경우에는 추출을 다시 하셔야 합니다.", "I");
		}
	}
}

// 수금 Dataset 변경 시
function ds_pay_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 1 이벤트 영역 끝 */

/* Tabpage 2 이벤트 영역 시작 */
// 업적년월 값 변경 시(꼼수인듯..)
function Tab00_tabpage2_div_search_cp_monthCal_onkillfocus(obj:cp_monthCal, e:KillFocusEventInfo) {
	//fn_afterProcOptSearch();
}

// 보험사 구분 선택
function Tab00_tabpage2_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	ds_insure4.filter("STR_RELATION2 == '" + obj.value + "'");
}

// 보험사 선택 => 수금 최종반영 옵션 불러오기
function Tab00_tabpage2_div_search_cbo_insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	Tab00.tabpage1.div_search.Combo00.value = Tab00.tabpage2.div_search.cbo_insure.value;
    fnc_searchProcOpt("tab2");
}


// 수금 최종반영 옵션 저장
function Tab00_tabpage2_Div00_btn_saveProcOption_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_saveProcOpt();
}


// 수금 최종반영
function Tab00_tabpage2_btn_saveDB_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_payApplyDB();
}

// 체크삭제
function Tab00_tabpage2_btn_delChkOutList_onclick(obj:Button,  e:ClickEventInfo) {
	for(var i = ds_payTmpList.rowcount; i >= 0; i--) {
		if(ds_payTmpList.getColumn(i, "체크") == "1") {
			ds_payTmpList.deleteRow(i);
		}
	}
}


// 그리드 리스트 전체 체크 및 해제
function Tab00_tabpage2_exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo) {
	var chkVal = obj.getCellProperty("Head", 0, "text");
	var setVal = "";
	
	if(chkVal == "1") {
		setVal = "1";
	} else {
		setVal = "0";
	}
	
	var ds = obj.binddataset;
	
	for(var i = 0; i < ds.rowcount; i++) {
		ds.setColumn(i, "체크", setVal);
	}
}

// 수금업로드리스트 더블 클릭 시 보유계약 상세 팝업 창
function Tab00_tabpage2_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	
	var nInsureCD	= ds_payTmpList.getColumn(e.row, "보험사코드");
	var nInsureNum	= ds_payTmpList.getColumn(e.row, "증권번호");
	
	fn_openContractDetail(nInsureCD, nInsureNum);
}


// 수금업로드리스트 조회 후
function ds_payTmpList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage2.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 수금업로드리스트 Dataset 상태 변경 시
function ds_payTmpList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	//fv_cntTxt.text = comSys.getGridRowCntText(obj);
}

// 수금업로드리스트 행 변경 시
function ds_payTmpList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	//fnc_searchDetail("PRE");
}
/* Tabpage 2 이벤트 영역 끝 */

/* Tabpage 3 이벤트 영역 시작 */
// 수금인 조회
function div_search_btn_00_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("COLSAWON_CD", "COLSAWON_NM");
}

// 수금인 조회 입력 초기화
function Tab00_tabpage3_div_search_btn_initCollectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("COLSAWON_CD", "COLSAWON_NM");
}


// 보험사 구분 선택
function Tab00_tabpage3_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	if(obj.value <> "") {
		ds_insure2.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + obj.value + "'");
	} else {
		ds_insure2.filter("STR_RELATION2 != ''");
	}
}

// 수금 데이터 삭제
function Tab00_tabpage3_btn_delDB_onclick(obj:Button,  e:ClickEventInfo) {
	var delDate = Tab00.tabpage3.div_search.cp_monthCal.getData();
	var delInsure = Tab00.tabpage3.div_search.cbo_insure.value;
	var delInsureNM = Tab00.tabpage3.div_search.cbo_insure.text;
	
	if(Base.isEmpty(delInsure)) {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		Tab00.tabpage3.div_search.cbo_insure.setFocus();
		return false;
	}
	
	if(comSys.showMsg(delDate.substring(0, 4) + "년 " + delDate.substring(4, 6) + "월 " + delInsureNM + " 수금 데이터를 삭제하시겠습니까?", "Q")) {
		fn_removeData(delDate, delInsure);
	}
}

// 수금리스트 Grid 더블 클릭 시 보유계약 상세 팝업 창
function Tab00_tabpage3_grd_payList_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var nInsureCD	= ds_payList.getColumn(e.row, "보험사코드");
	var nInsureNum	= ds_payList.getColumn(e.row, "증권번호");
	
	fn_openContractDetail(nInsureCD, nInsureNum);
}


// 수금리스트 Dataset rowposition 변경 시
function ds_payList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fnc_searchDetail();
}

// 수금리스트 Dataset 상태 변경 시
function ds_payList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 3 이벤트 영역 끝 */

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName, dsNam) {
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
   /*
		170517 FileDialog00생성 방법 변경.송하나
		var virtualFile = FileDialog00.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
	*/
 	var fdlg = new FileDialog;    
    var virtualFile =  fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;   
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(dsNam.saveCSV());
	vfile.close();
}


// 수금업로드 탭에서 전월마감일자 변경시 수금업로드리스트의 값도 업데이트
function Tab00_tabpage1_div_search_cp_dayCal00_onkillfocus(obj:cp_dayCal, e:KillFocusEventInfo) {
	Tab00.tabpage2.Div00.cp_dayCal.setData(Tab00.tabpage1.div_search.Div00.cp_dayCal00.getData());
}

function Tab00_tabpage2_Div00_cp_dayCal_onkillfocus(obj:cp_dayCal, e:KillFocusEventInfo) {
	Tab00.tabpage1.div_search.Div00.cp_dayCal00.setData(Tab00.tabpage2.Div00.cp_dayCal.getData());
}

function Tab00_tabpage4_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var iCol    = e.col;  // 전체(4), 계약반영건(5), 계약미반영건(6)
	var sDate   = ds_tab4.getColumn(ds_tab4.rowposition,"수금반영일자");
	var sInsure = ds_tab4.getColumn(ds_tab4.rowposition,"보험사코드");
	var suNum   = ds_tab4.getColumn(ds_tab4.rowposition,"수금번호");
	
	var sGbn  = ""
	var sCheck = false;
	  
	 switch(iCol) {
		case 4 :
			 sGbn ="";
			 sCheck = true;
			 break;
		case 5 :
			 sGbn ="Y";
			 sCheck = true;
			 break;
		case 6 :
			 sGbn ="N";
			 sCheck = true;			 
	         break;
	    case 7 :    // 초기화 작업...
	       sCheck = false;	
	       break;
	  }   
	
	    
	  if (iCol == 7 ){
	  
			if(comSys.showMsg(" 수금 업로드를 초기화(삭제) 하시겠습니까?", "Q")) {
			
			
				 fsp_clear();
				 fsp_addSingle("10.metlife/contract:ContractUpload_payUpload_d4", "", 0, "N");
				 // 서버 호출 
				 fsp_callService(
					""
					, ""
					, "ds_input="
					, ""		// outDs
					, "수금반영일자="		+ sDate
					+ " 보험사코드="		+ sInsure
					+ " 수금번호="  		+ suNum
					, "fn_afterSearchPay5_del"
					, false
				 );
			   }
			   
	       
	   }
	   else {
	    
				if (sCheck == false){
				   ds_tab4_dtl.clearData();
				   return;
				}
				
				fsp_clear();
				fsp_addSearch("10.metlife/contract:ContractUpload_pay_s5", false);
				// connect the server 
				fsp_callService(
					""
					, ""
					, "ds_input="						// inDs
					, "ds_tab4_dtl=ds_output"				// outDs
					, "수금반영일자="		+ sDate
					+ " 보험사코드="		+ sInsure
					+ " 수금번호="  		+ suNum
					+ " 구분="	+ sGbn 
					, "fn_afterSearchPay5"			// callback
					, false
					, false
					, false 
				);
	 }	  
}

// 조회 Callback
function fn_afterSearchPay5(ErrorCode, ErrorMsg) {
	Tab00.tabpage4.sta_exGridListCnt00.text = comSys.getGridRowCntText(ds_tab4_dtl);
	ds_tab4_dtl.rowposition=-1; 
}
function fn_afterSearchPay5_del(ErrorCode, ErrorMsg) { // 초기화,.
 
	if(ErrorCode > 0) {
		comSys.showMsg("수금 업로드 데이터 초기화[삭제]가 실패하였습니다.", "W", ["삭제"]);
	} else {
	    comSys.showMsg("수금 업로드 데이터 초기화[삭제]가 성공하였습니다.", "I", ["삭제"]);
		fn_search();
	}
}
function Tab00_tabpage2_btn_saveDB02_onclick(obj:Button,  e:ClickEventInfo)
{
   fnc_tab2_getData();
   
}
function fnc_tab2_getData(){

	  var sCd_Dept		= "";
	  var sDate			= "";
	  var insuCode = Tab00.tabpage2.div_search.cbo_insure.value;
	 
		ds_payTmpList.clearData();
		ds_payTmpListDetail.clearData();
	
		sDate = Tab00.tabpage2.div_search.cp_dayCal00.getData();
		
		fspSchName = "ContractUpload_payUpload_s";
		fv_schDs = ds_payTmpList;
		fv_schDsTxt = "ds_payTmpList";
		
		schInputDs = ds_input;
		schInputDsTxt = "ds_input";
		
		schCallBack = "fn_afterSearch";
		 
		
		//fv_schArg = "납입회차계산여부="		+ Tab00.tabpage2.Div00.chk_payNum.value;
		//fv_schArg += " 입금보험료계산여부="	+ Tab00.tabpage2.Div00.chk_payPrice.value;
		//fv_schArg += " 최종월도계산여부="		+ Tab00.tabpage2.Div00.chk_payNum01.value;
	//	fv_schArg = " 누락계약여부=0"; 
		
		schInputDs.setColumn(0, "누락계약여부",	"1");  // 누락건 = 1
		schInputDs.setColumn(0, "INSURE_CD",	insuCode);
		
	   
	//if(schInputDsTxt != "") {
		schInputDs.setColumn(0, "SHOP_CD",		sCd_Dept);
		schInputDs.setColumn(0, "WORK_SDATE",	sDate);
		
		fsp_clear();
		fsp_addSearch("10.metlife/contract:" + fspSchName, false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=" + schInputDsTxt	// inDs
			, fv_schDsTxt + "=ds_list"		// outDs
			, "" //fv_schArg
			, schCallBack
			, false
			, false
			, false
		);
	//}
		
} 
function Tab00_tabpage2_btn_getUB_onclick(obj:Button,  e:ClickEventInfo)
{
   fn_get_misList();
}
function fn_get_misList(){
	 //  수금과 계약최종월도 미매칭건 조회
	           var sInsure = Tab00.tabpage2.div_search.cbo_insure.value;
	 
	            fsp_clear();
				fsp_addSearch("10.metlife/contract:ContractUpload_payUpload_s2", false);
				// connect the server 
				fsp_callService(
					""
					, ""
					, "ds_input="						// inDs
					, "ds_tab2_misList=ds_output"				// outDs
					, "구분=s"	 
					+ " 보험사코드="		+ sInsure 
					, "fn_afterSearchTab2_List"			// callback
					, false
					, false
					, false 
				);
}

function fn_afterSearchTab2_List(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["조회"]);
	} else {
		//comSys.showMsg("조회 되었습니다.", "I");
		ds_tab2_misList.rowposition=-1;
		Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab2_misList);
	}
}


function Tab00_tabpage2_btn_saveDB00_onclick(obj:Button,  e:ClickEventInfo)
{
	// 수금 <=> 계약 최종월도 미매칭건,,, 체크건만 처리하기
	 
	var stdInsureCD = Tab00.tabpage2.div_search.cbo_insure.value;
	
	trace(stdInsureCD);
	
	if(stdInsureCD == "") {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		return;
	}
	 
	if(comSys.showMsg(" [최종월도] 미매칭 건을 매칭 처리하시겠습니까?", "Q")) {
		
			fsp_clear();
			fsp_addSave(
				""		// insert
				, "10.metlife/contract:ContractUpload_payUpload_i2"		// update
				, ""		// delete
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
				,""
				,"ds_input=ds_tab2_misList:U"		// inDs
				,""								// outDs
				,"구분=A 보험사코드="+stdInsureCD						// args 
				,"fn_afterSearchTab2_ListSave"
				,false
			);
	}
}

function fn_afterSearchTab2_ListSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("반영[최종월도=>매칭] 되었습니다.", "I");
		fn_get_misList();
		//ds_tab2_misList.rowposition=-1;
	}
}

function Tab00_tabpage2_btn_getUB00_onclick(obj:Button,  e:ClickEventInfo)
{
  fn_get_misList2();
}
	
function fn_get_misList2(){
	 //  현재 실효인데, 수금정상으로 들어온건.
	 
	           var sInsure = Tab00.tabpage2.div_search.cbo_insure.value;
	 
	            fsp_clear();
				fsp_addSearch("10.metlife/contract:ContractUpload_payUpload_s2", false);
				// connect the server 
				fsp_callService(
					""
					, ""
					, "ds_input="						// inDs
					, "ds_tab2_misList2=ds_output"				// outDs
					, "구분=s2"	 
					+ " 보험사코드="		+ sInsure 
					, "fn_afterSearchTab2_List2"			// callback
					, false
					, false
					, false 
				); 
}

function fn_afterSearchTab2_List2(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["조회"]);
	} else {
		//comSys.showMsg("조회 되었습니다.", "I");
		ds_tab2_misList.rowposition=-1;
		Tab00.tabpage2.sta_gridListCnt02.text = comSys.getGridRowCntText(ds_tab2_misList2);
	}
}

function Tab00_tabpage2_btn_saveDB03_onclick(obj:Button,  e:ClickEventInfo)
{
	// 실효 <=> 수금 정상인건...처리하기 ,  체크된것만...	 
	var stdInsureCD = Tab00.tabpage2.div_search.cbo_insure.value; 
	
	if(stdInsureCD == "") {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		return;
	}
	 
	if(comSys.showMsg(" 현재 [실효]건 => 수금정상 : 계약상태 => 정상으로 처리하시겠습니까?", "Q")) {
		
			fsp_clear();
			fsp_addSave(
				""		// insert
				, "10.metlife/contract:ContractUpload_payUpload_i2"		// update
				, ""		// delete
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
				,""
				,"ds_input=ds_tab2_misList2:U"		// inDs
				,""								// outDs
				,"구분=B 보험사코드="+stdInsureCD						// args 
				,"fn_afterSearchTab2_ListSave2"
				,false
			);
	}
}

function fn_afterSearchTab2_ListSave2(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("계약상태 반영[실효=>정상] 되었습니다.", "I");
		fn_get_misList2();
		//ds_tab2_misList.rowposition=-1;
	}
}
function ds_upload_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo)
{
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
