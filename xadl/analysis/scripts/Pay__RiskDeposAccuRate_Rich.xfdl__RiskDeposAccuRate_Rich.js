/********************************************************************************
 * Name			: RiskDeposAccuRate_Rich.xfdl
 * Title		: 위험예치적립율(리치)
 * Desc			: 위험예치적립율(리치)
 * 작성자		: 권미현
 * 작성일		: 2021.06.18
 * 변경사항	: 
 *	2021.06.24 기능추가 - 엑셀자료 업로드, 엑셀양식 다운로드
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
	
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	div_search.cp_monthCal00.setData(gv_LastMonth); // 마지막 업적년월(전월)
	
	// 2020-06-12 추가, 해당버튼들은 이 사원들만 처리
	// [M210004 - 안경민과장],[M213440 - 한충민대리] 
	// 2021-06-25 추가 한상우대리[M212704]
	if(FV_EMP_CODE == "admin" || FV_EMP_CODE == "M210004" || FV_EMP_CODE == "M213440" || FV_EMP_CODE == "M212704"){
        btn_baseRuleSet.visible = true;
        btn_closeMng.visible = true;
        btn_add.visible = true;
        btn_del.visible = true;
        btn_ExcelUP.visible = true;
        btn_ExcelFormDown.visible = true;
	}else{
        btn_baseRuleSet.visible = false;
        btn_closeMng.visible = false;
        btn_add.visible = false;
        btn_del.visible = false;
        btn_ExcelUP.visible = true;
        btn_ExcelFormDown.visible = true;
	} // End of if-else
	
	//fn_dataSearch("마감조회");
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
 
	var sDeptCd = div_search.exOrg_dept.getData();
	// 데이터셋 초기화
	ds_list.clearData();
	ds_input.clearData();
	ds_input.addRow();
	
	// input 셋팅(업적년월, 본부코드)
	ds_input.setColumn(0,"업적년월", div_search.cp_monthCal00.getData()); 
 	ds_input.setColumn(0, "본부코드", sDeptCd[0].code);
		
	fsp_clear();
	fsp_addSearch("pay:RiskDeposAccuRate_Rich_close_s", false); // 마감조회/fsp_addSearch(1)
	
	if(gbn == "조회"){
		
		var sDeptCd	= div_search.exOrg_dept.getData();
		var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value); //사원코드
		
		// 본부 선택이 안 되었을 시
		if(Base.isEmpty(sDeptCd[0].code)){ // && gbn == "조회"
			alert("사업단을 선택하세요.");
			return;
		}
		
		// input 셋팅(사원코드, 본부코드, 지사코드, 지점코드)
		ds_input.setColumn(0, "사원코드", noEmp);
		ds_input.setColumn(0, "지사코드", sDeptCd[1].code);
		ds_input.setColumn(0, "지점코드", sDeptCd[2].code);
	                                      
		fsp_addSearch("pay:RiskDeposAccuRate_Rich_s", false); // fsp_addSearch(2)
	}// 조회 if문 end
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input_close=ds_input ds_input=ds_input"	// inDs/마감조회 리스트조회
		, "ds_endState=ds_output_close ds_list=ds_output"	// outDs/마감조회 리스트조회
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
			"pay:RiskDeposAccuRate_Rich_i" // insert
			, "pay:RiskDeposAccuRate_Rich_i" // update
			, "pay:RiskDeposAccuRate_Rich_d" // delete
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
	
	var ym = ds_input.getColumn(0, "업적년월"); // 조회된 업적년월 값
	var fRow = ds_endState.findRow("업적년월",ym);

	var closeYn = ds_endState.getColumn(fRow,"위험예치적립율마감");

	switch(closeYn){
		case "T":
		div_search.edt_close.value = "마감";
		fv_closeYn = "T";
		break;
		default:
		div_search.edt_close.value = "";
		fv_closeYn = "F";
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg, TrId) {
	switch(TrId)
	{
		case "copy":
			comSys.showMsg("전월복사가 완료되었습니다.", ""); // 체크표시
			fn_dataSearch("조회");
			break;
		default:
			if(ErrorCode < 0) {
				comSys.showMsg("저장에 실패했습니다.", "W", ["저장"]);
			} else {
				comSys.showMsg("저장에 성공했습니다.", "I");
				fn_dataSearch("조회");
			}
			break;
	}// switch문 End
}
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
 // Excel Upload 함수
function fnc_exUpload(grdObj:Dataset) 
{
	var sDate = div_search.cp_monthCal00.getData(); // 업적년월
    var sDeptCd = div_search.exOrg_dept.getData()[0].code; // 본부코드
    var sPath = ""; // 엑셀파일
    
    // 본부 선택이 안 되었을 시
    if(comSys.transNullToEmpty(sDeptCd) == ""){
        comSys.showMsg("사업단을 선택하세요.","E","");
        return;
    } // End of if
    
    // 데이터셋 초기화
	grdObj.clearData();
	ds_list.clearData();
	
	sPath = comSys.fileDialog("LOAD", "EXCEL", "");
    
    if(comSys.transNullToEmpty(sPath) == ""){
        return;
    } // End of if
    
    grdObj.enableevent = false;
    grdObj.updatecontrol = false;
    ds_list.enableevent = false;
    ds_list.updatecontrol = false;
    
    this.setWaitCursor(true, true);
    
    comSys.oExtComp.excelImportByIndexIS(
        sPath // 엑셀 파일명(경로)
        , 0 // 시트(인덱스)번호
        , grdObj.name // 데이터를 저장할 데이터셋명
        , 1 // 데이터셋컬럼정보 사용여부(1: 사용, 0: 무시)
        , 1 // 일반숫자표현여부(1: 일반숫자, 0: 지수)
        , 3 // 소수점 자릿수
        , 2 // 시작 행위치
    );

    // 엑셀 레이아웃 맞지 않을때
    for(var i = 0; i< grdObj.rowcount; i++)
    {
        var row = ds_list.addRow();
        ds_list.setRowType(row,Dataset.ROWTYPE_INSERT);
        
        ds_list.setColumn(row,"사원코드",grdObj.getColumn(i,"사원코드"));
        ds_list.setColumn(row,"적립율",grdObj.getColumn(i,"적립율"));
        ds_list.setColumn(row,"비고",grdObj.getColumn(i,"비고"));
    
        // 기본값 설정
        ds_list.setColumn(row, "업적년월", sDate);
        ds_list.setColumn(row, "본부코드", sDeptCd);
    } // End of for

    this.setWaitCursor(false, true);
    
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
    
	grdObj.enableevent = true;
    grdObj.updatecontrol = true;
    ds_list.enableevent = true;
    ds_list.updatecontrol = true;
    
    ds_list.rowposition = 0;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 엑셀
function div_search_btn_excel_onclick(obj:Button,  e:ClickEventInfo) {
	var sSheetName = "Sheet1";				// 시트명
	var sFileName = "위험예치적립율(리치)";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);
	}
}

// 엑셀자료 업로드
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg(" 엑셀업로드 작업을 진행하시겠습니까?","Q")) return;
	
	fnc_exUpload(ds_ex); //dataset check
}

// 엑셀양식 다운로드
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(!comSys.showMsg(" 엑셀양식을 다운로드하시겠습니까?","Q")) return;

    ds_ex.clearData();
	comSys.exportExcel2(grid_exSample, "위험예치적립율(리치)","위험예치적립율(리치)",true); // true: 엑셀 저장
}


/**
* 사원찾기
*/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_empSearchPop("조회");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}

