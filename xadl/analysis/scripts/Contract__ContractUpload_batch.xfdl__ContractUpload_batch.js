/********************************************************************************
 * Name			: ContractUpload_batch.xfdl
 * Title		: 계약항목업로드
 * Desc			: 계약항목업로드
 * 작성자		: 오원준
 * 작성일		: 2020.07.28
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
var firstDate="";
var today="";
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
		{code:"IS01",	dsName:"ds_insure_1",	selecttype:"A", targetObj:Tab00.tabpage2.div_search.cbo_insure}	    // Tab page1 - 보험사
		,{code:"IS01",	dsName:"ds_insure",	selecttype:"A", targetObj:Tab00.tabpage2.div_search.cbo_insure}			// Tab page2 - 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode2(param);
	
	today = Base.date.getDate();	
	firstDate = Base.date.getFirstDate(today);
	Tab00.tabpage2.div_search.cp_periodCal_btn00.setData([firstDate, today]);
	
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 //업로드 반영
 function Tab00_tabpage1_btn_upload_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount==0){
		comSys.showMsg("처리할정보가 없습니다.","I");
		return;
	}
	if(!comSys.showMsg("업로드한 데이터를 저장하시겠습니까?","Q")) return;
	fn_save();
}
 
//업로드 DB저장
function fn_save(){
	// 채번 생성
	fsp_clear();
	fsp_addSearch("contract:ContractUpload_batch_n", false);	
	// 서버 호출
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_upload_num=ds_output"									// outDs
		, ""									// args
		, "fn_upload"
		, false
	);
}

function fn_upload(){
	var upload_num = ds_upload_num.getColumn(0,"rtnNum");
	
	fsp_clear();
	fsp_addMulti("contract:ContractUpload_batch_I");
	//fsp_addSingle("contract:ContractUpload_batch_I", "", 0, "", "B");		
	// 서버 호출
	fsp_callService(
		""
		, ""
		, "ds_input=ds_list:A"					// inDs
		, ""									// outDs
		, "업로드번호="+upload_num  // args
		, "Tab01_fn_last_upload"
		, true
	);
}

function Tab01_fn_last_upload(){
	var upload_num = ds_upload_num.getColumn(0,"rtnNum");
	
	fsp_clear();
	fsp_addSingle("contract:ContractUpload_batch", "", 0, "N");
	//fsp_addSingle("contract:ContractUpload_batch", "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, ""											// outDs
		, "업로드번호="+upload_num+" 작업일자="+today	// args
		, "fn_callback_upload"
		, false
		, false
		, ""
	);
}

function Tab02_fn_last_upload(){
	
	var upload_num = ds_statistics.getColumn(ds_statistics.rowposition,"업로드번호");
	var upload_date = ds_statistics.getColumn(ds_statistics.rowposition,"작업일자");
	
	fsp_clear();
	fsp_addSingle("contract:ContractUpload_batch", "", 0, "N");
	//fsp_addSingle("contract:ContractUpload_batch", "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, ""											// outDs
		, "업로드번호="+upload_num+" 작업일자="+upload_date			// args
		, "fn_callback_upload"
		, false
		, false
		, ""
	);
}

//업로드 통계 조회
 
 function fn_search()
{
	var date = Tab00.tabpage2.div_search.cp_periodCal_btn00.getData();
	var insure = Tab00.tabpage2.div_search.cbo_insure.value
	
	ds_input_search.clearData();
	ds_input_search.addRow();
	ds_input_search.setColumn(0,"업로드시작일자",date[0])
	ds_input_search.setColumn(0,"업로드종료일자",date[1])
	ds_input_search.setColumn(0,"보험사코드",insure);
	
	fsp_clear();
	fsp_addSearch("contract:ContractUpload_batch_S", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input_search"		// inDs
		, "ds_statistics=ds_output"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}

//업로드 통계 상세 조회
 function fn_search_detail()
 {
	var upload_num = ds_statistics.getColumn(ds_statistics.rowposition,"업로드번호");
	var work_date = ds_statistics.getColumn(ds_statistics.rowposition,"작업일자");
 
	fsp_clear();
	fsp_addSearch("contract:ContractUpload_batch_S_Detail", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""		// inDs
		, "ds_statistics_detail=ds_output"	// outDs
		, "업로드번호="+upload_num+" 작업일자="+work_date
		, "fn_afterSearch_detail"
		, true
	);
 }
 
 function fn_reset(){
	
	var upload_num = ds_statistics.getColumn(ds_statistics.rowposition,"업로드번호");
	var work_date = ds_statistics.getColumn(ds_statistics.rowposition,"작업일자");
	
	fsp_clear();
	fsp_addSingle("contract:ContractUpload_batch_R", "", 0, "", "B");		
	// 서버 호출
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, ""									// outDs
		, "업로드번호="+upload_num+" 작업일자="+work_date  // args
		, "fn_after_reset"
		, true
	);
 }
 
 /*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

function fn_callback_upload(nErrorCode, strErrorMsg,trId ){
	if( nErrorCode < 0 ) {
		comSys.showMsg("     저장 실패 : " + strErrorMsg,"I");	
    }else {		
		comSys.showMsg("저장을 완료했습니다","I" );
    }
}
function fn_after_reset(nErrorCode, strErrorMsg,trId ){
	if( nErrorCode < 0 ) {
		comSys.showMsg("     초기화 실패 : " + strErrorMsg,"I");	
    }else {		
		comSys.showMsg("초기화를 완료했습니다","I" );
		fn_search();
    }
}


function fn_afterSearch(nErrorCode, strErrorMsg,trId ){
	if( nErrorCode < 0 ) {
		comSys.showMsg("   조회 실패 : " + strErrorMsg,"I");	
    }else {		
      if(ds_statistics.rowcount > 0) {
			Tab00.tabpage2.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_statistics);
	  }
	  Tab00.tabpage2.grd_conLongList.setCellProperty("body", 4, "displaytype",'expr:계약반영==0 &&(작업일자 == '+today+' || 작업일자=="20200825") ? "button" : "normal"');
	  Tab00.tabpage2.grd_conLongList.setCellProperty("body", 4, "edittype",'expr:계약반영==0 &&(작업일자 == '+today+' || 작업일자=="20200825") ? "button" : "none"');
	  Tab00.tabpage2.grd_conLongList.setCellProperty("body", 4, "text",'expr:계약반영==0 &&(작업일자 == '+today+' || 작업일자=="20200825") ? "DB반영" : "완료"');
    }
}

function fn_afterSearch_detail(nErrorCode, strErrorMsg,trId ){
	if( nErrorCode < 0 ) {
		comSys.showMsg("   조회 실패 : " + strErrorMsg,"I");	
    }else {		
      if(ds_statistics_detail.rowcount > 0) {
			Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_statistics_detail);
	  }
    }
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
 //엑셀 업로드
function Tab00_tabpage1_div_search00_btn_loadFile_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.clearData();
	ds_list.deleteAll();
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    if(Base.isEmpty(sPath)){
		return;
    }
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, "ds_list", 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
	
    
    if(ds_list.rowcount > 0) {
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	}
    
    this.setWaitCursor(false, true);
}

//업로드 그리드 초기화
function Tab00_tabpage1_btn_resetClick_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.clearData();
}

//통계 작업내용 CELL클릭시
function Tab00_tabpage4_grd_conLongList_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var work_date = ds_statistics.getColumn(ds_statistics.rowposition,"작업일자")
	var stc_num = ds_statistics.getColumn(ds_statistics.rowposition,"계약반영")
	if(tooltip == "초기화"){
		if(comSys.showMsg("초기화를 진행하시겠습니까?","Q")){
			fn_reset();
		}
	}else if(tooltip =="DB반영" && (work_date ==today ||work_date == "20200825") && stc_num == 0){
		if(comSys.showMsg("계약반영을 진행하시겠습니까?","Q")){
			Tab02_fn_last_upload();
		}
	}else{
		fn_search_detail();
	}
}

//보험사 구분
function Tab00_tabpage2_div_search_rdo_insureGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value <> "") {
		ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + obj.value + "'");
	} else {
		ds_insure.filter("STR_RELATION2 != ''");
	}
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	var idx = Tab00.tabindex;
	if (idx == 0) {
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(Tab00.tabpage1.exGrid00, "","계약일괄업로드",false);   
		}
	} else {
		if(ds_statistics_detail.rowcount ==0){
			comSys.showMsg("처리할 내용이 없습니다.","I");
			return;
		}
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(Tab00.tabpage2.exGrid00, "","계약일괄업로드_통계",false);   
		}
	}
}
