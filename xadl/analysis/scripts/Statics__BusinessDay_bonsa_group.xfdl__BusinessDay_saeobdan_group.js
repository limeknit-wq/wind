/********************************************************************************
 * Name			: BusinessDay_bonsa_group.xfdl
 * Title		: 영업일보_사업단_조직별
 * Desc			: 영업일보_사업단_조직별
 * 작성자		: K.J.G
 * 작성일		: 2020.01.23
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;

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
		{code:"IS01",	dsName:"ds_insure",			selecttype:"A",	targetObj:div_search.cbo_insure}		// 보험사
		,{code:"IS139" ,dsName:"ds_IS139_2",  						targetObj:exGrid01,bindcolumn:"계약상태",edit:false}
	];
		
	//공통코드 가져오기
	gfn_comCode(param);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 조회 조건 날짜 셋팅
	today = Base.date.getDate();
	firstDate = Base.date.getFirstDate(today);
	
	bToday = Base.date.addMonth(today, -1);
	bFirstDate = Base.date.getFirstDate(bToday);
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);
	
	aToday = Base.date.addMonth(today, 1);
	
// 	fv_fspName = "ReceiveContractPeriodPerMonth";
// 	
// 	fv_targetDs = ds_list;
// 	fv_targetDsTxt = "ds_list";
// 	fv_targetCntTxt = sta_gridListCnt1;
// 	fv_targetGrd = grd_list;
	
	div_search.cp_periodConDate.setData([firstDate, today]);
//	div_search.cbo_recordStand.index = 0;
    
// 	// 리스트 화면에서 받아온 아규먼트 정보
// 	try {
// 		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
// 	} catch(ex) {}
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
 * 사용자정보 조회
 */ 
function fn_search() {
	
	ds_input.clearData();
	exGrid00.clear();
	ds_list.clearData();
	ds_detail.clearData();
	
	var nRow 		= ds_input.addRow();
	var sCd_Dept 	= "";
	var BusinessCD	= div_search.exOrg_dept.getData()[0].code; //사업단 코드
	var BonBuCD		= div_search.exOrg_dept.getData()[1].code; //본부 코드
	var JijeomCD	= div_search.exOrg_dept.getData()[2].code; //지점 코드
	var CenterCD	= div_search.exOrg_dept.getData()[3].code; //센터 코드
//	var TimCD		= div_search.exOrg_dept.getData()[4].code; //팀 코드
	var sDate		= div_search.cp_periodConDate.getData()[0];//시작일
	var eDate		= div_search.cp_periodConDate.getData()[1];//종료일
	var leadGbn		= comSys.transNullToEmpty(div_search.CheckBox00.value); //납방
	var contGbn		= comSys.transNullToEmpty(div_search.Radio00.value); //계약구분
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio02.value); //보험사구분
	var insureCD	= comSys.transNullToEmpty(div_search.cbo_insure.value); //보험사코드
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_recruitFP_cd.value); //사원코드
	var level		= comSys.transNullToEmpty(div_search.Radio01.value); //조직레벨
	
    if(leadGbn == true){
		leadGbn = '월납';
    } else {
		leadGbn = '';
    }

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input.setColumn(nRow, "시작일",		sDate);
	ds_input.setColumn(nRow, "종료일",		eDate);
	ds_input.setColumn(nRow, "사업단코드",	BusinessCD);
	ds_input.setColumn(nRow, "본부코드",	BonBuCD);
	ds_input.setColumn(nRow, "지점코드",	JijeomCD);
	ds_input.setColumn(nRow, "센터코드",	CenterCD);
	//ds_input.setColumn(0, "팀코드",		TimCD);
	ds_input.setColumn(nRow, "사원코드",	sawonCD);
	ds_input.setColumn(nRow, "구분",		contGbn);
	ds_input.setColumn(nRow, "보험사구분",	insureGbn);
	ds_input.setColumn(nRow, "보험사코드",	insureCD);
	ds_input.setColumn(nRow, "납방",		leadGbn);
	ds_input.setColumn(nRow, "레벨",		level);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:BusinessDay_bonsa_group_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"	// outDs
		, ""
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
 * 신규 호출
 */
function fn_new() {
}

/**
 * 출력 호출
 */
