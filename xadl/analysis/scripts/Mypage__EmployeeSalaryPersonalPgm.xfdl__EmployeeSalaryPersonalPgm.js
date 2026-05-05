/********************************************************************************
 * Name			: EmployeeSalaryPgm.xfdl
 * Title		: 내근직급여
 * Desc			: 내근직급여
 * 작성자		: 김정기
 * 작성일		: 2019.06.20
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
	
	// 날짜 변수 셋팅
	today			= Base.date.getDate();											// 오늘날짜
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate		= bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today			= Base.date.addMonth(today, -2);								// 2개월 전
    
	div_search.cp_periodMonthCal.setData([bToday, bToday]);							// 업적년월 값 초기 설정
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
	ds_input.clearData();
	
	var nRow 	= ds_input.addRow();
	var sDate	= div_search.cp_periodMonthCal.getData()[0];
	var eDate	= div_search.cp_periodMonthCal.getData()[1];
	
	ds_input.setColumn(nRow, "지급시작년월" , sDate);
	ds_input.setColumn(nRow, "지급종료년월" , eDate);
	ds_input.setColumn(nRow, "사원코드" 	, gv_userId);
	
	fsp_clear();
	fsp_addSearch("mypage:EmployeeSalaryPersonalPgm_s", false);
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
	var sGrid;							// 그리드명
	var sSheetName = "Sheet1";			// 시트명
	var sFileName = "내근 급여(본인) 내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
	}   
}


function fn_popPwd() {
	var oArgs ="";// "title,modeless";
	var sOption = "title"; // 타이틀바 안보이게...
	var rtn = comSys.openPopup("Account::EmployeeSalary_p01.xfdl", "EmpPwd", oArgs, sOption);
    
    if (rtn == 'close'){     
       parent.close(); 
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

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 인쇄
 */
function fn_ReportOutput()
{
	var cRow  = ds_list.rowposition;
	var SDate = ds_list.getColumn(cRow, "지급년월");
	
	var args = { popJrfName:"인사_급여명세서"
				 ,popArgs:"SDate#"+SDate+"#sawonCd#"+gv_userId
				 ,popTitle:"급여명세서 출력"
				 ,popDataList:null
				 ,popCnt:0//다중출력아니면 0
			   };  

	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 그리드 클릭
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var ds		= this[obj.binddataset];
	var nRow	= ds.rowposition;
	
	// 상세보기
	if(e.col == 4) {
		
		fn_ReportOutput(); //리포트출력	
	}
}
// 당월
function div_search_btn_thisM_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(0);
}

// 전월
function div_search_btn_prevM_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-1);
}

// 전전월
function div_search_btn_prev2M_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-2);
}

/**
 * 검색 월 설정
 */
function fn_setMonth(nMonth) {
	var setMonth = Base.date.addMonth(today, nMonth);
	
	div_search.cp_periodMonthCal.setData([setMonth, setMonth]);
}