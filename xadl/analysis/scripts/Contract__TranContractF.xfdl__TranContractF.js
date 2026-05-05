/********************************************************************************
 * Name			: TranContractF.xfdl
 * Title		: 수금사원이관
 * Desc			: 수금사원이관
 * 작성자		: 임준용
 * 작성일		: 2020.11.18
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var today = Base.date.getDate(); // 날짜 변수 셋팅

var fv_inputRow = -1;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//공통코드 가져오기
	gfn_comCode([
		{code:"IS195", dsName:"ds_transferReason", selecttype:"S", 	targetObj:div_newEmp.div_search.cmb_moveType} // 수금이관사유
		,{code:"IS01",	dsName:"ds_IS01_S",			selecttype:"A",	targetObj:div_oldEmp.div_search.cmb_insure,	STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	]);
	
	// 기초조회조건 설정 - 각 컴포넌트별로 바인딩된 상태
	ds_input.clearData();
	fv_inputRow = ds_input.addRow();
	ds_input.setColumn(fv_inputRow,"이관대상_사원구분","수금사원");
	ds_input.setColumn(fv_inputRow,"이관대상_이관구분","A"); // 본사
	ds_input.setColumn(fv_inputRow,"보험사코드","");
	ds_input.setColumn(fv_inputRow,"적용대상_이관일자",today);
	ds_input.setColumn(fv_inputRow,"적용대상_이관사유","");
	
	// 건수처리
	div_oldEmp.sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(ds_list)"; // 대상사원
	div_newEmp.sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(fds_list)"; // 적용사원
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

/**
 * 수금이관 대상 계약조회
*/
function fn_search(){
    if(comSys.transNullToEmpty(ds_input.getColumn(fv_inputRow,"이관대상_사원코드")) == ""){
        comSys.showMsg("이관대상 사원을 선택해주세요.","E","");
        return;
    }
    
    // 적용대상 초기화
    ds_input.setColumn(fv_inputRow,"적용대상_사원코드","");
    ds_input.setColumn(fv_inputRow,"적용대상_사원명","");
    ds_input.setColumn(fv_inputRow,"적용대상_조직","");
    ds_input.setColumn(fv_inputRow,"적용대상_사원구분","");
    ds_input.setColumn(fv_inputRow,"적용대상_이관구분","");
    ds_input.setColumn(fv_inputRow,"적용대상_이관구분명","");
    ds_input.setColumn(fv_inputRow,"적용대상_이관일자",today);
    ds_input.setColumn(fv_inputRow,"적용대상_이관사유","");

    fn_setCmpConfig(); // 컴포넌트 추가설정

	fsp_clear();
	fsp_addSearch(gv_fspGroup+"contract:TranContractF_s", false);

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
 * 이관 실행(저장)
*/
function fn_save(){
    /*
	if(comSys.transNullToEmpty(div_search00.edt_sawon_cd00.value)==''){
	   alert("   이관 대상 수금사원을 검색하세요 ! ");
	   div_search00.btn_fndsawon00.setFocus();
	   return false;	   
	}
	
	if(div_search00.Combo03.index == 0){
	   alert("   이관 사유를 선택하세요! ");
	   div_search00.Combo03.setFocus();
	   return false;
	}
	
	if(fnc_chkGridVal(exGrid01) == 0 ){
	  alert("   이관할 계약을 선택하세요 ! ");
	  return false;
	}
	
	if(comSys.showMsg("     수금이관 내용을 저장하시겠습니까?", "Q")) {
		
		var TranGbn       = comSys.transNullToEmpty(div_search.Radio00.value);  		// 이관구분
		var TranSacode    = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);   	// 이관수금사원
		var TranNewSacode = comSys.transNullToEmpty(div_search00.edt_sawon_cd00.value); // 이관할수금사원
		var TranDate      = comSys.transNullToEmpty(div_search00.tranDate00.value); 	// 이관일자
		var TranWhy       = comSys.transNullToEmpty(div_search00.Combo03.value);  		// 이관사유
		
		fsp_clear();
		fsp_addSave(
			""		// insert
			, "10.metlife/contract:TranContractF_01_iu"	// update
			, ""	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_conList:U"		// inDs
			, ""							// outDs
			, "이관구분="+TranGbn
				+" 이관수금사원코드="+TranSacode
				+" 이관할수금사원코드="+TranNewSacode
				+" 이관일자="+TranDate
				+" 이관사유="+TranWhy// args
			, "fn_afterSave"
			, false
		);
	}
	*/
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		// comSys.exportExcel2(exGrid00, "", pv_menuTitle, false);   
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["조회"]); 
		return;
	}
	
	// 적용대상 정보설정
    ds_input.setColumn(fv_inputRow,"적용대상_사원구분",ds_input.getColumn(fv_inputRow,"이관대상_사원구분"));
    ds_input.setColumn(fv_inputRow,"적용대상_이관구분",ds_input.getColumn(fv_inputRow,"이관대상_이관구분"));
    ds_input.setColumn(fv_inputRow,"적용대상_이관구분명",ds_moveType.lookup("코드",ds_input.getColumn(fv_inputRow,"이관대상_이관구분"),"명칭"));
}

