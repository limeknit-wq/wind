/********************************************************************************
 * Name			: SawonDeskDutyListF.xfdl
 * Title		: 내근자현황조회
 * Desc			: 내근자현황조회 - 엑셀출력용
 * 작성자		: JM,Oh
 * 작성일		: 2018.02.12
 * 변경사항		: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sDate;
var fv_deptLevel	= 4;

// 로그인 사원정보 가져오기
var fv_NO_EMP		=  comSys.getUserInfo("NO_EMP");

var fv_sCdDept		= "";
var fv_reTire		= "";

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
    today = Base.date.getDate();
    
	// 공통코드 설정
	//var param = [
	//	// 직책
		//{code:"IS10", dsName:"_ds_cdJobres", selecttype:"A", targetObj:div_search.cbo_cdJobres, edit:false}
	//	{code:"IS10", dsName:"_ds_cdJob4",  targetObj:exGrid00,bindcolumn:"재직구분", edit:false}
		 
		
	//];
	
	// 공통코드 가져오기
	//gfn_comCode(param);
	
	//div_search.Combo01.index = 0;
	
	ds_input.setColumn(0, "내근여부", "T");
	ds_input.setColumn(0, "사대보험가입여부", "F");
	ds_input.setColumn(0, "장애인여부", "F");
	ds_input.setColumn(0, "고용촉진대상자여부", "F");
	
	// 밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "연차사용일자|required^연차구분|required";
	
	fn_search();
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
	//var nDeptCd		= fn_ogranLastVal();
	var nDayOffYear	= div_search.cp_yearCal.getData();
	
	ds_input.setColumn(0, "점포코드",	'0000000001');
	ds_input.setColumn(0, "연차기준년",	nDayOffYear);
	ds_input.setColumn(0, "사원코드",	fv_NO_EMP);
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_s", false);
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

	// 저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			""									// insert
			, "insaorg:SawonDeskDutyListF_u"	// update
			, ""								// delete
			, ""								// flag column 명
			, ""								// key sql id
			, 0									// key 증가 값
			, ""
			, 0 
			, "N"								// 실행타입
		);

		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"				// inDs
			, ""								// outDs
			, "등록사원코드=" + gv_userId		// args
			, "fn_afterSave"
			, false
		);
	}
}

/**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀
 */
function fn_excel() {
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '내근자현황'; // 파일명
	
	if(ds_list.rowcount < 5000) {
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
			comSys.exportExcel2(exGrid00, sFileName, sSheetName, false);
		}	
	} else {
		if(comSys.showMsg("[CSV]파일로 내문서 폴더에 내보내기를 진행하시겠습니까?\n\n[취소버튼] 선택시 [엑셀파일] 로 내보냅니다.","Q")) { 
			excel_down_csv("사원리스트_전체", exGrid00);		  
		} else {
			comSys.exportExcel2(exGrid00, "", "사원리스트_전체", false);
		}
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
 * 연차 조회 콜백
 */
function fn_afterDetailSearch(ErrorCode, ErrorMsg) {
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_holidayHis);
	ds_holidayHis.rowposition = -1;
}

/**
 * 연차자동계산 콜백
 */
function fn_afterCreateSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	Display_Message("", false);
	
	ds_list.updatecontrol = false;
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setRowType(i, 4);
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/**
 * 연차 저장 콜백
 */
function fn_afterDetailSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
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