// 리스트 내 사원찾기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(ds_list.getRowType(ds_list.rowposition) <> Dataset.ROWTYPE_INSERT) return; // 등록 중이 아닐 경우 리턴
	
	var tooltipText = exGrid00.getCellProperty("body",e.cell,"tooltiptext");
	switch(tooltipText){ // 그리드 tooltiptext
		case "사원찾기":
			fn_empSearchPop("등록");
			break;
	}  
}


/**
* 사원 찾기 팝업
*/
function fn_empSearchPop(gbn){
	
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;
	
	if(gbn == "조회"){ // 검색쪽 사원 찾기
		div_search.edt_empNo.value = rtn[0];
		div_search.edt_empNm.value = rtn[1];
	}else{ // 리스트쪽 사원 찾기
		ds_list.setColumn(ds_list.rowposition,"사원코드",rtn[0]);
		ds_list.setColumn(ds_list.rowposition,"사원명",rtn[1]);
		ds_list.setColumn(ds_list.rowposition,"본부코드",rtn[45]);
	}
}


/**
* 전월복사
*/
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {

	//저장하시겠습니까 질의
	
	var deptCd = div_search.exOrg_dept.getData();
	if(Base.isEmpty(deptCd)){
		comSys.showMsg("사업단를 선택하세요.","W");
		return;
	}
	
	var yymm = div_search.cp_monthCal00.getData();
    if(!comSys.showMsg("'"+yymm+"' 업적년월의 전월 복사를 진행 하시겠습니까?","Q")) return;
    
	
	ds_in_ruleCopy.clearData();
	var nRow = ds_in_ruleCopy.addRow();
	
	ds_in_ruleCopy.setColumn(nRow,"적용업적년월", yymm); // 0번째부터 6자 길이
	ds_in_ruleCopy.setColumn(nRow,"본부코드", deptCd[0].code);

	fsp_clear();
	fsp_addSave(
		"pay:RiskDeposAccuRate_Rich_copy_i"	// insert
		, ""	// update
		, ""	// delete
		, ""	// flag column 명
		, ""	// key sql id
		, 0	// key 증가 값
		, "" 
		, 0 
		, "N"	// 실행타입
	);
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_ruleCopy:U" // inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave"
		,true
		,false
		,false
		,"copy" // TrId
	);
}


/** 
* 마감관리
*/
function btn_closeMng_onclick(obj:Button,  e:ClickEventInfo)
{
	var deptCd = div_search.exOrg_dept.getData();
	
	var oArgs = {pv_bonbu:deptCd[0].code // 본부코드
				 ,pv_yymm:div_search.cp_monthCal00.getData() //업적년월
				}; 
	var rtn = comSys.openPopup("Pay::RiskDeposAccuRate_Rich_p01.xfdl", "RiskDeposAccuRate_Rich_p01", oArgs);
}


// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(fv_closeYn == "T"){
		alert("이미 마감된 업적월입니다.");
		return;
	}
	
	var sDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	
	// 기본값 설정
	ds_list.setColumn(nRow, "업적년월", sDate);
	ds_list.setColumn(nRow, "적립율", 0);
	ds_list.setColumn(nRow, "마감여부", "F");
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

// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) 
{
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}