/**
 * 저장콜백
*/
function fn_afterSave(ErrorCode, ErrorMsg){
	if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["저장"]); 
		return;
	}
	
	comSys.showMsg("I0004", "I");
    fn_search();
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 사원찾기팝업
*/
function fn_openEmpSearch(){
    return comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", "");	
}

/**
 * 컴포넌트 추가설정
*/
function fn_setCmpConfig(){
    var grd = div_oldEmp.grd_list;
    
    // 적용사원 - 계약데이터처리용 임시 데이터셋 설정
	fds_list.binddataset = "ds_list";
	fds_list.filter("(이관대상 == 'Y')");
	
	
	for(var i = 0; i < grd.getCellCount("body"); i++){
        grd.setCellProperty("body",i,"background","expr:(이관대상 == 'Y') ? '#00C6ED' : ''");
        grd.setCellProperty("body",i,"background2","expr:(이관대상 == 'Y') ? '#00C6ED' : ''");
	} // End of for
}

/**
 * 데이터 저장
*/
function fn_saveData(){

}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사원검색 - 이관대상
function div_oldEmp_div_search_btn_empSearch_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = fn_openEmpSearch();
	
	if(Base.isEmpty(rtn)){
        return;
	}
	
	ds_input.setColumn(fv_inputRow,"이관대상_사원코드",rtn[0]);
	ds_input.setColumn(fv_inputRow,"이관대상_사원명",rtn[1]);
	ds_input.setColumn(fv_inputRow,"이관대상_조직",rtn[14]); // 양업조직
}

// 사원초기화 - 이관대상
function div_oldEmp_div_search_btn_empClear_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_input.setColumn(fv_inputRow,"이관대상_사원코드","");
	ds_input.setColumn(fv_inputRow,"이관대상_사원명","");
	ds_input.setColumn(fv_inputRow,"이관대상_조직","");
}

// 사원검색 - 적용대상
function div_newEmp_div_search_btn_empSearch_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = fn_openEmpSearch();
	
	if(Base.isEmpty(rtn)){
        return;
	}
	
	ds_input.setColumn(fv_inputRow,"적용대상_사원코드",rtn[0]);
	ds_input.setColumn(fv_inputRow,"적용대상_사원명",rtn[1]);
	ds_input.setColumn(fv_inputRow,"적용대상_조직",rtn[14]); // 양업조직
}

// 사원초기화 - 적용대상
function div_newEmp_div_search_btn_empClear_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_input.setColumn(fv_inputRow,"적용대상_사원코드","");
	ds_input.setColumn(fv_inputRow,"적용대상_사원명","");
	ds_input.setColumn(fv_inputRow,"적용대상_조직","");
}

// 계약선택 - 이관대상
function div_oldEmp_btn_moveData_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	for(var i = 0; i < ds_list.rowcount; i++){
        if(ds_list.getColumn(i,"선택여부") == "1"){
            ds_list.setColumn(i,"이관대상","Y");
            ds_list.setColumn(i,"선택여부","0");
        }
	}
	ds_list.enableevent = true;
}

// 계약선택해제 - 적용대상
function div_newEmp_btn_moveData_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	for(var i = 0; i < ds_list.rowcount; i++){
        if(ds_list.getColumn(i,"선택여부") == "1"){
            ds_list.setColumn(i,"이관대상","N");
            ds_list.setColumn(i,"선택여부","0");
        }
	}
	ds_list.enableevent = true;
}

// 그리드 전체선택 처리 - 적용대상
function div_newEmp_grd_list_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("head",e.col,"tooltiptext");
	
	if(tooltip == "전체선택"){
        var val = (obj.getCellProperty("head",e.col,"text")+"" == "0") ? "1" : "0";
        
        obj.setCellProperty("head",e.col,"text",val);
        
        for(var i = 0; i < fds_list.rowcount; i++){
            fds_list.setColumn(i,"선택여부",val);
        } // End of for
	} // End of if
}
