/********************************************************************************
 * Name			: CarContractUpload.xfdl
 * Title		: 업로드(자동차)
 * Desc			: 업로드(자동차)
 * 작성자		: JM,Oh
 * 작성일		: 2016.06.27
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode = "0000000001"; // 회사전체..코드
  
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

// 탭 변경 시 조회 건수 대상 Text Obj 변수 설정
var fv_cntTxt;

// Tabpage 1 (계약업로드)에 사용되는 전역변수 설정 - 구분 및 계약구분 변수 선언
var uGubun, insureCD, insureNM, dGubun;
var fv_fspName, fv_fspName_del, fv_fspName_app;
var fv_targetDs, fv_targetDsTxt, fv_outputGrd;
var fv_arg;

// Tabpage 2, 3 (업로드결과조회, 업로드통계조회)에 사용되는 전역변수 선언
var fspSchName, fspUpName, fspDelName;
var fv_schDs, fv_schDsTxt, fv_schGrd;
var fv_schArg;

// 공통으로 사용되는 전역변수 선언
var commArg;

var fv_iDatsetCnt_org = 0;
var fv_iDatsetCnt = 0;
var fv_iRowDisplayCnt = 0;
var fv_iProcCnt = 1000;		// DB에 한번에 올리는 처리건수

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
		{code:"IS01",	dsName:"ds_insure1",	selecttype:"S", targetObj:Tab00.tabpage1.div_search.cbo_insure}			// Tab page1 - 보험사
		,{code:"IS01",	dsName:"ds_insure2",	selecttype:"A", targetObj:Tab00.tabpage2.div_search.cbo_insure}			// Tab page2 - 보험사
		,{code:"OG25",	dsName:"ds_org",		selecttype:"A", targetObj:Tab00.tabpage2.div_search.cbo_cdAuthority}	// Tab page2 - 조직
		,{code:"IS01",	dsName:"ds_insure3",	selecttype:"A", targetObj:Tab00.tabpage3.div_search.cbo_insure}			// Tab page3 - 보험사
		
		,{code:"IS1012", dsName:"ds_IS1012",targetObj:Tab00.tabpage2.grd_conCarKeepList,bindcolumn:"사업용구분",edit:"true"} // 사업용구분
		,{code:"IS1013", dsName:"ds_IS1013",targetObj:Tab00.tabpage2.grd_conCarKeepList,bindcolumn:"우량구분",edit:"true"} // 우량구분
		,{code:"IS148",  dsName:"ds_IS148",targetObj:Tab00.tabpage2.grd_conCarKeepList,bindcolumn:"업무구분코드",edit:"false"} // 업무구분코드 
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);

	// 동적으로 조직콤보 갯수가 변경될때
	Tab00.tabpage2.div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	Tab00.tabpage2.div_search.exOrg_dept.SetDeptCode = fv_deptCode;		// 소속상위코드
	Tab00.tabpage2.div_search.exOrg_dept.exFn_compoClear();				// 조직콤포넌트 초기화
	
	// 보험사코드 구분 필터 처리
	ds_insure1.setColumn(0,"STR_RELATION1","T");
	ds_insure1.filter("STR_RELATION1 == 'T'");
	ds_insure2.setColumn(0,"STR_RELATION1","T");
	ds_insure2.filter("STR_RELATION1 == 'T'");
	ds_insure3.setColumn(0,"STR_RELATION1","T");
	ds_insure3.filter("STR_RELATION1 == 'T'");
	
	// 보험사정렬
	ds_insure1.updateSortGroup("S:+NO_SORT");
	ds_insure2.updateSortGroup("S:+NO_SORT");
	ds_insure3.updateSortGroup("S:+NO_SORT");
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// Tabpage 1 전역 변수 설정
	uGubun = Tab00.tabpage1.div_search.cbo_conGubun.value;
	insureCD = Tab00.tabpage1.div_search.cbo_insure.value;
	insureNM = Tab00.tabpage1.div_search.cbo_insure.text;
	dGubun = Tab00.tabpage1.div_search.rdo_gbn.value;
	
	fv_fspName = "CarContractUpload_new_" + insureCD + "_i";
	fv_fspName_del = "CarContractUpload_new_" + insureCD + "_ad";
	fv_fspName_app = "CarContractUpload_new_" + insureCD + "_a";
	
	fv_targetDs = ds_output_list;
	fv_targetDsTxt = "ds_output_list";
	
	fv_cntTxt = Tab00.tabpage1.Div01.sta_upGridListCnt;
	fv_outputGrd = Tab00.tabpage1.Div01.exGrid00;
	
	// Tabpage 2, 3 전역 변수 설정
	fspSchName = "CarContractUpload_new_s";
	fspUpName = "CarContractUpload_new_u";
	fspDelName = "CarContractUpload_new_d";
	
	fv_schDs = ds_carNewList;
	fv_schDsTxt = "ds_carNewList";
	fv_schGrd = Tab00.tabpage2.grd_conCarNewList;
	
	// 공통으로 사용되는 전역 변수 설정
	commArg = "등록사원코드=" + gv_userId;
	
	// Tabpage 1
	Tab00.tabpage1.div_search.cp_monthCal.setData(bToday);
	
	// Tabpage 2
	Tab00.tabpage2.div_search.cp_monthCal.setData(bToday);
	//Tab00.tabpage2.div_search.cp_periodReceiptDate.setData([bFirstDate, bLastDate]);
	Tab00.tabpage2.div_search.cp_periodReceiptDate.setData(['', '']);
	Tab00.tabpage2.div_search.cp_periodReceiptDate.setNullValue("F");
	
	Tab00.tabpage2.grd_conCarKeepList.position2 = "absolute l:0 r:0 t:182 b:29.46%";
	
	// Tabpage 3
	Tab00.tabpage3.div_search.cp_monthCal.setData(bToday);
	
	fnc_setReload();
    
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/* FORM 공통 FUNCTION 영역 시작 */
/**
 * 사용자정보 조회
 */ 
