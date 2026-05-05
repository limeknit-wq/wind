/********************************************************************************
 * Name			: RiskAllowancesReturnPay.xfdl
 * Title		: 위험충당금반환
 * Desc			: 위험충당금반환
 * 작성자		: S.H.J
 * 작성일		: 2016.10.05
 * 변경사항	: company => account 로 이동, 화면 새로 만듦 2016.10.05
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
 

}  
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	 
	fn_searchData("S","0000000001");
		
		
}

function fn_searchData(sGbn, sCD_DEPT){

	var sDsGbn = "";
	var sDate = "";  
 
	switch(sGbn){
		case "S":
			sDsGbn = "ds_RiskAllowRP=ds_output_RARP_1 ds_RiskAllowRP_C=ds_output_RARP_2 ds_RiskAllowRP2=ds_output_RARP_3";
			sDate = div_search.cp_payYMonth.getData();  
			break;
		case "DT":
			sDsGbn = "ds_RiskAllowRP_DT=ds_output_RARP_1";
			sDate = ds_RiskAllowRP.getColumn(ds_RiskAllowRP.rowposition,"위험충당금II_적립월");
			break;
	}
 
		fsp_clear();
		fsp_addSearch("account:RiskAllowancesReturnPay_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,sDsGbn // outDs
			,"MOD="+sGbn+" 지급년월="+sDate+" 점포코드="+sCD_DEPT// args 
			,"fn_afterSearch"
			,true
			,false
			,false
			,sGbn
			);
	


}

/**
 * 저장 호출
 */
function fn_save()
{	
	
	var sTabGbn = Tab00.tabindex;
	
	if(sTabGbn == 0){
		
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_RiskAllowRP))
		{
			comSys.showMsg("I0010","I"); 
			return;
		}	
		
		sDsGbn = "ds_input_RARP=ds_RiskAllowRP:U";
	
	}else if(sTabGbn == 1){
	
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_RiskAllowRP2))
		{
			comSys.showMsg("I0010","I"); 
			return;
		}	
		
		sDsGbn = "ds_input_RARP=ds_RiskAllowRP2:U";
	}

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		 
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "account:RiskAllowancesReturnPay_u"	// update
			, "account:RiskAllowancesReturnPay_d" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,sDsGbn 	// inDs
			,""	// outDs
			,"TABINDEX="+sTabGbn	// args 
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

	ds_RiskAllowRP.enableevent = false;
	ds_RiskAllowRP.deleteRow(ds_RiskAllowRP.rowposition);
	ds_RiskAllowRP.enableevent = true;
	
	
}

/**
 * 출력
 */
function fn_print(obj:Button,  e:ClickEventInfo)
{
	this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
 
if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      
    var TabGbn = Tab00.tabindex;   
	switch(TabGbn){
		case "0":
		 
			 comSys.exportExcel2(Tab00.tabpage1.exGrid00, "","Sheet1",false);   
			
			break;
		case "1":
			 comSys.exportExcel2(Tab00.tabpage2.exGrid00, "","Sheet1",false);   
			break; 
	}
      
     
      
      
   }

}
 
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{	
	if(TrId == "S"){
	 
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_RiskAllowRP);
		Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_RiskAllowRP2);
			 
	}
	   
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    { 
        comSys.showMsg("I0004","I");
        
		fn_searchData("S","");

    }
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 
 
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 배출지사 위험충당금II 조회
*/
function ds_RiskAllowRP_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sCD_DEPT = ds_RiskAllowRP.getColumn(e.newrow,"점포코드");
	fn_searchData("DT",sCD_DEPT);
}

/**
* 일괄생성
*/
function Tab00_tabpage1_btn_createData_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_payYMonth.getData();

	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sDate+"'"+" 해당 년월의 일괄생성을 하시겠습니까?\n\n ※해당 기등록건은 삭제됩니다.","Q"))
    {
		fsp_clear();
		fsp_addSingle("account:RiskAllowancesReturnPay_batch", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"지급년월="+sDate	// args 
			,"fn_afterSave"
			,false
		);
	}
}

 
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{	
	if(e.preindex == 0){
		
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(comSys.isDsUpdateChk(ds_RiskAllowRP))
		{
			comSys.showMsg("월별환급탭이 수정되었습니다. 저장후 이동하세요.","I"); 
			return false;
		}	
	
	}else if(e.preindex == 1){
	
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(comSys.isDsUpdateChk(ds_RiskAllowRP2))
		{
			comSys.showMsg("누적합계탭이 수정되었습니다. 저장후 이동하세요.","I"); 
			return false;
		}	
	}
}
 
function Tab00_tabpage1_btn_createData00_onclick(obj:Button,  e:ClickEventInfo)
{

    
	 for(var i=0; i<ds_RiskAllowRP.rowcount; i++){
	      
	      ds_RiskAllowRP_bank.addRow();
	      ds_RiskAllowRP_bank.setColumn(i,"은행명",ds_RiskAllowRP.getColumn(i,"은행명"));
	      ds_RiskAllowRP_bank.setColumn(i,"계좌번호",ds_RiskAllowRP.getColumn(i,"계좌번호"));
	      ds_RiskAllowRP_bank.setColumn(i,"송금",ds_RiskAllowRP.getColumn(i,"실송금액"));   
	      ds_RiskAllowRP_bank.setColumn(i,"송금계좌표시",comSys.transNullToEmpty(ds_RiskAllowRP.getColumn(i,"예금주")) + ' 위험충당금반환');
	      ds_RiskAllowRP_bank.setColumn(i,"입금계좌표시",'KGA위험충당금반환');
	      ds_RiskAllowRP_bank.setColumn(i,"지사",ds_RiskAllowRP.getColumn(i,"점포명"));   
	 }     
	
	 comSys.exportExcel2(Tab00.tabpage1.exGrid01, "","위험충당금반환_송금파일",false);   
	 
}
 