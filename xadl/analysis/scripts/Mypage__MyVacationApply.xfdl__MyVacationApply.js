/********************************************************************************
 * Name			: MyVacationMag.xfdl
 * Title		: 김정기
 * Desc			: 휴가신청
 * 작성자		: 김정기
 * 작성일		: 2019.04.02
 * 변경사항		: 
	2020.05.08 손혜진 - 복리-> 정기 반차 -> 오전반차,오후반차 명칭 변경 및 추가 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = '0000000001'; // 회사전체..코드

// 로그인 사원정보 가져오기
var fv_NO_EMP		=  comSys.getUserInfo("NO_EMP");

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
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
		{code:"HU130", dsName:"ds_HU130",  targetObj:exGrid00,bindcolumn:"승인상태", edit:false}
		,{code:"HU283", dsName:"ds_HU283",  targetObj:exGrid00,bindcolumn:"휴가구분", edit:false}
	];
	
	//공통코드 가져오기
	gfn_comCode(param);

	fn_gridSetCellProperty("F", "Body" , 1, "edittype"		,	"",	"none"	, "combo");//휴가구분
// 	fn_gridSetCellProperty("F", "Body" , 2, "edittype"		,	"",	"none"	, "date"); //휴가시작일자
// 	fn_gridSetCellProperty("F", "Body" , 4, "edittype"		,	"",	"none"	, "date"); //휴가종료일자
// 	fn_gridSetCellProperty("F", "Body" , 5, "displaytype"	,	"",	"normal","button");		//개월계산
// 	fn_gridSetCellProperty("F", "Body" , 5, "edittype"	 	,	"",	"none"	,"button");		//개월계산
// 	fn_gridSetCellProperty("T", "Body" , 5, "text"	 	 	,	"",	""		,"계산");		//개월계산
//	fn_gridSetCellProperty("F", "Body" , 6, "edittype"		,	"",	"none"	, "masknumber");	//휴가기간수
	fn_gridSetCellProperty("F", "Body" , 10, "edittype"		,	"",	"none"	, "text");	//비고
	
	fn_gridSetCellProperty2();
	
	fn_search2();
	
	// 밸리데이션 설정
	exGrid00.valid = "사원명|required^휴가구분|required^휴가시작일자|required^휴가종료일자|required";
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

	exGrid00.clear();
	ds_input.clearData();
	
	var nRow = ds_input.addRow();
	var nSDateYY= div_search.cp_yearCal.getData(); //조회년월
	
	ds_input.setColumn(nRow,"구분"		,"S2");
	ds_input.setColumn(nRow,"조회년월"	,nSDateYY);
	ds_input.setColumn(nRow,"사원코드"	,fv_NO_EMP);
	
	fsp_clear();
	fsp_addSearch("insaorg:MyVacationApply_s", false);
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
 * 조회
 */
function fn_search2() {
	
	ds_input.clearData();
	
	var nRow = ds_input.addRow();
	var nSDateYY= div_search.cp_yearCal.getData(); //조회년월
	
	ds_input.setColumn(nRow,"구분"		,"S1");
	ds_input.setColumn(nRow,"조회년월"	,nSDateYY);
	ds_input.setColumn(nRow,"사원코드"	,fv_NO_EMP);
	
	fsp_clear();
	fsp_addSearch("insaorg:MyVacationApply_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_vacation=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch2"
		, true
	);
}

/**
 * 저장
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
	
	// 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
		
	    for (var i = 0; i < ds_list.rowcount; i++) {
		
		var	rowType			= ds_list.getRowType(i);
		var vacationGbn 	= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가구분"));
		var startDate 		= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가시작일자"));
		var endDate 		= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가종료일자"));
		var vacationCount 	= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가기간"));
		
		if (vacationGbn == "C" && startDate != endDate) {
			comSys.showMsg("휴가구분이 '반차' 일 경우 '휴가시작일자'와 '휴가종료일자'가 동일해야합니다.", "E");
			return;
		}
		
		if (vacationCount == 0) {
			comSys.showMsg("휴가 기간은 '0'일 수 없습니다.", "E");
			return;
		}
	}//end fof for

	// 저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"insaorg:MyVacationMag_i"	// insert
			, "insaorg:MyVacationMag_u"	// update
			, "insaorg:MyVacationMag_d"	// delete
			, ""									// flag column 명
			, ""									// key sql id
			, 0										// key 증가 값
			, ""
			, 0 
			, "N"									// 실행타입
		);

		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"				// inDs
			, ""								// outDs
			, ""								// args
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
	fn_search2();
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 조회 콜백
 */
