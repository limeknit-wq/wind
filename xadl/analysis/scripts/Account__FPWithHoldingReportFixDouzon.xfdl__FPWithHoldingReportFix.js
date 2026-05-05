/********************************************************************************
 * Name			: FPWithHoldingReportFix.xfdl
 * Title		: FP원천징수 신고 확정 
 * Desc			: FP원천징수 신고 확정 
 * 작성자		: S.H.J
 * 작성일		: 2016.08.11
 * 변경사항	:  
	
	
 주민번호 추가 후  sp다시 작성 메뉴 버튼권한 풀어주기
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 


/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

   //공통코드 설정
	var param = [
 	        
 	        {code:"IS10", dsName:"ds_IS10",targetObj:exGrid00,bindcolumn:"직책코드",edit:false}
 	      
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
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
	var sDate_S = div_search.cp_periodMonthCal00.getData()[0];
	var sDate_E = div_search.cp_periodMonthCal00.getData()[1];
	var sFp  = comSys.transNullToEmpty(div_search.edt_FPnm.value);
	var sRegNo  = comSys.transNullToEmpty(div_search.edt_RegNo.value);
	
		 
		ds_input.setColumn(0, "사원명", sFp);
		ds_input.setColumn(0, "주민번호", sRegNo);
		
		fsp_clear();
		fsp_addSearch("account:FPWithHoldingReportFixDouzon_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,"시작년월="+sDate_S+" 종료년월="+sDate_E// args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{	

    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    	
	for(var i=0; i<ds_list.getRowCount(); i++)
	{
		if(ds_list.getColumn(i,"EARNER_NM") == null || ds_list.getColumn(i,"EARNER_NM") == ""){
			comSys.showMsg("소득자명을 입력하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		if(ds_list.getColumn(i,"REG_NO") == null || ds_list.getColumn(i,"REG_NO").length != 13){
			comSys.showMsg("주민등록번호를 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		if(ds_list.getColumn(i,"WOLDO") == null || ds_list.getColumn(i,"WOLDO").length != 6){
			comSys.showMsg("귀속년월을 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		if(ds_list.getColumn(i,"PAY_DATE") == null || ds_list.getColumn(i,"PAY_DATE").length != 8){
			comSys.showMsg("지급년월일을 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		if(ds_list.getColumn(i,"PAYMENT") == null || ds_list.getColumn(i,"PAYMENT") == ""){
			comSys.showMsg("지급액을 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		if(ds_list.getColumn(i,"TAX_RATE") == null || ds_list.getColumn(i,"TAX_RATE") == ""){
			comSys.showMsg("세율을 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		/*
		if(ds_list.getColumn(i,"TAX") == null || ds_list.getColumn(i,"TAX") == ""){
			comSys.showMsg("소득세를 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		
		if(ds_list.getColumn(i,"LOCAL_TAX") == null || ds_list.getColumn(i,"LOCAL_TAX") == ""){
			comSys.showMsg("지방소득세를 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
		*/
		
		if(ds_list.getColumn(i,"ACT_PAYMENT") == null || ds_list.getColumn(i,"ACT_PAYMENT") == ""){
			comSys.showMsg("차인지급액을 확인하십시오","w");
			ds_list.rowposition = i;
			return;
		}
	}
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
        
		fsp_clear();
		fsp_addSave(
			"account:FPWithHoldingFixDouzon_iu"	// insert
			, "account:FPWithHoldingFixDouzon_iu"	// update
			, "account:FPWithHoldingFixDouzon_d"	// delete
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

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}

 /**
 * 출력
 */

function fn_print()
{
	this.print(false);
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
		

}


/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fn_search();
        
    }
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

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

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

//Excel2 다
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "원천징수확정자료", "원천징수확정자료_양식", false);
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_excel);
}

/**
 * Excel Upload 함수
 */
function fnc_exUpload(upObj:Dataset) {
	upObj.clearData();
	upObj.deleteAll();

	upObj.updatecontrol = false;
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    //sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
	this.setWaitCursor(false, true);
	
    fn_excel_file_upload();
}

function fn_excel_file_upload(){
	if(comSys.showMsg(" 엑셀 업로드 작업을 진행하시겠습니까?","Q")){ 
		fsp_clear();
// 		fsp_addSave(
// 			"account:FPWithHoldingFixExcel_iu"	// insert
// 			, "account:FPWithHoldingFixExcel_iu"	// update
// 			, ""	// delete
// 			, ""	// flag column 명
// 			, ""	// key sql id
// 			, 0	// key 증가 값
// 			, "" 
// 			, 0 
// 			, "N"	// 실행타입
// 		);
		fsp_addMulti("account:FPWithHoldingFixExcel_iu","",0,"","N");
		// 서버 호출 
		
		fsp_callService(
			""
			,""
			,"ds_excel=ds_excel:A"	// inDs
			,""	// outDs
			,"NO_EMP="+gv_userId						// args 
			,"fn_afterExcelSave"
			,false
		);
	}
}

function fn_afterExcelSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fn_search();
        
    }
}
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_excel_file_upload();
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//기본값 셋팅
	var nRow; 
	nRow = ds_list.addRow();
	
	ds_list.selectRow(nRow);
}

function fn_delete(obj:Button,  e:ClickEventInfo)
{
	/*
	var sDate_S = div_search.cp_periodMonthCal00.getData()[0];
	var sDate_E = div_search.cp_periodMonthCal00.getData()[1];
	
	if(comSys.showMsg("귀속년월에 해당되는 모든 데이터가 삭제됩니다.\n진행하시겠습니까?","Q")){ 
		fsp_clear();
		fsp_addSearch("account:FPWithHoldingFixAll_d", false);
		
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"시작년월="+sDate_S+" 종료년월="+sDate_E// args 
			,"fn_afterAllDel"
			,false
		);
	}
	*/
}

function fn_afterAllDel(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fn_search();
        
    }
}
function btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteAll()
	ds_list.enableevent = true;
}