function fn_search() {
	var tIndex = Tab00.tabindex;
	var sCd_Dept = "";
	
	if(tIndex == 1) {
		sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
		if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
		
		fv_schArg = "업로드구분="	+ Tab00.tabpage2.div_search.cbo_conGubun.value;
		fv_schArg += " 매칭여부="	+ Tab00.tabpage2.div_search.rdo_match.value;
		
		ds_input.setColumn(0, "점포코드",		sCd_Dept);
		ds_input.setColumn(0, "업적년월",		Tab00.tabpage2.div_search.cp_monthCal.getData());
		ds_input.setColumn(0, "영수시작일자", Tab00.tabpage2.div_search.cp_periodReceiptDate.getData()[0]);
		ds_input.setColumn(0, "영수종료일자", Tab00.tabpage2.div_search.cp_periodReceiptDate.getData()[1]);
		
		fsp_clear();
		fsp_addSearch("contract:" + fspSchName, false);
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
	} else if(tIndex == 2) {
		fv_schArg = "WORK_SDATE="		+ Tab00.tabpage3.div_search.cp_monthCal.getData();
		fv_schArg += " UPLOAD_GUBUN="	+ Tab00.tabpage3.div_search.cbo_conGubun.value;
		fv_schArg += " CONTRACT_GUBUN="	+ "자동차";
		fv_schArg += " INSURE_CD="		+ Tab00.tabpage3.div_search.cbo_insure.value;
		
		fsp_clear();
		fsp_addSearch("contract:ContractUpload_log_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"		// inDs
			, "ds_uploadLog=ds_list"	// outDs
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
	
	switch(tIdx) {
		case 0 :
			break;
			
		case 1 :
			// 저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(fv_schDs)) {
				comSys.showMsg("I0010","I");
				return;
			}
			
			// 밸리데이션 체크
			if(!comValid.isValid(fv_schGrd)) return;
		   
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"contract:"		+ fspUpName			// insert
					, "contract:"	+ fspUpName			// update
					, "contract:"	+ fspDelName		// delete
					, ""								// flag column 명
					, ""								// key sql id
					, 0									// key 증가 값
					, "" 
					, 0 
					, "N"								// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, "ds_input=" + fv_schDsTxt + ":U"	// inDs
					, ""								// outDs
					, commArg							// args
					, "fn_afterUploadSave"
					, false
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
	var targetGrid, targetTitle;
	
	if(tIdx > 0) {
		if(tIdx == 1) {
			targetGrid = fv_schGrd;
			targetTitle = "업로드결과리스트";
		} else if(tIdx == 2) {
			targetGrid = Tab00.tabpage3.grd_conLogList;
			targetTitle = "업로드통계리스트";
		}

		comSys.exportExcel2(targetGrid, targetTitle, "Sheet1", false);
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


// 추출 패턴 조회 콜백
function fn_afterSearchPattern() {
	if(insureCD <> "") {
		fnc_searchOutputPattern();
	}
}

// 추출 리스트 양식 조회 콜백
function fn_afterSearchOutputPattern() {
	var nRowCnt = ds_basicCode.rowcount;
	
	if(nRowCnt > 0) {
		fv_outputGrd.redraw(false);
	
		if(insureCD <> "") {
			for(var j = 0; j < ds_output_list.colcount; j++) { // 그리드 헤더 초기화..
				fv_outputGrd.setCellProperty("head", j, "text", "");       
			}
			
			for(var i = 0; i < nRowCnt; i++) {
				fv_outputGrd.setCellProperty("head", i, "text", ds_basicCode.getColumn(i, "컬럼명"));
			}
		}
		
		fv_outputGrd.redraw(true);
	} else {
		for(var j = 0; j < ds_output_list.colcount; j++) { // 그리드 헤더 초기화..
			fv_outputGrd.setCellProperty("head", j, "text", "");       
		}
	
		comSys.showMsg("해당 보험사는 추출 리스트가 존재하지 않습니다.", "I");
	}
}


// 계약 Excel Upload 삭제 콜백
function fn_afterConDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("계약 업로드 데이터 삭제가 실패하였습니다.", "W", ["삭제"]);
	} else {
		fnc_saveDB();
	}
}

// 계약 Excel Upload Temp 저장 콜백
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
			Tab00.tabpage1.Div01.Grid00.visible = false;
			ds_result_txt.clearData();
			
			for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
				strDsName = "dsRAW_" + i;
				var v_rtnObj = this.removeChild(strDsName);
			}
			
			fnc_applyDB();
			/*comSys.showMsg("계약 데이터 업로드가 완료되었습니다.", "I");
			fnc_setDsServCallFunc();
			fnc_init();*/
			return;
		}
		
		// DB처리..  
		if(fv_iDatsetCnt >= 0) {		  
			fnc_dbproc("", strDsName, oDs);
		}
	}
}

// 계약 Excel Upload 저장 콜백
function fn_afterConApply(ErrorCode, ErrorMsg) {
	var sDate = Tab00.tabpage1.div_search.cp_monthCal.getData();
	var conGbn = Tab00.tabpage1.div_search.cbo_conGubun.value;
	var insuCode = Tab00.tabpage1.div_search.cbo_insure.value;

	if(ErrorCode > 0) {
		comSys.showMsg("계약 데이터 업로드가 실패하였습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("계약 데이터 업로드가 완료되었습니다.", "I");
		fnc_setDsServCallFunc();
		fnc_init();
		
		// 업로드 후 해당 업적년월, 보험사 기준 값을 업로드결과조회 및 업로드통계조회의 조건으로 자동 셋팅
		Tab00.tabpage2.div_search.cp_monthCal.setData(sDate);
		Tab00.tabpage2.div_search.cbo_conGubun.value = conGbn;
		Tab00.tabpage2.div_search.cbo_insure.value = insuCode;
		fnc_chgGrid(uGubun);
		
		Tab00.tabpage3.div_search.cp_monthCal.setData(sDate);
		Tab00.tabpage3.div_search.cbo_conGubun.value = conGbn;
		Tab00.tabpage3.div_search.cbo_insure.value = insuCode;
	}
}
/* Tabpage 1 CALLBACK FUNCTION 영역 끝 */

/* Tabpage 2 CALLBACK FUNCTION 영역 시작 */
// 조회 Callback
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	
	if(Tab00.tabindex == 1) {
		fn_searchDetail();
	}
}

