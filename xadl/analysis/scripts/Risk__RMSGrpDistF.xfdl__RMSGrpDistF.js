/********************************************************************************
 * Name			: RMSGrpDistF.xfdl
 * Title		: RMS 사업단 분포 조회
 * Desc			: RMS 사업단 분포 조회
 * 작성자		: JM,Oh
 * 작성일		: 2017.11.27
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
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
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회 호출
function fn_search() {
	var nData = div_search.cp_monthCal.getData();

	fsp_clear();
	fsp_addSearch("risk:RMSGrpDistF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, "적용년월=" + nData	// args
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
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

 