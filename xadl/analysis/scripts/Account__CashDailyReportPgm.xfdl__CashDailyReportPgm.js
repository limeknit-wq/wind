// /********************************************************************************
//  * Name			: CashDailyReportPgm.xfdl
//  * Title			: 자금일보
//  * Desc			: 자금일보
//  * 작성자		: S.H.J
//  * 작성일		: 2016.08.01
//  * 변경사항	:  
//  *******************************************************************************/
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
			 {code:"IS98", dsName:"ds_codelist2",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"YN_FINISH"}
				 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
    

	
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
 	
	
	var TabGbn = Tab00.tabindex;
	var sDateS = div_search.cp_periodCal00.getData()[0];
	var sDateE = div_search.cp_periodCal00.getData()[1];
	var sContent = comSys.transNullToEmpty(div_search.Edt_content.value);
	var	sCustomer = comSys.transNullToEmpty(div_search.Edt_customer.value);
	var	sBigo = comSys.transNullToEmpty(div_search.Edt_bigo.value);
	var	sincome = comSys.transNullToEmpty(div_search.Edt_income.value);
	var	sExpens = comSys.transNullToEmpty(div_search.Edt_expens.value);
	var	sItem = comSys.transNullToEmpty(div_search.Edt_item.value);
		 
		 ds_input.setColumn(0,"내용",sContent);
		 ds_input.setColumn(0,"거래처",sCustomer);
		 ds_input.setColumn(0,"비고",sBigo);
		 ds_input.setColumn(0,"수입",sincome);
		 ds_input.setColumn(0,"지출",sExpens);
		 ds_input.setColumn(0,"항목",sItem);
	
	var dsGbn = "";
	
	switch(TabGbn){
		case 0:
			dsGbn = "ds_tab00";
			break;
		case 1:
			dsGbn = "ds_tab01";
			break;
		case 2:
			dsGbn = "ds_tab02";
			break;
		case 3:
			dsGbn = "ds_tab03";
			break;
	
	}
		 
	 
		fsp_clear();
		fsp_addSearch("account:CashDailyReport_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,dsGbn+"=ds_output"	// outDs
			,"TABINDEX="+TabGbn+" 시작일자="+sDateS+" 종료일자="+sDateE// args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{	

	var TabGbn = Tab00.tabindex;
	var dsGbn = "";
	var sProc = "";
	
	switch(TabGbn){
		case 0:
			dsGbn = ds_tab00;
			sProc = "ds_input=ds_tab00:U";
			break;
		case 1:
			dsGbn = ds_tab01;
			sProc = "ds_input=ds_tab01:U";
			break;
		case 2:
			dsGbn = ds_tab02;
			sProc = "ds_input=ds_tab02:U";
			break;
	}

	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(dsGbn))
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		fsp_clear();
		fsp_addSave(
			"account:CashDailyReport_i"	// insert
			, "account:CashDailyReport_u"	// update
			, "account:CashDailyReport_d" // delete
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
			,sProc 	// inDs
			,""	// outDs
			,"TABINDEX="+TabGbn	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	  
	var TabGbn = Tab00.tabindex;
	var nRow ="";
	
	switch(TabGbn){
		case 0:
			nRow = ds_tab00.addRow();
			ds_tab00.setColumn(ds_tab00.rowposition,"IM_AMOUNT",0);
			ds_tab00.setColumn(ds_tab00.rowposition,"EX_AMOUNT",0);                                         
			break;                               
		case 1:
			nRow = ds_tab01.addRow();
			ds_tab01.setColumn(ds_tab01.rowposition,"PRE_BALANCE",0);
			ds_tab01.setColumn(ds_tab01.rowposition,"IM_AMOUNT",0);
			ds_tab01.setColumn(ds_tab01.rowposition,"EX_AMOUNT",0);
			ds_tab01.setColumn(ds_tab01.rowposition,"CUR_BALANCE",0);
			break;
		case 2:
			nRow = ds_tab02.addRow();
			ds_tab02.setColumn(ds_tab02.rowposition,"IM_EXPECT",0);
			ds_tab02.setColumn(ds_tab02.rowposition,"EX_EXPECT",0);
			break;
	}
}		

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case 0:
			ds_tab00.enableevent = false;
			ds_tab00.deleteRow(ds_tab00.rowposition);
			ds_tab00.enableevent = true;                                    
			break;                               
		case 1:
			ds_tab01.enableevent = false;
			ds_tab01.deleteRow(ds_tab01.rowposition);
			ds_tab01.enableevent = true;     
			break;
		case 2:
			ds_tab02.enableevent = false;
			ds_tab02.deleteRow(ds_tab02.rowposition);
			ds_tab02.enableevent = true;  
			break;
	}
}


 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	var TabGbn = Tab00.tabindex;
	var sGrid = "";
	
	switch(TabGbn){
		case 0:
			sGrid = Tab00.tabpage1.exGrid00;
			break;
		case 1:
			sGrid = Tab00.tabpage2.exGrid00;
			break;
		case 2:
			sGrid = Tab00.tabpage3.exGrid00;
			break;
		case 3:
			sGrid = Tab00.tabpage4.exGrid00;
			break;
	}



	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(sGrid, "","Sheet1",false);   
	}

}

