/********************************************************************************
 * Name			: InsureMonthlyAchievementStatus.xfdl
 * Title		: 보험사월별 매출현황
 * Desc			: 보험사월별 매출현황
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.16
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

	//조회년도에 따른 Grid head(날짜) 텍스트 설정
	fn_setMonth();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회
function fn_search() {
	//조회년도에 따른 Grid head(날짜) 텍스트 설정
	fn_setMonth();
	
	//조회년월
	var nSDate	= div_search.cp_yearCal00.getData();
	
	ds_input.setColumn(0,"업적년도",nSDate);
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:InsureMonthlyAchievementStatus_01_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, ""// args
		, "fn_afterSearch"
		, true
	);
}

 /**
 * 엑셀
 */

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

/**
 * 출력
 */
function fn_print() {
	//this.print(false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/ 
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition=-1;
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
 
/**
 * 조회년도에 따른 Grid head(날짜) 텍스트 설정
 */
function fn_setMonth() {
	var searchDate = div_search.cp_yearCal00.getData(); //조회년도

	exGrid00.setCellProperty( "Head", 1, "text", searchDate+"년 1월");
	exGrid00.setCellProperty( "Head", 2, "text", searchDate+"년 2월");
	exGrid00.setCellProperty( "Head", 3, "text", searchDate+"년 3월");
	exGrid00.setCellProperty( "Head", 4, "text", searchDate+"년 1Q(AVG)");
	
	exGrid00.setCellProperty( "Head", 5, "text", searchDate+"년 4월");
	exGrid00.setCellProperty( "Head", 6, "text", searchDate+"년 5월");
	exGrid00.setCellProperty( "Head", 7, "text", searchDate+"년 6월");
	exGrid00.setCellProperty( "Head", 8, "text", searchDate+"년 2Q(AVG)");
	
	exGrid00.setCellProperty( "Head", 9, "text", searchDate+"년 7월");
	exGrid00.setCellProperty( "Head", 10, "text", searchDate+"년 8월");
	exGrid00.setCellProperty( "Head", 11, "text", searchDate+"년 9월");
	exGrid00.setCellProperty( "Head", 12, "text", searchDate+"년 3Q(AVG)");
	
	exGrid00.setCellProperty( "Head", 13, "text", searchDate+"년 10월");
	exGrid00.setCellProperty( "Head", 14, "text", searchDate+"년 11월");
	exGrid00.setCellProperty( "Head", 15, "text", searchDate+"년 12월");
	exGrid00.setCellProperty( "Head", 16, "text", searchDate+"년 4Q(AVG)");
}


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/


