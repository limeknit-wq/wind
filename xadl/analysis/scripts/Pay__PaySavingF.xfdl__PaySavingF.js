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
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if(sCd_Dept == fv_deptCode){
        comSys.showMsg("사업단을 선택해주세요.","E","");
        return;
	}
	
	ds_listDetail.deleteAll();
	
	fsp_clear();
	fsp_addSearch("pay:PaySavingF_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"		// outDs
		, "종료일자="	+ sDate		// args 
		  + " 점포코드="	+ sCd_Dept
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
			"pay:PaySavingF_i"		// insert
			, "pay:PaySavingF_i"	// update
			, "pay:PaySavingF_d"	// delete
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
	var sFileName = "적립금 내역";	// 파일명
  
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
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nCode, rtn[0]);
			nDataset.setColumn(0, nName, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nCode, "");
		nDataset.setColumn(0, nName, "");
    }
}

/**
 * 상세 조회
 */
function fn_searchDetail() {
	var nRow		= ds_list.rowposition;
	var sawonCode	= ds_list.getColumn(nRow, "사원코드");
	var savingGbn	= ds_list.getColumn(nRow, "적립구분");
	
	if(nRow > -1) {
        fv_isDA = true;
	
		fsp_clear();
		fsp_addSearch("pay:PaySavingF_s2", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_listDetail=ds_output"	// outDs
			, "사원코드="	+ sawonCode
			  + " 적립구분="	+ savingGbn	// args
			, "fn_afterSearchDetail"
			, true
		);
	}
}

/**
 * 입력 값 셋팅
 */
function fn_setInputVal(sGbn) {
	var nRow, nCode, nName, nSaveGbn;

	if(sGbn == "i") {
		nRow		= ds_list.rowposition;
		nCode		= ds_list.getColumn(nRow, "사원코드");
		nName		= ds_list.getColumn(nRow, "사원명");
		nSaveGbn	= ds_list.getColumn(nRow, "적립구분");
	
		if(ds_list.rowcount == 0) {
			comSys.showMsg("추가하려는 데이터가 없습니다. 먼저 검색해주세요.", "I");
			return;
		}
	} else {
		nCode		= "";
		nName		= "";
		nSaveGbn	= "";
	
		ds_listDetail.clearData();
		ds_listDetail.deleteAll();
		
		ds_list.clearData();
		ds_list.deleteAll();
	}

	// var nAddRow = ds_listDetail.addRow();
	var nAddRow = ds_listDetail.insertRow(0);
	
	if ( nSaveGbn == "" ) nSaveGbn = "적립";

	ds_listDetail.setColumn(nAddRow, "적립일자",		today);
	ds_listDetail.setColumn(nAddRow, "적립구분",		nSaveGbn);
	ds_listDetail.setColumn(nAddRow, "사원코드",		nCode);
	ds_listDetail.setColumn(nAddRow, "사원명",		nName);
	ds_listDetail.setColumn(nAddRow, "금액",			0);
	ds_listDetail.setColumn(nAddRow, "본부코드",fv_bonbuCode); // 2020-03-05 추가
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
	ds_inputD.setColumn(0,"구분","da"); // 마스터
	ds_inputD.setColumn(0,"본부코드",bcode);
	ds_inputD.setColumn(0,"점포코드",sCd_Dept);
	ds_inputD.setColumn(0,"시작일자",sDate[0]);
	ds_inputD.setColumn(0,"종료일자",sDate[1]);
	
	fsp_clear();
    fsp_addSearch("pay:PaySavingF_s3", false);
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
 * 상세조회 - 전체사원조회 여부에 따른 컴포넌트 활성화여부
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
	fn_schSawon("I", ds_input, "사원코드", "사원명");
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
	if(e.col == 4) {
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
	
	// comSys.exportExcel2(Div00.exGrid01, "적립금현황_건별", "적립금현황_건별");   
	comSys.exportExcel2(grd_dtiEX, "적립금현황_건별", "적립금현황_건별");   
}

/**
* 2020.06.10 손혜진 추가
* 적립금액, 적립구분 변경시 지급 -, 적립+ 처리
**/
function ds_listDetail_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(!(e.columnid == "적립구분" || e.columnid == "금액")) return;
	
	var gbn = obj.getColumn(e.row,"적립구분");
	var money =  obj.getColumn(e.row,"금액");
	
	if(gbn == "적립" && money < 0 || gbn == "지급" && money > 0){
		money = money*(-1);
		obj.setColumn(e.row,"금액",money);
	}
}