function fn_print() {
	alert("출력");
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	comSys.exportExcel2(fv_targetGrd, "보유계약_유지율", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 조회 콜백
 */
function fn_afterSearch_DT(ErrorCode, ErrorMsg) {
	sta_gridListCnt2.text = comSys.getGridRowCntText(ds_detail);
}


// // 조직 선택 Callback
// function fn_ogranEvent() {
// 	var aData = div_search.exOrg_dept.getData();
// 
// 	var sDsColIdPx = "CD_DEPT";
// 	var sDsCplId;
// 	var sColIdx = "";
// 	
// 	for(var i = 0; i < fv_deptLevel; i++) {
// 		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
// 		sDsCplId = sDsColIdPx + sColIdx;
// 		ds_input.setColumn(0, sDsCplId, aData[i].code);
// 	}
// }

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

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(gbn,objDs:Dataset) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
    if(gbn == "G"){
		var nRow = objDs.rowposition;
		
		objDs.setColumn(nRow,"사원코드","");
		objDs.setColumn(nRow,"사원명","");
	}else{
		div_search.edt_recruitFP_cd.value = "";
		div_search.edt_recruitFP_nm.value = "";
	}
	
	if(!Base.isEmpty(rtn)) {
	
		if(gbn == "G"){
			objDs.setColumn(nRow,"사원코드",rtn[0]);
			objDs.setColumn(nRow,"사원명",rtn[1]);
		}else{
			div_search.edt_recruitFP_cd.value = rtn[0];
			div_search.edt_recruitFP_nm.value = rtn[1];
		}
		
	}
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset Onload
function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 디테일 조회
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	ds_input2.clearData();
	
	var nRow 		= ds_input2.addRow();
	var sCd_Dept 	= "";
	var BusinessCD	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사업단코드")); //사업단 코드
	var BonBuCD		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "본부코드")); //본부 코드
	var JijeomCD	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "지점코드")); //지점 코드
	var CenterCD	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "센터코드")); //센터 코드
//	var TimCD		= div_search.exOrg_dept.getData()[4].code; //팀 코드
	var sDate		= div_search.cp_periodConDate.getData()[0];//시작일
	var eDate		= div_search.cp_periodConDate.getData()[1];//종료일
	var leadGbn		= comSys.transNullToEmpty(div_search.CheckBox00.value); //납방
	var contGbn		= comSys.transNullToEmpty(div_search.Radio00.value); //계약구분
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio02.value); //보험사구분
	var insureCD	= comSys.transNullToEmpty(div_search.cbo_insure.value); //보험사코드
//	var sawonCD		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원코드")); //사원코드

    if(leadGbn == true){
		leadGbn = '월납';
    } else {
		leadGbn = '';
    }
    
    var bGbn = '';
    var bonbuGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,'본부명'));
    if (bonbuGbn == '사원코드_비매칭') {
		bGbn = 'N'
    }

   	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input2.setColumn(nRow, "시작일",		sDate);
	ds_input2.setColumn(nRow, "종료일",		eDate);
//	ds_input2.setColumn(nRow, "사원코드",	sawonCD);
	ds_input2.setColumn(nRow, "구분",		contGbn);
	ds_input2.setColumn(nRow, "보험사구분",	insureGbn);
	ds_input2.setColumn(nRow, "보험사코드",	insureCD);
	ds_input2.setColumn(nRow, "납방",		leadGbn);
	ds_input2.setColumn(nRow, "사업단코드",	BusinessCD);
	ds_input2.setColumn(nRow, "본부코드",	BonBuCD);
	ds_input2.setColumn(nRow, "지점코드",	JijeomCD);
	ds_input2.setColumn(nRow, "센터코드",	CenterCD);
	//ds_input2.setColumn(nRow, "팀코드",		TimCD);
	
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:BusinessDay_bonsa_group_s_dt", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input2"	// inDs
		, "ds_detail=ds_output"	// outDs
		, ""
		, "fn_afterSearch_DT"
		, true
	);
}

function div_search_CheckBox01_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	fnc_SupChk();
}

// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox01.value; // suppress 사용여부, 체크...엑셀받는용.
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i,"sup_사업단",tSupChk);
		ds_list.setColumn(i,"sup_본부",tSupChk);
		ds_list.setColumn(i,"sup_지점",tSupChk);
		ds_list.setColumn(i,"sup_센터",tSupChk);
	}
}

function Tab00_tabpage3_div_search_Radio02_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value;
	
	if (rdoVal == "L") {
		ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoVal + "'");
	} else if (rdoVal == "N") {
		ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoVal + "'");
	} else {
		ds_insure.filter("");
	}
	
	//Tab00.tabpage1.st_STitle00.text = "보험사";

}

//조회조건 사원찾기
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("S",null);
}

//조회조건 사원찾기 클리어
function div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_recruitFP_cd.value = "";
	div_search.edt_recruitFP_nm.value = "";
}
