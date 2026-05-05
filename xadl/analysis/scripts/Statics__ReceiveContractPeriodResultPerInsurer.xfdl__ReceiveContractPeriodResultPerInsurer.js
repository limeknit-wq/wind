/********************************************************************************
 * Name			: ReceiveContractPeriodResultPerInsurer.xfdl
 * Title		: 신계약 실적(월별)
 * Desc			: 신계약 실적(월별)
 * 작성자		: JM,Oh
 * 작성일		: 2016.08.03
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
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
		{code:"IS01",	dsName:"ds_insure",			selecttype:"A",	targetObj:div_search.cbo_insure}		// 보험사
	];
		
	//공통코드 가져오기
	gfn_comCode(param);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 조회 조건 날짜 셋팅
	today = Base.date.getDate();
	firstDate = Base.date.getFirstDate(today);
	
	bToday = Base.date.addMonth(today, -1);
	bFirstDate = Base.date.getFirstDate(bToday);
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);
	
	aToday = Base.date.addMonth(today, 1);
	
	fv_fspName = "ReceiveContractPeriodResultPerInsurer_long";
	
	fv_targetDs = ds_longList;
	fv_targetDsTxt = "ds_longList";
	fv_targetCntTxt = Tab00.tabpage1.sta_gridListCnt1;
	fv_targetGrd = Tab00.tabpage1.grd_list;
	
	div_search.cp_yearCal.setData(bToday);
	div_search.cbo_type.index = 0;
    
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
	
	sDate = div_search.cp_yearCal.getData();

	ds_input.setColumn(0, "점포코드",	sCd_Dept);
	ds_input.setColumn(0, "업적년도",	sDate);

	fsp_clear();
	fsp_addSearch("statics:" + fv_fspName + "_s", false);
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
	comSys.exportExcel2(fv_targetGrd, "보유계약_유지율", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fn_setFilter(div_search.Radio00.index);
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


// 조회기준 Filter Set
function fn_setFilter(idx) {
	switch(idx) {
		case 0 :
			fv_targetDs.filterstr = "순서4 <= 1";
			break;
		
		case 1 :
			fv_targetDs.filterstr = "순서4 <= 2";
			break;
			
		case 2 :
			fv_targetDs.filterstr = "순서4 <= 3";
			break;
			
		case 3 :
			fv_targetDs.filterstr = "순서4 <= 4";
			break;
			
		default :
			fv_targetDs.filterstr = "";
			break;
	}
	
	fv_targetCntTxt.text = comSys.getGridRowCntText(fv_targetDs);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset Onload
function ds_longList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage1.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 조회기준 선택 변경 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

// Tab 변경 시 FSP명, 대상 Dataset, 건수 Text obj, Grid 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	switch(obj.tabindex) {
		case 0 :
			fv_fspName = "ReceiveContractPeriodResultPerInsurer_long";
	
			fv_targetDs = ds_longList;
			fv_targetDsTxt = "ds_longList";
			fv_targetCntTxt = Tab00.tabpage1.sta_gridListCnt1;
			fv_targetGrd = Tab00.tabpage1.grd_list;
			
			div_search.sta_type.visible = true;
			div_search.cbo_type.visible = true;
			break;
			
		case 1 :
			fv_fspName = "ReceiveContractPeriodResultPerInsurer_car";
	
			fv_targetDs = ds_carList;
			fv_targetDsTxt = "ds_carList";
			fv_targetCntTxt = Tab00.tabpage2.sta_gridListCnt1;
			fv_targetGrd = Tab00.tabpage2.grd_list;
			
			div_search.sta_type.visible = false;
			div_search.cbo_type.visible = false;
			break;
			
		case 2 :
			fv_fspName = "ReceiveContractPeriodResultPerInsurer_basic";
	
			fv_targetDs = ds_basicList;
			fv_targetDsTxt = "ds_basicList";
			fv_targetCntTxt = Tab00.tabpage3.sta_gridListCnt1;
			fv_targetGrd = Tab00.tabpage3.grd_list;
			
			div_search.sta_type.visible = true;
			div_search.cbo_type.visible = true;
			break;
	}
	
	fv_targetCntTxt.text = comSys.getGridRowCntText(fv_targetDs);
}