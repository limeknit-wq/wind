/********************************************************************************
 * Name			: PayRedemptionF_Jisa.xfdl
 * Title		: FC 미환수관리(지사)
 * Desc			: FC 미환수관리(지사)
 * 작성자		: KYJUNG
 * 작성일		: 2017.11.30
 * 변경사항	: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 2;
var fv_deptCode  = "0000000001"; // 회사전체..코드

// 폼명
var frmName = "PayRedemptionJisa";

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodMonthCal00.setData([thisMonthFirstDate, today]);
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
 * 조회
 */ 
function fn_search() {

	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	ds_input.setColumn(0, "시작일자",	div_search.cp_periodMonthCal00.getData()[0]);	// FROM_DATE 담기
	ds_input.setColumn(0, "종료일자",	div_search.cp_periodMonthCal00.getData()[1]);    // To_DATE 담기
	ds_input.setColumn(0, "점포코드",	sCd_Dept);	// 지사코드담기
	ds_input.setColumn(0, "사원코드",	"");//comSys.transNullToEmpty());
	
	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"		// outDs
		, ""						// args
		, "fn_afterSearch"
		, true
	);
	
	//ds_listDetail.deleteAll();
}

/**
 * 저장 호출
 */
function fn_save() {

}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sGrid;						// 그리드명
	var sSheetName = "Sheet1";		// 시트명
	var sFileName = "지사 미환수내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
	}   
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

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sCd_Dept = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sCd_Dept = aData[i].code;
	}

	if(sCd_Dept == "") {
		sCd_Dept = "0000000001";  /// 회사전체...
	}
	
	return sCd_Dept;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

// 전월셋팅
function btn_lastMonth_onclick(obj:Button,  e:ClickEventInfo) {
	var nToday		= Base.date.getDate();
	var nBToday		= Base.date.addMonth(nToday, -1);
	
	var from	= Base.date.getFirstDate(nBToday);
	var to		= nBToday.substring(0, 6) + Base.date.getLastDayOfMonth(nBToday);
	
	div_search.cp_periodMonthCal00.setData([from, to]);
	
}

// 전체날짜셋팅
function btn_all_onclick(obj:Button,  e:ClickEventInfo) {

	div_search.cp_periodMonthCal00.setData(["20000101", "99991231"]);

}


