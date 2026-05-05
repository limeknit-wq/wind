/********************************************************************************
 * Name			: NewContractSalesHumanRating.xfdl
 * Title		: 신계약 순위(인별)
 * Desc			: 신계약 순위(인별)
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.16
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드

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
		{code:"IS1422", dsName:"ds_newCtRank", targetObj:div_search.cbo_rank} // 순위조건
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	ds_input.setColumn(0,"생손보","");
	
	// 날짜 변수 셋팅
	today			= Base.date.getDate();											// 오늘날짜
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate		= bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today			= Base.date.addMonth(today, -2);								// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel;								// 콤보갯수변경
    
	div_search.cp_periodMonthCal.setData([bToday, bToday]);							// 업적년월 값 초기 설정
	
	//권한가져오기
    fnc_getComboData();
}            

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 조회
 */ 
 function fn_search()
{	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if (sCd_Dept == "" && gv_orgAuthCode == "00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	//조회년월(시작,종료)
	var nSDate	= div_search.cp_periodMonthCal.getData()[0];
	var nEDate	= div_search.cp_periodMonthCal.getData()[1];
	var sawonCd	= comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"시작년월",nSDate);
	ds_input.setColumn(0,"종료년월",nEDate); 
	ds_input.setColumn(0,"사원코드",sawonCd);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:NewContractSalesQFP_01_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, ""// args
		, "fn_afterSearch"
		, true
	);
}          

 /**
 * 출력
 */

function fn_print()
{
	//this. print(false);
}

 /**
 * 엑셀
 */

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
 
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition=-1;
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "직책명",		rtn[35]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[26]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i=0; i<aData.length; i++)
	{
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd ==''){
		sDeptCd = '0000000001';  /// 회사전체...
		//comSys.showMsg("E0002","W",["조직을 선택하세요"]);
	}
	return sDeptCd;
}

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					,"구분=J2"	// args  
					,"" //---- 콜백
					,true);
						
     
}

 function ds_authority_onload(obj:Dataset, e:DSLoadEventInfo)
{
	ds_syAuth.insertRow(0)
	ds_syAuth.setColumn(0,"권한명","- 전체 -");	
    ds_syAuth.setColumn(0,"권한코드","");
    div_search.cbo_cdAuthority.index=0;
}

/**
 * 검색 월 설정
 */
function fn_setMonth(nMonth) {
	var setMonth = Base.date.addMonth(today, nMonth);
	
	div_search.cp_periodMonthCal.setData([setMonth, setMonth]);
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

// 당월
function div_search_btn_thisM_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(0);
}

// 전월
function div_search_btn_prevM_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-1);
}

// 전전월
function div_search_btn_prev2M_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-2);
}