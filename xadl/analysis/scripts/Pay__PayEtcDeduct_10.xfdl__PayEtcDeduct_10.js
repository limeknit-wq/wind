/********************************************************************************
 * Name			: PayEtcDeduct_10.xfdl
 * Title		: 예외처리(기타공제) 등록조회
 * Desc			: 예외처리(기타공제) 등록조회
 * 작성자		: B.S.H
 * 작성일		: 2019.05.10
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 2;
var fv_deptCode  = "0000000001"; // 회사전체..코드
var fv_sNoEmp = gds_userInfo.getColumn(0,'NO_EMP');  //사원코드
  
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
var today, beforeToday, afterToday, thisMonthFirstDate;
var beforeFirstDate, beforeLastDate;

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;
var fv_lastSchGbn = "";
var fv_lastSchDs, fv_lastSchDsTxt;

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
		{code:"IS330", dsName:"ds_gbn", selecttype:"", inCd:["10001","10002","10003"], targetObj:div_search.cbo_gbn} // 항목구분
		,{code:"IS10", dsName:"ds_job", selecttype:"A", targetObj:div_search.cbo_job} // 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	
	//기본적으로 현재년월 셋팅.//////////////////////
    //div_search.cp_monthCal.setData(gv_LastMonth);  //전월
    //////////////////////////////////////	
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
function fn_search() {
  
   // 1. 컬럼 헤더값 셋팅..
   fn_getColumn();
   
}
function fn_getColumn(){ // 컬럼 헤더값 셋팅
    var sCd_Dept = "";	
	var sDate = "";

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	sDate = div_search.cp_monthCal.getData();
        
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "업적년월", sDate);
    ds_input.setColumn(0, "구분", "C");
    
	fsp_clear(); 
	fsp_addSearch("account:PayEtcDeduct_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	  // inDs
		, "ds_column=ds_output"   //OutDs
		, ""                      // args 
		, "fn_after_getColumn"
		, true
	);
}
function fn_after_getColumn(){

	for(var j=2;j<ds_list.colcount;j++){  // 그리드 헤더 초기화..
		exGrid00.setCellProperty("head", j, "text", "");
   }
   // 데이터셋 초기화..
   ds_list.clearData();
   
   var RowCnt = ds_column.rowcount;
   for(var i =0;i<RowCnt; i++){  
	   exGrid00.setCellProperty("head", i+2, "text", ds_column.getColumn(i,"항목필드"));
   }
   
   fn_getData();
   
}   
function fn_getData() // 데이터 불러오기.
{
	var sCd_Dept = "";	
	var sDate = "";

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDate = div_search.cp_monthCal.getData();
    var sGbn  = comSys.transNullToEmpty(div_search.cbo_gbn.value);
    
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "업적년월", sDate);
    ds_input.setColumn(0, "구분", "S");

	fsp_clear(); 
	fsp_addSearch("account:PayEtcDeduct_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	  // inDs
		, "ds_list=ds_output"     //OutDs
		, ""                      // args 
		, "fn_afterSearch_format"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
 /*
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
	*/
	var inDs = "";
    var sDate = div_search.cp_monthCal.getData(); // 업적년월	   
    var sGbn  = comSys.transNullToEmpty(div_search.cbo_gbn.value);  //항목구분
    	
	ds_in_delete.setColumn(0, "업적년월", sDate);
    ds_in_delete.setColumn(0, "작업구분", "전체");

	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
			
		fsp_clear();
       	fsp_addMulti("10.metlife/account:PayEtcDeduct_d"); //1.기본자료 삭제		
		fsp_addMulti("account:PayEtcDeduct_i"); //2.건별자료 저장
		
		// 서버 호출			
		fsp_callService(
			""
			, ""
			, "ds_in_delete=ds_in_delete ds_input=ds_list:A"	// inDs
			, ""	// outDs
			, "업적년월="+sDate+" 항목구분="+sGbn	// args
			, "fn_afterSave"
			,  false
		);
		
	}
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
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	comSys.exportExcel2(exGrid00, "예외처리[지급]리스트", "Sheet1", false);
}

