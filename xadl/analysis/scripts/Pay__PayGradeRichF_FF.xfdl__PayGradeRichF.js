/********************************************************************************
 * Name			: PayGradeRichF.xfdl
 * Title		: 수수료등급반영(리치)
 * Desc			: 수수료등급반영(리치)
 * 작성자		: 손혜진
 * 작성일		: 2020.03.19
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
 
var fv_closeYn = "T"; //마감여부

var FV_EMP_CODE = comSys.getUserInfo("사원코드");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);
	
	//div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	div_search.cp_monthCal00.setData(gv_LastMonth);
	
	//공통코드 설정
	var param = [ 	        
			  {code:"IS6002", dsName:"ds_IS6002", selecttype:"A",targetObj:div_search.cbo_payRank} //수수료직급	       
			, {code:"IS6003", dsName:"ds_IS6003", selecttype:"A",targetObj:div_search.cbo_operYn}  //가동여부
			, {code:"IS6004", dsName:"ds_IS6004", selecttype:"A",targetObj:div_search.cbo_mngChk}  //관리자확인
			, {code:"IS6004", dsName:"ds_IS6004_bat", selecttype:"S",targetObj:cbo_mngChkSave}  //관리자확인
			, {code:"IS6002", dsName:"ds_IS6002_G",targetObj:exGrid00,bindcolumn:"반영직급",edit:"false"} 
			, {code:"IS6002", dsName:"ds_IS6002_G",targetObj:exGrid00,bindcolumn:"반영직급_손보",edit:"false"} 
			, {code:"IS6003", dsName:"ds_IS6003_G",targetObj:exGrid00,bindcolumn:"가동여부",edit:"false"} 
			, {code:"IS6004", dsName:"ds_IS6004_G",targetObj:exGrid00,bindcolumn:"관리자확인",edit:"false"} 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 2020-06-12 추가, 해당버튼들은 이 사원들만 처리
	// [M210004 - 안경민과장],[M213440 - 한충민대리] 
	// 메가에프 : [M990004 - 정성정대리], 2021-09-15 추가
	if(FV_EMP_CODE == "admin" || FV_EMP_CODE == "M210004" || FV_EMP_CODE == "M213440" || FV_EMP_CODE == "M990004"){
        btn_baseRuleSet.visible = true;
        btn_empRuleCopy.visible = true;
        btn_closeMng.visible = true;
        cbo_mngChkSave.visible = true;
        btn_mngChkBat.visible = true;
        btn_mngChkBat.visible = true;
        btn_add.visible = true;
        btn_del.visible = true;
	}else{
        btn_baseRuleSet.visible = false;
        btn_empRuleCopy.visible = false;
        btn_closeMng.visible = false;
        cbo_mngChkSave.visible = false;
        btn_mngChkBat.visible = false;
        btn_mngChkBat.visible = false;
        btn_add.visible = false;
        btn_del.visible = false;
	} // End of if-else
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	fn_dataSearch("마감조회");
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
function fn_excel(){

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false);   

}

function fn_search()
 {
	fn_dataSearch("조회");
 }
 
 //조회
 function fn_dataSearch(gbn)
 {
	ds_list.clearData();
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(0,"업적년월"		, div_search.cp_monthCal00.getData());
		
	fsp_clear();
	fsp_addSearch("pay:PayGradeRichF_close_s_MEGAF", false); //마감조회
	
	if(gbn == "조회"){
		var sDeptCd	= div_search.exOrg_dept.getData();
	
		if(Base.isEmpty(sDeptCd[0].code) && gbn == "조회"){
			alert("조직을 선택하세요.");
			return;
		}
		
		
		var payRank = comSys.transNullToEmpty(div_search.cbo_payRank.value); 	//수수료직급
		var operYn = comSys.transNullToEmpty(div_search.cbo_operYn.value); 		//가동여부
		var regYN = comSys.transNullToEmpty(div_search.cbo_rankRegGbn.value); 	//등급입력구분
		var mngChk = comSys.transNullToEmpty(div_search.cbo_rankRegGbn.value); 	//관리자확인
		var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);		//사원코드
			
		ds_input.setColumn(0,"반영직급"		, payRank);
		ds_input.setColumn(0,"가동여부"		, operYn);
		ds_input.setColumn(0,"등록여부"		, regYN);
		ds_input.setColumn(0,"관리자확인"	, mngChk);
		ds_input.setColumn(0,"사원코드"		, noEmp);
		ds_input.setColumn(0,"본부코드"		, sDeptCd[0].code);
		ds_input.setColumn(0,"지사코드"		, sDeptCd[1].code);
		ds_input.setColumn(0,"지점코드"		, sDeptCd[2].code);
	                                      
		fsp_addSearch("pay:PayGradeRichF_list_MEGAF", false);
	}
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_in_close=ds_input ds_input=ds_input"	// inDs
		, "ds_endState=ds_out_close ds_list=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		, false
	);
 }
 
 
 
// 저장
function fn_save(obj:Button,  e:ClickEventInfo) {

	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayGradeRichF_i_MEGAF"		// insert
			, "pay:PayGradeRichF_i_MEGAF"		// update
			, "pay:PayGradeRichF_d_MEGAF"		// delete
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
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, ""							// args
			, "fn_afterSave"
			, false
		);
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
	
	if(ds_endState.getColumn(0,"수수료등급마감") == "T"){
		fv_closeYn = "T";
		div_search.edt_close.value = "마감";
	}else{
		fv_closeYn = "F";
		div_search.edt_close.value = "";
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("저장에 성공했습니다.", "I");
		fn_dataSearch("조회");
	}
}
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, inputDs:Dataset, inputCD, inputNM) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_empNo.value = rtn[0];
			div_search.edt_empNm.value = rtn[1];
			
		}
    } else {
		div_search.edt_empNo.value = "";
		div_search.edt_empNm.value = "";
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 
 
// 엑셀
function div_search_btn_excel_onclick(obj:Button,  e:ClickEventInfo) {
	var sGrid;								// 그리드명
	var sSheetName = "Sheet1";				// 시트명
	var sFileName = "사원지급율(표준)내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);
	}
}


/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_empSearchPop("조회");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}


// 기초설정 - 창 열기 (전월복사)
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {

	var oArgs = ""; 

	var rtn = comSys.openPopup("Pay::PayGradeRichF_p01_FF.xfdl", "PayGradeRichF_p01_FF", oArgs);
}


//신규사원추가
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	if(fv_closeYn == "T"){
		alert("이미 마감된 업적월입니다.");
		return;
	}
	
	if(!comSys.showMsg("신규사원을 추가하시겠습니까?","Q")) return;
	
	ds_input.setColumn(0,"업적년월",div_search.cp_monthCal00.getData());
	
	fsp_clear();
	fsp_addMulti("pay:PayGradeRichF_add_emp_MEGAF", "", 0, "", "N");
	// 서버 호출
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, ""							// outDs
		, ""							// args
		, "fn_afterSave"
		, false
	);

}

// 규정삭제
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {

	if(ds_list.getRowType(ds_list.rowposition) <> Dataset.ROWTYPE_INSERT) return;
	var tooltipText = exGrid00.getCellProperty("body",e.cell,"tooltiptext");
	switch(tooltipText){
		case "사원찾기":
			fn_empSearchPop("등록");
			break;
	}  
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

//행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(fv_closeYn == "T"){
		alert("이미 마감된 업적월입니다.");
		return;
	}
	
	var sDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	// 기본값 설정
	ds_list.setColumn(nRow,"업적년월",sDate);
	ds_list.setColumn(nRow,"마감여부","F");
}

// 행삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
	if(fv_closeYn == "T"){
		alert("이미 마감된 업적월입니다.");
		return;
	}
	
	ds_list.deleteRow(ds_list.rowposition);
}


/**
* 사원 찾기 팝업
**/
function fn_empSearchPop(gbn){
	
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;
	
	if(gbn == "조회"){
		div_search.edt_empNo.value = rtn[0];
		div_search.edt_empNm.value = rtn[1];
	}else{
		ds_list.setColumn(ds_list.rowposition,"사원코드",rtn[0]);
		ds_list.setColumn(ds_list.rowposition,"사원명",rtn[1]);
	
	}
	
}

//관리자확인 일괄처리
function btn_mngChkBat_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0) return;
	
	if(fv_closeYn == "T"){
		alert("이미 마감된 업적월입니다.");
		return;
	}
	
	var mngChk = cbo_mngChkSave.value;
	if(Base.isEmpty(mngChk)){
		alert("관리자 확인 상태를 선택하세요.");
		return;
	}

	var mngChkTxt = cbo_mngChkSave.text;
	if(!comSys.showMsg(mngChkTxt+"로 일괄 변경 하시겠습니까?\n\n※확인 후 [저장] 클릭시 반영됩니다.","Q")) return;

	for(var i=0;i<ds_list.rowcount;i++){
		ds_list.setColumn(i,"관리자확인",mngChk);
	}
}

//마감관리
function btn_closeMng_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = ""; 
	             
	var rtn = comSys.openPopup("Pay::PayGradeRichF_p02_FF.xfdl", "PayGradeRichF_p02_FF", oArgs);
}
