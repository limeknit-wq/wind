/********************************************************************************
 * Name			: IncomeCarContractPgm.xfdl
 * Title		: 자동차수수료 건별조회
 * Desc			: 자동차수수료 건별조회
 * 작성자		: JM,Oh
 * 작성일		: 2016.11.16
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode = "0000000001"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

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
	
	// 공통코드 설정
	var param = [
		{code:"IS01",	dsName:"ds_insure",	selecttype:"A", targetObj:div_search.cbo_insure}			// 보험사
		,{code:"OG25",	dsName:"ds_org",	selecttype:"A", targetObj:div_search.cbo_cdAuthority}	// 조직
	];
	
	// 공통코드 가져오기
	gfn_comCode2(param);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;		// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();				// 조직콤포넌트 초기화
	
	// 보험사코드 구분 필터 처리
	ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == 'N'");
	
	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	var bToday2 = Base.date.addMonth(today, 1);	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday2.substring(0, 6) + Base.date.getLastDayOfMonth(bToday2);	// 1개월 전의 마지막날
	
	// 검색 조건 날짜 기본 셋팅
	div_search.cp_monthCal.setData(bToday);
	div_search.cp_periodReceiptDate.setData([bFirstDate, bLastDate]);
	div_search.cp_periodReceiptDate.setNullValue("A");
    
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
	
	//Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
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
/* FORM 공통 FUNCTION 영역 시작 */
/**
 * 사용자정보 조회
 */ 
function fn_search() {
	var sCd_Dept = "";
	
	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	fv_schArg = "매칭여부=" + div_search.rdo_match.value;
	
	ds_input.setColumn(0, "점포코드",		sCd_Dept);
	ds_input.setColumn(0, "업적년월",		div_search.cp_monthCal.getData());
	ds_input.setColumn(0, "영수시작일자",	div_search.cp_periodReceiptDate.getData()[0]);
	ds_input.setColumn(0, "영수종료일자",	div_search.cp_periodReceiptDate.getData()[1]);
	
	fsp_clear();
	fsp_addSearch("pay:CarContractUpload_pay_s3", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_list"	// outDs
		, fv_schArg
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
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() { 
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(grd_conCarKeepList, "","자동차수수료건별리스트",false);   
	}
	
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
// 조회 Callback
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
	
	return sDeptCd;
}


// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
		ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
	}
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(ds_input.rowposition, inputCD, "");
	ds_input.setColumn(ds_input.rowposition, inputNM, "");
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 모집인 검색
function Tab00_tabpage2_div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("모집인사원코드", "모집인사원명");
}

// 모집인 조회 입력 초기화
function Tab00_tabpage2_div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("모집인사원코드", "모집인사원명");
}


// Dataset 변경 시
function ds_carList_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = grd_conCarKeepList; 
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function fn_new(obj:Button,  e:ClickEventInfo)
{
	var woldo = div_search.cp_monthCal.getData();
	var oArgs = {woldo:woldo};
	var rtn = comSys.openPopup("Pay::IncomeCarContractPgm_p01.xfdl", "IncomeCarContractPgm", oArgs);
}

function fn_delete(obj:Button,  e:ClickEventInfo)
{
	
}