function fn_afterSearch2(ErrorCode, ErrorMsg) {
	//fn_search();
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
		fn_search2();
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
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
								   +"(comSys.transNullToEmpty(승인자) != '') ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(승인자) != '') ? '' : '"+component+"'");
	}
}

//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){

	/******휴가시작일자 시작******/
	exGrid00.setCellProperty( "Body"
							  , 2
							  , "edittype"
							  , "expr:"
							   +"(Base.isEmpty(휴가구분) || comSys.transNullToEmpty(승인자) != '') ? 'none' : 'date'");
	/******휴가시작일자 시작******/
	
	/******휴가종료일자 시작******/
	exGrid00.setCellProperty( "Body"
							  , 4
							  , "edittype"
							  , "expr:"
							   +"(Base.isEmpty(휴가시작일자) || comSys.transNullToEmpty(승인자) != '') ? 'none' : 'date'");
	/******휴가종료일자 시작******/
	
	/******계산버튼 시작******/
	exGrid00.setCellProperty( "Body"
							  , 5
							  , "displaytype"
							  , "expr:"
							   +"(!(휴가구분 == 'C' || 휴가구분 == 'D') && comSys.transNullToEmpty(승인자) == '') ? 'button' : 'normal'");
							   
	exGrid00.setCellProperty( "Body"
							  , 5
							  , "edittype"
							  , "expr:"
							   +"(!(휴가구분 == 'C' || 휴가구분 == 'D') && comSys.transNullToEmpty(승인자) == '') ? 'button' : 'none'");
							   
   	exGrid00.setCellProperty( "Body"
							  , 5
							  , "text"
							  , "expr:"
							   +"(!(휴가구분 == 'C' || 휴가구분 == 'D') && comSys.transNullToEmpty(승인자) == '') ? '계산' : ''");
	/******계산버튼 시작******/
	
// 	/******휴가기간수 시작******/
// 	exGrid00.setCellProperty( "Body"
// 							  , 6
// 							  , "edittype"
// 							  , "expr:"
// 							   +"((Base.isEmpty(휴가시작일자) && Base.isEmpty(휴가종료일자)) || comSys.transNullToEmpty(휴가구분) == 'C' || comSys.transNullToEmpty(승인자) != '') ? 'none' : 'masknumber'");
// 	/******휴가기간수 시작******/
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	// 오늘날짜 가져오기
	var objDate = new Date();
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_list.addRow();
	
 	ds_list.setColumn(nRow, "신청일자", fv_sDate); // 오늘날짜
 	ds_list.setColumn(nRow, "사원코드", fv_NO_EMP); // 사원코드
 	ds_list.setColumn(nRow, "승인상태", "01"); //승인상태

}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	
	var cRow = ds_list.rowposition;
	var registrationGbn = ds_list.getColumn(ds_list.rowposition,"승인상태");
	
	if (registrationGbn != "02") {
		ds_list.deleteRow(ds_list.rowposition);
	} else {
		
		comSys.showMsg("승인처리가 된 사원입니다.", "I");
		return;
	}
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
}

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	var cRow		= ds_list.rowposition;
	var chkVal		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"휴가시작일자"));
	var chkVal2		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"휴가종료일자"));
	var state 		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"승인상태"));
	var vacationGbn = comSys.transNullToEmpty(ds_list.getColumn(cRow,"휴가구분"));
	var today = Base.date.getDate();
	
	if (e.columnid == "휴가구분") {
		
		if (vacationGbn == "A") {
			ds_list.setColumn(cRow, "휴가기간", 0);
		} else if (vacationGbn == "B") {
			ds_list.setColumn(cRow, "휴가기간", 0);
		} else {
			ds_list.setColumn(cRow, "휴가기간", 0.5);
		}
		
	}	
	
	if (e.columnid == "휴가시작일자") {
		
		if (Base.isEmpty(state)) {
			comSys.showMsg("'휴가시작일'을 입력바랍니다.", "I");
 					exGrid00.setFocus();
 					exGrid00.setCellPos(2);
 					exGrid00.showEditor(true);
			return;
		}
	}

	if (e.columnid == "휴가종료일자") {
		
		//현재보다 과거 입력 불가능하게
		if(Base.isStringDate(chkVal) == true && Base.isStringDate(chkVal2) == true){
			var retVal = comSys.compareDate(chkVal, chkVal2);
				if(retVal > 0){
					comSys.showMsg("'휴가시작일' 보다 '휴가종료일'이 작을수 없습니다.", "W");
					ds_list.setColumn(ds_list.rowposition,"휴가종료일자","");
					exGrid00.setFocus();
					exGrid00.setCellPos(1);
					exGrid00.showEditor(true);
					return false;
				}
		}else{
			alert("The date format is not.");
			ds_list.setColumn(ds_list.rowposition,"휴가종료일자","");
			return false;
		}
	}
}

