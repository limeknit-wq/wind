/********************************************************************************
 * Name			: PayTotalCalcPgm.xfdl
 * Title		: 총지급수수료계산
 * Desc			: 총지급수수료계산
 * 작성자		: B.S.H
 * 작성일		: 2019.05.07
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 2;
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
	//div_search.cp_periodMonthCal.setData([bToday, bToday]);							// 업적년월 값 초기 설정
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
	var nSDate		= div_search.cp_periodMonthCal.getData()[0];
	var nEate		= div_search.cp_periodMonthCal.getData()[1];
	var nDeptCD		= fn_ogranLastVal(); // 선택한 최종조직코드
	var nAuth		= gv_orgAuth;
	
 	ds_input.setColumn(0,"시작지급년월",nSDate);
 	ds_input.setColumn(0,"종료지급년월",nEate);
 	ds_input.setColumn(0,"점포코드",nDeptCD); 	
 	//ds_input.setColumn(0,"사원코드",sSawonCd); 	//사원코드 binding 	
 	ds_input.setColumn(0,"작업자",fv_sNoEmp);
 	ds_input.setColumn(0,"권한",nAuth);
 		
	fsp_clear();
	fsp_addSearch("pay:PayGrpListF_S", false);
	
	// connect the server 
	fsp_callService(
		  ""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""                    // args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 상세조회
 */ 
