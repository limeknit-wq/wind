/********************************************************************************
 * Name			: PayRuleReg_SS.xfdl
 * Title		: 생보성과 수수료 
 * Desc			: 생보성과 수수료
 * 작성자		: 이소연
 * 작성일		: 2023.08.28
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
var tpgId; // 탭페이지
var workGbn; // 업무구분
var objDs; // 데이터셋
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {

	gfn_loadForm(obj);
	
	div_search.cp_monthCal_btn00.setData(gv_LastMonth); // 날짜설정 
	
	
	//공통코드 설정
	var param = [ 
			 {code:"IS01", dsName:"ds_IS01", selecttype:"S",targetObj:div_search.cbo_WSS}
			 ,{code:"IS01", dsName:"ds_codelist2",selecttype:"S",targetObj:Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate,bindcolumn:"보험사코드"}
	];
	gfn_comCode(param); // 공통코드 가져오기 
	 
	 
	 // 밸리데이션 설정

	Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate.valid = "required^업적년월|required^사업단코드|required^보험사코드|required|required|required|required|비고";
	
	// 초기 탭페이지
	tpgId = Tab00.components[Tab00.tabindex];
	workGbn = "보험사별지급율";
	objDs = ds_insurerPayoutRate;
	
	// 특정 컬럼 안보이게
	Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate.setRealColSize(3,0);
 	Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate.setRealColSize(4,0);
	
	
	
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	ds_IS01.filter("STR_RELATION2 == '"+"L"+"'"+" || CD_CODE == '"+"'"); // 생보만
	ds_codelist2.filter("STR_RELATION2 == '"+"L"+"'"+" || CD_CODE == '"+"'"); // 생보만
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */ 
function fn_search() {


	
	ds_input.clearData();
	if(tpgId.name == "tpg_insurerPayoutRate"){ // 보험사별 지급율
		workGbn = "보험사별지급율";
		objDs = ds_insurerPayoutRate;
	}else if(tpgId.name == "tpg_payee"){ // 지급대상자
		workGbn = "지급대상자";
		objDs = ds_payee;
	}
	
	// 사원코드
	var noEmpPayee = comSys.transNullToEmpty(div_search.edit_empNoPayee.value);		
	var noEmpCm = comSys.transNullToEmpty(div_search.edit_empNoCm.value);

	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"업무구분",workGbn);
	ds_input.setColumn(0,"업적년월",div_search.cp_monthCal_btn00.getData());
	ds_input.setColumn(0,"보험사코드",div_search.cbo_WSS.value);
	ds_input.setColumn(0,"지급대상사원코드",noEmpPayee);
	ds_input.setColumn(0,"계약대상사원코드",noEmpCm);
	
		



	
	//!Base.isUndefined(xArrTxt2)
	
	//trace("ds_input->"+ds_input.saveXML());

	fsp_clear();
	fsp_addSearch("pay:PayJisaDetail_fee_Regulations", false);
	// connect the server 
	fsp_callService(
		  ""
		, ""
		, "ds_input=ds_input"	// inDs
		, objDs.name+"=ds_output"	// outDs
		, ""  		            // args
		, "fn_afterSearch"      // 데이터셋 후처리..
		, true
	);
	
	
}

/**
 * 저장 호출
 */
function fn_save() {
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(objDs))
    {
        comSys.showMsg("I0010","I");
 
        return;
    }
    
    /*
    중복검사
    */
