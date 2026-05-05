/********************************************************************************
 * Name			: MonthlySalesRpt.xfdl
 * Title		: 월별 업적현황
 * Desc			: 월별 업적현황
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
var fv_deptCode = "0000000001"; // 회사전체..코드

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

var fv_Ds, fv_DsTxt, fv_Fsp, fv_Fsp2, fv_Grd;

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
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	     
    // 공통코드 설정
	var param = [
		{code:"IS88",		dsName:"ds_IS88",		selecttype:"C",			targetObj:div_search.cbo_type}					// 접수상태 
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	 

	// 컴포넌트 기본 설정
	//div_search.cp_periodCal00.setData([firstDate, today]);
	//div_search.cp_monthCal00.setData(today);
	//div_search.cbo_type.index = 0;
	
	// FP권한일 경우 검색 조건 고정
	// 20170525 s 팀장A 권한도 조건 고정
	if(fv_OrgAuthCode == "99") {
		ds_info.setColumn(0, "NO_EMP", fv_NO_EMP);
		ds_info.setColumn(0, "NM_EMP", fv_NM_KORNAME);
		
		div_search.btn_FPsc.visible = false;
		div_search.Button00.visible = false;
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
	var sGbn = div_search.cbo_type.value;    
	 
	ds_input.setColumn(0, "점포코드",	nDeptCd);									// CD_DEPT 담기  
	ds_input.setColumn(0, "접수구분",	sGbn);
	ds_input.setColumn(0, "업적년월",	div_search.cp_monthCal00.getData());		// (업적월)
	
	fsp_clear(); 
	fsp_addSearch("10.metlife/contract:P_MonthlySalesRpt_s",	false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output" 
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
		comSys.exportExcel2(exGrid00, pv_menuTitle, pv_menuTitle, false);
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
	ds_list.rowposition = -1;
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
	 
			for(var i = 0; i < ds_list.rowcount; i++) {
				ds_list.setColumn(i,"sup_본부",tSupChk);
				ds_list.setColumn(i,"sup_지점",tSupChk);
				ds_list.setColumn(i,"sup_팀",tSupChk);
			} 
}

// 조회기준 Filter Set
function fn_setFilter(idx) { // 0:본부, 1:지점, 2:팀
   
   // fnc_SupChk(); // suppress 사용여부 체크...
    
	switch(idx) {
		case 0 : // 본부별
			ds_list.filterstr = "순서4 <= 1";
			exGrid00.setFormatColProperty(0, "size", 70);
			exGrid00.setFormatColProperty(1, "size", 0);
			exGrid00.setFormatColProperty(2, "size", 0); 
			break;
			
		case 1 : // 지점별 
			ds_list.filterstr = "순서4 <= 2";
			exGrid00.setFormatColProperty(0, "size", 70);
			exGrid00.setFormatColProperty(1, "size", 70);
			exGrid00.setFormatColProperty(2, "size", 0); 
			break;
			
		case 2 :  // 팀별 
			ds_list.filterstr = "순서4 <= 3";
			exGrid00.setFormatColProperty(0, "size", 70);
			exGrid00.setFormatColProperty(1, "size", 70);
			exGrid00.setFormatColProperty(2, "size", 70); 
			break;
			
		default :
			ds_list.filterstr = "";
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition=-1;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 엑셀2 버튼 클릭 시
function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo) {
	var GridNam;
	var sheetNam; 
			GridNam =  exGrid00;
	 
	
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		comSys.exportExcel3(GridNam, "", "Sheet1", false);   
	}
}
 
 
// 조직명포함(엑셀다운용) 클릭 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
    fnc_SupChk();
}

// 조회기준 선택 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}
  
