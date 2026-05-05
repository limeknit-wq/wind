/********************************************************************************
 * Name			: PayEtcDeductPgm.xfdl
 * Title		: 예외처리[기타지급공제]등록
 * Desc			: 예외처리[기타지급공제]등록
 * 작성자		: B.S.H
 * 작성일		: 2019.05.04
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
var fv_TabGbn = 0; //탭 인덱스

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
	
	//공통코드 설정
	/*
	var param = [
		//{code:"IS01",	dsName:"ds_insure",	selecttype:"A", targetObj:div_search.cbo_insure}  // 보험사(검색영역)		
	];
	*/
		
	//공통코드 가져오기
	//gfn_comCode(param);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; // 콤보갯수변경
			
	//기본적으로 현재년월 셋팅.//////////////////////
    //div_search.cp_monthCal00.setData(gv_LastMonth);  //전월
    //cp_monthCal00.setData(gv_LastMonth);             //전월
    
    div_search.cbo_JigubGbn.index = 0;  //전체,지급공제,조서상선지급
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
    var sOutds;
    var sfspname;
	var sDate = div_search.cp_monthCal00.getData();
	var sSawonCd = comSys.transNullToEmpty(div_search.edt_sw_cd.value);
	var sWorkGbn = comSys.transNullToEmpty(div_search.cbo_JigubGbn.value); 
	
	if(fv_TabGbn == 1){  //시책금(업로드)
	   sWorkGbn = "시책금";
	}
	else if(fv_TabGbn == 2){  //시책물품_생손보(업로드)
	   sWorkGbn = "시책물품";
	}
		
	/*
	if(fv_TabGbn == 3){  //시책금(업로드)
	   sWorkGbn = "시책금";
	}
	else if(fv_TabGbn == 4){  //시책물품_생손보(업로드)
	   sWorkGbn = "시책물품";
	}
	*/
	
	ds_input.setColumn(0,"지급년월",sDate);
 	ds_input.setColumn(0,"사원코드",sSawonCd);
 	ds_input.setColumn(0,"작업구분",sWorkGbn);
    ds_input.setColumn(0,"등록사원코드",fv_sNoEmp);
    
	switch(fv_TabGbn){
		case "0":  //기타지급공제(총괄)
			sOutds = "ds_list=ds_output";
			sfspname = "10.metlife/pay:PayEtcDeductPgm_01_S";
			break;
        /*			
		case "1":  //기타공제(업로드)
			sOutds = "ds_list01=ds_output";
			sfspname = "10.metlife/pay:PayEtcDeductPgm_02_S";
			break;
		case "2":  //조서상선지급(업로드)
			sOutds = "ds_list02=ds_output";
			sfspname = "10.metlife/pay:PayEtcDeductPgm_03_S";
			break;
        */
		case "1":  //시책금상세(업로드)
			sOutds = "ds_list03=ds_output";
			sfspname = "10.metlife/pay:PayEtcDeductPgm_04_S";
			break;
		case "2":  //시책물품생손보(업로드)
			sOutds = "ds_list04=ds_output";
			sfspname = "10.metlife/pay:PayEtcDeductPgm_04_S";
			break;						
		default:;
	}
	    
		    
	fsp_clear();
	fsp_addSearch(sfspname, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, sOutds                // outDs
		, ""	                // args 
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
    var inDs = "";
    var sfspname01 = "";
    var sfspname02 = "";
    var sfspname03 = "";
    var InsMsg = "";
    var sMsgBigo = "";
    var sMonth = div_search.cp_monthCal00.getData();


    //기타지급공제총괄
    if(fv_TabGbn == 0){
       alert("[기타지급공제총괄]에서는 [저장] 할 수  없습니다.");
       return false;
    }
    /*
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(fv_TabGbn == 1){  //기타공제(업로드)
		if(!comSys.isDsUpdateChk(ds_list01)) {
			comSys.showMsg("I0010","I");
			return;
		}
		// 밸리데이션 체크
        if(!comValid.isValid(Tab00.tabpage2.exGrid01)) return;	
        
        ds_input.setColumn(0,"작업구분","기타공제");
        
        inDs = "ds_input=ds_input ds_input2=ds_list01:A ds_input2sum=ds_input";
        
        sfspname01 = "10.metlife/pay:PayEtcDeductPgm_02_D";
        sfspname02 = "10.metlife/pay:PayEtcDeductPgm_02_I";
        sfspname03 = "10.metlife/pay:PayEtcDeductPgm_02_SUM";  //작업구분=기타공제
        
        sMsgBigo = "예외처리(기타공제)";
    }
    
    else if(fv_TabGbn == 2) {  //조서상선지급(업로드)
		if(!comSys.isDsUpdateChk(ds_list02)) {
			comSys.showMsg("I0010","I");
			return;
		}    
		
		// 밸리데이션 체크
        if(!comValid.isValid(Tab00.tabpage3.exGrid02)) return;
        ds_input.setColumn(0,"작업구분","조서상선지급");
        
        inDs = "ds_input=ds_input ds_input3=ds_list02:A ds_input2sum=ds_input";
        
        sfspname01 = "10.metlife/pay:PayEtcDeductPgm_03_D";
        sfspname02 = "10.metlife/pay:PayEtcDeductPgm_03_I";
        sfspname03 = "10.metlife/pay:PayEtcDeductPgm_02_SUM";  //작업구분=조서상선지급
        
        sMsgBigo = "예외처리(조서상선지급)"
    }
    */
    else if(fv_TabGbn == 1) {  //시책금(업로드)
		if(!comSys.isDsUpdateChk(ds_list03)) {
			comSys.showMsg("I0010","I");
			return;
		}    
		
		// 밸리데이션 체크
        if(!comValid.isValid(Tab00.tabpage4.exGrid03)) return;
        ds_input.setColumn(0,"작업구분","시책금");
        
        //inDs = "ds_input=ds_input ds_input4=ds_list03:A";
        inDs = "ds_input=ds_input ds_input4=ds_list03:A ds_input4sum=ds_input";
        
        sfspname01 = "10.metlife/pay:PayEtcDeductPgm_04_D";
        sfspname02 = "10.metlife/pay:PayEtcDeductPgm_04_I";
        sfspname03 = "10.metlife/pay:PayEtcDeductPgm_04_SUM";  //작업구분=시책금
        
        sMsgBigo = "예외처리(시책금)"
    }
    
    else if(fv_TabGbn == 2) {  //시책물품_생손보(업로드)
		if(!comSys.isDsUpdateChk(ds_list04)) {
			comSys.showMsg("I0010","I");
			return;
		}    
		
		// 밸리데이션 체크
        if(!comValid.isValid(Tab00.tabpage5.exGrid04)) return;
        ds_input.setColumn(0,"작업구분","시책물품");
        
        //inDs = "ds_input=ds_input ds_input4=ds_list04:A";
        inDs = "ds_input=ds_input ds_input4=ds_list04:A ds_input4sum=ds_input";
        
        sfspname01 = "10.metlife/pay:PayEtcDeductPgm_04_D";
        sfspname02 = "10.metlife/pay:PayEtcDeductPgm_04_I";
        sfspname03 = "10.metlife/pay:PayEtcDeductPgm_04_SUM";  //작업구분=시책물품
        
        sMsgBigo = "예외처리(시책물품)"
    }
        
    InsMsg = "[ "+sMonth.substring(0, 4) + "년 " + sMonth.substring(4, 6);
    InsMsg += "월 ]의 [ " + sMsgBigo + " ] 데이터를 [저장] 하시겠습니까?";    	
	   
    // 저장 확인 메세지
    if(comSys.showMsg(InsMsg,"Q")) {
		fsp_clear();
		/*
		if (fv_TabGbn == 1 || fv_TabGbn == 2 ){
			fsp_addMulti(sfspname01); //1.기본자료 삭제		
			fsp_addMulti(sfspname02); //2.건별자료 저장
			fsp_addMulti(sfspname03); //3.건별자료 최종 결과 저장
		}
		*/
		if (fv_TabGbn == 1 || fv_TabGbn == 2 ){
			fsp_addMulti(sfspname01); //1.기본자료 삭제		
			fsp_addMulti(sfspname02); //2.건별자료 저장
			fsp_addMulti(sfspname03); //3.건별자료 최종 결과 저장
		}
		
		// 서버 호출			
		fsp_callService(
			""
			, ""
			, inDs		// inDs
			, ""		// outDs
			, ""        // args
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
	var sGrid;							// 그리드명
	var sSheetName = "Sheet1";			// 시트명
	var sFileName ="";              	// 파일명
  
    if(fv_TabGbn == "0") {  //기타지급공제(총괄)  
        sFileName = "기타지급공제(총괄)내역";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		    comSys.exportExcel2(Tab00.tabpage1.exGrid00, sFileName, sSheetName);   
	    } 
    } 
    /*
    else if(fv_TabGbn == "1") {  //기타공제(업로드)   
        sFileName = "예외처리[기타공제]내역";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		    comSys.exportExcel2(Tab00.tabpage2.exGrid01, sFileName, sSheetName);   
	    } 
    }
    else  if(fv_TabGbn == "2"){ //조서상선지급(업로드)
        sFileName = "조서상선지급(생보/손보)내역";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		    comSys.exportExcel2(Tab00.tabpage3.exGrid02, sFileName, sSheetName);   
	    } 
    }
    	*/
    else  if(fv_TabGbn == "1"){ //시책금상세(업로드)
        sFileName = "시책금상세내역";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		    comSys.exportExcel2(Tab00.tabpage4.exGrid03, sFileName, sSheetName);   
	    } 
    }
    else  if(fv_TabGbn == "2"){ //시책물품생손보(업로드)
        sFileName = "시책물품생손보내역";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		    comSys.exportExcel2(Tab00.tabpage5.exGrid04, sFileName, sSheetName);   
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
	switch(fv_TabGbn){
		case "0":  //기타지급공제(총괄)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			break;
		/*
		case "1":  //기타공제(업로드)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list01);
			break;
		case "2":  //조서상선지급(업로드)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list02);
			break;		
        */				
		case "1":  //시책금상세(업로드)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list03);
			break;
		case "2":  //시책물품생손보(업로드)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list04);
			break;						
		default:;
	}	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {

 // trace("ErrorCode====>"+ErrorCode);
	if(ErrorCode >= 0) {		
		comSys.showMsg("I0004","I");
		return;
	} else {
	    comSys.showMsg("E0002", "W", ["저장"]);
		//comSys.showMsg("I0004", "I");
		return;
		//fn_search();
	}
}

/**
 * 삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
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

/**
 * 사원 조회 팝업
 */
function fn_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		ds_input.setColumn(0, inputCD, rtn[0]);
		ds_input.setColumn(0, inputNM, rtn[1]);
	}
}