// 	var duplicateArray = [];  // 중복된 값을 담는 배열
// 	for(var i = 0; i < objDs.rowcount; i++) {
// 		// 추가 된 행 검사 2
// 		curRowType = objDs.getRowType(i);
// 		trace(i+":curRowType->"+curRowType);
// 		if(curRowType=="2"){ // 추가된 행의 경우
// 			var achievementMonth   = objDs.getColumn(i,"업적년월");
// 			var divisionCode = objDs.getColumn(i,"사업단코드");
// 			var insuranceCompanyCode = objDs.getColumn(i,"보험사코드");
// 			var insuranceCompanyName = ds_codelist2.lookup("CD_CODE",insuranceCompanyCode,"NM_CODE");
// 			var productType = objDs.getColumn(i,"상품구분");
// 			var employeeCode = objDs.getColumn(i,"사원코드");
// 			trace("!=======================================================!");
// 			trace("achievementMonth->"+achievementMonth);
// 			trace("divisionCode->"+divisionCode);
// 			trace("insuranceCompanyCode->"+insuranceCompanyCode);
// 			trace("productType->"+productType);
// 			trace("employeeCode->"+employeeCode);
// 			trace("!=======================================================!");
// 			var nRowCnt = objDs.getCaseCount(
// 				"업적년월 == '"+achievementMonth
// 				+"' && 사업단코드=='"+divisionCode
// 				+"' && 보험사코드=='"+insuranceCompanyCode
// 				+"' && 상품구분=='"+productType
// 				+"' && 사원코드=='"+employeeCode
// 			);	
// 			
// 			if(nRowCnt!=0){
// 				duplicateArray.push("["+achievementMonth+" | "+divisionCode+" | "+insuranceCompanyName+"]");
// 			}
// 			
// 			
// 		}
// 	}
// 	// 중복된 값 출력
// 	if(duplicateArray.length>0){
// 		// 중복 된 값 문자열로 출력
// 		var combinedString = duplicateArray.join('\n'); 
// 		comSys.showMsg('중복된 값은 추가 할 수 없습니다.\n\n'+combinedString,"E","");
// 		return false;
// 	}


    // div_search에 있는 업적년월과 그리드에 있는 업적년월이 일치하지 않으면 저장되지 않도록 해야 함
    var yearMonthInSearch  = div_search.cp_monthCal_btn00.getData();
	var yearMonthInGrid = objDs.getColumn(0,"업적년월");
    if(yearMonthInSearch != yearMonthInGrid) {
		comSys.showMsg("E0002","I",["업적년월을 확인해주세요"]);
		return;
    }
    

	// 밸리데이션 체크
    var testGrid; // 밸리데이션을 체크할 그리드
    if(objDs.name=="ds_insurerPayoutRate"){
		//if(!comValid.isValid(Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate)) return;
		if(!comValid.isValid(Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate)) return;
    }else if(objDs.name=="ds_payee"){
		//if(!comValid.isValid(Tab00.tpg_payee.exGrid_payee)) return;
		if(!comValid.isValid(Tab00.tpg_payee.exGrid_payee)) return;
    }

       
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"pay:PayRuleReg_SS_i"	// insert
			, "pay:PayRuleReg_SS_u"	// update
			, "pay:PayRuleReg_SS_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0		// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input="+objDs.name+":U"	// inDs
			,""	// outDs
			,"업무구분="+workGbn// args 
			,"fn_afterSave"
			,true
		);
	}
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

	var flieNM;
	var forExcelGrid;
	if(objDs.name=="ds_insurerPayoutRate"){
		flieNM = "보험사별규정관리";
		forExcelGrid = Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate;
	}else if(objDs.name=="ds_payee"){
		flieNM = "대상사원관리";
		forExcelGrid = Tab00.tpg_payee.exGrid_payee;
	}	
	comSys.exportExcel2(forExcelGrid, flieNM, flieNM, false); 
}


/**
 * 행추가
 */
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	// 업적년월
	var sYearMonth	= div_search.cp_monthCal_btn00.getData();
	if(Base.isEmpty(sYearMonth)){
		alert("업적년월을 선택하세요.");
		return;
	}
	
	
	var insCd = comSys.transNullToEmpty(div_search.cbo_WSS.value); //보험사코드
	var noEmpPayee = comSys.transNullToEmpty(div_search.edit_empNoPayee.value); // 지급대상사원
	var noEmpCm = comSys.transNullToEmpty(div_search.edit_empNoCm.value); // 계약대상사원

		
	
	/*
	데이터 추가
	*/
	//기본값 셋팅
	var nRow = objDs.addRow();	
	objDs.setColumn(nRow,"업적년월",sYearMonth);
	objDs.setColumn(nRow,"사업단코드","0000000003");
	objDs.setColumn(nRow,"비고","");
	if(tpgId.name == "tpg_insurerPayoutRate"){ 
		objDs.setColumn(nRow,"보험사코드",insCd);
		objDs.setColumn(nRow,"지급율01",0);
		objDs.setColumn(nRow,"지급율15",0);
		objDs.setColumn(nRow,"지급율16",0);
		objDs.setColumn(nRow,"지급율17",0);
	}else if(tpgId.name == "tpg_payee"){
		var okno1 = objDs.setColumn(nRow,"지급대상사원코드",noEmpPayee);
		var okno2 = objDs.setColumn(nRow,"계약대상사원코드",noEmpCm);
	}



	
	
	

}

/**
 * 행삭제
 */
