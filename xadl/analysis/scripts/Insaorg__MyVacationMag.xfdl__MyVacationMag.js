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
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드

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
	
// 	// 조회 조건 날짜 셋팅
// 	var objDate = new Date();
// 	var NowYear = objDate.getYear(); //올해
// 	var lastYear = NowYear-1//작년
// 	var nextYear = NowYear+1//후년	
// 	var today = Base.date.getDate(); // 오늘
// 	var typeChange1 = String(lastYear+"0101");
// 	var typeChange2 = String(lastYear);
// 
// 	div_search.cp_periodMonthCal.setData([typeChange1, today]);
	
	//공통코드 설정
	var param = [
		// 직책
		{code:"HU130", dsName:"ds_HU130", selecttype:"A", targetObj:div_search.cbo_status}
		,{code:"HU130", dsName:"ds_HU130_2",  targetObj:exGrid00,bindcolumn:"승인상태", edit:false}
	];
	
	//공통코드 가져오기
	gfn_comCode(param);

	fn_gridSetCellProperty("F", "Body" , 11, "edittype",	"",	"none", "combo");		//휴가구분
// 	fn_gridSetCellProperty("F", "Body" , 12, "edittype",	"",	"none", "date");		//휴가시작일자
// 	fn_gridSetCellProperty("F", "Body" , 14, "edittype",	"",	"none", "date");		//휴가종료일자
	//fn_gridSetCellProperty("F", "Body" , 16, "edittype",	"",	"none", "masknumber");	//휴가기간수
	fn_gridSetCellProperty("F", "Body" , 26, "edittype",	"",	"none", "text");		//비고
	
	fn_gridSetCellProperty2();
	
	// 밸리데이션 설정
	exGrid00.valid = "사원명|required^휴가구분|required^휴가시작일자|required^휴가종료일자|required^휴가기간|required";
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
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.

	var nSDateYY	= div_search.cp_yearCal.getData(); //조회년월
	var sawonCd	 = comSys.transNullToEmpty(div_search.edt_sawonCD.value); //사원코드
	var sawonNm	 = comSys.transNullToEmpty(div_search.edt_sawonNM.value); //사원명	
	var statusGbn	= comSys.transNullToEmpty(div_search.cbo_status.value); //승인상태
	
	ds_input.setColumn(0, "점포코드"	, sCd_Dept);
	ds_input.setColumn(0, "조회년월"	, nSDateYY);
	ds_input.setColumn(0, "사원코드"	, sawonCd);
	ds_input.setColumn(0, "사원명"		, sawonNm);
	ds_input.setColumn(0, "승인상태"	, statusGbn);
	
	fsp_clear();
	fsp_addSearch("insaorg:MyVacationMag_s", false);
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
	
	var cRow = ds_list.rowposition;
	var vacationCount = comSys.transNullToEmpty(ds_list.getColumn(cRow, "휴가기간"));
	
	if (vacationCount < 0) {
		comSys.showMsg("휴가기간수를 입력바랍니다.","I");
		return;
	}
	
	for (var i = 0; i < ds_list.rowcount; i++) {// 여기진행중.....
		
		var	rowType			= ds_list.getRowType(i);
		var vacationGbn 	= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가구분"));
		var startDate 		= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가시작일자"));
		var endDate 		= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가종료일자"));
		var vacationCount 	= comSys.transNullToEmpty(ds_list.getColumn(i,"휴가기간"));
		
		if (!(vacationGbn == 'C' || vacationGbn == 'D') && startDate != endDate) {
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//Display_Message("", false);
	
	ds_list.updatecontrol = true;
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
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   return sDeptCd;
}

// 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
	var cRow = ds_list.rowposition;
	var sData = comSys.transNullToEmpty(ds_list.getColumn(cRow, "신청일자"));
		sData = sData.substring(0,4);
	
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_vacation.xfdl", "SawonList_p01_vacation", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		
		oArgs = {pv_sNoEmp:"",pv_sNoEmpNm:"", pv_sCdDept:"", pv_sNmDept:"" ,pv_sData:sData};  
		
// 		for(var k in oArgs){
// 			trace(k+" : "+oArgs[k]);
// 		}
		
		rtn = comSys.openPopup("Insaorg::SawonList_p01_vacation.xfdl", "SawonList_p01_vacation", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "팀명",		rtn[12]);
			nDataset.setColumn(nRow, "직급명",		rtn[4]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "재직구분",	rtn[22]);
			
			nDataset.setColumn(nRow, "연차",		rtn[45]);
			nDataset.setColumn(nRow, "사용연차",	rtn[46]);
			nDataset.setColumn(nRow, "남은연차",	rtn[47]);
			nDataset.setColumn(nRow, "복리",		rtn[48]);
			nDataset.setColumn(nRow, "사용복리",	rtn[49]);
			nDataset.setColumn(nRow, "남은복리",	rtn[50]);
			nDataset.setColumn(nRow, "입사일자",	rtn[19]);
		}
    } else {
		
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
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

	var colIdx = exGrid00.getBindCellIndex("body","휴가시작일자");
	/******휴가시작일자 시작******/
	exGrid00.setCellProperty( "Body"
							  , colIdx
							  , "edittype"
							  , "expr:"
							   +"(Base.isEmpty(휴가구분) || comSys.transNullToEmpty(승인자) != '') ? 'none' : 'date'");
	/******휴가시작일자 시작******/
	
	colIdx = exGrid00.getBindCellIndex("body","휴가종료일자");
	/******휴가종료일자 시작******/
	exGrid00.setCellProperty( "Body"
							  , colIdx
							  , "edittype"
							  , "expr:"
							   +"(Base.isEmpty(휴가시작일자) || comSys.transNullToEmpty(승인자) != '') ? 'none' : 'date'");
	/******휴가종료일자 시작******/
 
	/******계산버튼 시작******/
	exGrid00.setCellProperty( "Body"
							  , colIdx+1 // 휴가종료일자 col +1
							  , "displaytype"
							  , "expr:"
							   +"(!(휴가구분 == 'C' || 휴가구분 == 'D') && comSys.transNullToEmpty(승인자) == '') ? 'button' : 'normal'");
							   
	exGrid00.setCellProperty( "Body"
							  , colIdx+1
							  , "edittype"
							  , "expr:"
							   +"(!(휴가구분 == 'C' || 휴가구분 == 'D') && comSys.transNullToEmpty(승인자) == '') ? 'button' : 'none'");
							   
   	exGrid00.setCellProperty( "Body"
							  , colIdx+1
							  , "text"
							  , "expr:"
							   +"(!(휴가구분 == 'C' || 휴가구분 == 'D') && comSys.transNullToEmpty(승인자) == '') ? '계산' : ''");
	/******계산버튼 시작******/
	
	colIdx = exGrid00.getBindCellIndex("body","휴가기간수");
	/******휴가기간수 시작******/
	exGrid00.setCellProperty( "Body"
							  , colIdx
							  , "edittype"
							  , "expr:"
							   +"(Base.isEmpty(휴가시작일자) || comSys.transNullToEmpty(승인자) != '') ? 'none' : 'masknumber'");
	/******휴가기간수 끝******/

	
	colIdx = exGrid00.getBindCellIndex("body","승인상태");
	/******승인상태 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , colIdx
							  , "edittype"
							  , "expr:"
// 							   +"(fv_NO_EMP == '000365' || fv_NO_EMP == 'ADMIN') ? 'combo' : 'none'");
// 							   
							   +"(comSys.transNullToEmpty(fv_NO_EMP) != '') ?"
							   +"(("
							   +"(승인상태 == '02' && getRowType(currow) == Dataset.ROWTYPE_NORMAL)"
							   +"||"
							   +"(comSys.transNullToEmpty(승인자) != '')"
							   +"||"
							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)) ? 'none' : 'combo') : 'none'");
	/******승인상태 버튼 시작******/
	
	colIdx = exGrid00.getBindCellIndex("body","사원명");
	/******사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , colIdx+1 //사원명 col +1
							  , "displaytype"
							  , "expr:"
							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'normal'");
							   
	exGrid00.setCellProperty( "Body"
							  , colIdx+1
							  , "edittype"
							  , "expr:"
							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'none'");
							   
	/******사원찾기 버튼 끝******///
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
// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	// 오늘날짜 가져오기
	var objDate = new Date();
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	// 기본값 셋팅
	var nRow = ds_list.addRow();
	
 	ds_list.setColumn(nRow, "신청일자", fv_sDate); // 오늘날짜 셋팅
 	ds_list.setColumn(nRow, "승인상태", "01"); //수기등록 셋팅

}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	
	var cRow = ds_list.rowposition;
	var registrationGbn = ds_list.getColumn(ds_list.rowposition,"승인상태");
	
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
}

