/********************************************************************************
 * Name			: NewReceiptionCalcLowData.xfdl
 * Title		: 신계약 접수/정산(건별)
 * Desc			: 신계약 접수/정산(건별)
 * 작성자		: IC,Kim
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

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

var fv_Ds, fv_DsTxt, fv_Grd;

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
	
	//공통코드 설정
	var param = [
		{code:"IS01",	dsName:"ds_insure",		selecttype:"A", targetObj:div_search.cbo_Insure}	// 보험사
	];
		
	// 공통코드 가져오기
	gfn_comCode(param);
	
	//ds_insure.filter("CD_CODE == 'ISR112'");
	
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
	//ds_insure.filter("CD_CODE == 'ISR112'");
	div_search.cbo_Insure.index = 0;

	fv_Ds = ds_tab00;
	fv_DsTxt = "ds_tab00";
	fv_Grd = Tab00.tabpage1.exGrid00;

	// 컴포넌트 기본 설정
	div_search.cp_periodCal00.setData([firstDate, today]);
	div_search.cbo_type.index = 0;
	
	// FP권한일 경우 검색 조건 고정 
	
	 
	if (gv_orgAuthCode == "00"){
	   div_search.Radio00.index = 0;
	   fn_setFilter(0);
	 }
	else {
			if(fv_OrgAuthCode == "99") { // fP일때...
				ds_info.setColumn(0, "NO_EMP", fv_NO_EMP);
				ds_info.setColumn(0, "NM_EMP", fv_NM_KORNAME);
				
				div_search.btn_FPsc.visible = false;
				div_search.Button00.visible = false;
			}
			else {
			   div_search.Radio00.index = 1;
			   fn_setFilter(1);
			   }
	}
	
	
	
	
	if(fv_btnYN_excel == "T") {
		div_search.Button01.visible = true;
	} else {
		div_search.Button01.visible = false;
	}
  
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
// 조회
function fn_search() {
	var nDeptCd		= fn_ogranLastVal();							// 선택한 최종조직코드
	if(Base.isEmpty(nDeptCd)) nDeptCd = fv_deptCode;				// 선택이 없으면 기본 회사전체코드 넣어주기
	
	var fv_TabIndex	= Tab00.tabindex;
	var nSawon		= div_search.edt_FPcd.value;
	var nPinam		= div_search.Edit01.value;
	var nInsuGbn	= "";
	
	// 탭에 따라 보험사구분
	switch(fv_TabIndex) {
		case 0 :
			nInsuGbn = "M";
			break;
			
		case 1 :
			nInsuGbn = "L";
			break;
			
		case 2 :
			nInsuGbn = "F";
			break;
	}
	
	ds_input.setColumn(0, "GBN",		fv_TabIndex);
	ds_input.setColumn(0, "점포코드",	nDeptCd);									// CD_DEPT 담기
	ds_input.setColumn(0, "계약시작일",	div_search.cp_periodCal00.getData()[0]);	// FROM_DATE 담기
	ds_input.setColumn(0, "계약종료일",	div_search.cp_periodCal00.getData()[1]);	// TO_DATE 담기
	ds_input.setColumn(0, "보험사구분",	nInsuGbn);
	ds_input.setColumn(0, "사원코드",	nSawon);
	ds_input.setColumn(0, "계약자",		nPinam);
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:NewReceiptionCalcLowData_MaxDate_s", false);
	fsp_addSearch("10.metlife/contract:NewReceiptionCalcLowData_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, fv_DsTxt + "=ds_output"
		  + " ds_maxDate=ds_outputDate"	// outDs
		, ""							// args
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
		fv_Ds.setColumn(i,"sup_사업단",tSupChk);
		fv_Ds.setColumn(i,"sup_본부",tSupChk);
		fv_Ds.setColumn(i,"sup_지점",tSupChk);
	}
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
	var tIdx = Tab00.tabindex;
   
    fnc_SupChk(); // suppress 사용여부 체크...
    
	switch(idx) {
		case 0 : // 사업단별
			fv_Ds.filterstr = "순서4 <= 1";
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 0);
			fv_Grd.setFormatColProperty(3, "size", 0); 
			break;
			
		case 1 : // 본부별 
			fv_Ds.filterstr = "순서4 <= 2";
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 80);
			fv_Grd.setFormatColProperty(3, "size", 0);
			break;
			
		case 2 :  // 지점별 
			fv_Ds.filterstr = "순서4 <= 3";
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 80);
			fv_Grd.setFormatColProperty(3, "size", 70);
			break;
			
		case 3 :  // 설계별 
			fv_Ds.filterstr = "순서4 <= 10";
			fv_Grd.setFormatColProperty(1, "size", 70);
			fv_Grd.setFormatColProperty(2, "size", 80);
			fv_Grd.setFormatColProperty(3, "size", 70);
			break;
			
		default :
			fv_Ds.filterstr = "";
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}

 
	
	
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 엑셀2 버튼 클릭 시
function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo) {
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
			
		case 2 :
			GridNam = Tab00.tabpage3.exGrid00;
			break;
	}
	
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		comSys.exportExcel3(GridNam, "", "Sheet1", false);   
	}
}

// 사원찾기 팝업창
function fn_SawonSearch(obj:Button,  e:ClickEventInfo) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);

	if(!Base.isEmpty(rtn)) {	
		ds_info.setColumn(0, "NO_EMP", rtn[0]);
		ds_info.setColumn(0, "NM_EMP", rtn[1]);
	}
}

// 사원찾기 입력항목 초기화
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo) {
	ds_info.setColumn(0, "NO_EMP", "");
	ds_info.setColumn(0, "NM_EMP", "");
}

// 조직명포함(엑셀다운용) 클릭 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
    fnc_SupChk();
}

// 조회기준 선택 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	switch(obj.tabindex) {
		case 0 :
			// 보험사 필터 처리
			//ds_insure.filter("CD_CODE == 'ISR112'");
			div_search.cbo_Insure.index = 0;
		
			fv_Ds = ds_tab00;
			fv_DsTxt = "ds_tab00";
			fv_Grd = Tab00.tabpage1.exGrid00;
			break;
			
		case 1 :
			// 보험사 필터 처리
			ds_insure.filter("(CD_CODE == '' || STR_RELATION2 == 'L') && CD_CODE != 'ISR112'");
			div_search.cbo_Insure.index = 0;
		
			fv_Ds = ds_tab01;
			fv_DsTxt = "ds_tab01";
			fv_Grd = Tab00.tabpage2.exGrid00;
			break;
			
		case 2 :
			// 보험사 필터 처리
			ds_insure.filter("(CD_CODE == '' || STR_RELATION2 == 'N') && CD_CODE != 'ISR112'");
			div_search.cbo_Insure.index = 0;
		
			fv_Ds = ds_tab02;
			fv_DsTxt = "ds_tab02";
			fv_Grd = Tab00.tabpage3.exGrid00;
			break;
	}
	
	fn_setFilter(div_search.Radio00.index);
}
