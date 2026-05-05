/********************************************************************************
 * Name			: PayEtcDeductIncome.xfdl
 * Title		: 예외처리[수입]등록
 * Desc			: 예외처리[수입]등록
 * 작성자		: O.J.M
 * 작성일		: 2017.07.14
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드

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
	
	//공통코드 설정
	var param = [
		{code:"IS01",	dsName:"ds_insure",		selecttype:"A", targetObj:div_search.cbo_insure}			// 보험사(검색영역)
		//,{code:"IS320",	dsName:"ds_deduct",		selecttype:"A", targetObj:div_search.cbo_deduct}			// 공제항목(검색영역)
		,{code:"IS01",	dsName:"ds_insure2",	selecttype:"S", targetObj:exGrid00, bindcolumn:"NM_CODE"}	// 보험사
		//,{code:"IS320",	dsName:"ds_deduct2",	selecttype:"S", targetObj:exGrid00, bindcolumn:"NM_CODE"}	// 공제항목
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; // 콤보갯수변경
	div_search.cp_monthCal00.setData(today);
	
	//div_search.Radio00.index = 0; //예외처리구분
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    ////////////////////////////////////////////////
    
    // 기본적으로 전월 셋팅.//////////////////////
    cp_monthCal00.setData(gv_LastMonth);
    ////////////////////////////////////////////////
    
    // 이교연 계산기 버튼 비활성화
    if ( gv_userId == "41102" )
    {
		div_search.btn_05.enable = false;
		div_search.btn_05.visible = false;
    }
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
	var sDate = div_search.cp_monthCal00.getData();
	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	var radio = div_search.Radio00.value;
	
	ds_input.setColumn(0, "예외처리구분", radio);
	
	fsp_clear();
	fsp_addSearch("pay:PayEtcDeductIncome_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"		// outDs
		, "업적년월="	+ sDate		// args 
		  + " 점포코드="	+ sCd_Dept
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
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
			"pay:PayEtcDeductIncome_i"		// insert
			, "pay:PayEtcDeductIncome_i"	// update
			, "pay:PayEtcDeductIncome_d"	// delete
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
			, "등록사원코드=" + gv_userId	// args
			, "fn_afterSave"
			, false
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
	var sGrid;							// 그리드명
	var sSheetName = "Sheet1";			// 시트명
	var sFileName = "예외처리(수입)내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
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
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {

 // trace("ErrorCode====>"+ErrorCode);
	if(ErrorCode >= 0) {		
		comSys.showMsg("I0004","I");
		return;
	} else {
	    comSys.showMsg("E0002", "W", ["저장"]);
		//comSys.showMsg("I0004", "I");
		return;
		//fn_search();
	}
}

/**
 * 삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
		fn_search();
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

/**
 * 사원 조회 팝업
 */
function fn_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		ds_input.setColumn(0, inputCD, rtn[0]);
		ds_input.setColumn(0, inputNM, rtn[1]);
	}
}

/**
 * 사원 검색 초기화
 */
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(0, inputCD, "");
	ds_input.setColumn(0, inputNM, "");
}


/**
 * 사원 조회 팝업 (그리드에서 호출)
 */
function fn_searchGrdSawon(nType) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		var nRow = ds_list.rowposition;
	
		if(nType == "swLD") {
			ds_list.setColumn(nRow, "지사장사원코드",	rtn[0]);
			ds_list.setColumn(nRow, "지사장사원명",	rtn[1]);
		} else {
			ds_list.setColumn(nRow, "수금사원코드",	rtn[0]);
			ds_list.setColumn(nRow, "수금사원명",	rtn[1]);
			
			ds_list.setColumn(nRow, "본부코드",		rtn[5]);
			ds_list.setColumn(nRow, "본부명",		rtn[6]);
			ds_list.setColumn(nRow, "지사코드",		rtn[7]);
			ds_list.setColumn(nRow, "지사명",		rtn[8]);
			ds_list.setColumn(nRow, "지점코드",		rtn[9]);
			ds_list.setColumn(nRow, "지점명",		rtn[10]);
			ds_list.setColumn(nRow, "팀코드",		rtn[11]);
			ds_list.setColumn(nRow, "팀명",			rtn[12]);
		}
	}
}


/**
 * 엑셀자료 업로드
 */
function fn_uploadExcel() {
	var sPath = comSys.fileDialog("LOAD", "", "");
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
	exGrid00.redraw(false);
	ds_list.enableevent = false;
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, ds_list.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i, "업적년월",		div_search.cp_monthCal00.getData());
		//ds_list.setColumn(i, "예외처리구분",	"수입");
		ds_list.setColumn(i, "일련번호",		0);
		ds_list.setColumn(i, "엑셀등록여부",	"Y");
	}
	
	exGrid00.redraw(true);	 
	ds_list.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 수금사원 찾기
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("수금사원코드", "수금사원명");
}

