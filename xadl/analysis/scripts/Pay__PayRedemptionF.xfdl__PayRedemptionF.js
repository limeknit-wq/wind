/********************************************************************************
 * Name			: PaySavingF.xfdl
 * Title		: FC 적립금관리
 * Desc			: FC 적립금관리
 * 작성자		: JM,Oh
 * 작성일		: 2017.08.03
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = gv_DeptCboCnt;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var fv_bonbuCode = comSys.getUserInfo("사업단"); // 본부코드

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

var fv_isDA = true; // 상세-사원전체조회여부

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; // 콤보갯수변경
	div_search.cp_dayCal00.setData(today);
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
	var sDate = div_search.cp_dayCal00.getData();
	var empCode = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); // 사원코드
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	var bcode = div_search.exOrg_dept.getData()[0].code;
	
	if(sCd_Dept == fv_deptCode){
        comSys.showMsg("사업단을 선택해주세요.","E","");
        return;
	}
	
	ds_listDetail.clearData();
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"구분","M"); // 마스터
	ds_input.setColumn(0,"본부코드",bcode);
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"종료일자",sDate);
	ds_input.setColumn(0,"사원코드",empCode);

	
	fsp_clear();
	fsp_addSearch("pay:PayRedemptionF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"		// outDs
		, "" // args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	if(!fn_setDtiComp()){
        return;
	}
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_listDetail)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
    // 밸리데이션 체크
    if(!comValid.isValid(Div00.exGrid01)) return;
   
    // 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayRedemptionF_i"		// insert
			, "pay:PayRedemptionF_i"	// update
			, "pay:PayRedemptionF_d"	// delete
			, ""						// flag column 명
			, ""						// key sql id
			, 0							// key 증가 값
			, "" 
			, 0 
			, "N"						// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_listDetail:U"	// inDs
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
	var sGrid;						// 그리드명
	var sSheetName = "Sheet1";		// 시트명
	var sFileName = "미환수 내역";	// 파일명
  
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
 * 상세조회 콜백
 */
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_listDetail);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
		return;
	}
	
	comSys.showMsg("I0004", "I");
    fn_search();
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
		sDeptCd = fv_deptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, nDataset:Dataset, nCode, nName) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I" || actType == "S") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			if(actType == "I"){
				nDataset.setColumn(0, nCode, rtn[0]);
				nDataset.setColumn(0, nName, rtn[1]);
			}else{
				div_search.edt_sawon_cd.value = rtn[0];
				div_search.edt_sawon_nm.value = rtn[1];
			}
		}
    } else {
		if(nCode == '사원코드'){
			div_search.edt_sawon_nm.value = "";
			div_search.edt_sawon_cd.value = "";
		}
		//nDataset.setColumn(0, nCode, "");
		//nDataset.setColumn(0, nName, "");
    }
}

/**
 * 상세 조회
 */
function fn_searchDetail() {
	var ds = ds_list;
	var row = ds.rowposition;
	
	fv_isDA = true;
	
	ds_listDetail.clearData();
	
	ds_inputD.clearData();
	ds_inputD.addRow();
	ds_inputD.setColumn(0,"구분","D"); // 마스터
	ds_inputD.setColumn(0,"본부코드",ds.getColumn(row,"미환수_본부코드"));
	ds_inputD.setColumn(0,"점포코드","");
	ds_inputD.setColumn(0,"종료일자",ds.getColumn(row,"미환수일자"));
	ds_inputD.setColumn(0,"사원코드",ds.getColumn(row,"사원코드"));
	
	if(row < 0) return;
	
	fsp_clear();
    fsp_addSearch("pay:PayRedemptionF_s2", false);
    // connect the server 
    fsp_callService(
        ""
        , ""
        , "ds_input=ds_inputD"				// inDs
        , "ds_listDetail=ds_output"	// outDs
        , "" // args
        , "fn_afterSearchDetail"
        , true
    );
}

/**
 * 상세 조회 - 사원전체
 */