// 상세조회 Callback
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.Div00.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_carListDetail);
	
	// Dataset Grid Format 자동 셋팅
	gfn_setDrawGrid(Tab00.tabpage2.Div00.grd_conCarDetailList, 9, 20);
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = Tab00.tabpage2.div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

// 저장 Callback
function fn_afterUploadSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 사원 매칭 처리 콜백
function fn_afterMatchUdate(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) { // 실패
		comSys.showMsg("E0002", "W", ["매칭저장"]);
		
	} else {
		comSys.showMsg("I0004", "I"); 
		fn_search();
	}
}

// 최종반영 Callback
function fn_afterApply(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("계약 반영에 실패하였습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("계약에 반영되었습니다.", "I");
	}
}
/* Tabpage 2 CALLBACK FUNCTION 영역 끝 */

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/* Tabpage 1 사용자 FUNCTION 영역 시작 */
// 전역 변수 및 Dataset 재설정, 패턴 조회 함수 모음
function fnc_setReload() {
	fnc_setDsServCallFunc();
	fnc_init();
	fnc_searchPattern();
}

// 업로드구분 및 계약구분에 따라 대상 Dataset, Fsp명, Callback 함수 설정
function fnc_setDsServCallFunc() {
	uGubun = Tab00.tabpage1.div_search.cbo_conGubun.value;
	insureCD = Tab00.tabpage1.div_search.cbo_insure.value;
	insureNM = Tab00.tabpage1.div_search.cbo_insure.text;
	dGubun = Tab00.tabpage1.div_search.rdo_gbn.value;
	
	switch(uGubun) {
		case "신계약" :
			if(dGubun == "실적") {
				fv_fspName = "CarContractUpload_new_" + insureCD + "_i";
				fv_fspName_del = "CarContractUpload_new_" + insureCD + "_ad";
				fv_fspName_app = "CarContractUpload_new_insure_a";
			} else {
				fv_fspName = "CarContractUpload_new2_" + insureCD + "_i";
				fv_fspName_del = "CarContractUpload_new2_" + insureCD + "_ad";
				fv_fspName_app = "CarContractUpload_new2_insure_a";
			}
			
			break;
			
		case "수수료" :
			fv_fspName = "CarContractUpload_pay_" + insureCD + "_i";
			fv_fspName_del = "CarContractUpload_pay_" + insureCD + "_ad";
			fv_fspName_app = "CarContractUpload_pay_insure_a";
			break;
	}
}

