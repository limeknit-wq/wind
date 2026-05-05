/********************************************************************************
 * Name			: ContractImperfectSalesRowData.xfdl
 * Title		: 불완전판매 건별 리스트
 * Desc			: 불완전판매 건별 리스트
 * 작성자		: JM,Oh
 * 작성일		: 2016.08.19
 * 변경사항	: 2017.01.02 S.H.J 항목추가
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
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

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;
var fv_commArg;
  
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
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure}	// 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 조직콤포넌트 초기화
	div_search.exOrg_dept.exFn_compoClear();
	
	// 전역 변수 설정
	fv_fspName = "ContractImperfectSalesRowData";
	
	fv_targetDs = ds_list;
	fv_targetDsTxt = "ds_list";
	fv_targetCntTxt = sta_upGridListCnt;
	fv_targetGrd = exGrid00;
	
	fv_commArg = "등록사원코드=" + gv_userId;
	
	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	div_search.cp_periodconDate.setData([firstDate, today]);
	div_search.cbo_insure.index = 0;
	
	exGrid01.position2 = "absolute l:0 r:0 t:166 b:0.37%";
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
	var sDeptCd = fn_ogranLastVal();
	var sDate = div_search.cp_periodconDate.getData()[0];
	var eDate = div_search.cp_periodconDate.getData()[1];
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "조회시작일자", sDate);
	ds_input.setColumn(0, "조회종료일자", eDate);

	fsp_clear();
	fsp_addSearch("contract:" + fv_fspName + "_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, fv_targetDsTxt + "=ds_list"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경 또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(fv_targetDs)) {
		comSys.showMsg("I0010", "I");
		return;
	}

	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"contract:" + fv_fspName + "_i"			// insert
			, "contract:" + fv_fspName + "_i"		// update
			, "contract:" + fv_fspName + "_d"		// delete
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
			, "ds_input=" + fv_targetDsTxt + ":U"	// inDs
			, ""									// outDs
			, fv_commArg							// args
			, "fn_afterUploadSave"
			, false
		);
	}
}

/**
 * 신규 호출
 */
function fn_new() {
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
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	comSys.exportExcel2(fv_targetGrd, "건별유지내역", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_targetCntTxt.text = comSys.getGridRowCntText(fv_targetDs);
}

function fn_afterTempSearch(ErrorCode, ErrorMsg) {
	fv_targetCntTxt.text = comSys.getGridRowCntText(ds_listTmp);
	
	exGrid01.visible = false;
	ds_listTmp.copyData(fv_targetDs);
	
	for(var i = 0; i < fv_targetDs.rowcount; i++) {
		fv_targetDs.setRowType(i, 2);
	}
}

// 임시 데이터 삭제 콜백
function fn_afterTempUploadDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("삭제가 실패하였습니다.", "W", ["삭제"]);
	} else {
		fn_tempSave();
	}
}

// 임시 데이터 저장 콜백
function fn_afterTempUploadSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		fn_searchTemp();
	}
}

// 저장 콜백
function fn_afterUploadSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 삭제 콜백
function fn_afterUploadDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("삭제가 실패하였습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("삭제되었습니다.", "I");
		fn_search();
	}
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
		if(!Base.isEmpty(aData[i].code)) sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000001";	/// 회사전체...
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


// 업로드 Dataset 초기화
function fn_init() {
	fv_targetDs.clearData();
	fv_targetDs.deleteAll();
	
	ds_listTmp.clearData();
	ds_listTmp.deleteAll();
}

// Excel Upload 함수
function fn_exUpload() {
	var sPath = comSys.fileDialog("LOAD", "", "");
    
	exGrid01.redraw(false);
	ds_listTmp.enableevent = false;
	
	this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[Div00.exSheet.index, ds_listTmp.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
	
	fv_targetCntTxt.text = comSys.getGridRowCntText(ds_listTmp);
	
	this.setWaitCursor(false, true);
	
	exGrid01.redraw(true);
	ds_listTmp.enableevent = true;
	
	if(ds_listTmp.rowcount > 0) {
		fn_tempDel();
	}
	
	exGrid01.visible = true;
	return;
}

// 임시 데이터 삭제
function fn_tempDel() {
	fsp_clear();
	fsp_addSingle("contract:" + fv_fspName + "_temp_d", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="
		, ""							// outDs
		, fv_commArg					// args 
		, "fn_afterTempUploadDelete"
		, false
	);
}

// 임시 데이터 저장
function fn_tempSave() {
	for(var i = 0; i < ds_listTmp.rowcount; i++) {
		ds_listTmp.setRowType(i, "I");
	}

	fsp_clear();
	fsp_addSave(
		"contract:" + fv_fspName + "_temp_i"	// insert
		, "contract:" + fv_fspName + "_temp_i"	// update
		, ""									// delete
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
		, "ds_input=ds_listTmp:U"				// inDs
		, ""									// outDs
		, fv_commArg							// args
		, "fn_afterTempUploadSave"
		, false
	);
}

// 임시 데이터 조회
function fn_searchTemp() {
	fsp_clear();
	fsp_addSearch("contract:" + fv_fspName + "_temp_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="					// inDs
		, fv_targetDsTxt + "=ds_list"	// outDs
		, fv_commArg
		, "fn_afterTempSearch"
		, true
	);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 수금인 조회
function div_search_btn_schCollectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("수금사원코드", "수금사원명");
}

// 수금인 조회 입력 초기화
function div_search_btn_initCollectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("수금사원코드", "수금사원명");
}

// 모집인 조회
function div_search_btn_schCollectFP00_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("모집사원코드", "모집사원명");
}

// 모집인 조회 입력 초기화
function div_search_btn_initCollectFP00_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("모집사원코드", "모집사원명");
}
 
 
// 데이터 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_targetCntTxt.text = comSys.getGridRowCntText(obj);
}


// 엑셀 양식 받기
function Div00_btn_exSample_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.exportExcel2(exGrid_sample, "건별유지등록_양식", "Sheet1", false);
}

// "엑셀 업로드" 클릭 이벤트
function Div00_btn_loadFile_onclick(obj:Button,  e:ClickEventInfo) {
	fn_init();
	fn_exUpload();
}


// 리스트 전체 체크 및 해제
function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo) {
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
			ds.setColumn(i, "체크", setVal);
		}
		
		obj.redraw(true);
		ds.enableevent = true;
	}
}

// 체크 삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	fv_targetGrd.redraw(false);
	fv_targetDs.enableevent = false;
	fv_targetDs.updatecontrol = true;

	for(var i = fv_targetDs.rowcount; i >= 0; i--) {
		if(fv_targetDs.getColumn(i, "체크") == "1") {
			fv_targetDs.deleteRow(i);
		}
	}
	
	fv_targetGrd.redraw(true);
	fv_targetDs.enableevent = true;
	fv_targetDs.updatecontrol = false;
}