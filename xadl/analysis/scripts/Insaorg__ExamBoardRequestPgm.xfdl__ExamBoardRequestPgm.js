/********************************************************************************
 * Name		: ExamBoardRequestPgm.xfdl
 * Title	: 시험신청관리(본사)
 * Desc		: 시험신청관리(본사)
 * 작성자	: 
 * 작성일	: 2017.12.06
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_today, fv_sDate, fv_eDate;
var fv_deptLevel	= 3;
var fv_deptCd		= "";
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT		= comSys.getUserInfo("CD_DEPT");
var fv_NM_DEPT		= comSys.getUserInfo("NM_DEPT");
var fv_NO_EMP		= comSys.getUserInfo("NO_EMP");
var fv_NM_KORNAME	= comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY	= comSys.getUserInfo("CD_AUTHORITY");
var fv_NM_BONBU		= comSys.getUserInfo("사업단명");
var fv_NM_JISA		= comSys.getUserInfo("본부명");
var fv_NM_JIJUM		= comSys.getUserInfo("지점명");

// 권한 관련 전역변수
var fv_AuthYN		= "F";
var fv_userFspNM	= "";

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj); 
	
	fv_today = Base.date.getDate();
	
	fv_sDate = Base.date.addMonth(fv_today, -1);
	fv_eDate = fv_today;
	
	// 날짜설정
	div_search.cp_periodMonthCal.setData([fv_sDate, fv_eDate]);
	
	// 밸리데이션 설정
	exGrid00.valid			= "시험명|required^접수보험사|required";
	Div00.exGrid01.valid	= "본부명|required^신청자명|required^신청자주민번호|required^핸드폰번호|required^응시지역|required^시험종목|required";
    
	// 공통코드 설정
	var param = [
		{code:"IS01",		dsName:"ds_insure",			targetObj:exGrid00,			bindcolumn:"접수보험사", edit:"false"}
		, {code:"HU220",	dsName:"ds_examSubject",	targetObj:Div00.exGrid01,	bindcolumn:"시험종목",	edit:"false"}
		, {code:"HU221",	dsName:"ds_state",			targetObj:Div00.exGrid01,	bindcolumn:"접수상태",	edit:"false"}
		, {code:"HU221",	dsName:"ds_cbo_state",		targetObj:Div00.cbo_state}
		, {code:"IS01",	dsName:"ds_IS01",selecttype:"A" ,	targetObj:div_search.Combo00}
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 권한에 따른 설정
	//trace(gv_orgAuthCode);
	if(gv_orgAuthCode == "00" || gv_orgAuthCode == "05") {
		fv_AuthYN = "T";
	} else {
		fv_AuthYN = "F";
	}
	
	fn_setAuth();
	
	fn_orgSearch();
	
	
	// 첨부파일 DIV 위치 정렬
	Div01.position2 = "absolute l:33.07% w:492 t:25.57% h:183";
	
	// 사진 미리보기 DIV 위치 정렬
	Div02.position2 = "absolute l:33.07% w:527 t:25.57% h:418";
	
	fn_search();
}

// 공통코드 후처리
function fn_afterOnload() {
    
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
// 조회
function fn_search() {
	var nSDate	= div_search.cp_periodMonthCal.getData()[0];
	var nEDate	= div_search.cp_periodMonthCal.getData()[1];
	var nInsureCD = comSys.transNullToEmpty(div_search.Combo00.value);
	
	ds_input.setColumn(0, "시험시작년월",	nSDate);
	ds_input.setColumn(0, "시험종료년월",	nEDate);
	ds_input.setColumn(0, "보험사코드",	nInsureCD);
	ds_input.setColumn(0, "시험명",	nInsureCD);
	//ds_input.setColumn(0, "점포코드",	nInsureCD);
	
// 	if (gv_level_code != '00'){
// 	  ds_input.setColumn(0, "본부코드",	gv_bonbu_code);
// 	}
// 	else {
// 	  ds_input.setColumn(0, "본부코드",	nBonbuCD);
// 	}
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:ExamBoardRequest_s", false);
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
// 저장 호출
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
	// 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:ExamBoardRequest_i"		// insert
			, "10.metlife/insaorg:ExamBoardRequest_i"		// update
			, "10.metlife/insaorg:ExamBoardRequest_d"		// delete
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
			, ""		// args
			, "fn_afterSave"
			, false
		);
	}
}
// 출력
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "점포및임차현황";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
	}
}

function fn_new(){

}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

// 신청자 조회 콜백
function fn_afterSearchUser(ErrorCode, ErrorMsg) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_user);
	ds_user.rowposition=-1;
	
	// 신청일에 따라 신청 입력 그리드 컨트롤 (권한코드 00일 때는 동작 안함)
	if(fv_AuthYN == "F") {
		fn_setSinChungGrid();
	}
}
// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_search();
    }
}

// 신청자 저장 콜백
function fn_afterSaveUser(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_searchDetail();
    }
}

// 신청자 접수 상태 일괄 처리 콜백
function fn_afterSaveState(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_searchDetail();
    }
}

// 사진 파일 삭제 처리 콜백
function fn_callback_fileDel(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_user.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_user.setColumn(nRow,	"사진파일명",	"");
		ds_user.setColumn(nRow,	"사진URL",		"");
		ds_user.setColumn(nRow,	"사진유무",		"F");
	}
}

// 수험표 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_user.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_user.setColumn(nRow,	"수험표파일명",	"");
		ds_user.setColumn(nRow,	"수험표URL",		"");
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
 // 사업단 불러오기....
function fn_orgSearch() {
	
	fsp_clear();
	fsp_addSearch("10.metlife/account:AccElctrTaxin_orgCombo", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_bonbuCd=ds_out_bonbu"				// outDs
		, "DB명="+gv_DB		// args
		, ""
		, false
	);
}

// 권한 설정
function fn_setAuth() {
	var nVisible = false;
	
	if(fv_AuthYN == "T") {
		fv_userFspNM = "ExamBoardRequest_user_i2";
		nVisible = true;
		
		// 시험일정 리스트 그리드 셋팅
		//exGrid00.setCellProperty("body", 0, "edittype", "combo");
		exGrid00.setCellProperty("body", 1, "edittype", "date");
		exGrid00.setCellProperty("body", 2, "edittype", "text");
		exGrid00.setCellProperty("body", 3, "edittype", "combo");
		exGrid00.setCellProperty("body", 4, "edittype", "date");
		exGrid00.setCellProperty("body", 5, "edittype", "date");
		exGrid00.setCellProperty("body", 6, "edittype", "date");
		exGrid00.setCellProperty("body", 7, "edittype", "masknumber");
		
		// 신청자 리스트 그리드 셋팅
		Div00.exGrid01.setRealColSize(6, 30);								// 지사 입력사항(조직찾기)
		Div00.exGrid01.setRealColSize(19, 30);								// 본사 진행사항(수험표 파일 첨부)
		Div00.exGrid01.setRealColSize(20, 30);								// 본사 진행사항(수험표 파일 삭제)
		Div00.exGrid01.setRealColSize(30, 70);								// 등록자
		Div00.exGrid01.setRealColSize(31, 70);								// 수정자
		
		Div00.exGrid01.setCellProperty("body", 2, "edittype", "date");		// 신청일
		Div00.exGrid01.setCellProperty("body", 17, "edittype", "combo");	// 본사 진행사항(접수)
		Div00.exGrid01.setCellProperty("body", 21, "edittype", "text");		// 본사 진행사항(수험번호)
		Div00.exGrid01.setCellProperty("body", 22, "edittype", "date");		// 본사 진행사항(시험일자)
		Div00.exGrid01.setCellProperty("body", 23, "edittype", "text");		// 본사 진행사항(시험시간)
		Div00.exGrid01.setCellProperty("body", 24, "edittype", "text");		// 본사 진행사항(시험장소)
		Div00.exGrid01.setCellProperty("body", 25, "edittype", "text");		// 본사 진행사항(비고)
		Div00.exGrid01.setCellProperty("body", 26, "edittype", "text");		// 본사 진행사항(시험점수)
		Div00.exGrid01.setCellProperty("body", 27, "edittype", "text");		// 본사 진행사항(3보험시험점수)
		Div00.exGrid01.setCellProperty("body", 28, "edittype", "combo");	// 본사 진행사항(합격여부)
	} else {
		fv_userFspNM = "ExamBoardRequest_user_i";
		nVisible = false;
		
		// 시험일정 리스트 그리드 셋팅
		exGrid00.setCellProperty("body", 0, "edittype", "none");
		exGrid00.setCellProperty("body", 1, "edittype", "none");
		exGrid00.setCellProperty("body", 2, "edittype", "none");
		exGrid00.setCellProperty("body", 3, "edittype", "none");
		exGrid00.setCellProperty("body", 4, "edittype", "none");
		exGrid00.setCellProperty("body", 5, "edittype", "none");
		exGrid00.setCellProperty("body", 6, "edittype", "none");
		exGrid00.setCellProperty("body", 7, "edittype", "none");
		
		// 신청자 리스트 그리드 셋팅
		Div00.exGrid01.setRealColSize(6, 0);								// 지사 입력사항(조직찾기)
		Div00.exGrid01.setRealColSize(19, 0);								// 본사 진행사항(수험표 파일 첨부)
		Div00.exGrid01.setRealColSize(20, 0);								// 본사 진행사항(수험표 파일 삭제)
		Div00.exGrid01.setRealColSize(30, 0);								// 등록자
		Div00.exGrid01.setRealColSize(31, 0);								// 수정자
		
		Div00.exGrid01.setCellProperty("body", 2, "edittype", "none");		// 신청일
		Div00.exGrid01.setCellProperty("body", 17, "edittype", "none");		// 본사 진행사항(접수)
		Div00.exGrid01.setCellProperty("body", 21, "edittype", "none");		// 본사 진행사항(수험번호)
		Div00.exGrid01.setCellProperty("body", 22, "edittype", "none");		// 본사 진행사항(시험일자)
		Div00.exGrid01.setCellProperty("body", 23, "edittype", "none");		// 본사 진행사항(시험시간)
		Div00.exGrid01.setCellProperty("body", 24, "edittype", "none");		// 본사 진행사항(시험장소)
		Div00.exGrid01.setCellProperty("body", 25, "edittype", "none");		// 본사 진행사항(비고)
		Div00.exGrid01.setCellProperty("body", 26, "edittype", "none");		// 본사 진행사항(시험점수)
		Div00.exGrid01.setCellProperty("body", 27, "edittype", "none");		// 본사 진행사항(3보험시험점수)
		Div00.exGrid01.setCellProperty("body", 28, "edittype", "none");		// 본사 진행사항(합격여부)
		
		// 신청자 리스트 엑셀 다운용 그리드 셋팅(등록자, 수정자 항목이 출력되지 않게 방지)
		Div00.exGrid00.deleteContentsCol(23);
		Div00.exGrid00.deleteContentsCol(23);
	}
	
	btn_01.visible			= nVisible;
	btn_02.visible			= nVisible;
	
	Div00.cbo_state.visible	= nVisible;
	Div00.btn_05.visible	= nVisible;
}

// 신청일에 따라 신청 입력 그리드 컨트롤
function fn_setSinChungGrid() {
	var startDate	= ds_list.getColumn(ds_list.rowposition, "신청시작일자");
	var endDate		= ds_list.getColumn(ds_list.rowposition, "신청종료일자");

	// 전체 권한이 아닐 때만 동작
	if(fv_today < startDate || fv_today > endDate) {
		Div00.exGrid01.setRealColSize(10, 0);
// 		Div00.exGrid01.setRealColSize(14, 200);
// 		Div00.exGrid01.setRealColSize(15, 200);
	
		//Div00.exGrid01.setCellProperty("body", 6, "edittype", "none");
		Div00.exGrid01.setRealColSize(6, 0);	// 사원선택   (사원찾기)
		//Div00.exGrid01.setCellProperty("body", 8, "edittype", "none");
		Div00.exGrid01.setCellProperty("body", 11, "edittype", "none");
		Div00.exGrid01.setCellProperty("body", 12, "edittype", "none");
		//Div00.exGrid01.setCellProperty("body", 16, "edittype", "none");
	} else {
		Div00.exGrid01.setRealColSize(10, 30);
// 		Div00.exGrid01.setRealColSize(14, 30);
// 		Div00.exGrid01.setRealColSize(15, 30);
		
		//Div00.exGrid01.setCellProperty("body", 6, "edittype", "text");
		//Div00.exGrid01.setCellProperty("body", 8, "edittype", "text");
		Div00.exGrid01.setCellProperty("body", 11, "edittype", "text");
		Div00.exGrid01.setCellProperty("body", 12, "edittype", "text");
		//Div00.exGrid01.setCellProperty("body", 16, "edittype", "combo");
	}
} 
 
// 선택된 조직 최종값
function fn_ogranLastVal() {
	var aData	= div_search.exOrg_dept.getData();
	var sDeptCd	= "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000000";  /// 회사전체...
	}
	
	return sDeptCd;
}

// 신청자 조회
function fn_searchDetail() {
	var nRow = ds_list.rowposition;
	
				  
	if(nRow > -1) {
		var nSeq	= ds_list.getColumn(nRow, "일련번호");
		var nDeptCD	=  fn_ogranLastVal();
		 
		//trace(nDeptCD);
		if(!Base.isEmpty(nSeq)) {
			fsp_clear();
			fsp_addSearch("10.metlife/insaorg:ExamBoardRequest_user_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, ""			// inDs
				, "ds_user=ds_output"			// outDs
				, "점포코드="		+ nDeptCD
				  + " 시험일련번호="	+ nSeq		// args 
				, "fn_afterSearchUser"
				, true
			);
		}
	}
}



// 파일 사이즈 체크
function fn_getFileSize(nSize) {
    nSize = parseInt(nSize);  

    var sVal	= 0;
    var sType	= "";
    
    if(nSize > 0) {
		if(nSize > (1 * 1024 * 1024)) {
			sVal = Math.round((nSize / 1024) / 1024, 2);
			sType = "MB";
		} else {
			sVal = Math.round((nSize / 1024), 2);
			sType = "KB";
		}
    }
   
    return sVal + "|" + sType;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 리스트 클릭
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchDetail();
}


// 행추가 및 삭제
function fn_new_detail(obj:Button,  e:ClickEventInfo) {
	if(obj.name == "btn_01") {
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "일련번호",		0);
		ds_list.setColumn(nRow, "시험년월",		fv_today.substring(0, 6));
		ds_list.setColumn(nRow, "시험일자",		fv_today);
		ds_list.setColumn(nRow, "신청시작일자",	fv_today);
		ds_list.setColumn(nRow, "신청종료일자",	fv_today);
		ds_list.setColumn(nRow, "정원",			0);
	} else if(obj.name == "btn_02") {
		if(ds_user.rowcount > 0) {
			comSys.showMsg("교육 신청건이 있으면, 삭제할 수 없습니다!", "w");
			return;
		}
		
		ds_list.deleteRow(ds_list.rowposition);
	} else if(obj.name == "btn_03") {
		if(ds_list.rowcount == 0) {
			comSys.showMsg("신청할 교육이 없습니다.", "w");
			return;
		}
		
		var masterSeq	= ds_list.getColumn(ds_list.rowposition, "일련번호");
		var maxCount	= ds_list.getColumn(ds_list.rowposition, "정원");
		var startDate	= ds_list.getColumn(ds_list.rowposition, "신청시작일자");
		var endDate		= ds_list.getColumn(ds_list.rowposition, "신청종료일자");
		var curCount	= ds_user.rowcount + 1;
		
// 		if(curCount > maxCount) { --2019.06.26 김정기 주석터리함. 미사용
// 			comSys.showMsg("정원이 꽉 찼습니다.", "w");
// 			return;
// 		}
		
		if(fv_AuthYN == "F") {
			if(fv_today < startDate || fv_today > endDate) {
				comSys.showMsg("신청 기간이 아닙니다.", "w");
				return;
			}
		}
		
		var nRow = ds_user.addRow();
		ds_user.setColumn(nRow, "시험일련번호",	masterSeq);
		ds_user.setColumn(nRow, "신청일자",		fv_today);
		ds_user.setColumn(nRow, "체크",			"0");
		ds_user.setColumn(nRow, "접수상태",			"01");
		
		if(fv_AuthYN == "F") {
			ds_user.setColumn(nRow, "소속점포코드",	fn_ogranLastVal());
			ds_user.setColumn(nRow, "본부명",		fv_NM_BONBU);
			//ds_user.setColumn(nRow, "지사명",		fv_NM_JISA);
			ds_user.setColumn(nRow, "지점명",		fv_NM_JIJUM);
		}
	} else if(obj.name == "btn_04") {
		var chkVal = false;
		
		Div00.exGrid01.redraw(false);
		ds_user.enableevent = false;

		for(var i = ds_user.rowcount; i >= 0; i--) {
			if(ds_user.getColumn(i, "체크") == "1") {
				chkVal = true;
				ds_user.deleteRow(i);
			}
		}
		
		if(!chkVal) {
			comSys.showMsg("삭제할 항목을 선택해주세요.", "w");
		}
		
		Div00.exGrid01.redraw(true);
		ds_user.enableevent = true;
	}
}

// 일괄처리
function Div00_btn_05_onclick(obj:Button,  e:ClickEventInfo) {
	var nChkYN		= "N";
	var nProcGbn	= Div00.cbo_state.value;
	var nProcGbnTxt	= Div00.cbo_state.text;

	for(var i = 0; i < ds_user.rowcount; i++) {
		if(ds_user.getColumn(i, "체크") == "1") {
			nChkYN = "Y";
		}
	}
	
	if(nChkYN == "N") {
		comSys.showMsg("선택된 항목이 없습니다.", "w");
		return;
	}

	if(comSys.showMsg("선택한 항목을 \"" + nProcGbnTxt + "\" 처리하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addSave(
			""									// insert
			, "10.metlife/insaorg:ExamBoardRequest_user_u"	// update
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
			, "ds_input=ds_user:U"				// inDs
			, ""								// outDs
			, "변경접수상태="	+ nProcGbn
			  + " 등록사원코드="	+ fv_NO_EMP		// args 
			, "fn_afterSaveState"
			, false
		);
	}
}

// 신청 리스트 엑셀 다운
function Div00_btn_07_onclick(obj:Button,  e:ClickEventInfo) {
	var GridNam = Div00.exGrid00;
	
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcelImage(GridNam, "", "Sheet1", "image", false);
    }
}

// 신청자 리스트 변경사항 저장
function Div00_btn_06_onclick(obj:Button,  e:ClickEventInfo) {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_user)) {
		comSys.showMsg("I0010", "I");
		return;
	}
    
	// 밸리데이션 체크
	if(!comValid.isValid(Div00.exGrid01)) return;
	
	if(comSys.showMsg("C0001", "Q")) {
		
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:" + fv_userFspNM			// insert
			, "10.metlife/insaorg:" + fv_userFspNM			// update
			, "10.metlife/insaorg:ExamBoardRequest_user_d"	// delete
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
			, "ds_input=ds_user:U"				// inDs
			, ""								// outDs
			, "등록사원코드=" + fv_NO_EMP		// args
			, "fn_afterSaveUser"
			, false
		);
	}
}


// 신청자 리스트 클릭
function Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nRow = ds_user.rowposition;

  if (e.col == 6){
	  var oArgs = "" 
	    /*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
        var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    
    
			if(!Base.isEmpty(rtn))
			{
				ds_user.setColumn(ds_user.rowposition,"신청사원코드",rtn[0]);
				ds_user.setColumn(ds_user.rowposition,"신청자명",rtn[1]);
				//ds_user.setColumn(ds_user.rowposition,"직책",rtn[13]);
				ds_user.setColumn(ds_user.rowposition,"본부명",rtn[6]);
				ds_user.setColumn(ds_user.rowposition,"지점명",rtn[10]);
				ds_user.setColumn(ds_user.rowposition,"신청자주민번호",rtn[18]);
				ds_user.setColumn(ds_user.rowposition,"주소",rtn[32]);
				ds_user.setColumn(ds_user.rowposition,"주소상세",rtn[33]);
				ds_user.setColumn(ds_user.rowposition,"핸드폰번호",rtn[17]);
			}
	}		
	
	//  본사권한에 따라....
	if(fv_AuthYN == "T") {
	 /*	var nArgs = {
			pv_sCdDept : fn_ogranLastVal()
		};
		
		var rtn = comSys.openPopup("Insaorg::OrgList_p02.xfdl", "OrgList_p02", nArgs);
		
		if(!Base.isEmpty(rtn)) {
			ds_user.setColumn(nRow, "소속점포코드",	rtn[6]);
			ds_user.setColumn(nRow, "본부명",		rtn[1]);
			ds_user.setColumn(nRow, "지사명",		rtn[3]);
			ds_user.setColumn(nRow, "지점명",		rtn[5]);
		}
		*/
		
	
	}
	
	
	// 주소 찾기 팝업 활성화
	/*if(e.col == 10) {
		var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", "");
		
		if(!Base.isEmpty(rtn)) {
			ds_user.setColumn(nRow, "주소", rtn.roadFullAddr);
		}
	}
	*/
	
	// 사진 파일 첨부
	/*if(e.col == 14) {
		var objFileList	= ImgFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
		
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			// 파일 용량 체크를 위해 읽기
			var vObj	= new VirtualFile(filePath, VirtualFile.openRead | VirtualFile.openBinary);
			var objArr	= fn_getFileSize(vObj.getFileSize()).split("|");
			
			//trace(objArr[0] + " " + objArr[1]);
			
			if(objArr[1] == "MB" && parseFloat(objArr[0]) > 1) {
				comSys.showMsg("사진 파일은 1MB를 넘을 수 없습니다.", "I");
				return;
			} else {
				if(!Base.isEmpty(fileName)) {
					var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
				
					try {
						if(vFile_up) {
							var rtn = HttpObject00.upload("http://182.162.100.21:6010/fsp/MetLife/fileUpload.jsp?PATH=/MetLife/Exam&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
							trace("사진 파일 업로드 : " + rtn);
						}
					} catch(ex) {
						trace("사진 파일 업로드 오류");
					}
				}
			}
			
			break;
		}
	}
	
	// 사진 파일 삭제
	if(e.col == 15) {
		var nFileYN		= ds_user.getColumn(nRow, "사진유무");
		var nFileNM		= ds_user.getColumn(nRow, "사진파일명");
		
		if(nFileYN == "T") {
			if(comSys.showMsg("사진 파일을 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, "http://182.162.100.21:6010/fsp/Exam/fileDelete.jsp?PATH=/Exam&FILE=" + nFileNM
					, ""
					, "out_ds=output"
					, "in_var2=2"
					, "fn_callback_fileDel"
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
	}
	*/
	
	// 수험표 파일 첨부
	if(e.col == 14) {
		var objFileList	= PdfFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
		
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			// 파일 용량 체크를 위해 읽기
			var vObj	= new VirtualFile(filePath, VirtualFile.openRead | VirtualFile.openBinary);
			var objArr	= fn_getFileSize(vObj.getFileSize()).split("|");
			
			//trace(objArr[0] + " " + objArr[1]);
			
			if(objArr[1] == "MB" && parseFloat(objArr[0]) > 1) {
				comSys.showMsg("수험표 파일은 1MB를 넘을 수 없습니다.", "I");
				return;
			} else {
				if(!Base.isEmpty(fileName)) {
					var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
				
					try {
						if(vFile_up) {
						    trace("시험 - 수험표");
							var rtn = HttpObject01.upload("http://182.162.100.21:6010/fsp/MetLife/fileUpload.jsp?PATH=/MetLife/Exam/pdf&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
							trace("수험표 파일 업로드 : " + rtn);
							
							// 직책변경관련 파일
							//var rtn = HttpObject01.upload("http://182.162.100.21:6010/fsp/MetLife/fileUpload.jsp?PATH=/MetLife/Insa/ChangeRole&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
							
							// 활동중지 관련
							//var rtn = HttpObject01.upload("http://182.162.100.21:6010/fsp/MetLife/fileUpload.jsp?PATH=/MetLife/Insa/ActStop&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
						}
					} catch(ex) {
						trace("수험표 파일 업로드 오류");
					}
				}
			}
			
			break;
		}
	}
	
	// 수험표 파일 삭제
	if(e.col == 15) {
		var nFileNM = ds_user.getColumn(nRow, "수험표파일명");
		
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("수험표 파일을 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, "http://182.162.100.21:6010/fsp/Exam/fileDelete.jsp?PATH=/Exam/pdf&FILE=" + nFileNM
					, ""
					, "out_ds=output"
					, "in_var2=2"
					, "fn_callback_fileDel2"
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
	}
}