/**
 * 지급 수수료 집계
 */
function fnc_save02() {

	var sDate = div_search.cp_monthCal.cal_Month.value.toFormatString("%Y%m");
	ds_input.setColumn(0,"업적년월",sDate);
	
	fsp_clear();
		//fsp_addMulti("pay:FPInComeCalcPgm_batch", "", 0, "", "N");
		fsp_addMulti("pay:FPInComeCalcPgm_iu", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"					// inDs
			,""					// outDs
			,""	// args
			,"fn_afterBatch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_confirm(obj:Button, e:ClickEventInfo) {
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(ds_list.rowcount == 0) {
		comSys.showMsg("조회 된 데이터가 없습니다.","I");
		return;
	}
	
	var inDs;
	var args;
	var msg;
	var sDate = div_search.cp_monthCal.getData();
	
	if (obj.name == "btn_06") { //승인
		msg = "관리자 승인을 하시겠습니까?"
		inDs = "ds_input=ds_list:A"
		args = "작업구분=승인 지급년월="+sDate+" 화면구분=기타공제"
	} else { //취소
		msg = "관리자 취소를 하시겠습니까?"
		inDs = "ds_input=ds_list:A"
		args = "작업구분=취소 지급년월="+sDate+" 화면구분=기타공제"
	}
	
    // 저장하시겠습니까 질의
    if(comSys.showMsg(msg , "Q")) {
		fsp_clear();
		fsp_addMulti("10.metlife/pay:exceptionMAGAM_u");
		
		// 서버 호출
		fsp_callService(
			""
			, ""
			, inDs//"ds_input=ds_list:U"		// inDs
			, ""								// outDs
			, args//"작업구분=저장"				// args
			, "fn_afterSave"
			, false
		);
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	
}
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        fn_search();
        
    }
}
function fn_afterSave_close(ErrorCode, ErrorMsg) // 마감처리...
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
       //btn_03.enable=false;
    }
}
function fn_afterSearch_format(ErrorCode, ErrorMsg)
{	     
    
    //ds_list.rowposition=-1;
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//trace(exGrid00.getCurFormatString());
	var headText = '';
	
	//지사 입력 항목 조회시 숨김
	 for(var i=0;i<ds_list.colcount;i++){ 
		headText = exGrid00.getCellProperty("head", i, "text");
		//race(i + ' = ' + headText);
		if ( headText == '지급수수료' || headText == '기타세전수수료' || headText == '기타세후수수료' || headText == '세후경비(경리)' )
		{	
			exGrid00.setFormatColProperty(i+1, "size",0);		//사원검색 merge 칼럼 때문에 i+1 처리
		}
     }

}

function fn_afterBatch(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("오류가 발생했습니다. 오류코드:"+ErrorCode+" 오류메시지:"+ErrorMsg,"E",["지급수수료"]);   
    }
    else
    {
        comSys.showMsg("지급수수료 집계가 완료되었습니다.","I");        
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
    
    ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
	ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(ds_input.rowposition, inputCD, "");
	ds_input.setColumn(ds_input.rowposition, inputNM, "");
}


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

// 모집인(FP) 검색
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("사원코드", "사원명");
}

// 모집인(FP) 조회 입력 초기화
function div_search_btn_initCollectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("사원코드", "사원명");
}


