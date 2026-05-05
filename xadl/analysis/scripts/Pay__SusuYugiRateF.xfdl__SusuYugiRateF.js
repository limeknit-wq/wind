/********************************************************************************
 * Name			: SusuYugiRateF.xfdl
 * Title		: 수수료유지율현황
 * Desc			: 수수료유지율현황
 * 작성자		: 손혜진
 * 작성일		: 2020.03.31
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
	
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	//공통코드 설정
	var param = [
	           {code:"IS01", dsName:"ds_IS01",  selecttype:"S",targetObj:div_search.cbo_insCd} // 보험사...
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
		
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);	
	
	div_search.cp_monthCal_btn00.setData(bToday);
	
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	ds_IS01.filter("STR_RELATION2 == 'L' || comSys.transNullToEmpty(CL_CODE) == '' ");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */ 
function fn_search() {
	
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value);
	
	if(Base.isEmpty(insCd)){
		alert("보험사를 선택하세요.");
		return;
	}
	
	var sDeptCd	= div_search.exOrg_dept.getData();
	var yymm = div_search.cp_monthCal_btn00.getData();
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value);
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"업적년월",yymm);
 	ds_input.setColumn(0,"사업단코드",sDeptCd[0].code);
 	ds_input.setColumn(0,"본부코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"센터코드",sDeptCd[3].code);
 	ds_input.setColumn(0,"사원코드",sawonCD);
 	ds_input.setColumn(0,"보험사코드",insCd);
 		
	fsp_clear();
	fsp_addSearch("pay:SusuYugiRateF_s", false);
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

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		} 
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

function Radio00_canitemchange(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='0'){
	   exGrid00.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   exGrid00.treeinitstatus= "collapse,all";
	  // exGrid00.setTreeStatus(0,true);
	}
}