// 작업창 초기화
function fnc_init() {
	ds_RAW_data.clearData();	// 엑셀 Dataset 초기화
	fv_targetDs.clearData();	// 추출 리스트 Dataset 초기화
	
	Tab00.tabpage1.Div00.sta_exGridListCnt.text = comSys.getGridRowCntText(ds_RAW_data);
	Tab00.tabpage1.Div01.sta_upGridListCnt.text = comSys.getGridRowCntText(fv_targetDs);
	Tab00.tabpage1.div_search00.btn_saveDB.enable = false;
	
	// 엑셀 리스트 Header Background Color 초기화
	var cellCnt = Tab00.tabpage1.Div00.exGrid01.getCellCount("Head");
	
	for(var j = 0; j < cellCnt; j++) {
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("head", j, "background", "");
	}
	
	// 추출 리스트 Header Text 초기화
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

// 추출 패턴 조회
function fnc_searchPattern() {
	fsp_clear();
	fsp_addSearch("contract:ContractUpload_pattern_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_pattern=ds_patternList"	// outDs
		, "업로드구분="	+ uGubun
		  + " 계약구분="	+ "자동차"
		  + " 보험사코드="	+ insureCD
		  + " 상세구분="	+ dGubun
		, "fn_afterSearchPattern"
		, true
	);
}

// 추출 리스트 양식 조회
function fnc_searchOutputPattern() {
	var tblFspName = "";

	if(dGubun == "실적") {
		tblFspName = "CarContractUpload_table_s";
	} else {
		tblFspName = "CarContractUpload_table2_s";
	}

	fsp_clear();
	fsp_addSearch("contract:" + tblFspName, false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, "ds_basicCode=ds_list"		// outDs
		, "업로드구분="	+ uGubun
		  + " 보험사명="	+ insureNM
		  + " 상세구분="	+ dGubun
		, "fn_afterSearchOutputPattern"
		, true
	);
}


// Excel Upload 함수
function fnc_exUpload() {
	// 엑셀 리스트 Background Color 초기화
	for(var i = 0; i < Tab00.tabpage1.Div00.exGrid01.getCellCount("head"); i++) {
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("head", i, "background", "");
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("body", i, "background", "");
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("body", i, "background2", "");
	}
	
	fv_fName = "";

	var sPath = comSys.fileDialog("LOAD", "", "");
    
	Tab00.tabpage1.Div00.exGrid01.redraw(false);
	ds_RAW_data.enableevent = false;
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;
    
    fv_chkExcelNewColumn = true;  // 엑셀항목추가로 패턴 변경여부 체크
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[Tab00.tabpage1.div_search00.exSheet.index, ds_RAW_data.name, 1, 1, 0, 1] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
	
	if(bSucc < 0) {
		fv_chkExcelNewColumn = true;
    } else {
		fnc_chkExcelNewColumn();
    }
	
	Tab00.tabpage1.Div00.sta_exGridListCnt.text = comSys.getGridRowCntText(ds_RAW_data);
	
	for(var i = 1; i < ds_RAW_data.rowcount; i++) {
		fv_targetDs.addRow();
	}
    
	if(!fv_chkExcelNewColumn) {
		comSys.showMsg("엑셀자료의 변경으로 패턴이 변경되었습니다.[패턴 재설정 필요]", "I");
	}
	
	Tab00.tabpage1.Div00.exGrid01.redraw(true);	 
	ds_RAW_data.enableevent = true;
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
}

// 엑셀파일의 항목과 패턴저장된 항목과 일치하지 않을때...
// 엑셀항목명 자릿수로 위치 체크함, 색깔로 표현해주기...
function fnc_chkExcelNewColumn() {
	var sExcelNm = "";
	var sDbFieldNm = "";
	var iPos = "0";
	var iPosFnm = "";
   
	for(var j = 0; j < ds_pattern.rowcount; j++) {
		iPos = ds_pattern.getColumn(j, "엑셀위치");
		iPosFnm = "Column" + iPos;
       
		sDbFieldNm	= ds_pattern.getColumn(j, "엑셀항목명");	// 디비에 저장된 패턴..
		sExcelNm	= ds_RAW_data.getColumn(0, iPosFnm);		// 실제 엑셀 파일, 필드명...
       
		if(sDbFieldNm != "undefined") {
			if(sExcelNm != sDbFieldNm) {
				Tab00.tabpage1.Div00.exGrid01.setCellProperty("head", iPos, "background", "yellow");
				fv_chkExcelNewColumn = false;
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

	if(ds_RAW_data.rowcount == 0) {
		comSys.showMsg("엑셀파일을 먼저 불러오세요.", "I");
		return false;
	}  

	if(ds_pattern.rowcount == 0) {
		comSys.showMsg("등록된 추출 패턴이 없습니다.", "I");
		return false;
	}
	
	if(sGbn == "Y") {
		if(comSys.showMsg("일괄 패턴추출을 진행하시겠습니까?", "Q")) {
		} else {
			return false;
		}
	}

	for(var z = 0; z < ds_pattern.rowcount; z++) {
		strNam2 = "";
		strNam = ds_pattern.getColumn(z, "항목명");
		x = ds_pattern.getColumn(z, "엑셀위치");
		
		x = parseInt(x, 10);
		y = parseInt(ds_pattern.getColumn(z, "위치"), 10);
		strNam2 = ds_RAW_data.getColumn(0, x);
		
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
	var v_ret = "";
	var v_regExp = new RegExp("'");
	
	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;

	for(var j = 1; j < ds_RAW_data.rowcount; j++) {
		strText = comSys.transNullToEmpty(ds_RAW_data.getColumn(j, x));
		strText = strText.trim();
		
		if(strText == null || strText == "") {
		} else {
			strText	= comSys.transNullToEmpty(strText); // 공백제거...
			v_ret	= strText.replace(v_regExp, "");
			v_ret	= v_ret.replace("[", "");
			v_ret	= v_ret.replace("]", "");
			v_ret	= v_ret.replace(',', "");
			v_ret	= v_ret.replace(/\'/gi, "");
			
			fv_targetDs.setColumn(j - 1, y, v_ret);
			strText = "";
		}
	} // end of for
	
	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;
	
	Tab00.tabpage1.div_search00.btn_saveDB.enable = true;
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
		ds_pattern.setColumn(nRow, "업로드구분",	uGubun);	// 업로드구분
		ds_pattern.setColumn(nRow, "계약구분",		"자동차");	// 계약구분
		ds_pattern.setColumn(nRow, "상세구분",		dGubun);	// 상세구분
		ds_pattern.setColumn(nRow, "항목명",		colName);	// 추출항목명
		ds_pattern.setColumn(nRow, "엑셀위치",		x);			// 엑셀좌표
		ds_pattern.setColumn(nRow, "위치",			y);			// 추출좌표
		ds_pattern.setColumn(nRow, "엑셀항목명",	xNam);		// 엑셀추출항목명
	}
}


// DB에서 기존 데이터 삭제
function fnc_delDB() {
	var delDate = Tab00.tabpage1.div_search.cp_monthCal.getData();
	insureCD = Tab00.tabpage1.div_search.cbo_insure.value;

	fv_arg = "업적년월="		+ delDate;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " "				+ commArg;
	
	fsp_clear();
	fsp_addSingle("contract:" + fv_fspName_del, "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""		// outDs
		, fv_arg	// args 
		, "fn_afterConDelete"
		, false
	);
}

// DB에 데이터 저장
function fnc_saveDB() {
	var iRowCnt = fv_outputGrd.rowcount; 
	var iDbGridCnt = parseInt(iRowCnt / fv_iProcCnt);    
	var sLastGbn = "";
	var iRowRealCnt = 0;
	
	fv_iRowDatsetCnt = 0;
    fv_iDatsetCnt = iDbGridCnt;
    fv_iDatsetCnt_org = iDbGridCnt;
    
    // 업로드 진행 상태 창 보이기
	Tab00.tabpage1.Div01.Grid00.visible = true;
	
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
	
	Tab00.tabpage1.Div01.Grid00.visible = true;
}

// 처리Row건수, 당월삭제여부(첫번째건),마지막건여부,데이터셋명
function fnc_dbproc(sLastGbn, strDsName, objDataSet) {
	var totCnt			= objDataSet.rowcount;
	var delDate			= Tab00.tabpage1.div_search.cp_monthCal.getData(); 
	
	fv_iRowDisplayCnt	= totCnt;
	insureCD			= Tab00.tabpage1.div_search.cbo_insure.value;
	
	fv_arg = "업적년월="		+ delDate;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " "				+ commArg;

	fsp_clear();
	fsp_addMulti("contract:" + fv_fspName, "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=" + strDsName
		, ""		// outDs
		, fv_arg	// args 
		, "fn_afterConSave"
		, false
	);
}

// 실제 데이터에 반영
function fnc_applyDB() {
	var delDate	= Tab00.tabpage1.div_search.cp_monthCal.getData();
	insureCD	= Tab00.tabpage1.div_search.cbo_insure.value;

	fv_arg = "업적년월="		+ delDate;
	fv_arg += " 보험사코드="	+ insureCD;
	fv_arg += " "				+ commArg;

	fsp_clear();
	fsp_addSingle("contract:" + fv_fspName_app, "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=" + fv_targetDsTxt
		, ""		// outDs
		, fv_arg	// args 
		, "fn_afterConApply"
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
				  "contract:ContractUpload_pattern_i"	// insert
				, "contract:ContractUpload_pattern_i"	// update
				, "contract:ContractUpload_pattern_d"	// delete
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
				, "ds_input=ds_pattern:U"	// inDs
				, ""						// outDs
				, commArg					// args
				, "fn_afterPatternSave"
				, false
			);
		}
	}
}


// 추출 리스트 선택 초기화
function fnc_outputClickReset() {
	fv_outHeadName = "";
	fv_outBodyName = "";

	for(var i = 0; i < fv_outputGrd.getCellCount("head"); i++) {
		fv_outputGrd.setCellProperty("body", i, "background", "");
		fv_outputGrd.setCellProperty("body", i, "background2", "");
	}
	
	Tab00.tabpage1.Div01.btn_delCol.enable = false;
}
/* Tabpage 1 사용자 FUNCTION 영역 끝 */

/* Tabpage 2 사용자 FUNCTION 영역 시작 */
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal() {
	var aData = Tab00.tabpage2.div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
	
	return sDeptCd;
}


// 업로드 구분에 따라 UI 설정
function fnc_chgGrid(gbn) {
	// 이전 Dataset 초기화
	fv_schDs.clearData();
	fv_schDs.deleteAll();
	ds_carListDetail.clearData();
	ds_carListDetail.deleteAll();
	
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	Tab00.tabpage2.Div00.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_carListDetail);

	switch(gbn) {
		case "신계약" :
			Tab00.tabpage2.grd_conCarNewList.visible = true;
			Tab00.tabpage2.grd_conCarKeepList.visible = false;
			break;
			
		case "수수료" :
			Tab00.tabpage2.grd_conCarNewList.visible = false;
			Tab00.tabpage2.grd_conCarKeepList.visible = true;
			break;
	}
}

// 업로드 구분에 따라 대상 Dataset, Fsp명 함수 설정
function fnc_setSchDsFsp(gbn) {
	switch(gbn) {
		case "신계약" :
			fspSchName = "CarContractUpload_new_s";
			fspUpName = "CarContractUpload_new_u";
			fspDelName = "CarContractUpload_new_d";
			
			fv_schDs = ds_carNewList;
			fv_schDsTxt = "ds_carNewList";
			fv_schGrd = Tab00.tabpage2.grd_conCarNewList;
			Tab00.tabpage2.Button00.visible=false;
			Tab00.tabpage2.Button01.visible=false;
			Tab00.tabpage2.Button02.visible=false;
			break;
			
		case "수수료" :
			fspSchName = "CarContractUpload_pay_s";
			fspUpName = "CarContractUpload_pay_u";
			fspDelName = "CarContractUpload_pay_d";
			
			fv_schDs = ds_carKeepList;
			fv_schDsTxt = "ds_carKeepList";
			fv_schGrd = Tab00.tabpage2.grd_conCarKeepList;
			Tab00.tabpage2.Button00.visible=true;
			Tab00.tabpage2.Button01.visible=true;
			Tab00.tabpage2.Button02.visible=true;
			break;
	}
}


// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
		ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
	}
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(ds_input.rowposition, inputCD, "");
	ds_input.setColumn(ds_input.rowposition, inputNM, "");
}


