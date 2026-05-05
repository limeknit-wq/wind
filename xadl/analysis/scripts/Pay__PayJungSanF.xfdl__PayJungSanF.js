/********************************************************************************
 * Name			: PayJungSanF.xfdl
 * Title		: 보험사별 명세서
 * Desc			: 보험사별 명세서
 * 작성자		: JM,Oh
 * 작성일		: 2017.07.31
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

// 폼명
var frmName = "PayJungSanF";

var fv_OrgAuthCode = gv_orgAuthCode;
var fv_AuthYN = "F";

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
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

	div_search.cp_monthCal00.setData(today);
	
	if(fv_OrgAuthCode == "00") { // 마켓팅 사원여부
		fv_AuthYN = "T";
	} else {
		fv_AuthYN = "F";
	}
	
	//항목별상세 position2 셋팅
	Div01.position2 = "absolute r:1 w:63.96% t:79 h:502";
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    ////////////////////////////////////////////////
	
	fn_searchBasicCode();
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

	ds_list.clearData();			//수수료정산금액계산
	ds_income.clearData();			//수수료명세표
	ds_incomeDetail.clearData(); 	//보험사급여 상세
	ds_incomeDetail2.clearData(); 	//수수료명세 상세
	ds_detail.clearData();			//항목별상세
	
	exGrid00.clear(); //수수료정산금액계산
                    
	var sDate	= div_search.cp_monthCal00.getData();
	var sDeptCd	= div_search.exOrg_dept.getData();
	var chkExcept = div_search.chk_except.value;
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"업적년월",sDate);
	ds_input.setColumn(0,"본부코드",sDeptCd[0].code);
	ds_input.setColumn(0,"지사코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"예외처리구분",chkExcept);
		
	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_s", false);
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
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fn_initIncomeDetail2();
}

/**
 * 수수료 명세표 조회 콜백
 */
function fn_afterSearchIncome(ErrorCode, ErrorMsg) {
	Div00.Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_income);
}

/**
 * 보험사 급여상세/수수료 명세서 상세내역 조회 콜백
 */
function fn_afterSearchIncomeDetail(ErrorCode, ErrorMsg) {
	
	//보험사 급여상세
	Div00.Div01.sta_gridListCnt.text = comSys.getGridRowCntText(ds_incomeDetail);
	
	//수수료 명세서 상세내역
	Div02.exGrid01.createFormat();
	Div02.exGrid01.appendContentsRow("summ");
	
	Div02.sta_gridListCnt.text = comSys.getGridRowCntText(ds_incomeDetail2);
	
	var nColCount = Div02.exGrid01.getCellCount("head");
	
	for(var i = 0; i < nColCount; i++) {
		getText = Div02.exGrid01.getCellProperty("head", i, "text");
	
		if(getText == "업적년월" || getText == "회차"  || getText == "점포코드") {
			Div02.exGrid01.setCellProperty("body", i, "align", "center");
		}
		
		if(getText == "증권번호" || getText == "계약관리자" || getText == "점포코드" || getText == "일련번호") {
			Div02.exGrid01.setCellProperty("body", i, "displaytype", "text");
		}
		
		// 값이 숫자 Type 이면 속성 변경
		if(
			(getText != "업적년월" && getText != "일련번호" && getText != "모집사원" && getText != "수금사원"
			&& getText != "점포코드" && getText != "점포명" && getText != "본부명" && getText != "지사명" && getText != "지점명" && getText != "팀명"
			&& getText != "증권번호" && getText != "회차" && getText != "계약관리자" && getText != "사원코드" && getText != "계약일자")
			&& Base.isNumber(parseInt(ds_incomeDetail2.getColumn(i, getText)))
		) {
			Div02.exGrid01.setCellProperty("body", i, "align", "right");
			Div02.exGrid01.setCellProperty("body", i, "displaytype", "number");
			Div02.exGrid01.setCellProperty("body", i, "padding", "0 5 0 0");
			
			Div02.exGrid01.setCellProperty("summ", i, "expr", "getSum(\"" + getText + "\")");
			Div02.exGrid01.setCellProperty("summ", i, "align", "right");
			Div02.exGrid01.setCellProperty("summ", i, "displaytype", "number");
			Div02.exGrid01.setCellProperty("summ", i, "padding", "0 5 0 0");
		} else {
			if(getText == "합계") {
				Div02.exGrid01.setCellProperty("body", i, "align", "right");
				Div02.exGrid01.setCellProperty("body", i, "displaytype", "number");
				Div02.exGrid01.setCellProperty("body", i, "padding", "0 5 0 0");
				
				Div02.exGrid01.setCellProperty("summ", i, "expr", "getSum(\"" + getText + "\")");
				Div02.exGrid01.setCellProperty("summ", i, "align", "right");
				Div02.exGrid01.setCellProperty("summ", i, "displaytype", "number");
				Div02.exGrid01.setCellProperty("summ", i, "padding", "0 5 0 0");
			}
		}
	}
}