// 수금사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("수금사원코드", "수금사원명");
}

// 처리사원 찾기
function div_search_btn_schProcSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("처리사원코드", "처리사원명");
}

// 처리사원 초기화
function div_search_btn_initProcSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("처리사원코드", "처리사원명");
}


// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow, "업적년월",		div_search.cp_monthCal00.getData());
	//ds_list.setColumn(nRow, "예외처리구분",	"수입");
	ds_list.setColumn(nRow, "일련번호",		0);
	ds_list.setColumn(nRow, "엑셀등록여부",	"N");
	
	ds_list.setColumn(nRow, "지급액",	0);
	ds_list.setColumn(nRow, "공제액",	0);
	
}

// 행삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	//trace(ds_list.getColumn(ds_list.rowposition, "업적년월") + ", " + b2Today.substring(0, 6));

	// 선택한 데이터의 마감월이 1개월 전까지만 삭제할 수 있게 처리
	if(ds_list.getColumn(ds_list.rowposition, "업적년월") > b2Today.substring(0, 6)) {
		ds_list.deleteRow(ds_list.rowposition);
	} else {
		comSys.showMsg("해당월은 마감되어 삭제가 불가능합니다.", "W");
	}
}

// 일괄삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	var delMonth = cp_monthCal00.getData();
	var delMsg = delMonth.substring(0, 4) + "년 " + delMonth.substring(4, 6);
	delMsg += "월의 예외처리(수입) 데이터를 일괄 삭제하시겠습니까?";
	delMsg += "\n(※ 현재 로그인한 사원이 업로드한 소속본부 데이터만 삭제됩니다.)";

    if(delMonth > b2Today.substring(0, 6)) {
		//ds_list.deleteRow(ds_list.rowposition);
	} else {
		comSys.showMsg("해당월은 마감되어 삭제가 불가능합니다.", "W");
		return;
	}

	if(comSys.showMsg(delMsg, "Q")) { 
		fsp_clear();
		fsp_addSingle("pay:PayEtcDeductIncome_ad", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input="					// inDs
			, ""							// outDs
			, "업적년월=" + delMonth
			  + " 등록사원코드=" + gv_userId	// args
			, "fn_afterAllDelete"
			, false
		);
	}
}


// 사원 찾기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nRow = ds_list.getRowType(ds_list.rowposition);
	
	if(e.col == 3) {
		fn_searchGrdSawon("swLD");
	} else if(e.col == 5) {
		fn_searchGrdSawon("swFP");
	}
}


// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.clearData();
	fn_uploadExcel();
}

// 엑셀양식 다운로드
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.exportExcel2(grd_list00, "예외처리[수입] 양식", "Sheet1", false);
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


function div_search_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	var aData = div_search.exOrg_dept.getData();
	
	if (aData[0].code == '0000000007' && aData[1].code <> '')
	{
		alert("전략파트는 지사를 전체로 해야합니다.");
		return;
	}
	
	var sDate = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y 년 %m 월");
	
	if(!confirm("[ " + sDate + " ] 지급수수료를 집계 하시겠습니까?", "Question", "question") ) {
		return false;
	} else {
		Display_Message("[ 지급수수료 [정산] 작업 중 입니다.", true);
	}
	
	fnc_save02();
}

function fnc_save02() {

	var sDate = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y%m");
	//ds_input00.setColumn(0,"업적년월",sDate);
	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	fsp_clear();
		//fsp_addMulti("pay:FPInComeCalcPgm_batch", "", 0, "", "N");
		fsp_addMulti("pay:FPInComeCalcPgm_iu", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"					// inDs
			,""					// outDs
			,"업적년월="+sDate+" 점포코드="+sCd_Dept+" 등록사원코드="+gv_userId		// args
			,"fn_afterBatch"
			,true
			);
}

function fn_afterBatch(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("오류가 발생했습니다. 오류코드:"+ErrorCode+" 오류메시지:"+ErrorMsg,"E",["지급수수료"]);   
    }
    else
    {
        
        Display_Message("", false);
        
        comSys.showMsg("지급수수료 집계가 완료되었습니다.","I");     
           
    }
}

//작업진행시 진행상태 Display
function Display_Message(MSG, GBN)
{
   Div90000.text = MSG;
   Div90000.visible = GBN;
}