function fn_searchDetailAll() {
	var sDate = Div00.cpcal_dsearchDay.getData();
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	var bcode = div_search.exOrg_dept.getData()[0].code;
	
	if(sCd_Dept == fv_deptCode){
        comSys.showMsg("사업단을 선택해주세요.","E","");
        return;
	}
	
	fv_isDA = false;
	
	ds_list.clearData();
	ds_listDetail.clearData();
	
	ds_inputD.clearData();
	ds_inputD.addRow();
	ds_inputD.setColumn(0,"구분","DA"); // 마스터
	ds_inputD.setColumn(0,"본부코드",bcode);
	ds_inputD.setColumn(0,"점포코드",sCd_Dept);
	ds_inputD.setColumn(0,"시작일자",sDate[0]);
	ds_inputD.setColumn(0,"종료일자",sDate[1]);
	
	fsp_clear();
    fsp_addSearch("pay:PayRedemptionF_s3", false);
    // connect the server 
    fsp_callService(
        ""
        , ""
        , "ds_input=ds_inputD"				// inDs
        , "ds_listDetail=ds_output"	// outDs
        , "" // args
        , "fn_afterSearchDetail"
        , true
    );
}

/**
 * 입력 값 셋팅
 */
function fn_setInputVal(sGbn) {
	var nRow, nCode, nName, nSaveGbn;

	if(sGbn == "i") {
		nRow = ds_list.rowposition;
		nCode = ds_list.getColumn(nRow, "사원코드");
		nName = ds_list.getColumn(nRow, "사원명");
	
		if(ds_list.rowcount == 0) {
			comSys.showMsg("추가하려는 데이터가 없습니다. 먼저 검색해주세요.", "I");
			return;
		}
	} else {
		nCode = "";
		nName = "";
		nSaveGbn = "";
	
		ds_listDetail.clearData();
		ds_list.clearData();
	} // End of if-else

	// var nAddRow = ds_listDetail.addRow();
	var nAddRow = ds_listDetail.insertRow(0);

	ds_listDetail.setColumn(nAddRow, "미환수일자",today);
	ds_listDetail.setColumn(nAddRow, "사원코드",nCode);
	ds_listDetail.setColumn(nAddRow, "사원명",nName);
	ds_listDetail.setColumn(nAddRow, "환수금액",0);
	ds_listDetail.setColumn(nAddRow, "미환수_본부코드",fv_bonbuCode); // 2020-03-05 추가
}

/**
 * 상세조회 - 전체사원조회 여부에 따른 컴포넌트 활성화여부
 * @param isDA {boolean} true:활성화,false:비활성화
*/
function fn_setDtiComp(){
    if(!fv_isDA){
        comSys.showMsg("전체사원조회일때는 사용할 수 없습니다.","E","");
    }
    
    return fv_isDA;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("S", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 리스트 클릭 시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchDetail();
}


// 신규사원추가
function Div00_btn_addSawon_onclick(obj:Button,  e:ClickEventInfo) {
	if(!fn_setDtiComp()){
        return;
	}
	
	fn_setInputVal("n");
}

// 행추가
function Div00_btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	if(!fn_setDtiComp()){
        return;
	}
	
	fn_setInputVal("i");
}

// 행삭제
function Div00_btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	if(!fn_setDtiComp()){
        return;
	}
	
	ds_listDetail.deleteRow(ds_listDetail.rowposition);
}


// 상세 사원 찾기
function Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(tooltip == "사원찾기") {
		fn_schSawon("I", ds_listDetail, "사원코드", "사원명");
	}
}


// Dataset position 변경 시
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail();
}

// Dataset 레코드 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// Dataset 레코드 변경 시
function ds_listDetail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 상세리스트-사원전체조회
function Div00_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_searchDetailAll();
}

// 상세조회-엑셀다운로드
function Div00_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		return;
	}
	
	// comSys.exportExcel2(Div00.exGrid01, "미환수현황_건별", "미환수현황_건별");   
	comSys.exportExcel2(grd_ex, "미환수현황_건별", "미환수현황_건별");   
}