//그리그 클릭시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow		= ds_list.rowposition;
	var choiceRow 	= ds_list.getRowType(nRow);
	var sGetData 	= comSys.transNullToEmpty(ds_list.getColumn(nRow, "승인상태"));
	var vacationGbn = comSys.transNullToEmpty(ds_list.getColumn(nRow, "휴가구분")); 
	var start		= comSys.transNullToEmpty(ds_list.getColumn(nRow, "휴가시작일자")); 
	var end 		= comSys.transNullToEmpty(ds_list.getColumn(nRow, "휴가종료일자")); 
	
	
	colIdx = exGrid00.getBindCellIndex("body","사원명");
	if(e.col == colIdx+1 && choiceRow == Dataset.ROWTYPE_INSERT && sGetData != "02") { // 사원찾기
		fn_schSawon("G", ds_list, "", "");
	}
	
	colIdx = exGrid00.getBindCellIndex("body","휴가시작일자");
	if (e.col == colIdx) {
		if (Base.isEmpty(vacationGbn)) {
			comSys.showMsg("'휴가구분'을 입력바랍니다.", "I");
			return;
		}
	}
	
	colIdx = exGrid00.getBindCellIndex("body","휴가종료일자");
	if (e.col == colIdx && Base.isEmpty(vacationGbn)) {
		if (Base.isEmpty(start)) {
			comSys.showMsg("'휴가시작일'을 입력바랍니다.", "I");
 					exGrid00.setFocus();
 					exGrid00.setCellPos(11);
 					exGrid00.showEditor(true);
			return;
		}
	}
	
	if (e.col == colIdx+1 && !(vacationGbn == 'C' || vacationGbn == 'D')) { //계산
		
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

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	var cRow		= ds_list.rowposition;
	var chkVal		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"휴가시작일자"));
	var chkVal2 	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"휴가종료일자"));
	var state 		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"승인상태"));
	var vacationGbn = comSys.transNullToEmpty(ds_list.getColumn(cRow,"휴가구분"));
	var today 		= Base.date.getDate();
	
	if (e.columnid == "휴가구분") {
		
		if (vacationGbn == "A") {
			ds_list.setColumn(cRow, "휴가기간", 0);
		} else if (vacationGbn == "B") {
			ds_list.setColumn(cRow, "휴가기간", 0);
		} else {
			ds_list.setColumn(cRow, "휴가기간", 0.5);
		}
		
	}	
	