// 업로드 TEMP 조회
function fn_searchDetail() {
	var nRow		= fv_schDs.rowposition;
	var posiDate	= fv_schDs.getColumn(nRow, "업적년월");
	var insuCode	= fv_schDs.getColumn(nRow, "보험사코드");
	var conCode		= fv_schDs.getColumn(nRow, "증권번호");
	var receiptDate = fv_schDs.getColumn(nRow, "영수일자");
	var loopNum		= fv_schDs.getColumn(nRow, "일련번호");
	var insuSDate	= fv_schDs.getColumn(nRow, "보험개시일자");
	
	var payNum		= "";	// 납입회차
	
	var conGbn		= "";	// 계약구분 (신계약)
	var gbn			= "";	// 구분 (신계약)
	var baeseoGbnCd	= "";	// 배서구분코드 (신계약)
	
	var receiptGbn	= "";	// 영수구분 (수수료)
	var baeseoGbn	= "";	// 배서구분 (수수료)
	
	var uSchGubun	= Tab00.tabpage2.div_search.cbo_conGubun.value;
	var uGbn		= "";
	
	if(uSchGubun == "신계약") {
		uGbn = "new";
	} else {
		uGbn = "pay";
	}
	
	if(nRow > -1) {
		fv_arg = "업적년월="						+ posiDate;
		fv_arg += " 보험사코드="					+ insuCode;
		fv_arg += " 증권번호="						+ conCode;
		fv_arg += " 영수일자="						+ receiptDate;
		
		if(uSchGubun == "수수료") {
			receiptGbn	= fv_schDs.getColumn(nRow, "영수구분");
			baeseoGbn	= fv_schDs.getColumn(nRow, "배서구분");
			payNum		= fv_schDs.getColumn(nRow, "납입회차");
		
			switch(insuCode) {
				case "ISR201" :
				case "ISR202" :
					fv_arg += " 보험개시일자="	+ insuSDate;
					break;
					
				case "ISR210" :
					fv_arg += " 납입회차="			+ payNum;
					break;
					
				case "ISR207" :
					fv_arg += " 영수구분="			+ receiptGbn;
					fv_arg += " 보험개시일자="	+ insuSDate;
					fv_arg += " 배서구분="			+ baeseoGbn;
					break;
					
				default :
					fv_arg += " 일련번호="			+ loopNum;
					break;
			}
		} else {
			payNum		= fv_schDs.getColumn(nRow, "납입회차");
			conGbn		= fv_schDs.getColumn(nRow, "계약구분");
			baeseoGbnCd	= fv_schDs.getColumn(nRow, "배서구분코드");
			gbn			= fv_schDs.getColumn(nRow, "구분");
			
			if(gbn == "해지") {
				uGbn = "new2";
			}
			
			switch(insuCode) {
				case "ISR202" :
					fv_arg += " 보험개시일자="		+ insuSDate;
					fv_arg += " 납입회차="				+ payNum;
					fv_arg += " 계약구분="				+ conGbn;
					break;
					
				case "ISR207" :
					fv_arg += " 보험개시일자="		+ insuSDate;
					fv_arg += " 배서구분코드="		+ baeseoGbnCd;
					break;
					
				case "ISR210" :
					fv_arg += " 납입회차="				+ payNum;
					break;
					
				default :
					fv_arg += " 일련번호="				+ loopNum;
					break;
			}
		}
		
		fsp_clear();
		fsp_addSearch("contract:CarContractUpload_" + uGbn + "_" + insuCode + "_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="					// inDs
			, "ds_carListDetail=ds_list"	// outDs
			, fv_arg
			, "fn_afterSearchDetail"
			, true
		);
	}
}
/* Tabpage 2 사용자 FUNCTION 영역 끝 */

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 탭 변경 시
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	if(obj.tabindex == 0) {
		fv_cntTxt = Tab00.tabpage1.Div01.sta_upGridListCnt;
	} else if(obj.tabindex == 1) {
		fv_cntTxt = Tab00.tabpage2.sta_gridListCnt1;
	} else if(obj.tabindex == 2) {
		fv_cntTxt = Tab00.tabpage3.sta_gridListCnt1;
	}
}

