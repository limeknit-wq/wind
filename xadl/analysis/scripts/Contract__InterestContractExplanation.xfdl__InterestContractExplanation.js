/********************************************************************************
 * Name			: InterestContractExplanation.xfdl
 * Title		: 관심계약 소명서
 * Desc			: 관심계약 소명서
 * 작성자		: JM,Oh
 * 작성일		: 2016.07.04
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드
  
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

// 공통으로 사용되는 변수
var fv_commArg;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 전역 변수 설정
	fv_fspName = "InterestContractExplanation";
	
	fv_targetDs = ds_list;
	fv_targetDsTxt = "ds_list";
	fv_targetCntTxt = Div01.sta_gridListCnt1;
	fv_targetGrd = Div01.grd_list;
	
	fv_commArg = "등록사원코드=" + gv_userId;
	
	// 컴포넌트 설정
	div_search.cp_periodRegDate.setData([firstDate, today]);
    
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
/**
 * 사용자정보 조회
 */ 
function fn_search() {
	var sCd_Dept = "";	
	var sDate = "";
	var eDate = "";

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	sDate = div_search.cp_periodRegDate.getData()[0];
	eDate = div_search.cp_periodRegDate.getData()[1];
	

	ds_input.setColumn(0, "소명등록점포코드", sCd_Dept);
	ds_input.setColumn(0, "소명등록시작일자", sDate);
	ds_input.setColumn(0, "소명등록종료일자", eDate);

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
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(fv_targetDs)) {
		comSys.showMsg("I0010","I");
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
			, "fn_afterSave"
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
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	comSys.exportExcel2(fv_targetGrd, "관심계약소명서현황", "Sheet1", false);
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

// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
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


// 관심계약 선택 팝업
function fnc_searchContract() {
	var oArgs = "";
	var rtn = comSys.openPopup("Contract::InterestContractExplanation_p01.xfdl", "InterestContractExplanation_p01", oArgs);
	
	if(comSys.transNullToEmpty(rtn) != "") {
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "소명등록일자",		today);
		ds_list.setColumn(nRow, "소명등록점포코드",	gv_userDept);
		ds_list.setColumn(nRow, "소명등록사원코드",	gv_userId);
		ds_list.setColumn(nRow, "소명등록사원명",		gv_userName);
		ds_list.setColumn(nRow, "본부명",				"");
		ds_list.setColumn(nRow, "지사명",				"");
		ds_list.setColumn(nRow, "지점명",				"");
		ds_list.setColumn(nRow, "보험사코드",			rtn[0]);
		ds_list.setColumn(nRow, "보험사명",			rtn[1]);
		ds_list.setColumn(nRow, "증권번호",			rtn[2]);
		ds_list.setColumn(nRow, "계약자명",			rtn[3]);
		ds_list.setColumn(nRow, "피보험자명",			rtn[4]);
		ds_list.setColumn(nRow, "보험료",				rtn[5]);
		ds_list.setColumn(nRow, "상품명",				rtn[6]);
		ds_list.setColumn(nRow, "납기",					rtn[7]);
		ds_list.setColumn(nRow, "모집사원코드",		rtn[8]);
		ds_list.setColumn(nRow, "모집사원명",			rtn[9]);
		
		ds_list.setColumn(nRow, "지사장승인상태",		"F");
		ds_list.setColumn(nRow, "본부장승인상태",		"F");
		ds_list.setColumn(nRow, "논리삭제여부",		"F");
	}
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	Div01.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 등록인(FP) 검색
function div_search_btn_schRegFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("소명등록사원코드", "소명등록사원명");
}

// 등록인(FP) 검색 입력 초기화
function div_search_btn_initRegFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("소명등록사원코드", "소명등록사원명");
}


// 행 추가
function Div01_btn_addOpt_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchContract();
}

// 체크 삭제
function Div01_btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	for(var i = fv_targetDs.rowcount; i >= 0; i--) {
		if(fv_targetDs.getColumn(i, "체크") == "1") {
			fv_targetDs.deleteRow(i);
		}
	}
}

// 그리드 리스트 전체 체크 및 해제
function Div01_grd_list_onheadclick(obj:Grid, e:GridClickEventInfo) {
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