/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	var dsGbn = "";
	var SeetNo = 0;
	
	switch(TabGbn){
		case 0:
			dsGbn = ds_tab00;
			//SeetNo = 0;
			break;
		case 1:
			dsGbn = ds_tab01;
			SeetNo = 1;
			break;
		case 2:
			dsGbn = ds_tab02;
			SeetNo = 2;
			break;
	}

	fnc_exUpload(dsGbn,SeetNo);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	//comSys.exportExcel2(Grid00, "상품코드_양식", "상품코드_양식", false);
	comSys.ExportMultSheet("자금일보_양식", "exGrid01::자금일보::TITLE1,exGrid02::계좌별잔액::TITLE2,exGrid03::집행예정및미환수::TITLE3"); //Sheet1 여러개일 때
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{
	TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case 0:
			 sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			 sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case 2:
			 sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case 3:
			 sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab03);
			break;
	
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
        
        fn_search();
        
    }
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

 // Excel Upload 함수
function fnc_exUpload(obj:Dataset, SeetNo) {
	
	obj.enableevent = false;
	obj.clearData();
	obj.enableevent = true;
 

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[SeetNo, obj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(obj);
    
    if(obj.rowcount > 0) {
		obj.updatecontrol = false; 
		fn_afterData(obj.name);
	}
    
    this.setWaitCursor(false, true);
    
    

}

/**
 * 엑셀 후처리 
 */
function fn_afterData(dsGbn){

	if(dsGbn == 'ds_tab00'){

		for (var i=0; i<ds_tab00.getRowCount(); i++) {
		
			ds_tab00.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			sYYMM_data = ds_tab00.getColumn(i,"DT_ENTRY");
			sYYMM = gfn_dateReplace(sYYMM_data);
				
			ds_tab00.setColumn(i,"DT_ENTRY",sYYMM);
			
			//ds_tab00.setColumn(i,"엑셀"," ");
			
			//trace(ds_tab00.getRowType(i));
			
		}
		
		ds_tab00.updatecontrol = true; 
	}else if(dsGbn == 'ds_tab01'){
	
		for (var i=0; i<ds_tab01.getRowCount(); i++) {
		
			ds_tab01.setColumn(i,"엑셀"," ");
		}
		
		ds_tab00.updatecontrol = true;
	
	}else{
	
		for (var i=0; i<ds_tab02.getRowCount(); i++) {
		
			ds_tab02.setColumn(i,"엑셀"," ");
			
		}
		
		ds_tab00.updatecontrol = true;
	}
	
	

}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 항목별 수입/지출 클릭시 해당 자금일보 보여주기
 */
function Tab00_tabpage4_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	div_search.Edt_item.value = ds_tab03.getColumn(e.row,"NM_ITEM");
	Tab00.tabindex = 0;
	fn_search();
}


/**
 * 탭 이동시
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{

	
	switch(e.postindex){
		case 0:
			btn_01.visible = true;
			btn_02.visible = true;
			btn_03.visible = true;
			btn_04.visible = true;
			sta_gridListCnt.position2 = "absolute r:134 w:110 t:87 h:19";
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			btn_01.visible = true;
			btn_02.visible = true;
			btn_03.visible = true;
			btn_04.visible = true;
			sta_gridListCnt.position2 = "absolute r:134 w:110 t:87 h:19";
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case 2:
			btn_01.visible = true;
			btn_02.visible = true;
			btn_03.visible = true;
			btn_04.visible = true;
			sta_gridListCnt.position2 = "absolute r:134 w:110 t:87 h:19";
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case 3:
			 btn_01.visible = false;
			 btn_02.visible = false;
			 btn_03.visible = false;
			 btn_04.visible = false;
			 sta_gridListCnt.position2 = "absolute r:1 w:62 t:86 h:19";
			 sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab03);
			break;
	
	}
}


/**
 * 탭 수정시
 */
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{
	var dsGbn;

	switch(e.preindex){
		case "0":
			dsGbn = comSys.isDsUpdateChk(ds_tab00);		
			break;
		case "1":
			dsGbn = comSys.isDsUpdateChk(ds_tab01);		
			break;
		case "2":
			dsGbn = comSys.isDsUpdateChk(ds_tab03);
			break;
		default:;

	}
	
	if(dsGbn==true){ 
		alert("수정중 탭 이동 불가 ");
		return false;
	}
}