/**
 * 항목별 상세내역 조회 콜백
 */
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {

	Div01.sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);
}


/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData	= div_search.exOrg_dept.getData();
	var sDeptCd	= "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 수수료 기초 테이블 스키마 정보 조회
 */
function fn_searchBasicCode() {
	fsp_clear();
	fsp_addSearch("pay:PayBasicCode_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_basicCode=ds_output"	// outDs
		, ""						// args
		, ""
		, true
	);
}


/**
 * 수수료 명세표 조회
 */
function fn_searchIncome(sDate, sDeptCd) {

	Div00.Div00.exGrid01.clear(); //수수료명세표
	Div00.Div01.exGrid02.clear(); //보험사급여 상세
	Div02.exGrid01.clear(); //수수료명세 상세
	
	ds_incomeDetail.clearData();
	ds_income.clearData();
	
	Div00.visible = true; 	//수수료명세표
	Div02.visible = true; 	//수수료명세상세
	Div01.visible = false; //항목별상세
	
	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_income_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_income=ds_output"		// outDs
		, ""						// args
		, "fn_afterSearchIncome"
		, true
	);
}


/**
 * 항목별 상세내역 조회
 */
function fn_searchDetail(sDate, sDeptCd, sGbn, jposchk) {

	Div00.visible = false; 	//수수료명세표
	Div02.visible = false; 	//수수료명세상세
	Div01.visible = true; //항목별상세
	
	Div01.exGrid01.clear(); //항목별상세
	ds_detail.clearData();
	
	var setTitle1, setTitle2 = "";
	
	ds_input.setColumn(0,"항목명",sGbn);
	ds_input.setColumn(0,"분담금조회구분",jposchk);
	ds_input.setColumn(0,"보험사","");
	
	
	switch(sGbn) {
		case "기공제_소득세_주민세" :
			setTitle1 = "지급액(과표)";
			setTitle2 = "세액 공제액";
			break;
			
		case "세후공제액" :
			setTitle1 = "";
			setTitle2 = "세후공제액";
			break;
			
		default :
			setTitle1 = "지급액";
			setTitle2 = "공제액";
			break;
	}
	
	Div01.exGrid01.setCellProperty("head", 2, "text", setTitle1);
	Div01.exGrid01.setCellProperty("head", 3, "text", setTitle2);
	
	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_detail_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_detail=ds_output"		// outDs
		, ""						// args
		, "fn_afterSearchDetail"
		, true
	);
}

/**
 * 보험사 급여상세/수수료 명세서 상세내역 조회
 */
function fn_searchIncomeDetail() {
	
	ds_incomeDetail.clearData();
	ds_incomeDetail2.clearData();
	
	var sName	= ds_income.getColumn(ds_income.rowposition, "보험사명");
	var sGbn	= ds_income.getColumn(ds_income.rowposition, "구분");
	ds_input.setColumn(0,"보험사",sName);
	ds_input.setColumn(0,"초회유지구분",sGbn);
	
	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_incomeDetail_s", false); //보험사 급여상세 조회
	fsp_addSearch("pay:" + frmName + "_incomeDetail2_s", false); //수수료 명세 상세
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input ds_input_d2=ds_input"			// inDs
		, "ds_incomeDetail=ds_output ds_incomeDetail2=ds_output_d2"	// outDs
		, "" // args
		, "fn_afterSearchIncomeDetail"
		, true
	);
}


/**
 * 수수료 명세 상세내역 Data 및 Grid 초기화
 */
