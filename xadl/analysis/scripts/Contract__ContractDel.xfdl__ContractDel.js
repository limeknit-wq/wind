/********************************************************************************
 * Name			: NewContractEnroll.xfdl
 * Title		: 계약삭제관리
 * Desc			: 계약삭제관리
 * 작성자		: 박지영
 * 작성일		: 2020.02.12
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출


// 날짜 변수 설정
var firstDate, lastDate;
var bToday, bFirstDate, bLastDate;
var aToday;

var today = Base.date.getDate();
var thisMonthFirstDate = Base.date.getFirstDate(today);
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
    var param = [
		{code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_YN00}	// 보험사코드
		
		,{code:"IS01", 	 dsName:"ds_IS01_1",	targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"보험사코드", edit: false}
		,{code:"IS01", 	 dsName:"ds_IS01_3",	targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"보험사코드", edit: false}
		,{code:"IS01", 	 dsName:"ds_IS01_4",	targetObj:Tab00.tabpage2.exGrid01, bindcolumn:"보험사코드", edit: false}
		,{code:"IS139",  dsName:"ds_IS139",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"매칭계약_계약상태", edit: false}
		
		,{code:"IS139",  dsName:"ds_IS139_1",	targetObj:Tab00.tabpage1.exGrid01, bindcolumn:"매칭계약_계약상태"}//엑셀다운
		
		,{code:"IS01", 	dsName:"ds_IS01_2",		targetObj:Tab00.tabpage1exGrid02, bindcolumn:"보험사코드"} //업로드 그리드
		,{code:"IS01", dsName:"ds_excel_cause", targetObj:Tab00.tabpage1exGrid03} //보험사명 엑셀 참고용
	]
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	//밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "작업일자|required^보험사코드|required^증권번호|required";

	// 조회 조건 날짜 셋팅
	div_search.cp_dayCal00.setData(today);
	div_search.cp_periodCal_btn00.setData([thisMonthFirstDate,today]);
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */ 
function fn_search()
{ 
	var fv_TabGbn = Tab00.tabindex;
	var sDate	= div_search.cp_dayCal00.getData();
	var nSDate = div_search.cp_periodCal_btn00.getData()[0];
	var nEDate = div_search.cp_periodCal_btn00.getData()[1];
	var isCode = comSys.transNullToEmpty(div_search.cbo_YN00.value);//보험사코드
	var delYN  = div_search.Radio01.value;

	switch(fv_TabGbn){
		case "0": //계약업로드 탭
			ds_input.setColumn(0, "보험사코드", isCode);
			//ds_input.setColumn(0, "작업일자", sDate);
			ds_input.setColumn(0, "시작일자", nSDate);
			ds_input.setColumn(0, "종료일자", nEDate);
			ds_input.setColumn(0, "삭제여부", delYN);
			
			fsp_clear();
			fsp_addSearch("contract:ContractDel_s1", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_input"	// inDs
				, "ds_list=ds_output"	// outDs
				, ""
				, "fn_afterSearch"
				, true
			);
			
			break;
			
		case "1": //통계조회 탭
			ds_input.setColumn(0, "보험사코드", isCode);
			//ds_input.setColumn(0, "작업일자", sDate);
			ds_input.setColumn(0, "시작일자", nSDate);
			ds_input.setColumn(0, "종료일자", nEDate);
			
			//신계약등록현황 조회(수기데이터,합산)
			fsp_clear();
			fsp_addSearch("contract:ContractDel_s2", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"	// inDs
				,"ds_list_tab2=ds_output"	// outDs
				,""// args
				,"fn_afterSearchTab2"
				,true
			);
			break;
		
		default:;
	}
	
}

//탭2 상세 조회
function fn_searchDetail() {
	var nRow = ds_list_tab2.rowposition;
	var sDate = ds_list_tab2.getColumn(nRow, "작업일자");
	var isCode = ds_list_tab2.getColumn(nRow, "보험사코드");
	
	//신계약등록현황 조회(수기데이터,합산)
	fsp_clear();
	fsp_addSearch("contract:ContractDel_s2_det", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_detail=ds_output"	// outDs
		,"작업일자="+sDate
		 +" 보험사코드="+isCode// args
		,"fn_afterSearchDetail"
		,true
	);
	
}