function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
	objDs.enableevent = false;
	objDs.deleteRow(objDs.rowposition);
	objDs.enableevent = true;
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	
	if(tpgId.name == "tpg_insurerPayoutRate"){ 
		// 보험사 코드 수정되지 않도록 해야함(추가인 경우에만 수정 가능)
		Tab00.tpg_insurerPayoutRate.exGrid_insurerPayoutRate.setCellProperty("Body",2,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
		Tab00.tpg_insurerPayoutRate.sta_gridListCntL.text = comSys.getGridRowCntText(objDs);
	}else if(tpgId.name == "tpg_payee"){
		// 지급대상사원코드, 계약대상사원코드 추가인 경우에만 수정 가능
		Tab00.tpg_payee.exGrid_payee.setCellProperty("Body",2,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'text' : 'readonly'");
		Tab00.tpg_payee.exGrid_payee.setCellProperty("Body",3,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'text' : 'readonly'");
		Tab00.tpg_payee.sta_gridListCntR.text = comSys.getGridRowCntText(objDs);
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

//구분값 변경이 그리드 포맷 변경
function div_search_rdo_Gbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	Tab00.tpg_pymntCmsnRow.exGrid00.formatid = e.postvalue;
}


//탭 변경시 구분 visible 처리
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	tpgId = obj.components[e.postindex];


	// 아래는 탭에 따라 div_search 부분 보이는 것 제어(지금은 일단 필요x)
// 	if(tpgId.name == "tpg_incmCmsnCN"){ //보험사별지급율
// 		div_search.rdo_Gbn.visible = false;
// 		div_search.sta_cdAuthority00.visible = false;
// 	}else{ // 지급대상자
// 		div_search.rdo_Gbn.visible = true;
// 		div_search.sta_cdAuthority00.visible = true;
// 	}


	switch(tpgId.name){
		case "tpg_insurerPayoutRate":
			workGbn = "보험사별지급율"; 
			objDs = ds_insurerPayoutRate;
		break;
		case "tpg_payee":
			workGbn = "지급대상자"; 
			objDs 	= ds_payee;
		break;
	}
}



/**
 * 엑셀 업로드
 */
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(objDs);
}



/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{	
	ds_payeeEx.clearData();
	comSys.exportExcel2(Tab00.tpg_payee.exGrid_payee_ex, "대상사원관리업로드_양식", "Sheet1", false);
	

}

 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    Tab00.tpg_payee.sta_gridListCntR.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_MatchSearch(upObj);
  	}
    
    this.setWaitCursor(false, true);
    
 

}


function fn_MatchSearch(upObj:Dataset){




	this.ds_payee.updatecontrol = false;
	for (var i=0; i<objDs.rowcount; i++) {
		var oksetRowType = objDs.setRowType(i,"I"); 
		objDs.setColumn(i,"업적년월",div_search.cp_monthCal_btn00.getData());
		objDs.setColumn(i,"사업단코드","0000000003");		
	}
	this.ds_payee.updatecontrol = true;
}



/**
* 사원찾기(계약관리사원)
**/
function div_search_btn_schCollectSwCm_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		div_search.edit_empNoCm.value = rtn[0];
		div_search.edit_empNmCm.value = rtn[1];
	}
}

/**
* 사원찾기-초기화(계약관리사원)
**/
function div_search_btn_initCollectSwCm_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edit_empNoCm.value = "";
	div_search.edit_empNmCm.value = "";
}

/**
* 사원찾기(지급대상사원)
**/
function div_search_btn_schCollectSwPayee_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		div_search.edit_empNoPayee.value = rtn[0];
		div_search.edit_empNmPayee.value = rtn[1];
	}
}

/**
* 사원찾기-초기화(지급대상사원)
**/
function div_search_btn_initCollectSwPayee_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edit_empNoPayee.value = "";
	div_search.edit_empNmPayee.value = "";
}

function btn_del_all_monthyear_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg("      업적년월: '" +div_search.cp_monthCal_btn00.getData()+ "' 전체삭제 하시겠습니까(바로 적용됩니다)?", "Q")) return;
	fn_allDelete(div_search.cp_monthCal_btn00.getData());
}

/**
* 전체삭제
**/
function fn_allDelete(yearMonth)
{ 
	
	ds_input_del.clearData();
	var nRow = ds_input_del.addRow();
	ds_input_del.setColumn(nRow,"업적년월",yearMonth);

	fsp_clear();
	fsp_addSingle("pay:PayRuleReg_SS_d_all", "", 0, "", "B");
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input_del:U"		// inDs
		, ""		// outDs
		, "" // args 
		, "fn_afterSave"
		, false
	);
}