function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{ 

    var sDate = div_search.cp_monthCal.getData(); // 업적년월	

		//저장하시겠습니까 질의
    if(comSys.showMsg(" [ "+sDate+" ]년월 예외처리_지급 작업이 마감됩니다. 이후 다시 생성하시려면, 관리자에게 문의하세요."+"\n\n 마감처리 하시겠습니까?","Q"))
    { 
		  
		fsp_clear();
		fsp_addSingle("pay:pay_close_prc", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sDate+" 항목구분=예외처리_지급 마감구분=T"// args 
			,"fn_afterSave_close"
			,false
		);
	}
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//var sDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	//ds_list.setColumn(ds_list.rowposition,"업적년월",sDate);
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

/*
//지급 수수료 집계 Button 클릭시 사용
function div_search_btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var sDate = div_search.cp_monthCal.cal_Month.value.toFormatString("%Y 년 %m 월");
	
	if(!confirm("[ " + sDate + " ] 지급수수료를 집계 하시겠습니까?", "Question", "question") ) {
		return false;
	}
	
	fnc_save02();
}
*/

/*
//사원찾기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 5) {
		var oArgs = "";
		var rtn;
    
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			//ds_list.setColumn(e.row, "본부", rtn[6]);
			//ds_list.setColumn(e.row, "지사", rtn[8]);
			//ds_list.setColumn(e.row, "지점", rtn[10]);
			ds_list.setColumn(e.row, "사원코드", rtn[0]);
			ds_list.setColumn(e.row, "사원명", rtn[1]);
		}
	}
}
*/

function fn_schSawon(actType, nDataset:Dataset) {
	
}

function btn_reset_onclick(obj:Button,  e:ClickEventInfo)
{
	for ( var i = 0; i < ds_list.rowcount; i++ )
	{
		for ( var j = 1; j < ds_list.colcount-1; j++ )
		{
			var xx = ds_list.getColumn(i,j);
			
			if ( comSys.transZeroToEmpty(xx) != 0 )
			{
				ds_list.setColumn(i,j,'');
			}
		}
	}
}

//콤보값변경시 그리드 원래 형태로 변경해주기 
function div_search_cbo_gbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	for(var j=2;j<ds_list.colcount-1;j++){  // 그리드 헤더 초기화..
		exGrid00.setCellProperty("head", j, "text", "");
		exGrid00.setFormatColProperty(j+1,"size",110); //그리드 기본형태로 변경
		//exGrid00.setFormatColProperty(j+1,"size",110); //그리드 기본형태로 변경
   }
   // 데이터셋 초기화..
   ds_list.clearData();
}



function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo)
{
    comSys.exportExcel2(exGrid00, "[시책물품(생보/손보)] 양식", "시책물품(생손보)", false);

}

function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo)
{
   ds_list.clearData();	
   
   fn_uploadExcel();
}


/**
 * 엑셀자료 업로드
 */
function fn_uploadExcel() {
	
// 	for(var j=2;j<ds_list.colcount-1;j++){  // 그리드 헤더 초기화..
// 		exGrid00.setCellProperty("head", j, "text", "");
// 		exGrid00.setFormatColProperty(j+1,"size",110); //그리드 기본형태로 변경
// 		//exGrid00.setFormatColProperty(j+1,"size",110); //그리드 기본형태로 변경
//     }
 	// 데이터셋 초기화..
 	ds_list.clearData();
	
    var Str_yymm = div_search.cp_monthCal.getData();
	var sPath = comSys.fileDialog("LOAD", "", "");
	var bSucc = 0;
	var i = 0;
	
    if(sPath == "") {
		return false;
    }
    	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
  
	exGrid00.redraw(false);
	ds_list.enableevent = false;
		
	bSucc = comSys.oExtComp.excelMultiImportByIndex(
		sPath
		,[0, ds_list.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
	);		
    
//     if(bSucc == -1) {
// 		this.setWaitCursor(false, true);
// 		return false;
// 	}
	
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
    	// 로딩 커서 닫기
	this.setWaitCursor(false, true);
    
    comSys.showMsg("Excel 업로드가 완료 되었습니다.\n\n※저장필수!!!", "I");
//     
// 	// 로딩 커서 종료
// 	this.setWaitCursor(false, true);
}
