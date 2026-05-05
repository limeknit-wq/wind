/********************************************************************************
 * Name			: PayRuleReg_Busan.xfdl
 * Title		: 수수료규정등록(MCB)
 * Desc			: 수수료규정등록(MCB)
 * 작성자		: 손혜진
 * 작성일		: 2020.03.09
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000001"; // 회사전체..코드
var fv_OrgAuthCode 	= gv_orgAuthCode; //조직권한코드


// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);
	
	Tab00.tpg_reg.div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	Tab00.tpg_reg.div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	Tab00.tpg_search.div_search_t2.exOrg_dept_t2.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	Tab00.tpg_search.div_search_t2.exOrg_dept_t2.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 공통코드 설정
	var param = [
			  {code:"IS01", dsName:"ds_IS01_G"	, targetObj:Tab00.tpg_reg.exGrid00, bindcolumn:"보험사코드"}
			  ,{code:"IS10", dsName:"ds_IS10"	, selecttype:"S", targetObj:Tab00.tpg_search.div_search_t2.cbo_rank}
			
		];

	//공통코드 가져오기
	gfn_comCode(param);

	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전
	
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	var nRow = ds_IS01_G.insertRow(0);
	ds_IS01_G.setColumn(nRow,"CD_CODE","20000");
	ds_IS01_G.setColumn(nRow,"NM_CODE","손보전체");
	
	nRow = ds_IS01_G.insertRow(0);
	ds_IS01_G.setColumn(nRow,"CD_CODE","10000");
	ds_IS01_G.setColumn(nRow,"NM_CODE","생보전체");
	
	nRow = ds_IS01_G.insertRow(0);
	ds_IS01_G.setColumn(nRow,"CD_CODE","00000");
	ds_IS01_G.setColumn(nRow,"NM_CODE","전체");
	
	ds_IS10.filter("CD_CODE == '' || STR_RELATION4 > '00'");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
function fn_excel(){

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	var tpgId = Tab00.components[Tab00.tabindex];
	comSys.exportExcel2(tpgId.exGrid00, "","Sheet1",false);   

}

function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "시작일자"	, (today.substring(0, 6))+"01");
	ds_list.setColumn(nRow, "종료일자"	, "99991231");
	
	
}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	var tpgId = Tab00.components[Tab00.tabindex];
	var dsObj;
	switch(tpgId.name){
		case "tpg_reg":
			dsObj = ds_reg;
			break;
		case "tpg_search":
			dsObj = ds_search;
			break;
	}
	tpgId.sta_gridListCnt.text = comSys.getGridRowCntText(dsObj);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		fn_regSearch();
	}
}

/**
 * 규정삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsgm, TrId) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정삭제를 실패했습니다.", "W", ["삭제"]);
	} else {

		if(TrId <> ds_reg.rowcount-1) return;
		comSys.showMsg("규정삭제를 성공했습니다.", "I");
		fn_regSearch();
	}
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
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 
 function fn_search()
 {
	var tpgId = Tab00.components[Tab00.tabindex];

	switch(tpgId.name){
		case "tpg_reg":
			fn_regSearch();
			break;
		case "tpg_search":
			fn_insSearch();
			break;
	}
	
 } 
 
 //지급규정등록 조회
 function fn_regSearch()
 {
	
	var sDeptCd	= Tab00.tpg_reg.div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var schGbn = comSys.transNullToEmpty(Tab00.tpg_reg.div_search.rdo_schGbn.value); 	//조회구분
	var noEmp = comSys.transNullToEmpty(Tab00.tpg_reg.div_search.edt_empNo.value);	//사원코드
	var insGbn = comSys.transNullToEmpty(Tab00.tpg_reg.div_search.rdo_insGbn.value); 	//보험사구분
	var bjCd = comSys.transNullToEmpty(Tab00.tpg_reg.div_search.cbo_bojong.value); 	//보종코드
		
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"구분", schGbn);
	ds_input.setColumn(0,"사업단코드", sDeptCd[0].code);
	ds_input.setColumn(0,"본부코드"	, sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
	ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code);
	ds_input.setColumn(0,"사원코드"	, noEmp);
	ds_input.setColumn(0,"보험사구분"	, insGbn);
	ds_input.setColumn(0,"보종"			, bjCd);

	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_Busan_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_reg=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		, true
	);
 }
 
 //지급규정등록 보험사 조회
 function fn_insSearch()
 {
	var sDeptCd	= Tab00.tpg_search.div_search_t2.exOrg_dept_t2.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("사업단을 선택하세요.");
		return;
	}
	
	
	var rnkCd 	= comSys.transNullToEmpty(Tab00.tpg_search.div_search_t2.cbo_rank.value); 	//직책
	
	if(Base.isEmpty(rnkCd)){
		alert("직책을 선택하세요.");
		return;
	}	
	
	var insGbn 	= comSys.transNullToEmpty(Tab00.tpg_search.div_search_t2.rdo_insGbn.value); //보험사구분
		
	ds_input.clearData(); 
	var nRow = ds_input.addRow();

	ds_input.setColumn(0,"본부코드"		, sDeptCd[0].code);
	ds_input.setColumn(0,"보험사구분"	, insGbn);
	ds_input.setColumn(0,"직책코드"		, rnkCd);

	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_Busan_Ins", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_search=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		, true
	);
 } 
// 저장
function fn_save(obj:Button,  e:ClickEventInfo) {

	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_reg)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
	// 밸리데이션 체크
    //if(!comValid.isValid(texGrid00)) return;
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayRuleReg_Busan_i"			// insert
			, "pay:PayRuleReg_Busan_i"		// update
			, ""							// delete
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
			, "ds_input=ds_reg:U"			// inDs
			, ""							// outDs
			, "작업구분=I"							// args
			, "fn_afterSave"
			, false
		);
	}
}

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
* 사원 찾기 팝업
**/
function fn_empSearchPop(noCol,nmCol){
	
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;
	
	if(noCol == "조회"){
		Tab00.tpg_reg.div_search.edt_empNo.value = rtn[0];
		Tab00.tpg_reg.div_search.edt_empNm.value = rtn[1];
	}else{
		ds_list.setColumn(ds_list.rowposition,noCol,rtn[0]);
		ds_list.setColumn(ds_list.rowposition,nmCol,rtn[1]);
		
		if(noCol == "사원코드"){
			ds_list.setColumn(ds_list.rowposition,"본부코드",rtn[45]); 	//사업단
			ds_list.setColumn(ds_list.rowposition,"본부명",rtn[46]);	//사업단명
			ds_list.setColumn(ds_list.rowposition,"지사코드",rtn[5]);	//본부
			ds_list.setColumn(ds_list.rowposition,"지사명",rtn[6]);		//본부명
			ds_list.setColumn(ds_list.rowposition,"지점코드",rtn[9]);	
			ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);	
			ds_list.setColumn(ds_list.rowposition,"팀코드",rtn[11]);
			ds_list.setColumn(ds_list.rowposition,"팀명",rtn[12]);
		}
	}
	
}


