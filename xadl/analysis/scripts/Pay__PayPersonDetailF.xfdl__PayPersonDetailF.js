/********************************************************************************
 * Name			: PayPersonDetailF.xfdl
 * Title		: 지급상세내역(본인)
 * Desc			: 지급상세내역(본인)
 * 작성자		: 손혜진
 * 작성일		: 2020.04.01
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출


/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

    // 조회 조건 날짜 셋팅
	div_search.cp_periodMonthCal_btn00.setData([gv_LastMonth+'01', gv_LastMonth+'01']);
	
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
	
	
	var fromTo = div_search.cp_periodMonthCal_btn00.getData();
	var sNum = comSys.transNullToEmpty(div_search.Edit01.value);
	
	ds_input.setColumn(0,"시작일자",fromTo[0]);
	ds_input.setColumn(0,"종료일자",fromTo[1]);
 	ds_input.setColumn(0,"본부명",gv_org1);
 	ds_input.setColumn(0,"사원코드",gv_userId);
 	ds_input.setColumn(0,"증권번호",sNum);
 		
	fsp_clear();
	fsp_addSearch("pay:PayDetailF_S", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""                    // args
		, "fn_afterSearch"      // 데이터셋 후처리..
		, true
	);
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
	comSys.exportExcel2(exGrid00, "지급상세내역", "Sheet1", false); 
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

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