// 신청자 리스트 더블 클릭 시
function Div00_exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var nRow = ds_user.rowposition;

	/*if(e.col == 13) {
		var nFileNM = ds_user.getColumn(nRow, "사진파일명");
	
		if(!Base.isEmpty(nFileNM)) {
			Div02.visible = true;
			Div02.WebBrowser00.url = "http://182.162.100.21:6010/fsp/Exam/" + nFileNM;
		} else {
			comSys.showMsg("이미지가 없습니다.", "I");
		}
	}
	*/
	if(e.col == 14) {
		var nFileNM = ds_user.getColumn(nRow, "수험표파일명");
		
		system.execBrowser("http://182.162.100.21:6010/fsp/Exam/pdf/" + nFileNM);
	}
}

// 사진 미리보기 닫기
function Div02_btn_close_onclick(obj:Button,  e:ClickEventInfo) {
	Div02.visible = false;
}


// 사진 파일 서버에 업로드 후 체크
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_user.rowposition;
	
		ds_user.setColumn(nRow,	"사진파일명",	e.errormsg);
		ds_user.setColumn(nRow,	"사진URL",		"http://182.162.100.21:6010/fsp/Exam/" + e.errormsg);
		ds_user.setColumn(nRow,	"사진유무",		"T");
	} else {
		comSys.showMsg("사진 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	}
}

// 수험표 파일 서버에 업로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_user.rowposition;
	
		ds_user.setColumn(nRow,	"수험표파일명",	e.errormsg);
		ds_user.setColumn(nRow,	"수험표URL",		"http://182.162.100.21:6010/fsp/Exam/pdf/" + e.errormsg);
	} else {
		comSys.showMsg("수험표 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	}
}


// 파일첨부
function btn_addFile_onclick(obj:Button,  e:ClickEventInfo) {
	Div01.cp_multiFileUpDown.fileInfoSet();
}

// 파일삭제
function btn_delFile_onclick(obj:Button,  e:ClickEventInfo) {
	Div01.cp_multiFileUpDown.fileDelete();
}

// 다운로드
function btn_downFile_onclick(obj:Button,  e:ClickEventInfo) {
	Div01.cp_multiFileUpDown.fileDownload("ExamBoardRequest");
}

// 닫기
function Div01_btn_close_onclick(obj:Button,  e:ClickEventInfo) {
	Div01.visible = false;
}


// 시험일정 리스트 체인지
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail();
}

// 시험일정 리스트 추가 및 삭제 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

// 신청자 추가 및 삭제 시
function ds_user_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_user);
}