// 작업진행시 진행상태 Display
function Display_Message(MSG, GBN) {
	Div90000.text = MSG;
	Div90000.visible = GBN;
}

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName, dsNam) {
	// ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName + ".csv";
    
    var csvdata = "";
	
	// Head추가
	var nCount = dsNam.getCellCount("Head");
	
	for(var i = 0; i < nCount; i++) {
		csvdata = csvdata + "\"" + dsNam.getCellText(-1, i) + "\"";
		
		if(i != nCount - 1) {
			csvdata = csvdata + ",";
		}
	}
	
	// body추가
	csvdata = csvdata + "\n" + dsNam.getCsvData();
	
	// Summary추가
	nCount = dsNam.getCellCount("Summary");
	
	if(nCount > 0) {
		csvdata = csvdata + "\n";
	}
	
 	for(var i = 0; i < nCount; i++) {
 		csvdata = csvdata + "\"" + dsNam.getCellText(-2, i) + "\"";
 		
 		if(i != nCount - 1) {
			csvdata = csvdata + ",";
 		}
 	}

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------
 	var fdlg = new FileDialog;    
    var virtualFile = fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;   
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(csvdata);
	vfile.close();
}


// 연차 리스트 조회
function fn_searchDetail() {
	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:SawonDeskDutyListF_detail_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="						// inDs
		, "ds_holidayHis=ds_holidayHis"			// outDs
		, "사원코드="		+ nSawonCd
		  + " 연차기준년="	+ nDayOffYear	// args
		, "fn_afterDetailSearch"
		, true
	);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 연차자동계산 조회
function div_search_btn_calcHoliday_onclick(obj:Button,  e:ClickEventInfo) {
	var nDeptCd		= fn_ogranLastVal();
	var nDayOffYear	= div_search.cp_yearCal.getData();
	
	ds_input.setColumn(0, "점포코드",	nDeptCd);
	ds_input.setColumn(0, "연차기준년",	nDayOffYear);
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, "조회구분=C"			// args
		, "fn_afterCreateSearch"
		, true
	);
}

// 연차생성
function div_search_btn_createHoliday_onclick(obj:Button,  e:ClickEventInfo) {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}

	if(ds_list.rowcount == 0) {
		comSys.showMsg("연차를 생성할 데이터가 없습니다. \"연차자동계산\"을 먼저 진행해주세요.", "I");
		return;
	}

	var nDayOffYear	= div_search.cp_yearCal.getData();

	// 연차생성 질의
	if(comSys.showMsg("조회된 사원들의 연차를 " + nDayOffYear + "년 기준으로 생성하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addSave(
			""									// insert
			, "insaorg:SawonDeskDutyListF_c"	// update
			, ""								// delete
			, ""								// flag column 명
			, ""								// key sql id
			, 0									// key 증가 값
			, ""
			, 0 
			, "N"								// 실행타입
		);

		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"				// inDs
			, ""								// outDs
			, "등록사원코드=" + gv_userId		// args
			, "fn_afterSave"
			, false
		);
	}
}


// 리스트 포지션 이동
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail();
}


// 연차내역 저장
function Tab00_tabpage1_btn_save_onclick(obj:Button,  e:ClickEventInfo) {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_holidayHis)) {
		comSys.showMsg("I0010","I");
		return;
	}
	
	// 밸리데이션 체크
	if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;

	var nDayOffYear	= div_search.cp_yearCal.getData();
	
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"insaorg:SawonDeskDutyListF_detail_i"	// insert
			, "insaorg:SawonDeskDutyListF_detail_i"	// update
			, "insaorg:SawonDeskDutyListF_detail_d"	// delete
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
			, "ds_input=ds_holidayHis:U"			// inDs
			, ""									// outDs
			, "등록사원코드=" + gv_userId			// args
			, "fn_afterDetailSave"
			, false
		);
	}
}

// 행추가
function Tab00_tabpage1_btn_addRow_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow	= ds_holidayHis.addRow();
	var nRow2	= ds_list.rowposition;
	 
	ds_holidayHis.setColumn(nRow, "사원코드", ds_list.getColumn(nRow2, "사원코드"));
	ds_holidayHis.setColumn(nRow, "연차년도", div_search.cp_yearCal.getData());
}

// 행삭제
function Tab00_tabpage1_btn_delRow_onclick(obj:Button,  e:ClickEventInfo) {
	ds_holidayHis.deleteRow(ds_holidayHis.rowposition);
}


// 연차내역 리스트 변동 시
function ds_holidayHis_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_holidayHis);
}
