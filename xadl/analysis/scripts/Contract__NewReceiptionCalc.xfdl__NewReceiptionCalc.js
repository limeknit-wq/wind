/********************************************************************************
 * Name			: NewReceiptionCalc.xfdl
 * Title		: 신계약 접수정산(총괄)
 * Desc			: 신계약 접수정산(총괄)
 * 작성자		: JM,Oh
 * 작성일		: 2016.05.09
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode = "0000000000"; // 회사전체..코드
  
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

var fv_Ds, fv_DsTxt, fv_Fsp, fv_Fsp2, fv_Grd;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화

	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날

	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날

	// 전역 변수 설정
	fv_Ds = ds_tab00;
	fv_DsTxt = "ds_tab00";
	fv_Grd = Tab00.tabpage1.exGrid00;

	// 컴포넌트 기본 설정
	div_search.cp_periodCal00.setData([firstDate, today]);
	div_search.cbo_type.index = 0;

	fn_tabChg();	 
	
	if(fv_btnYN_excel == "T") {
		div_search.Button00.visible = true;
	} else {
		div_search.Button00.visible = false;
	}
	
	if (gv_orgAuthCode == "00"){
	   div_search.Radio00.index = 0;
	   fn_setFilter(0);
	 }
	else {
	   div_search.Radio00.index = 1;
	   fn_setFilter(1);
	}
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 // 조회
function fn_search() {
	var nDeptCd		= fn_ogranLastVal();							// 선택한 최종조직코드
	if(Base.isEmpty(nDeptCd)) nDeptCd = fv_deptCode;				// 선택이 없으면 기본 회사전체코드 넣어주기

	Tab00.tabpage1.exGrid00.enableredraw = true; 
	Tab00.tabpage1.exGrid00.redraw();
	
	fv_Ds.clearData();
	 
	ds_input.setColumn(0, "점포코드",		nDeptCd);									// CD_DEPT 담기
	ds_input.setColumn(0, "계약시작일자",	div_search.cp_periodCal00.getData()[0]);	// FROM_DATE 담기
	ds_input.setColumn(0, "계약종료일자",	div_search.cp_periodCal00.getData()[1]);	// TO_DATE 담기
	ds_input.setColumn(0, "보험사구분",		Tab00.tabindex == 0 ? "L" : "F");			// 보험사구분
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:NewReceiptionCalc_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, fv_DsTxt + "=ds_output"	// outDs
		, ""						// args 
		, "fn_afterSearch"
		, true
	);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(fv_Grd, pv_menuTitle, pv_menuTitle, false);   
	}
}

/**
 * 출력
 */
function fn_print() {
	this.print(false);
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

// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox00.value; // suppress 사용여부, 체크...엑셀받는용.
	
	for(var i = 0; i < fv_Ds.rowcount; i++) {
		fv_Ds.setColumn(i, "sup_사업단",	tSupChk);
		fv_Ds.setColumn(i, "sup_본부",	tSupChk);
		fv_Ds.setColumn(i, "sup_지점",	tSupChk);
	}	
}


// Tab 변경
function fn_tabChg() {
	switch(Tab00.tabindex) {
		case 0 :
			fv_Ds = ds_tab00;
			fv_DsTxt = "ds_tab00";
			fv_Grd = Tab00.tabpage1.exGrid00;
			break;
			
		case 1 :
			fv_Ds = ds_tab01;
			fv_DsTxt = "ds_tab01";
			fv_Grd = Tab00.tabpage2.exGrid00;
			break;
	}
	
	fn_setFilter(div_search.Radio00.index);
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
    fnc_SupChk();

	switch(idx) {
		case 0 :
			fv_Ds.filterstr = "순서4 <= 1";
			
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 0);
			fv_Grd.setFormatColProperty(3, "size", 0);
			break;
			
		case 1 :
			fv_Ds.filterstr = "순서4 <= 2";
			
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 80);
			fv_Grd.setFormatColProperty(3, "size", 0);
			break;
			
		case 2 :
			fv_Ds.filterstr = "순서4 <= 3";
			
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 80);
			fv_Grd.setFormatColProperty(3, "size", 70);
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 엑셀2 클릭 시
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo) {
	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	switch(tabGbn) {
		case 0 :
			GridNam = Tab00.tabpage1.exGrid00;
			break;
			
		case 1 :
			GridNam = Tab00.tabpage2.exGrid00;
			break;
	}
	
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		comSys.exportExcel3(GridNam, "", "Sheet1", false);   
    }
}

// 조회기준 선택
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

function div_search_Radio00_onitemclick(obj:Radio, e:RadioMouseEventInfo) {
	fn_setFilter(obj.index);
}

// 조직명포함 체크 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
	fnc_SupChk();
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	fn_tabChg();
}
