/********************************************************************************
 * Name			: PayShareEmpListF.xfdl
 * Title		: 수수료 공유사원 조회
 * Desc			: 수수료 공유사원 조회
 * 작성자		: 임준용
 * 작성일		: 2018.02.21
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_deptCode  = "0000000001"; // 회사전체..코드
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	/*
	//공통코드 설정
	var param = [
		// {code:"IS01",dsName:"ds_is01",selecttype:"A",targetObj:div_search.cbo_insure} // 원수사 - 조회
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	*/
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회 호출
function fn_search() {
    var empCode = comSys.transNullToEmpty(div_search.edt_empCode.value); // 사원코드
    
    ds_input.clearData();
    ds_input.addRow();
    ds_input.setColumn(0,"점포코드",fn_ogranLastVal());
    ds_input.setColumn(0,"사원코드","");
    
    if(empCode != ""){
        ds_input.setColumn(0,"사원코드",empCode);
    }

	fsp_clear();
	fsp_addSearch("pay:PayShareEmpListF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input:A" // inDs
		,"ds_list=ds_output" // outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

// 출력 호출
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(grd_list, "", "보종별지급율현황", false);
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = "[총 <b v='true'>"+ds_list.rowcount+"</b> 건]";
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
	
	if(sDeptCd == ""){
        return fv_deptCode;
    }
	
	return sDeptCd;
}


/**
 * 사원조회 팝업 - 결과 리턴
*/
function fnc_searchSawonRTN() {
	var oArgs = "";
	var sOption = "resizable=true";//,autosize=false,width=1200,height=900";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs,sOption);

	if(!Base.isEmpty(rtn)) {
        return rtn;
	}
	
	return null;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

// 사원검색
function div_search_btn_empSearch_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = fnc_searchSawonRTN();
	
	if(!Base.isEmpty(rtn)){
        div_search.edt_empCode.value = rtn[0];
        div_search.edt_empName.value = rtn[1];
	}
}

// 사원초기화
function div_search_btn_empClear_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_empCode.value = "";
    div_search.edt_empName.value = "";
}
