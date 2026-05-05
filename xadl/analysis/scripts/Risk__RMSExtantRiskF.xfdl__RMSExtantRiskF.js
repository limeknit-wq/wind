/********************************************************************************
 * Name			: RMSExtantRiskF.xfdl
 * Title		: RMS 조직별 잔존 리스크
 * Desc			: RMS 조직별 잔존 리스크
 * 작성자		: JM,Oh
 * 작성일		: 2017.11.28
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

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 평가등급 코드 조회
	fn_searchCode();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회 호출
function fn_search() {
	var nData = div_search.cp_monthCal.getData();

	fsp_clear();
	fsp_addSearch("risk:RMSExtantRiskF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"		// outDs
		, "적용년월="	+ nData
		  + " 조회사원="	+ gv_userId	// args
		, "fn_afterSearch"
		, true
	);
}

// 저장 호출
function fn_save() {
	
}

// 출력 호출
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(grd_list, "", "Sheet1", false);
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	fn_setFilter(div_search.Radio00.index);
}

// 코드 조회 콜백
function fn_afterSearchCode(ErrorCode, ErrorMsg) {
	div_search.cbo_gubun.index = 0;
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 평가등급 코드 조회
function fn_searchCode() {
	fsp_clear();
	fsp_addSearch("risk:RMSResultF_code_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="			// inDs
		, "ds_gubun=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearchCode"
		, true
	);
}


// 조직명포함(엑셀다운용) 체크 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox00.value; // suppress 사용여부, 체크...엑셀받는용.
     
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i, "sup_사업단",	tSupChk);
		ds_list.setColumn(i, "sup_본부",	tSupChk);
		ds_list.setColumn(i, "sup_지점",	tSupChk);
		ds_list.setColumn(i, "sup_센터",	tSupChk);
		ds_list.setColumn(i, "sup_팀",		tSupChk);
	}	
}


// 조회기준 Filter Set
function fn_setFilter(idx) {
    fnc_SupChk(); // suppress 사용여부 체크...
    
	switch(idx) {
		case 0 : // 사업단별
			ds_list.filterstr = "순서4 <= 1";
			grd_list.setFormatColProperty(1, "size", 140);
			grd_list.setFormatColProperty(2, "size", 0);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0); 
			grd_list.setFormatColProperty(5, "size", 0);
			grd_list.setFormatColProperty(6, "size", 0);
			grd_list.setFormatColProperty(7, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 1 : // 본부별 
			ds_list.filterstr = "순서4 <= 2";
			grd_list.setFormatColProperty(1, "size", 140);
			grd_list.setFormatColProperty(2, "size", 140);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			grd_list.setFormatColProperty(5, "size", 0);
			grd_list.setFormatColProperty(6, "size", 0);
			grd_list.setFormatColProperty(7, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 2 :  // 지점별 
			ds_list.filterstr = "순서4 <= 4";
			grd_list.setFormatColProperty(1, "size", 140);
			grd_list.setFormatColProperty(2, "size", 140);
			grd_list.setFormatColProperty(3, "size", 140);
			grd_list.setFormatColProperty(4, "size", 0);
			grd_list.setFormatColProperty(5, "size", 0);
			grd_list.setFormatColProperty(6, "size", 0);
			grd_list.setFormatColProperty(7, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 3 :  // 센터별 
			ds_list.filterstr = "순서4 <= 5";
			grd_list.setFormatColProperty(1, "size", 140);
			grd_list.setFormatColProperty(2, "size", 140);
			grd_list.setFormatColProperty(3, "size", 140);
			grd_list.setFormatColProperty(4, "size", 140);
			grd_list.setFormatColProperty(5, "size", 0);
			grd_list.setFormatColProperty(6, "size", 0);
			grd_list.setFormatColProperty(7, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 4 :  // 팀별 
			ds_list.filterstr = "순서4 <= 6";
			grd_list.setFormatColProperty(1, "size", 140);
			grd_list.setFormatColProperty(2, "size", 140);
			grd_list.setFormatColProperty(3, "size", 140);
			grd_list.setFormatColProperty(4, "size", 140);
			grd_list.setFormatColProperty(5, "size", 140);
			grd_list.setFormatColProperty(6, "size", 0);
			grd_list.setFormatColProperty(7, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 5 :  // 설계별 
			ds_list.filterstr = "순서4 <= 99";
			grd_list.setFormatColProperty(1, "size", 140);
			grd_list.setFormatColProperty(2, "size", 140);
			grd_list.setFormatColProperty(3, "size", 140);
			grd_list.setFormatColProperty(4, "size", 140);
			grd_list.setFormatColProperty(5, "size", 140);
			grd_list.setFormatColProperty(6, "size", 100);
			grd_list.setFormatColProperty(7, "size", 100);
			ds_list.rowposition=-1;
			break;
			
		default :
			ds_list.filterstr = "";
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회기준 체크 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}
 
// 조직명포함(엑셀다운용) 체크 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
	fnc_SupChk();
}
