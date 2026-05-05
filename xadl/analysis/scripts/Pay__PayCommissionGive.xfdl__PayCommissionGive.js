/********************************************************************************
 * Name			: PayCommissionGivePgm.xfdl
 * Title		: 커미션 지급
 * Desc			: 커미션 지급
 * 작성자		: B.S.H
 * 작성일		: 2019.04.16
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드
var fv_sNoEmp = gds_userInfo.getColumn(0,'NO_EMP');  //사원코드

// Target Dataset 및 Grid, Callback 함수 설정
var fv_Dataset, fv_Grid;

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// Target Dataset 및 Grid, Callback 함수 초기 지정
	fv_Dataset		= ds_list;	
	fv_Grid			= exGrid00;
		
	// 날짜 변수 셋팅
	today			= Base.date.getDate();											// 오늘날짜
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate		= bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today			= Base.date.addMonth(today, -2);								// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel;								// 콤보갯수변경
    
    //기본적으로 현재년월 셋팅
	//div_search.cp_monthCal00.setData(gv_LastMonth);  //전월
	
	div_search.cbo_JigubGbn.index = 1;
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
	var nSDate  = div_search.cp_monthCal00.getData();  // 지급년월
	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드
	var nAuth	= gv_orgAuth;
	
	var sSawonCd = comSys.transNullToEmpty(div_search.edt_sw_cd.value);
	var sDiffGbn = comSys.transNullToEmpty(chk_jeGbn.value);
	var sContractNo = comSys.transNullToEmpty(div_search.Edit00.value);
	var sJigubGbn = comSys.transNullToEmpty(div_search.cbo_JigubGbn.value); 
	
 	ds_input.setColumn(0,"지급년월",nSDate);
 	ds_input.setColumn(0,"조회구분","지급");
 	ds_input.setColumn(0,"점포코드",nDeptCD); 	
 	ds_input.setColumn(0,"사원코드",sSawonCd);
 	ds_input.setColumn(0,"보험사코드","ISR112"); 	//기본값 : 메트라이프(ISR112)
 	ds_input.setColumn(0,"상이자료조회",sDiffGbn); 	
 	ds_input.setColumn(0,"작업자",fv_sNoEmp);
 	ds_input.setColumn(0,"증권번호",sContractNo);
 	ds_input.setColumn(0,"지급구분",sJigubGbn);
 		
	fsp_clear();
	fsp_addSearch("10.metlife/pay:PayCommissionGivePgm_S", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""                    // args
		, "fn_afterSearch"      // 데이터셋 후처리..
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	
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
	var sGrid       = "exGrid00";	    // 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "커미션_부활/대체취소";	    // 파일명
	
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName,false);    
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
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

// 수금사원 찾기
function div_search_btn_schSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 수금사원 초기화
function div_search_btn_initSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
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