function fn_initIncomeDetail2() {
	Div02.exGrid01.redraw(false);
	ds_incomeDetail2.enableevent = false;

	ds_incomeDetail2.clearData();
	
	var nColCount = Div02.exGrid01.getCellCount("head");
	
	for(var i = 0; i < nColCount; i++) {
		Div02.exGrid01.deleteContentsRow("head", i, false);
		Div02.exGrid01.deleteContentsRow("body", i, false);
		Div02.exGrid01.deleteContentsRow("summ", i, false);
	}
	
	Div02.exGrid01.redraw(true);
	ds_incomeDetail2.enableevent = true;
}


/**
 * 엑셀 다운
 */
function fn_convertExcel(sGrid, sFileName) {
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(sGrid, sFileName, "Sheet1");
	}
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 수수료 정산 금액 - 엑셀 다운
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	fn_convertExcel(exGrid00, "수수료 정산 금액");
}
 
// 수수료 정산 금액 - 셀 클릭
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var sDate	= div_search.cp_monthCal00.getData();
	var sDeptCd	= fn_ogranLastVal(); // 선택한 최종조직코드
	
	var nRow	= ds_list.rowposition;
	var sGbn	= ds_list.getColumn(nRow, "항목명");
	
	fn_initIncomeDetail2();
	
	if(sGbn == "수입수수료") {
		fn_searchIncome(sDate, sDeptCd);
	} else {
		// 항목별 상세내역 호출
		fn_searchDetail(sDate, sDeptCd, sGbn, "전체");
	}
}


// 수수료 명세표 내역 Dataset 변화 시
function ds_income_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.Div00.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 개별 명세서
function Div00_Div00_btn_printStatement_onclick(obj:Button,  e:ClickEventInfo) {
	//리포트 출력 수정예정.
	/*
	var sDate	= div_search.cp_monthCal00.getData();
	var sInsure	= ds_income.getColumn(ds_income.rowposition, "보험사코드");
	var sDeptCd	= fn_ogranLastVal(); // 선택한 최종조직코드
	var sFSP	= "";

	if(sDeptCd == "0000000001" || sDeptCd == "JISA") {
		sFSP = "IncomePgm_S_TEAM_report_kga";
	} else {
		sFSP = "IncomePgm_S_TEAM_report_row";
	}
	
	var oArgs = {  
		pv_Arg1		: sDate
		, pv_Arg2	: sInsure
		, pv_Arg3	: sDeptCd
		, pv_Arg4	: fv_AuthYN
		, pv_Arg5	: sFSP
	};  
			 
	var rtn = comSys.openPopup("Report::Report_PayStatementPrint_p01.xfdl", "Report_PayStatementPrint_p01", oArgs, "resizable=true, modeless=true");
	*/
}

// 수수료 명세표 - 엑셀 다운
function Div00_Div00_btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	fn_convertExcel(Div00.Div00.exGrid01, "수수료 명세표");
}

// 수수료 명세표 - 셀 클릭 -> 보험사 급여상세/수수료명세 상세 조회
function Div00_Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_initIncomeDetail2();
	fn_searchIncomeDetail();
	
}


// 보험사 급여 상세 내역 Dataset 변화 시
function ds_incomeDetail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.Div01.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 보험사 급여상세 - 엑셀 다운
function Div00_Div01_btn_downExcel2_onclick(obj:Button,  e:ClickEventInfo) {
	fn_convertExcel(Div00.Div01.exGrid02, "보험사 급여상세");
}


// 수수료 명세 상세 내역 Dataset 변화 시
function ds_incomeDetail2_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div02.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 수수료 명세 상세내역 - 엑셀 다운
function Div02_btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	fn_convertExcel(Div02.exGrid01, "수수료 명세 상세내역");
}


// 항목별 상세 내역 Dataset 변화 시
function ds_detail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div01.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 항목별 상세내역 - 엑셀 다운
function Div01_btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	fn_convertExcel(Div01.exGrid01, "항목별 상세내역");
}

// //데이터클리어
// function fn_datasetClear() 
// {	
// 	ds_list.clearData();
// 	ds_income.clearData();
// 	ds_incomeDetail.clearData();
// 	ds_incomeDetail2.clearData();
// }
