/********************************************************************************
 * Name			: BusinessDay_saeobdan.xfdl
 * Title		: 영업일보_사업단
 * Desc			: 영업일보_사업단
 * 작성자		: K.J.G
 * 작성일		: 2020.01.23
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;

var programID 		= parent.pv_menuId;
var fv_NO_EMP      = gv_userId;	 // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  = gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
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
		{code:"IS139" ,dsName:"ds_IS139_2",  targetObj:exGrid01,bindcolumn:"계약상태",edit:false}  
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
		//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
// 		,{code:"IS01",dsName:"ds_insureCode00",targetObj:Tab00.tabpage1.Combo17}	// 원수사..생손보포함해서..
// 		,{code:"IS01",dsName:"ds_insureCode01",targetObj:Tab00.tabpage2.Combo17}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);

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
	
	div_search.cp_periodConDate.setData([today, today]);
//	div_search.cbo_recordStand.index = 0;
    
// 	// 리스트 화면에서 받아온 아규먼트 정보
// 	try {
// 		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
// 	} catch(ex) {}

	//로그인한 조직권한에따라 최초에 조회기준 설정
	switch(gv_orgAuthCode) {
		case "00" : // 전체
			div_search.Radio01.value = "A";
			break;
			
		case "01" : // 사업단
			div_search.Radio01.value = "B";
			break;
			
		case "02" :  // 본부
			div_search.Radio01.value = "C";
			break;
			
		case "04":  // 지점
			div_search.Radio01.value = "D";
			break;
			
  		case "05" :  // 센터
 			div_search.Radio01.value = "E";
  			break;
  			
  		case "06" :  // 팀
  			div_search.Radio01.value = "F";
 			break;
			
		case "99" :  // 설계사
			div_search.Radio01.value = "F";
			break;
		default :;
	}
	
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_schRecruitFP.enable = true;
        div_search.btn_initRecruitFP.enable = true;
       // div_search.edt_recruitFP_nm.enable = true;
        
	} else {
        div_search.btn_schRecruitFP.enable = false;
        div_search.btn_initRecruitFP.enable = false;
       // div_search.edt_recruitFP_nm.enable = false;
	}

	//FP일경우 신청인fp 고정
	if(gv_orgAuthCode == '99'){
		div_search.edt_recruitFP_cd.value = fv_NO_EMP;
		div_search.edt_recruitFP_nm.value = fv_NM_KORNAME;
		div_search.btn_schRecruitFP.visible = false;
		div_search.btn_initRecruitFP.visible = false;
		div_search.Radio01.enable=false;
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
	var aData = div_search.exOrg_dept.getData(); //조회 조직
	var idx = 0;  //조직레벨 index

	var sDate		= div_search.cp_periodConDate.getData()[0];//시작일
	var eDate		= div_search.cp_periodConDate.getData()[1];//종료일
	var leadGbn		= comSys.transNullToEmpty(div_search.CheckBox00.value); //납방
	var contGbn		= comSys.transNullToEmpty(div_search.Radio00.value); //계약구분
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio02.value); //보험사구분
	var insureCD	= comSys.transNullToEmpty(div_search.cbo_insure.value); //보험사코드
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_recruitFP_cd.value); //사원코드
	
    if(leadGbn == true){
		leadGbn = '월납';
    } else {
		leadGbn = '';
    }

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input.setColumn(nRow, "시작일",		sDate);
	ds_input.setColumn(nRow, "종료일",		eDate);
	ds_input.setColumn(nRow, "점포코드",	sCd_Dept); 
	
	ds_input.setColumn(nRow, "사원코드",	sawonCD);
	ds_input.setColumn(nRow, "구분",		contGbn);
	ds_input.setColumn(nRow, "보험사구분",	insureGbn);
	ds_input.setColumn(nRow, "보험사코드",	insureCD);
	ds_input.setColumn(nRow, "납방",		leadGbn);
	
	//조회 조직에 따라 조직레벨 셋팅
	for(var i=0; i<aData.length; i++)
	{
		if(Base.isEmpty(aData[i].code))
		{
			if(i==0) break;
			
			idx = i-1;
			break;
		}
	}// end of for
	
	if(idx > div_search.Radio01.index){
		div_search.Radio01.index = idx;
	}else{
		idx = div_search.Radio01.index;
	}
	
	fn_setFilter(idx)
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:BusinessDay_saeobdan_s3", false);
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
	comSys.exportExcel2(exGrid00, "영업일보(인별,조직)", "영업일보(인별,조직)", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
  ds_list.rowposition = -1;
	//sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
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
	var sDate		= div_search.cp_periodConDate.getData()[0];//시작일
	var eDate		= div_search.cp_periodConDate.getData()[1];//종료일
	var leadGbn		= comSys.transNullToEmpty(div_search.CheckBox00.value); //납방
	var contGbn		= comSys.transNullToEmpty(div_search.Radio00.value); //계약구분
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio02.value); //보험사구분
	var insureCD	= comSys.transNullToEmpty(div_search.cbo_insure.value); //보험사코드
	var sawonCD		= ds_list.getColumn(ds_list.rowposition, "사원코드"); //사원코드
	var DeptCD		= ds_list.getColumn(ds_list.rowposition, "점포코드"); //점포코드

    if(leadGbn == true){
		leadGbn = '월납';
    } else {
		leadGbn = '';
    }
    
	if(gv_orgAuthCode == '99'){
		sawonCD = gv_userId;
    }

   	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input2.setColumn(nRow, "시작일",		sDate);
	ds_input2.setColumn(nRow, "종료일",		eDate);
	ds_input2.setColumn(nRow, "점포코드",	DeptCD);
	ds_input2.setColumn(nRow, "사원코드",	sawonCD);
	ds_input2.setColumn(nRow, "구분",		contGbn);
	ds_input2.setColumn(nRow, "보험사구분",	insureGbn);
	ds_input2.setColumn(nRow, "보험사코드",	insureCD);
	ds_input2.setColumn(nRow, "납방",		leadGbn);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:BusinessDay_saeobdan_s_dt", false);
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

/**
* 조회조건 보험사구분 설정
*/
function Tab00_tabpage3_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}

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
  