function exGrid00_onchar(obj:Grid, e:GridEditCharEventInfo)
{
	var vacationGbn = ds_list.getColumn(ds_list.rowposition, "휴가구분"); 
	var start		= ds_list.getColumn(ds_list.rowposition, "휴가시작일자"); 
	var end 		= ds_list.getColumn(ds_list.rowposition, "휴가종료일자"); 

	if (e.col == 2) {
		if (Base.isEmpty(vacationGbn)) {
			comSys.showMsg("'휴가구분'을 입력바랍니다.", "I");
			ds_list.setColumn(ds_list.rowposition,"휴가시작일자","");
			ds_list.setColumn(ds_list.rowposition,"휴가종료일자","");
			return;
		}
	}
	
	if (e.col == 4) {
		if (Base.isEmpty(start)) {
			comSys.showMsg("'휴가시작일'을 입력바랍니다.", "I");
 					exGrid00.setFocus();
 					exGrid00.setCellPos(2);
 					exGrid00.showEditor(true);
			return;
		}
	}

}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var vacationGbn = ds_list.getColumn(ds_list.rowposition, "휴가구분"); 
	var start		= ds_list.getColumn(ds_list.rowposition, "휴가시작일자"); 
	var end 		= ds_list.getColumn(ds_list.rowposition, "휴가종료일자"); 

	if (e.col == 2) {
		if (Base.isEmpty(vacationGbn)) {
			comSys.showMsg("'휴가구분'을 입력바랍니다.", "I");
			return;
		}
	}
	
	if (e.col == 4 && Base.isEmpty(vacationGbn)) {
		if (Base.isEmpty(start)) {
			comSys.showMsg("'휴가시작일'을 입력바랍니다.", "I");
 					exGrid00.setFocus();
 					exGrid00.setCellPos(2);
 					exGrid00.showEditor(true);
			return;
		}
	}

	if (e.col == 5 && !(vacationGbn == 'C' || vacationGbn == 'D')) {
		
		if (Base.isEmpty(vacationGbn)) {
			comSys.showMsg("'휴가구분'을 입력바랍니다.", "I");
			return;
		}
		
		if (Base.isEmpty(start)) {
			comSys.showMsg("'휴가시작일'을 입력바랍니다.", "I");
			return;
		}
		
		if (Base.isEmpty(end)) {
			comSys.showMsg("'휴가종료일'을 입력바랍니다.", "I");
			return;
		}
		
		//년월일 자르기
		var sYear	= start.substring(0,4);
		var sMonth	= start.substring(4,6);
		var sDay	= start.substring(6,8);
		
		var eYear	= end.substring(0,4);
		var eMonth	= end.substring(4,6);
		var eDay	= end.substring(6,8);
		
		//년월일 자르기 "-" 넣어주기
		var date1 = new Date(sYear+"-"+sMonth+"-"+sDay);
		var date2 = new Date(eYear+"-"+eMonth+"-"+eDay);
		
		var count = 0;
		
		while(true) {  
			
			var temp_date = date1;
			if(temp_date.getTime() > date2.getTime()) {
				//trace("count : " + count);
				ds_list.setColumn(ds_list.rowposition, "휴가기간",count);
				break;
			} else {
				var tmp = temp_date.getDay();
				if(tmp == 0 || tmp == 6) {
					// 주말
					//trace("주말");
				} else {
					// 평일
					//trace("평일");
					count++;         
				}
				temp_date.setDate(date1.getDate() +1); 
			}
		}
	}
}


// function MyVacationApply_onsetfocus(obj:Form, e:SetFocusEventInfo)
// {
// 	fn_search2();
// }