// 	if (e.columnid == "휴가시작일자") {
// 		
// 		//현재보다 과거 입력 불가능하게
// 		if(Base.isStringDate(today) == true && Base.isStringDate(chkVal) == true){
// 			var retVal = comSys.compareDate(today, chkVal);
// // 				if(retVal > 0){
// // 					comSys.showMsg("'현재날자' 보다 '휴가시작일'이 작을수 없습니다.", "W");
// // 					ds_list.setColumn(ds_list.rowposition,"휴가시작일자","");
// // 					exGrid00.setFocus();
// // 					exGrid00.setCellPos(10);
// // 					exGrid00.showEditor(true);
// // 					return false;
// // 				}
// 		}else{
// 			alert("The date format is not.");
// 			return false;
// 		}
// 	}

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
					exGrid00.setCellPos(12);
					exGrid00.showEditor(true);
					return false;
				}
		}else{
			alert("The date format is not.");
			return false;
		}
	}
}

//복사하기
function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}
}

/**
* 조회조건 엔터로 사원찾기
*/
function fn_sawonSearch(obj:Edit, e:KeyEventInfo)
{
	if (obj.name == "edt_sawonNM") {
		if (e.keycode == "13") {
			div_search.edt_sawonCD.value = "";
			fn_search();
		}//end of if
	}
	
	if (obj.name == "edt_sawonCD") {
		if (e.keycode == "13") {
			div_search.edt_sawonNM.value = "";
			fn_search();
		}//end of if
	}
}