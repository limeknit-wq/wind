/********************************************************************************
 * Name			: BranchContractResultReport.xfdl
 * Title		: 점포별 유실적현황
 * Desc			: 점포별 유실적현황
 * 작성자		: JM,Oh
 * 작성일		: 2016.08.05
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
var fv_Ds, fv_DsTxt, fv_Fsp, fv_Grd;
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
    div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
    
    // 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	//div_search.cp_periodCal00.setData([firstDate, today]);
	div_search.cp_monthCal00.setData(bToday);
	
	fv_Ds = ds_tab00;
	fv_DsTxt = "ds_tab00";
	fv_Fsp = "BranchContractResultReport_long_s";
	fv_Grd = exGrid00;
	
	 if (fv_btnYN_excel =='T'){
	     div_search.Button01.visible = true;
	 }
	 else {
	     div_search.Button01.visible = false;
	 }
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 // 조회
function fn_search() {
	var sDeptCd = fn_ogranLastVal();
	var sType = div_search.cbo_type.value;
	 
	ds_input.setColumn(0, "점포코드",		sDeptCd);									// CD_DEPT 담기 
	ds_input.setColumn(0, "접수상태",		sType);
	ds_input.setColumn(0, "업적년월",		div_search.cp_monthCal00.getData());		// 자동차(업적월)
	
	fsp_clear();
	fsp_addSearch("risk:InterestBranchContractResultReport_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_report=ds_out_intRpt"	// outDs
		, ""	// args 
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_report);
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

// 조회기준 Filter Set
function fn_setFilter(idx) {
	var tabIdx = Tab00.tabindex;

	switch(idx) {
		case 0 :
			fv_Ds.filterstr = "순서4 <= 1";
			
			fv_Grd.setFormatColProperty(1, "size", 50);
			fv_Grd.setFormatColProperty(2, "size", 0);
			fv_Grd.setFormatColProperty(3, "size", 0);
			fv_Grd.setFormatColProperty(4, "size", 0);
			fv_Grd.setFormatColProperty(5, "size", 0);
			fv_Grd.setFormatColProperty(6, "size", 0);
			fv_Grd.setFormatColProperty(7, "size", 0);
			
			if(tabIdx == 0 || tabIdx == 3) {
				fv_Grd.setFormatColProperty(6, "size", 0);
			}
			
			break;
		
		case 1 :
			fv_Ds.filterstr = "순서4 <= 2";
			
			fv_Grd.setFormatColProperty(1, "size", 50);
			fv_Grd.setFormatColProperty(2, "size", 50);
			fv_Grd.setFormatColProperty(3, "size", 0);
			fv_Grd.setFormatColProperty(4, "size", 0);
			fv_Grd.setFormatColProperty(5, "size", 0);
			fv_Grd.setFormatColProperty(6, "size", 0);
			                         
			if(tabIdx == 0 || tabIdx == 3) {
				fv_Grd.setFormatColProperty(6, "size", 0);
			}
			
			break;
			
		case 2 :
			fv_Ds.filterstr = "순서4 <= 3";
			
			fv_Grd.setFormatColProperty(1, "size", 50);
			fv_Grd.setFormatColProperty(2, "size", 50);
			fv_Grd.setFormatColProperty(3, "size", 50);
			fv_Grd.setFormatColProperty(4, "size", 0);
			fv_Grd.setFormatColProperty(5, "size", 0);
			fv_Grd.setFormatColProperty(6, "size", 0);
			                         
			if(tabIdx == 0 || tabIdx == 3) {
				fv_Grd.setFormatColProperty(6, "size", 0);
			}
			
			break;
			
		case 3 :
			fv_Ds.filterstr = "순서4 <= 4";
			
			fv_Grd.setFormatColProperty(1, "size", 50);
			fv_Grd.setFormatColProperty(2, "size", 50);
			fv_Grd.setFormatColProperty(3, "size", 50);
			fv_Grd.setFormatColProperty(4, "size", 50);
			fv_Grd.setFormatColProperty(5, "size", 0);
			fv_Grd.setFormatColProperty(6, "size", 0);
			                         
			if(tabIdx == 0 || tabIdx == 3) {
				fv_Grd.setFormatColProperty(6, "size", 0);
			}
			
			break;
			
		default :
			fv_Ds.filterstr = "";
			
			fv_Grd.setFormatColProperty(1, "size", 50);
			fv_Grd.setFormatColProperty(2, "size", 50);
			fv_Grd.setFormatColProperty(3, "size", 50);
			fv_Grd.setFormatColProperty(4, "size", 50);
			fv_Grd.setFormatColProperty(5, "size", 70);
			fv_Grd.setFormatColProperty(6, "size", 70);
			                         
			if(tabIdx == 0 || tabIdx == 3) {
				fv_Grd.setFormatColProperty(6, "size", 70);
			}
		
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 탭 변경 

// 조회기준 선택 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

function div_search_Radio00_onitemclick(obj:Radio, e:RadioMouseEventInfo) {
	fn_setFilter(obj.index);
}
function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	
var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrid00;
	}
	if (tabGbn == 3){
	    GridNam = Tab00.tabpage4.exGrid00;
	}
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