function fn_search_detail() {
	var nSDate		= div_search.cp_periodMonthCal.getData()[0];
	var nEate		= div_search.cp_periodMonthCal.getData()[1];
	var nDeptCD		= fn_ogranLastVal(); // 선택한 최종조직코드
	var nAuth		= gv_orgAuth;
	
 	ds_input.setColumn(0,"시작지급년월",nSDate);
 	ds_input.setColumn(0,"종료지급년월",nEate);
 	ds_input.setColumn(0,"점포코드",nDeptCD); 	
 	//ds_input.setColumn(0,"사원코드",sSawonCd); 	//사원코드 binding 	
 	ds_input.setColumn(0,"작업자",fv_sNoEmp);
 		
	fsp_clear();
	fsp_addSearch("pay:PayTotalCalcPgm_S", false);
	
	// connect the server 
	fsp_callService(
		  ""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""                    // args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 수수료계산 호출
 */
function fn_InsaBnsCalc() {
	
	var nEDate		  = div_search.cp_periodMonthCal.getData()[1]; //종료년월
	
 	ds_inputCalc.setColumn(0,"지급년월",nEDate);
 	ds_inputCalc.setColumn(0,"수수료집계구분","99"); 	  //총지급수수료계산값(고정)
 	ds_inputCalc.setColumn(0,"수수료코드","");
 	ds_inputCalc.setColumn(0,"보험사코드","");   //보험사코드(메트라이프생명 고정)

	fsp_clear();
	fsp_addSingle("10.metlife/pay:PayTotalCalcPgm_Calc_I", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_inputCalc"	// inDs
		, ""	                // outDs
		, ""                    // args
		, "fn_afterCalc"        // 데이터셋 후처리..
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
	var sGrid       = "exGrid00";		// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "총지급수수료계산";	// 파일명
	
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

/**
 * 계산 콜백
 */
function fn_afterCalc(ErrorCode, ErrorMsg) {

 // trace("ErrorCode====>"+ErrorCode);
	if(ErrorCode >= 0) {
		comSys.showMsg("총지급수수료 계산 작업이 완료되었습니다.","I");	 
		return;
	} else {
	    comSys.showMsg("E0002", "W", ["수수료계산"]);	    
		return;
	}
}

/**
 * 데이터다운로드 콜백
 */
function fn_afterExcel(ErrorCode, ErrorMsg) 
{
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
	
	var sGrid       = exGrid01;	// 그리드명
	var sSheetName	= "Sheet1";		// 시트명
	var sFileName	= "총지급수수료계산";	// 파일명
	
 	exGrid01.createFormat();// 조회해온 데이터 그리드에 생성
 	
	exGrid01.setCellProperty("body",0, "displaytype", "date");		// 지급년월
	exGrid01.setCellProperty("body",0, "mask", "yyyy-MM");			
	exGrid01.setCellProperty("body",0, "calendardisplaynulltype", "none");			
	exGrid01.setCellProperty("body",0, "align", "center");
	exGrid01.setCellProperty("body",1, "displaytype", "text");		// 사원코드
	exGrid01.setCellProperty("body",2, "displaytype", "text");		// MetCode
	exGrid01.setCellProperty("body",3, "displaytype", "text");		// 사원명
	exGrid01.setCellProperty("body",4, "displaytype", "text");		// 본부명
	exGrid01.setCellProperty("body",5, "displaytype", "text");		// 지점명
	exGrid01.setCellProperty("body",6, "displaytype", "text");		// 팀명
	exGrid01.setCellProperty("body",7, "displaytype", "text");		// 직급명
	exGrid01.setCellProperty("body",8, "displaytype", "text");		// 직책명
	exGrid01.setCellProperty("body",9, "displaytype", "date"); 		// 위촉일자
	exGrid01.setCellProperty("body",9, "calendardisplaynulltype", "none"); 		
	exGrid01.setCellProperty("body",9, "align", "center"); 		
	exGrid01.setCellProperty("body",10, "displaytype", "date"); 	// 해촉일자
	exGrid01.setCellProperty("body",10, "calendardisplaynulltype", "none"); 		
	exGrid01.setCellProperty("body",10, "align", "center"); 	
	
	exGrid01.setCellProperty("body",11, "displaytype", "text");		// 위촉차월수
	exGrid01.setCellProperty("body",12, "displaytype", "number");	// 재직구분명
	
	exGrid01.setCellProperty("body",13, "displaytype", "text");		// 분급대상자
	exGrid01.setCellProperty("body",14, "displaytype", "text");		// 갱신불가자
	exGrid01.setCellProperty("body",15, "displaytype", "text");		// 증액불가자
	exGrid01.setCellProperty("body",16, "displaytype", "text");		// 갱신거부자
	exGrid01.setCellProperty("body",17, "displaytype", "text");		// 증액거부자
	exGrid01.setCellProperty("body",18, "displaytype", "text");		// SS대상자
	exGrid01.setCellProperty("body",19, "displaytype", "text");		// SSPLUS대상자
	
	exGrid01.setCellProperty("head",20, "displaytype", "number");	// 금월수당계
	exGrid01.setCellProperty("head",20, "align"		 , "right");	
	
	exGrid01.setCellProperty("body",21, "displaytype", "number");	// 당월수입금액
	exGrid01.setCellProperty("head",21, "align"		 , "right");	
	exGrid01.setCellProperty("body",22, "displaytype", "number");	// 소득금액
	exGrid01.setCellProperty("head",22, "align"		 , "right");	
	exGrid01.setCellProperty("body",23, "displaytype", "number");	// 세전지급액
	exGrid01.setCellProperty("head",23, "align"		 , "right");	
	exGrid01.setCellProperty("body",24, "displaytype", "number");	// 소득세
	exGrid01.setCellProperty("head",24, "align"		 , "right");	
	exGrid01.setCellProperty("body",25, "displaytype", "number");	// 주민세
	exGrid01.setCellProperty("head",25, "align"		 , "right");	
	exGrid01.setCellProperty("body",26, "displaytype", "number");	// 세금계
	exGrid01.setCellProperty("head",26, "align"		 , "right");	
	exGrid01.setCellProperty("body",27, "displaytype", "number");	// 전월미환수합계
	exGrid01.setCellProperty("head",27, "align"		 , "right");	
	exGrid01.setCellProperty("body",28, "displaytype", "number");	// 당월환수금액
	exGrid01.setCellProperty("head",28, "align"		 , "right");	
	exGrid01.setCellProperty("body",29, "displaytype", "number");	// 실지급액
	exGrid01.setCellProperty("head",29, "align"		 , "right");	

	exGrid01.setCellProperty("body",30, "displaytype", "number");	// 실이체지급액
	exGrid01.setCellProperty("head",30, "align"		 , "right");	
	
	exGrid01.setCellProperty("body",31, "displaytype", "number");	// 채권압류액
	exGrid01.setCellProperty("head",31, "align"		 , "right");	
		
	var nCount = exGrid01.getCellCount("Head"); //그리드 Head카운트
	var i = 32; //채권압류 이후 그리드인덱스
	for(var i = 12; i < nCount-1; i++) {		
		exGrid01.setCellProperty("body", i, "displaytype", "number");
		exGrid01.setCellProperty("body", i, "align", "right");		
	}
		
	comSys.exportExcel2(sGrid, sFileName, sSheetName,false); //액셀다운로드
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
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
 * 검색 월 설정
 */
function fn_setMonth(nMonth) {
	var setMonth = Base.date.addMonth(today, nMonth);
	
	div_search.cp_periodMonthCal.setData([setMonth, setMonth]);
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


// 수금사원 찾기
function div_search_btn_schSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 수금사원 초기화
function div_search_btn_initSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{	
	var nSDate		= div_search.cp_periodMonthCal.getData()[0];
	var nEate		= div_search.cp_periodMonthCal.getData()[1];
	var sSawonCd	= div_search.edt_sw_cd.value;
	var nDeptCD		= fn_ogranLastVal(); // 선택한 최종조직코드
	
	
	var StartYYYY = nSDate.substring(0,4);
	var StartMM   = nSDate.substring(4,6);
	
	var EndYYYY = nEate.substring(0,4);
	var EndMM 	= nEate.substring(4,6);
	
	if(!comSys.showMsg("지급년월 : "+StartYYYY+"."+StartMM+" 부터 "+EndYYYY+"."+EndMM+" 까지 조회데이터 엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		return;
	}
	
 	ds_input.setColumn(0,"시작지급년월",nSDate);
 	ds_input.setColumn(0,"종료지급년월",nEate);
 	ds_input.setColumn(0,"점포코드",nDeptCD); 	
 	ds_input.setColumn(0,"사원코드",sSawonCd);
 		
 		
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
	 		
	 		
	fsp_clear();
	fsp_addSearch("10.metlife/pay:PayTotalCalcPgm_excel", false);
	
	// connect the server 
	fsp_callService(
		  ""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_excel=ds_output"	// outDs
		, ""                    // args
		, "fn_afterExcel"
		, true
	);
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);	
}

function div_search_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	var nEDate		  = div_search.cp_periodMonthCal.getData()[1]; //종료년월
	var CalcMsg = "["+nEDate.substring(0, 4) + "년 " + nEDate.substring(4, 6)+"월] 총지급수수료";
		CalcMsg += " 계산을 하시겠습니까?";
	
    if(comSys.showMsg(CalcMsg, "Q")) { 
	   fn_InsaBnsCalc();
	}
    else {
        comSys.showMsg("[총지급수수료 계산] 작업을 취소하셨습니다.","I");        
        return;    
    }	
}