/* Tabpage 1 이벤트 영역 시작 */
// 업로드구분 Combo 선택 변경 시
function Tab00_tabpage1_div_search_cbo_conGubun_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fnc_setReload();
}

// 보험사 Combo 선택 변경 시
function Tab00_tabpage1_div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	var rdoVal = obj.value;
	var rdoTxt = obj.text;

	if(Base.isEmpty(rdoVal) == false) {
		Tab00.tabpage1.Div00.st_STitle00.text = rdoTxt;
	} else {
		Tab00.tabpage1.Div00.st_STitle00.text = "보험사";
	}
	
	fnc_setReload();
}

// 구분 선택 변경 시
function Tab00_tabpage1_div_search_rdo_gbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fnc_setReload();
}


// 패턴 저장
function Tab00_tabpage1_div_search00_btn_savePattern_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_savePattern();
}

// 패턴 행 삭제
function Tab00_tabpage1_div_search00_btn_delPatternList_onclick(obj:Button,  e:ClickEventInfo) {
	ds_pattern.deleteRow(ds_pattern.rowposition);
}


// (엑셀)파일 불러오기
function Tab00_tabpage1_div_search00_btn_loadFile_onclick(obj:Button,  e:ClickEventInfo) {
	if(Base.isEmpty(insureCD)) {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		Tab00.tabpage1.div_search.cbo_insure.setFocus();
		return false;
	}
	
	fnc_init();
	fnc_exUpload();
}

// 패턴 추출(건별)
function Tab00_tabpage1_div_search00_btn_13_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_patternOutput("N");
}

// 패턴 추출(일괄)
function Tab00_tabpage1_div_search00_btn_00_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_patternOutput("Y");
}

// 업로드 저장
function Tab00_tabpage1_div_search00_btn_saveDB_onclick(obj:Button,  e:ClickEventInfo) {
	var confirmMSG = insureNM;
	var delChk = Tab00.tabpage1.div_search00.delChk.value;
	var delMonth = Tab00.tabpage1.div_search.cp_monthCal.getData();
	
	confirmMSG += " 데이터 업로드를 진행합니다.";
	
	if(delChk == "Y") {
		confirmMSG += "\n" + delMonth.substring(0, 4) + "년 " + delMonth.substring(4, 6) + "월 업로드한 자료가 삭제된 후 저장됩니다.";
	}
	
	confirmMSG += "\n\n계속하시겠습니까?";
	
	if(comSys.showMsg(confirmMSG, "Q")) {
		if(delChk == "Y") {
			fnc_delDB();
		} else {
			fnc_saveDB();
		}
	}
}


// 엑셀 리스트 추출클릭 초기화
function Tab00_tabpage1_btn_resetClick_onclick(obj:Button,  e:ClickEventInfo) {
	fv_fName = "";
	
	for(var i = 0; i < Tab00.tabpage1.Div00.exGrid01.getCellCount("head"); i++) {
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("body", i, "background", "");
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("body", i, "background2", "");
	}
}

// 엑셀 리스트 선택한 행 삭제
function Tab00_tabpage1_btn_delExcelList_onclick(obj:Button,  e:ClickEventInfo) {
	if(ds_RAW_data.rowcount == 0) return;
	ds_RAW_data.enableevent = false;
	ds_RAW_data.deleteRow(ds_RAW_data.rowposition);
	ds_RAW_data.enableevent = true;
}

// 엑셀 리스트 클릭한 셀 복사
function Tab00_tabpage1_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var thisCol = e.col;
	
	fv_ePos = thisCol; // 위치값.
	
	fv_fName = ds_RAW_data.getColumn(0, thisCol);
	obj.setCellProperty("body", thisCol, "background", "papayawhip");
	obj.setCellProperty("body", thisCol, "background2", "papayawhip");
	
	trace("fv_fName : " + fv_fName);
	
	if(e.oldcol > -1) {
		obj.setCellProperty("body", e.oldcol, "background", "");
		obj.setCellProperty("body", e.oldcol, "background2", "");
	}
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

// 추출 리스트 선택한 행 삭제
function Tab00_tabpage1_btn_delOutList_onclick(obj:Button,  e:ClickEventInfo) {
	if(fv_targetDs.rowcount == 0) return;
	fv_targetDs.enableevent = false;
	fv_targetDs.deleteRow(fv_targetDs.rowposition);
	fv_targetDs.enableevent = true;
}

