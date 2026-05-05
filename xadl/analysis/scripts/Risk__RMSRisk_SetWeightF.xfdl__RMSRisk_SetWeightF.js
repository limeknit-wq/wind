/********************************************************************************
 * Name			: RMSSetWeightF.xfdl
 * Title		: RMS 가중치 설정
 * Desc			: RMS 가중치 설정
 * 작성자		: JM,Oh
 * 작성일		: 2017.11.24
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
	
	fn_searchRMS();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회 호출
function fn_search() {
    //ds_input.setColumn(0,"GBN",'s');
	//ds_input.setColumn(0,"CL_CODE",'CRM');
	
	fsp_clear();
	fsp_addSearch("risk:RMSRisk_SetWeightF_s", false);	
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, true
	);
}

// 저장 호출
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
    // 밸리데이션 체크
    //if(!comValid.isValid(fv_Grd)) return;
   
    // 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			  "risk:RMSSetWeightF_i"		// insert
			, "risk:RMSSetWeightF_i"	// update
			, "risk:RMSSetWeightF_d"	// delete
			, ""						// flag column 명
			, ""						// key sql id
			, 0							// key 증가 값
			, "" 
			, 0 
			, "N"						// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, "등록사원코드=" + gv_userId	// args
			, "fn_afterSave"
			, false
		);
	}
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

// 가중치 구분 코드 조회 콜백
function fn_afterSearchCode(ErrorCode, ErrorMsg) {
	//ds_gubun.filter("STR_RELATION1 == '' || STR_RELATION1 == '가중치'");
	div_search.cbo_gubun.index = 0;
}

// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 가중치 구분 코드 조회
function fn_searchRMS() {
	
	//ds_input.setColumn(0,"GBN",'cs');
	//ds_input.setColumn(0,"CL_CODE",'CRM');
	
	fsp_clear();
	fsp_addSearch("risk:RMSRisk_SetWeightCodeF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_gubun=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearchCode"
		, true
	);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.addRow();
}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.deleteRow(ds_list.rowposition);
}