/**
 * 사원 검색 초기화
 */
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(0, inputCD, "");
	ds_input.setColumn(0, inputNM, "");
}


/**
 * 엑셀자료 업로드
 */
function fn_uploadExcel() {
    var Str_yymm = div_search.cp_monthCal00.getData();
	var sPath = comSys.fileDialog("LOAD", "", "");
	var bSucc = 0;
	var i = 0;
	
    if(sPath == "") {
		return false;
    }
    	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    /*        
    if(fv_TabGbn == "1") {  //기타공제(업로드)     
		Tab00.tabpage2.exGrid01.redraw(false);
		ds_list01.enableevent = false;
			
		bSucc = comSys.oExtComp.excelMultiImportByIndex(
			sPath
			,[0, ds_list01.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		);		
    }
    else if(fv_TabGbn == "2") { //조서상선지급(업로드)
		Tab00.tabpage3.exGrid02.redraw(false);
		ds_list02.enableevent = false; 
		   
		bSucc = comSys.oExtComp.excelMultiImportByIndex(
			sPath
			,[0, ds_list02.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		);			   
    }
    */
    if(fv_TabGbn == "1") { //시책금상세(업로드)
		Tab00.tabpage4.exGrid03.redraw(false);
		ds_list03.enableevent = false; 
		   
		bSucc = comSys.oExtComp.excelMultiImportByIndex(
			sPath
			,[0, ds_list03.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		);			   
    }    
    else if(fv_TabGbn == "2") { //시책물품생손보(업로드)
		Tab00.tabpage5.exGrid04.redraw(false);
		ds_list04.enableevent = false; 
		   
		bSucc = comSys.oExtComp.excelMultiImportByIndex(
			sPath
			,[0, ds_list04.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		);			   
    }       
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	/*
    if(fv_TabGbn == "1") {  //기타공제(업로드)	
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list01);
		
		for( i = 0; i < ds_list01.rowcount; i++) {
			ds_list01.setColumn(i, "지급년월", Str_yymm);
			ds_list01.setColumn(i, "일련번호", 0);
		}
		
		Tab00.tabpage2.exGrid01.redraw(true);	 
		ds_list01.enableevent = true;
    }
    else if(fv_TabGbn == "2")  { //조서상선지급(업로드)
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list02);
		
		for( i = 0; i < ds_list02.rowcount; i++) {
			ds_list02.setColumn(i, "지급년월", Str_yymm);
			ds_list02.setColumn(i, "일련번호", 0);
		}
		
		Tab00.tabpage3.exGrid02.redraw(true);	 
		ds_list02.enableevent = true;    
    }
    */
    if(fv_TabGbn == "1")  { //시책금(업로드)
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list03);
		
		for( i = 0; i < ds_list03.rowcount; i++) {
			ds_list03.setColumn(i, "지급년월", Str_yymm);
			ds_list03.setColumn(i, "작업구분", "시책금");
			ds_list03.setColumn(i, "일련번호", 0);
		}
		
		Tab00.tabpage4.exGrid03.redraw(true);	 
		ds_list03.enableevent = true;    
    }
    else if(fv_TabGbn == "2")  { //시책물품_생손보(업로드)
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list04);
		
		for( i = 0; i < ds_list04.rowcount; i++) {
			ds_list04.setColumn(i, "지급년월", Str_yymm);
			ds_list04.setColumn(i, "작업구분", "시책물품");
			ds_list04.setColumn(i, "일련번호", 0);
		}
		
		Tab00.tabpage5.exGrid04.redraw(true);	 
		ds_list04.enableevent = true;    
    }
            
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 수금사원 찾기
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("사원코드", "사원명");
}