// 추출 리스트 확대 / 축소
function Tab00_tabpage1_btn_zoom_onclick(obj:Button,  e:ClickEventInfo) {
	var edtZoom = Tab00.tabpage1.Div01.edt_zoom;
	
	if(edtZoom.value == "N") {
		Tab00.tabpage1.div_search00.visible = false;
		Tab00.tabpage1.Div01.btn_zoom.text = "원래대로";
		Tab00.tabpage1.Div01.position2 = "absolute l:0 r:0 t:5.75% h:94.25%";
		edtZoom.value = "Y";
	} else {
		Tab00.tabpage1.div_search00.visible = true;
		Tab00.tabpage1.Div01.btn_zoom.text = "크게보기";
		Tab00.tabpage1.Div01.position2 = "absolute l:0 r:0 t:66.26% h:33.74%";
		edtZoom.value = "N";
	}
}

// 엑셀 리스트 -> 추출 리스트 데이터 추출
function Tab00_tabpage1_Div01_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var x			= fv_ePos;	// 엑셀에서 클릭한 col
	var y			= e.col;	// 표준포맷에서 클릭한 col
	var xNam		= fv_fName;	// 엑셀에서 클릭한 col head 명
	
	if(xNam != "") {
		// 추출 리스트에서 체크, 보험사명, 기준년월, 수금반영일자 외 컬럼만 상단 엑셀 항목에서 내리는 거 가능
		fnc_moveExcelRow(x, y);
		fnc_setPattern(x, y, xNam);	// 패턴셋팅
		
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("body", x, "background", "");
		Tab00.tabpage1.Div00.exGrid01.setCellProperty("body", x, "background2", "");
		fv_fName = "";
	} else {
		if(e.oldcol > -1) {
			obj.setCellProperty("body", e.oldcol, "background", "");
			obj.setCellProperty("body", e.oldcol, "background2", "");
		}
		
		obj.setCellProperty("body", y, "background", "papayawhip");
		obj.setCellProperty("body", y, "background2", "papayawhip");
		
		fv_outHeadName = obj.getCellProperty("head", y, "text");
		fv_outBodyName = obj.getCellProperty("body", y, "text");
		fv_outBodyName = fv_outBodyName.replace("bind:", "");
		
		if(fv_outBodyName != "") {
			Tab00.tabpage1.Div01.btn_delCol.enable = true;
		}
	}
}


// 엑셀 Dataset 변경 시
function ds_RAW_data_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	var chaRowCnt;
	var chkEvent = false;

	Tab00.tabpage1.Div00.sta_exGridListCnt.text = comSys.getGridRowCntText(obj);
	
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

// 추출 리스트 Dataset 변경 시
function ds_output_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 1 이벤트 영역 끝 */

/* Tabpage 2 이벤트 영역 시작 */
// 업로드구분 변경
function Tab00_tabpage2_div_search_cbo_conGubun_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fnc_chgGrid(obj.value);
	fnc_setSchDsFsp(obj.value);	
}


// 모집인 검색
function Tab00_tabpage2_div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("모집인사원코드", "모집인사원명");
}

// 모집인 조회 입력 초기화
function Tab00_tabpage2_div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("모집인사원코드", "모집인사원명");
}

// 관리인 검색
function Tab00_tabpage2_div_search_btn_schManageFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("관리인사원코드", "관리인사원명");
}

// 관리인 조회 입력 초기화
function Tab00_tabpage2_div_search_btn_initManageFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("관리인사원코드", "관리인사원명");
}


// 사원 매칭처리
function Tab00_tabpage2_btn_matchProc_onclick(obj:Button,  e:ClickEventInfo) {
	var uSchGubun = Tab00.tabpage2.div_search.cbo_conGubun.value;
	var sDate = Tab00.tabpage2.div_search.cp_monthCal.getData();
	var uSchInsureCD = Tab00.tabpage2.div_search.cbo_insure.value;
	var uSchInsureNM = Tab00.tabpage2.div_search.cbo_insure.text;
	var confimMsg = "";
	
	confimMsg += sDate.substring(0, 4) + "년 " + sDate.substring(4, 6) + "월";
	
	if(uSchInsureCD <> "") {
		 confimMsg += " " + uSchInsureNM;
	} else {
		confimMsg += " 전체";
	}
	
	confimMsg += " " + uSchGubun + " 데이터의 사원을 매칭 처리하시겠습니까?";

	if(comSys.showMsg(confimMsg, "Q")) {
		fv_arg = "업로드구분="		+ uSchGubun;
		fv_arg += " 업적년월="		+ sDate;
		fv_arg += " 보험사코드="	+ uSchInsureCD;
		fv_arg += " " + commArg;
	
		fsp_clear();
		fsp_addSearch("contract:CarContractUpload_sawonMatch_u", false);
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


// 계약 최종 반영
function Tab00_tabpage2_btn_saveDB_onclick(obj:Button,  e:ClickEventInfo) {
	var uSchGubun = Tab00.tabpage2.div_search.cbo_conGubun.value;
	var sDate = Tab00.tabpage2.div_search.cp_monthCal.getData();
	var uSchInsureCD = Tab00.tabpage2.div_search.cbo_insure.value;
	var uSchInsureNM = Tab00.tabpage2.div_search.cbo_insure.text;
	var uGbn = "";
	var confimMsg = "";
	
	if(uSchInsureCD == "") {
		comSys.showMsg("보험사를 선택해주세요.", "I");
		return;
	}
	
	if(uSchGubun == "신계약") {
		uGbn = "new";
	} else {
		uGbn = "pay";
	}
	
	confimMsg += sDate.substring(0, 4) + "년 " + sDate.substring(4, 6) + "월";
	confimMsg += " " + uSchInsureNM + " " + uSchGubun + " 업로드 데이터를 계약에 반영하시겠습니까?";

	fv_arg = "보험사코드="	+ uSchInsureCD;
	fv_arg += " "			+ commArg;

	if(comSys.showMsg(confimMsg, "Q")) {
		ds_input.setColumn(0, "업적년월", sDate);
	
		fsp_clear();
		fsp_addSingle("contract:CarContractUpload_" + uGbn + "_a", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"
			, ""		// outDs
			, fv_arg	// args 
			, "fn_afterApply"
			, false
		);
	}
}


// 체크삭제
function Tab00_tabpage2_btn_delList_onclick(obj:Button,  e:ClickEventInfo) {

  var uSchGubun = Tab00.tabpage2.div_search.cbo_conGubun.value;
  
  if(uSchGubun == "신계약") {
	for(var i = ds_carNewList.rowcount; i >= 0; i--) {
		if(ds_carNewList.getColumn(i, "체크") == "1") {
			ds_carNewList.deleteRow(i);
		}
	}
  }	
  else { // 수수료 삭제...
    for(var i = ds_carKeepList.rowcount; i >= 0; i--) {
		if(ds_carKeepList.getColumn(i, "체크") == "1") {
			ds_carKeepList.deleteRow(i);
		}
	}  
  }	
}

// 그리드 리스트 전체 체크 및 해제
function Tab00_tabpage2_grd_conCarList_onheadclick(obj:Grid, e:GridClickEventInfo) {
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

// TEMP 조회
function Tab00_tabpage2_grd_conCarList_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchDetail();
}

function ds_carNewList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail();
}


// Dataset 변경 시
function ds_carList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 2 이벤트 영역 끝 */

/* Tabpage 3 이벤트 영역 시작 */
// 업로드 통계 리스트 조회 시
function ds_uploadLog_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage3.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}
/* Tabpage 3 이벤트 영역 끝 */