/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_empSearchPop("조회","");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	Tab00.tpg_reg.div_search.edt_empNo.value = "";
	Tab00.tpg_reg.div_search.edt_empNm.value = "";
}


// 기초설정 - 창 열기
function btn_baseRuleSet_onclick(obj:Button,  e:ClickEventInfo) {

	var oArgs = ""; 
	             
	var rtn = comSys.openPopup("Pay::PayRuleReg_Busan_p01.xfdl", "PayRuleReg_Busan_p01", oArgs);
}


// 사원규정복사 - 창 열기
function btn_empRuleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = "";
	var rtn = comSys.openPopup("Pay::PayRuleReg_Busan_p02.xfdl", "PayRuleReg_Busan_p02", oArgs);
}

// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	
	if(ds_reg.rowcount == 0) {
		comSys.showMsg("삭제할 데이터가 존재하지 않습니다.", "W");
        return;
    }

	if(!comSys.showMsg("현재 조회된 규정을 삭제하시겠습니까?", "Q")) return;
		
	for(var i=0;i<ds_reg.rowcount;i++){
	
		fsp_clear();
		fsp_addMulti("pay:PayRuleReg_Busan_i", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_reg:A"	// inDs
			, ""			// outDs
			, "작업구분=D"	// args
			, "fn_afterDelete"
			, false
			, false
			, false
			, i
		);
	}
}