function div_search_Radio01_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fn_setFilter(obj.index);
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
//	var tIdx = Tab00.tabindex;
   
    //fnc_SupChk(); // suppress 사용여부 체크...
    
    ds_detail.clearData();
    
    
	switch(idx) {
		case 0 : // 사업단별
			ds_list.filterstr = "순서4 <= 1";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 0);
			exGrid00.setFormatColProperty(2, "size", 0);
			exGrid00.setFormatColProperty(3, "size", 0); 
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0); 
			ds_list.rowposition=-1;
			break;
			
		case 1 : // 본부별 
			ds_list.filterstr = "순서4 <= 2";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 0);
			exGrid00.setFormatColProperty(3, "size", 0); 
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0); 
			ds_list.rowposition=-1;
			break;
			
		case 2 :  // 지점별 
			ds_list.filterstr = "순서4 <= 3";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 0); 
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0); 
			ds_list.rowposition=-1;
			break;
			
		case 3 :  // 센터별 
			ds_list.filterstr = "순서4 <= 4";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 100); 
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0); 
			ds_list.rowposition=-1;
			break;
			
		case 4 :  // 팀별 
			ds_list.filterstr = "순서4 <= 5";
			exGrid00.setFormatColProperty(0, "size", 80);
			exGrid00.setFormatColProperty(1, "size", 80);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 100); 
			exGrid00.setFormatColProperty(4, "size", 100);
			exGrid00.setFormatColProperty(5, "size", 0); 
			break;
			
		case 5 :  // 설계별 
			ds_list.filterstr = "순서4 <= 10";
			exGrid00.setFormatColProperty(0, "size", 75);
			exGrid00.setFormatColProperty(1, "size", 80);
			exGrid00.setFormatColProperty(2, "size", 75);
			exGrid00.setFormatColProperty(3, "size", 80); 
			exGrid00.setFormatColProperty(4, "size", 80);
			exGrid00.setFormatColProperty(5, "size", 100); 
			ds_list.rowposition=-1;
			break;
			
		default :
			ds_list.filterstr = "";
			break;
	}
	
	//sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}
function div_search_Radio01_canitemchange(obj:Radio, e:ItemChangeEventInfo)
{
	var aData = div_search.exOrg_dept.getData(); //조회 조직
	var idx = 0;  //조직레벨 index
	var cur_idx = e.postindex;


	//조회 조직에 따라 조직레벨 셋팅
	for(var i=0; i<aData.length; i++)
	{
		if(Base.isEmpty(aData[i].code))
		{
			if(i==0) break;
			
			idx = i-1;
			break;
		}
	}
	
	if(cur_idx < idx)
	{
		comSys.showMsg("조회 조직보다 상위의 조직레벨은 선택 불가합니다.","W");
		return false;
	}
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(exGrid01, "영업일보(인별,조직)-상세", "영업일보(인별,조직)-상세", false);
}

function fn_csv(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
		var ds;
		
		if (obj.name == 'btn_CSV'){
			ds = ds_list;
		}
		else {
			ds = ds_detail;
		}
		var formTitle = form.titletext;
		gfn_excel_down_csv(formTitle,ds);
	}
}
