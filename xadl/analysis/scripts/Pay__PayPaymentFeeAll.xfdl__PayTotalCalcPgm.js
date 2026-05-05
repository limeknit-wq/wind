/********************************************************************************
 * Name			: PayPaymentFeeAll.xfdl
 * Title		: 지급수수료계산(전체)
 * Desc			: 지급수수료계산(전체)
 * 작성자		: 
 * 작성일		: 
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000001"; // 회사전체..코드

// Target Dataset 및 Grid, Callback 함수 설정
var fv_Dataset, fv_DatasetTxt, fv_Grid;
var fv_afterSearch, fv_afterSave;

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

	//기본적으로 현재년월 셋팅
	//div_search.cp_monthCal.setData(gv_LastMonth);	//전월
	
	fn_gridSetCellProperty("F", "Body" , 7, "displaytype",	"",	"button"	,"normal");	//개별집계
	fn_gridSetCellProperty("F", "Body" , 7, "edittype"	 ,	"",	"button"	,"none");	//개별집계
	fn_gridSetCellProperty("T", "Body" , 7, "text"	 	 ,	"",	"개별집계"		,"");	//개별집계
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
	var nSDate	= div_search.cp_monthCal.getData();// 지급년월
	
	ds_input.setColumn(nRow, "지급년월"			, nSDate);
	ds_input.setColumn(nRow, "수수료집계구분"	, "20");
	ds_input.setColumn(nRow, "수수료코드"		, "ALL");
	ds_input.setColumn(nRow, "보험사코드"		, "");
	
	fsp_clear();
	fsp_addSearch("10.metlife/pay:PayPaymentFeeAll_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 * 공통집계
 */ 
function fn_Calc(nSDate, susulyoGbn, susulyoCD, boheomsaCD) {

	ds_input.clearData();
	
	var nRow 	= ds_input.addRow();

 	ds_input.setColumn(nRow, "지급년월"			,nSDate);
 	ds_input.setColumn(nRow, "수수료집계구분"	,susulyoGbn);
 	ds_input.setColumn(nRow, "수수료코드"		,susulyoCD);
 	ds_input.setColumn(nRow, "보험사코드"		,boheomsaCD); 
 		
	fsp_clear();
	fsp_addSingle("10.metlife/pay:PayPaymentFeeAll_I", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, ""	                // outDs
		, ""                    // args
		, "fn_afterCalc"        // 데이터셋 후처리..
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
	var sGrid       = "exGrid00";// 그리드명
	var sSheetName	= "Sheet1";	// 시트명
	var sFileName	= "Sheet1";	// 파일명
	
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName,false);    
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
 * 계산 콜백
 */
function fn_afterCalc(ErrorCode, ErrorMsg) {

 // trace("ErrorCode====>"+ErrorCode);
	if(ErrorCode >= 0) {
		comSys.showMsg("지급수수료 계산 작업이 완료되었습니다.","I");	 
		return;
	} else {
	    comSys.showMsg("E0002", "W", ["수수료계산"]);	    
		return;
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
 * 그리드 setCellProperty 설정
 * @uniqueness	{string} 특이사항
 * @strBand 	{string} 설정하고자 하는 셀의 영역입니다.'Head'/'Body'/'Summ'('Summary')를 지정합니다.
 * @nCellIdx	{number} 설정하고자 하는 셀의 인덱스입니다.
 * @strPropID	{string} 설정하고자 하는 셀의 속성명입니다.
 * @varValue	{string} 설정할 속성값입니다.
 * @type		{string} none OR normal
 * @component	{string} button,combo 등등....
 */
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){

	if (uniqueness == "F") {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(수수료정산) == 'F' && comSys.transNullToEmpty(수수료정산기준) == 'T') ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(수수료정산) == 'F' && comSys.transNullToEmpty(수수료정산기준) == 'T') ? '"+type+"' : ''");
	}
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
/**
 * 계산버튼
 */ 
function div_search_btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
	var nSDate	= div_search.cp_monthCal.getData();// 지급년월
	var	YYYY	= nSDate.substring(0,4);
	var	MM		= nSDate.substring(4,6);
	
	if(comSys.showMsg("["+YYYY+"년 "+MM+"월] 전체집계를 진행하시겠습니까?", "Q")) {
		fn_Calc(nSDate, "20", "ALL", "");
	} else {
		comSys.showMsg("[전체집계 계산] 작업을 취소하셨습니다.","I");        
		return;    
	}	
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow		= ds_list.rowposition;
	var susulyoMST	= comSys.transNullToEmpty(ds_list.getColumn(cRow, "수수료정산"));
	var susulyoDT	= comSys.transNullToEmpty(ds_list.getColumn(cRow, "수수료정산기준"));
	var paymentDate	= comSys.transNullToEmpty(ds_list.getColumn(cRow, "지급년월"));
	var susulyoCD	= comSys.transNullToEmpty(ds_list.getColumn(cRow, "수수료코드"));
	var susulyoNM	= comSys.transNullToEmpty(ds_list.getColumn(cRow, "수수료명"));
	var	YYYY		= paymentDate.substring(0,4);
	var	MM			= paymentDate.substring(4,6);
	
	if (e.col == 7 && susulyoMST == "F" && susulyoDT == "T") {
		if(comSys.showMsg("["+YYYY+"년 "+MM+"월] "+susulyoNM+" 을(를) 개별집계를 진행하시겠습니까?", "Q")) {
			
			fn_Calc(paymentDate, "20", susulyoCD, "");
			
		} else {
			
			comSys.showMsg("[개별집계 계산] 작업을 취소하셨습니다.","I");        
			return;    
		}	
	}
}