// 수금사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("사원코드", "사원명");
}


/*
// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow, "지급년월",		div_search.cp_monthCal00.getData());
	ds_list.setColumn(nRow, "일련번호",		0);
}

// 행삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	// 선택한 데이터의 마감월이 1개월 전까지만 삭제할 수 있게 처리
	if(ds_list.getColumn(ds_list.rowposition, "지급년월") > b2Today.substring(0, 6)) {
		ds_list.deleteRow(ds_list.rowposition);
	} else {
		comSys.showMsg("해당년월은 마감되어 삭제가 불가능합니다.", "W");
	}
}
*/

// 일괄삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	var delMonth = cp_monthCal00.getData();
	var delMsg = delMonth.substring(0, 4) + "년 " + delMonth.substring(4, 6);
	var sMsgBigo = "";
	var sfspname01 = "";
	
	/*
	if(fv_TabGbn == "1") {  //기타공제(업로드)
	    sMsgBigo = "예외처리(기타공제)";
	    sfspname01 = "10.metlife/pay:PayEtcDeductPgm_02_D";
	}
	else if(fv_TabGbn == "2") {
	     sMsgBigo = "예외처리(조서상선지급)"
	     sfspname01 = "10.metlife/pay:PayEtcDeductPgm_03_D";
	}
	*/
	if(fv_TabGbn == "1") {
	     sMsgBigo = "예외처리(시책금)"
	     sfspname01 = "10.metlife/pay:PayEtcDeductPgm_04_D";
	}
	else if(fv_TabGbn == "2") {
	     sMsgBigo = "예외처리(시책물품생손보)"
	     sfspname01 = "10.metlife/pay:PayEtcDeductPgm_04_D";
	}		
		
	delMsg += " 월의 [ " + sMsgBigo + " ] 데이터를 일괄 삭제하시겠습니까?";

    if(fv_TabGbn == 1){  //시책금(업로드)
	   ds_input.setColumn(0,"작업구분","시책금");
	}
	else if(fv_TabGbn == 2){  //시책물품_생손보(업로드)
	   ds_input.setColumn(0,"작업구분","시책물품");
    }
    
    /*
	if(fv_TabGbn == 3){  //시책금(업로드)
	   ds_input.setColumn(0,"작업구분","시책금");
	}
	else if(fv_TabGbn == 4){  //시책물품_생손보(업로드)
	   ds_input.setColumn(0,"작업구분","시책물품");
    }
    */
    
    /*
    if(delMonth > b2Today.substring(0, 6)) {
	} else {
		comSys.showMsg("해당년월은 마감되어 삭제가 불가능합니다.", "W");
		return;
	}
	*/

	if(comSys.showMsg(delMsg, "Q")) { 
		fsp_clear();
		fsp_addMulti(sfspname01); //1.기본자료 삭제
						
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"	// inDs
			, ""				    // outDs
			, ""                    // args
			, "fn_afterAllDelete"
			, false
		);
	}
}


// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo) {
    /*
    if(fv_TabGbn == "1") {  //기타공제(업로드)     
		ds_list01.clearData();	
    }
    else if(fv_TabGbn == "2")  { //조서상선지급(업로드)
		ds_list02.clearData();	   
    } 
    */
    if(fv_TabGbn == "1")  { //시책금상세(업로드)
		ds_list03.clearData();	   
    }
    else if(fv_TabGbn == "2")  { //시책물품생손보(업로드)
		ds_list04.clearData();	   
    }
        	
	fn_uploadExcel();
}

// 엑셀양식 다운로드
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {	
	/*
    if(fv_TabGbn == "1") {  //기타공제(업로드)     
		comSys.exportExcel2(exGrid_sample01, "예외처리[기타공제] 양식", "기타공제", false);
    }
    else if(fv_TabGbn == "2") { //조서상선지급(업로드)
		comSys.exportExcel2(exGrid_sample02, "[조서상선지급(생보/손보)] 양식", "조서상선지급(생손보)", false);
    }
    */
    if(fv_TabGbn == "1") { //시책금상세(업로드)
		comSys.exportExcel2(exGrid_sample03, "[시책금] 양식", "시책금", false);
    }	
    else if(fv_TabGbn == "2") { //시책물품생손보(업로드)
		comSys.exportExcel2(exGrid_sample04, "[시책물품(생보/손보)] 양식", "시책물품(생손보)", false);
    }	        
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


/**
 *  탭이동시  
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabGbn = Tab00.tabindex; 
	 
	if (fv_TabGbn == "0") {  //기타지급공제(총괄)
		cp_monthCal00.visible = false;
		btn_allDel.visible = false;
		
		div_search.sta_workname.visible = true;
		div_search.cbo_JigubGbn.visible = true;	  
	}
    else {
		cp_monthCal00.visible = true;
		btn_allDel.visible = true;
		
		div_search.sta_workname.visible = false;
		div_search.cbo_JigubGbn.visible = false;    
    }
	
	switch(fv_TabGbn){
		case "0":  //기타지급공제(총괄)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			break;
		/*	
		case "1":  //기타공제(업로드)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list01);
			break; 
		case "2":  //조서상선지급(업로드)
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list02);
			break;
		*/
		case "1":  //시책금상세(업로드)		    
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list03);
			break;						
 		case "2":  //시책물품생손보(업로드)
 			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list04);
 			break;						
	}
}
