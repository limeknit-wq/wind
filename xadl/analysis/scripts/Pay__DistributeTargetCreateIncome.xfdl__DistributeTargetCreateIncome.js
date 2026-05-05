/********************************************************************************
 * Name			: DistributeTargetSecurity.xfdl
 * Title		: 분급대상 증권 등록
 * Desc			: 분급대상 증권 등록
 * 작성자		: JM,Oh
 * 작성일		: 2016.04.19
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

// Tabpage에 따라 다른 Dataset, 조회결과 Text Obj, Grid, FspName 셋팅 변수
var fv_Ds, fv_DsTxt, fv_FspName;
var fv_cntTxt, fv_Grd;

var fv_Ds2, fv_DsTxt2;
var fv_cntTxt2, fv_Grd2;

// 오늘날짜 변수
var thisDate, setThisDate;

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
}
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search() {
	var sDeptCd = fn_ogranLastVal();

	ds_input.setColumn(0, "점포코드",	sDeptCd); // CD_DEPT 담기
	ds_input.setColumn(0, "지급년월",	div_search.cp_monthCal.getData());
	
	fsp_clear();
	fsp_addSearch("pay:DistributeTargetCreateIncome_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	comSys.exportExcel2(fv_Grd, "", "Sheet1", false);
}
 
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}


/**
 * 조직선택 콜백
 */
function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "점포코드";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}


/**
 * 수수료 자료 생성 콜백
 */
function fn_afterCreateData(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("수수료 자료 생성이 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("수수료 자료 생성이 완료되었습니다.", "I");
		div_search.exOrg_dept.exFn_compoClear(); // 조직콤포넌트 초기화
		fn_search();
	}
}

/**
 * 마감처리 콜백
 */
function fn_afterCloseProc(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("마감처리에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("마감처리가 완료되었습니다.", "I");
		div_search.exOrg_dept.exFn_compoClear(); // 조직콤포넌트 초기화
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
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 수수료 자료 생성
 */
function fn_createData() {
	var yearMonth	= div_search.cp_monthCal.getData();
	var yearTxt		= yearMonth.substring(0, 4);
	var monthTxt	= yearMonth.substring(4, 6);

	if(comSys.showMsg(yearTxt + "년 " + monthTxt + "월의 분급대상 수수료 자료를 생성하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addMulti("pay:DistributeTargetCreateIncome_i", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"
			, ""								// outDs
			, "등록사원코드="	+ gv_userId		// args
			, "fn_afterCreateData"
			, false
		);
	}
}

/**
 * 월마감 처리
 */
function fn_closeProc() {
	var yearMonth	= div_search.cp_monthCal.getData();
	var yearTxt		= yearMonth.substring(0, 4);
	var monthTxt	= yearMonth.substring(4, 6);

	if(comSys.showMsg(yearTxt + "년 " + monthTxt + "월을 마감처리를 하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addMulti("pay:DistributeTargetCreateIncome_c", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"
			, ""								// outDs
			, "등록사원코드="	+ gv_userId		// args
			, "fn_afterCloseProc"
			, false
		);
	}
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 자료생성
function div_search_btn_createData_onclick(obj:Button,  e:ClickEventInfo) {
	fn_createData();
}

// 월마감
function div_search_btn_magam_onclick(obj:Button,  e:ClickEventInfo) {
	fn_closeProc();
}