//저장
function fn_save(obj:Button,  e:ClickEventInfo)
{
	var fv_TabGbn = Tab00.tabindex;
	switch(fv_TabGbn){
		case "0": //계약업로드 탭
			//저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_list))
			{
				comSys.showMsg("I0010","I");
				return;
			}
			
			//밸리데이션 체크
			if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
		   
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{
				fsp_clear();
				fsp_addSave(
					"contract:ContractDel_i"	// insert
					, ""	// update
					, "contract:ContractDel_d"	// delete
					, ""	// flag column 명
					, ""	// key sql id
					, 0	// key 증가 값
					, "" 
					, 0 
					, "N"	// 실행타입
				);
				// 서버 호출 
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_list:U"	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			}
			
			break;
		case "1": //통계조회 탭
			
			break;
		
		default:;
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
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}


/**
 * 통계조회 콜백
 */
function fn_afterSearchDetail(ErrorCode, ErrorMsg) 
{
	Tab00.tabpage2.sta_gridListCnt01.text = comSys.getGridRowCntText(ds_detail);
}

function fn_afterSearchTab2(ErrorCode, ErrorMsg) 
{
	Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_list_tab2);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	  
    if(ErrorCode <> 0 )  // Error
    {
        comSys.showMsg("E0002","E",["저장"]); 
        return;
        
    }
     else
     {
         comSys.showMsg("I0004","I",["저장"]);
         fn_search();          
     }
     
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	var sDate	= div_search.cp_dayCal00.getData();

	//기본값 셋팅
	var nRow;
	nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "작업일자", sDate);
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}


function fn_excel(obj:Button,  e:ClickEventInfo)
{	
	var fv_TabGbn = Tab00.tabindex;
	switch(fv_TabGbn){
		case "0"://계약등록 TAB
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
				comSys.exportExcel2(Tab00.tabpage1.exGrid01, "","Sheet1",false);   
			}
			break;
		case "1"://계약등록현황 TAB	
// 			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
// 				comSys.exportExcel2(Tab00.tabpage2.exGrid00, "","Sheet1",false);   
// 			}
			break;
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 엑셀양식 다운
**/
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("계약삭제관리_양식", "Tab00.tabpage1.exGrid02::업로드폼::TITLE1, Tab00.tabpage1.exGrid03::(참고)보험사명::TITLE2"); //Sheet1
}


//엑셀 업로드
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_excel_up);
}

// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	ds_list.clearData();
	ds_list.deleteAll();
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_excelMatch();
  	}
    this.setWaitCursor(false, true);
}


/**
 * 엑셀 매칭
 */
function fn_excelMatch(){
	var sDate	= div_search.cp_dayCal00.getData();
	for (var i=0; i<ds_excel_up.getRowCount(); i++) {
		ds_list.addRow();
		
		ds_list.setColumn(i, "보험사명", ds_excel_up.getColumn(i, "보험사코드"));
		
        var nRow = ds_IS01_2.findRow( "NM_CODE", ds_excel_up.getColumn(i,"보험사코드") );
        ds_list.setColumn(i,"보험사코드"  ,ds_IS01_2.getColumn(nRow,"CD_CODE")); 
        
        ds_list.setColumn(i,"증권번호"  ,ds_excel_up.getColumn(i,"증권번호"));
        ds_list.setColumn(i,"작업일자"  ,sDate);
	}
}



// DB계약 내역 클릭 시
function div_main_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchDetail();
}

// DB계약 내역 rowposition 변경 시
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail();
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    
    if(choice_count == 0){
		comSys.showMsg("체크된 건이 없습니다.", "I");
		return;
	}
	  
			
			//밸리데이션 체크
			//if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
		   
			//저장하시겠습니까 질의
			if(comSys.showMsg(" 해당건을 삭제 하겠습니까?  < 계약에서 바로 삭제 됩니다 > ","Q"))
			{
				fsp_clear();
				fsp_addSave(
					""	// insert
					, "contract:ContractDel_d"	// update
					, ""	// delete
					, ""	// flag column 명
					, ""	// key sql id
					, 0	// key 증가 값
					, "" 
					, 0 
					, "N"	// 실행타입
				);
				// 서버 호출 
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_list:U"	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			}
			 
	 
	
	
	/*
	for(var i=ds_list.getRowCount(); i>= 0; i--) {
		if(ds_list.getColumn(i,"CHK") == "1"){
			ds_list.deleteRow(i);
		}
	}
	
	comSys.showMsg(choice_count+"건이 삭제되었습니다. 저장을 꼭 해주세요.", "Q");
	*/
}


function Tab00_tabpage1_btn_00_onclick(obj:Button,  e:ClickEventInfo)
{
	var fv_TabGbn = Tab00.tabindex;
	switch(fv_TabGbn){
		case "0": //계약업로드 탭
			//저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_list))
			{
				comSys.showMsg("I0010","I");
				return;
			}
			
			//밸리데이션 체크
			if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
		   
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{
				fsp_clear();
				fsp_addSave(
					"contract:ContractDel_i"	// insert
					, ""	// update
					, ""	// delete
					, ""	// flag column 명
					, ""	// key sql id
					, 0	// key 증가 값
					, "" 
					, 0 
					, "N"	// 실행타입
				);
				// 서버 호출 
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_list:U"	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			}
			
			break;
		case "1": //통계조회 탭
			
			break;
		
		default:;
	}
}