// 규정삭제
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {

	if(e.col == 0 && ds_reg.getRowType(e.row) <> Dataset.ROWTYPE_INSERT){
		var nRow			= ds_reg.rowposition;
        var strStartDate	= ds_reg.getColumn(nRow, "시작일자");
        var strEndDate		= ds_reg.getColumn(nRow, "종료일자");
        var strEmpCode		= ds_reg.getColumn(nRow, "사원코드");
        
		strStartDate		= strStartDate.substring(0, 4) + "-" + strStartDate.substring(4, 6);
		strEndDate			= strEndDate.substring(0, 4) + "-" + strEndDate.substring(4, 6);
        
        var strMsg = "선택하신 규정[사원코드 : " + strEmpCode;
        strMsg += ", 적용기간 : " + strStartDate + "~" + strEndDate+"]을 삭제하시겠습니까?";
        
        if(comSys.showMsg(strMsg, "Q")) {
			
			ds_in_del.clearData();
		
			var seq	 = ds_reg.getColumn(nRow, "SEQ");
			var nRow = ds_in_del.addRow();
			ds_in_del.setColumn(nRow,"작업구분","D");
			ds_in_del.setColumn(nRow,"SEQ",seq);
			ds_in_del.setColumn(nRow,"사원코드",strEmpCode);
        
			fsp_clear();
			fsp_addMulti("pay:PayRuleReg_Busan_i", "", 0, "", "N");
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_in_del:U"	// inDs
				, ""			// outDs
				, ""	// args
				, "fn_afterDelete"
				, false
				, false
				, false
				, ds_reg.rowcount-1
			);
        }
	}
    
}



function ds_reg_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo)
{
	Tab00.tpg_reg.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

function btn_setTime_onclick(obj:Button,  e:ClickEventInfo)
{
	var vStd = Tab00.tpg_reg.edt_start.value;
	var vEnd = Tab00.tpg_reg.edt_end.value;
	var nRow = ds_reg.rowposition;
	var tStd = '';
	var tEnd = '';
	var tBind = '';
	var vValue = Tab00.tpg_reg.edt_Value.value;
	var vAll = Tab00.tpg_reg.cb_All.isChecked();
	

	// 숫자가 아닌경우 리턴
	if ( isNaN(vValue) ) {
		Tab00.tpg_reg.edt_Value.setFocus();
		return;
	}

	if ( nRow < 0 ) return;
	
	if ( vEnd == '')
	{
		Tab00.tpg_reg.edt_end.setFocus();
		return;
	}
	if ( vStd == '')
	{
		Tab00.tpg_reg.edt_start.setFocus();
		return;
	}
	if ( vValue == '')
	{
		Tab00.tpg_reg.edt_Value.setFocus();
		return;
	}
	
	if ( vAll == true )
	{
		for ( var j = 0; j < ds_reg.rowcount; j++ )
		{
			for ( var i = parseInt(vStd); i <= parseInt(vEnd); i++ )
			{		
				if (i < 10)	{	
					tStd = '0'+i;
				} else {
					tStd = i;
				}
				
				tBind = '지급율'+tStd;
				
				ds_reg.setColumn(j,tBind,vValue);	
				
			}
		}
		
	} else if ( vAll == false )	{
		for ( var i = parseInt(vStd); i <= parseInt(vEnd); i++ )
		{		
			if (i < 10)	{	
				tStd = '0'+i;
			} else {
				tStd = i;
			}
			
			tBind = '지급율'+tStd;
			
			ds_reg.setColumn(nRow,tBind,vValue);	
			
		}
	}
}