/* 성과1 + 성과2 수수료 수동계산 */
function ds_carKeepList_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
    var biAmt   = obj.getColumn(obj.rowposition,"비례수수료");
    var sungAmt1= obj.getColumn(obj.rowposition,"성과수수료");
    var sungAmt2= obj.getColumn(obj.rowposition,"성과수수료2");
    var totAmt  = biAmt + sungAmt1 + sungAmt2;
      
	    obj.setColumn(obj.rowposition,"수수료합계",totAmt); 
	    
	    
	var chk_boAmt = obj.getColumn(obj.rowposition,"책임보험료");
    var imm_boAmt = obj.getColumn(obj.rowposition,"임의보험료");
    var tot_boAmt = chk_boAmt + imm_boAmt;
    
    //if(obj.getColumn(obj.rowposition,"보험사명")=="흥국화재" || obj.getColumn(obj.rowposition,"보험사명")=="롯데손보" || obj.getColumn(obj.rowposition,"보험사명")=="메리츠화재"){
       obj.setColumn(obj.rowposition,"보험료", obj.getColumn(obj.rowposition,"보험료"));    
	//}
	//else {
	//   obj.setColumn(obj.rowposition,"보험료", tot_boAmt);  
	//}
}

function Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 업적년월
    var sDate = Tab00.tabpage2.div_search.cp_monthCal.getData();
    // 보험사코드
	var sInsu = Tab00.tabpage2.div_search.cbo_insure.value;
	
	if(comSys.showMsg("[ "+sDate+" ]월분 자동차 성과수수료 생성작업을 진행하시겠습니까? ","Q"))
    {
	
	    ds_input.setColumn(0,'업적년월',sDate)
		ds_input.setColumn(0,'보험사코드',sInsu)
		
		fsp_clear();
		fsp_addSingle("pay:PayCarRulPgm_e", "", 0, "", "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input =ds_input"			// inDs
			,""								// outDs
			,"업적년월="+sDate+	// args
			 " 보험사코드="+sInsu // 
			,"fn_afterBatch"
			,false
			);
    }
}

function fn_afterBatch(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("자동차 성과수수료 집계가 완료되었습니다.","I"); 
        fn_search();
        return;
       
    }
    else {
        comSys.showMsg("자동차 성과수수료 집계에 실패하였습니다. 전산실에 문의하세요.","E"); 
        return;
    }
    

}

function Tab00_tabpage2_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 업적년월
    var sDate = Tab00.tabpage2.div_search.cp_monthCal.getData();
    // 보험사코드
	var sInsu = Tab00.tabpage2.div_search.cbo_insure.value;
	
	if(comSys.showMsg("[ "+sDate+" ]월분 자동차 FP용 [사업용구분]자료 생성작업을 진행하시겠습니까? ","Q"))
    {
	
	    ds_input.setColumn(0,'업적년월',sDate)
		ds_input.setColumn(0,'보험사코드',sInsu)
		
		fsp_clear();
		fsp_addSingle("pay:PayCarRulPgm_fp", "", 0, "", "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input =ds_input"			// inDs
			,""								// outDs
			,"업적년월="+sDate+	// args
			 " 보험사코드="+sInsu // 
			,"fn_afterBatch"
			,false
			);
    }
}

function Tab00_tabpage2_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 업적년월
    var sDate = Tab00.tabpage2.div_search.cp_monthCal.getData();
    // 보험사코드
	var sInsu = Tab00.tabpage2.div_search.cbo_insure.value;
	
	if(comSys.showMsg("[ "+sDate+" ]월분 자동차 FP용 [최종 정산]자료 생성작업을 진행하시겠습니까? ","Q"))
    {
	
	    ds_input.setColumn(0,'업적년월',sDate)
		ds_input.setColumn(0,'보험사코드',sInsu)
		
		fsp_clear();
		fsp_addSingle("pay:PayCarRulPgm_Calc", "", 0, "", "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input =ds_input"			// inDs
			,""								// outDs
			,"업적년월="+sDate+	// args
			 " 보험사코드="+sInsu // 
			,"fn_afterCalc"
			,false
			);
    }
}

function fn_afterCalc(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("자동차 정산자료 등록이 완료되었습니다.","I"); 
        //fn_search();
        return;
       
    }
    else {
        comSys.showMsg("자동차 정산자료 등록이 실패하였습니다. 전산실에 문의하세요.","E"); 
        return;
    }
    

}