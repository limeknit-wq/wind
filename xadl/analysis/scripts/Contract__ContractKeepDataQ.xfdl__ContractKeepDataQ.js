/********************************************************************************
 * Name			: ContractKeepDataQ.xfdl
 * Title		: 건별유지 조회
 * Desc			: 건별유지 조회
 * 작성자		: JM,Oh
 * 작성일		: 2016.07.26
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept		= "";
var fv_deptLevel	= 4;
var fv_deptCode		= "0000000001"; // 회사전체..코드
  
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

var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');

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
		{code:"IS01", dsName:"ds_insure1", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);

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
	fv_fspName = "ContractKeepDataQ";
	
	fv_targetDs = ds_list;
	fv_targetDsTxt = "ds_list";
	fv_targetCntTxt = sta_gridListCnt1;
	fv_targetGrd = grd_list;
	
	// 컴포넌트 기본 값 설정
	div_search.cp_monthCal.setData(today);
	
	ds_input.setColumn(0, "조회시작회차", "1");
	ds_input.setColumn(0, "조회종료회차", "99");
	
	// FP권한일 경우 검색 조건 고정
	// 20170525 s 팀장A 권한도 조건 고정
	
	if(fv_OrgAuthCode == "99" || fv_OrgAuthCode == "06") {
		ds_input.setColumn(0, "사원코드",	fv_NO_EMP);
		ds_input.setColumn(0, "사원명",	fv_NM_KORNAME);
		
		div_search.btn_schRecruitFP.visible = false;
		div_search.btn_initRecruitFP.visible = false;
	}
    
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

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	sDate = div_search.cp_monthCal.getData();

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", sDate);

	fsp_clear();
	fsp_addSearch("contract:" + fv_fspName + "_s", false);
	fsp_addSearch("contract:" + fv_fspName + "_lastDate_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"					// inDs
		, fv_targetDsTxt + "=ds_list"
		  + " " + fv_targetDsTxt + "2=ds_list2"	// outDs
		, ""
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
 * 신규 호출
 */
function fn_new() {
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

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset Onload
function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}


// 모집인(FP) 검색
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("사원코드", "사원명");
}

// 모집인(FP) 검색 입력 초기화
function div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("사원코드", "사원명");
}
