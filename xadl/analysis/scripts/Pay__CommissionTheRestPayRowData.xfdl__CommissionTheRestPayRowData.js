/********************************************************************************
 * Name			: CommissionTheRestPayRowData.xfdl
 * Title		: 수수료외지급(건별)
 * Desc			: 수수료외지급(건별)
 * 작성자		: S.H.J
 * 작성일		: 2016.06.23
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 // 20170511 s 체크비트
 var bErrorYn = false;
 var nRecCnt = 0;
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
			 {code:"IS01", dsName:"ds_codelist0",selecttype:"A",targetObj:div_search.cbo_insure}
			 
			 ,{code:"IS01", dsName:"ds_IS01_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"ISRCORPCD", edit: false}
			 ,{code:"IS01", dsName:"ds_IS01_2", targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"ISRCORPCD", edit: false}
				 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 그리드,점포리스트 콤보 셋팅가져오기
    fnc_getDept(); 
    
    ds_codelist0.updateSortGroup("S:+NO_SORT");	
    
    // 기본적으로 전월 셋팅.//////////////////////
    var today = Base.date.getDate();
   div_search.cp_periodMonthCal00.setData([gv_LastMonth, today]);
    /////////////////////////////////////////////////
    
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
	var TabGbn = Tab00.tabindex;
	var sOutDs = "";
	switch(TabGbn){
		case 0:
			sOutDs = "ds_tab00=ds_output";
			break;
		case 1:
			sOutDs = "ds_tab01=ds_output";
			break;
	}


 	var sDeptCd = fn_ogranLastVal();
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sDateS = div_search.cp_periodMonthCal00.getData()[0];
	var sDateE = div_search.cp_periodMonthCal00.getData()[1];
	
	ds_input.setColumn(0,"보험사코드",sInsure);
	
		fsp_clear();
		fsp_addSearch("pay:CommissionTheRestPayRowData_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutDs	// outDs
			,"TABINDEX="+TabGbn+" 점포코드="+sDeptCd+" 시작년월="+sDateS+" 종료년월="+sDateE// args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	
	var sInDs = "";
	
	var TabGbn = Tab00.tabindex;
	
	var sDsGbn = "";
	
	switch(TabGbn){
		case 0: 
			sInDs = "ds_input=ds_tab00:U";
			sDsGbn = ds_tab00;
			break;
		case 1: 
			sInDs = "ds_input=ds_tab01:U";
			sDsGbn = ds_tab01;
			break;
	}

	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(sDsGbn))
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		fsp_clear();
		fsp_addSave(
			"pay:CommissionTheRestPayRowData_i"	// insert
			, ""	// update
			, "pay:CommissionTheRestPayRowData_d" // delete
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
			,sInDs 	// inDs
			,""	// outDs
			,"TABINDEX="+TabGbn	// args 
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
	var TabGbn = Tab00.tabindex;
	
	if(TabGbn == 0){
	
		ds_tab00.enableevent = false;
		ds_tab00.deleteRow(ds_tab00.rowposition);
		ds_tab00.enableevent = true;
	}
	else{
		ds_tab01.enableevent = false;
		ds_tab01.deleteRow(ds_tab01.rowposition);
		ds_tab01.enableevent = true;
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

	var fv_TabGbn = Tab00.tabindex;
	var sOutds;
	
	switch(fv_TabGbn){
		case "0":
			sOutds = Tab00.tabpage1.exGrid00;
			sType = Tab00.tabpage1.text;
			break;
		case "1":
			sOutds = Tab00.tabpage2.exGrid00;
			sType = Tab00.tabpage2.text;
			break;
		default:;
		}

if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(sOutds, "","Sheet1",false);   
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
     
    var TabGbn = Tab00.tabindex;
    
	switch(TabGbn){
		case 0:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
	}
}

/**
 * 엑셀업로드 원수사 매칭
 */
function fn_afterExcel(ErrorCode, ErrorMsg, TrId)
{	

	var TabGbn = Tab00.tabindex;
	
	//trace(ds_excelData.rowcount);
	
	trace("탭 " + TabGbn);
	
	nRecCnt++;
	
	switch(TabGbn){
		case 0:
			if ( Base.isEmpty(ds_excelData.getColumn(0,"지점")) ){
			  //comSys.showMsg("지점코드 등록여부를 확인해 주세요!","E"); 
			  //return;
			  bErrorYn = true;
			}
						
			ds_tab00.setRowType(TrId,Dataset.ROWTYPE_INSERT);
			ds_tab00.setColumn(TrId,"ISRCORPCD",ds_excelData.getColumn(0,"보험사코드"));
			ds_tab00.setColumn(TrId,"CD_REGION",ds_excelData.getColumn(0,"본부"));
			ds_tab00.setColumn(TrId,"CD_DIVISION",ds_excelData.getColumn(0,"지사"));
			ds_tab00.setColumn(TrId,"CD_BRANCH",ds_excelData.getColumn(0,"지점"));
			
			if(nRecCnt == ds_tab00.rowcount && bErrorYn == true){
				comSys.showMsg("지점코드 등록여부를 확인해 주세요!","E"); 
			}
			
			break;                                                 
		case 1:
			trace(nRecCnt);
			trace(ds_tab01.rowcount);
			if ( Base.isEmpty(ds_excelData.getColumn(0,"사원코드")) ){
				//comSys.showMsg("설계사코드 등록여부를 확인해 주세요!","E"); 
				bErrorYn = true;
			}
			
			ds_tab01.setRowType(TrId,Dataset.ROWTYPE_INSERT);
			ds_tab01.setColumn(TrId,"ISRCORPCD",ds_excelData.getColumn(0,"보험사코드"));
			ds_tab01.setColumn(TrId,"CD_REGION",ds_excelData.getColumn(0,"본부"));
			ds_tab01.setColumn(TrId,"CD_DIVISION",ds_excelData.getColumn(0,"지사"));
			ds_tab01.setColumn(TrId,"CD_BRANCH",ds_excelData.getColumn(0,"지점"));
			ds_tab01.setColumn(TrId,"NO_EMP",ds_excelData.getColumn(0,"사원코드"));
			ds_tab01.setColumn(TrId,"사원명",ds_excelData.getColumn(0,"사원명"));
			
			if(nRecCnt == ds_tab01.rowcount && bErrorYn == true){
				comSys.showMsg("설계사코드 등록여부를 확인해 주세요!","E"); 
			}
			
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

/**
 * 점포명 콜백
 */
function fn_afterSearch1(ErrorCode, ErrorMsg)
{
	//trace(ds_dept.saveXML());
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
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
 
 /**
 * Excel Upload 함수
 */
function fnc_exUpload(upObj:Dataset,SheetNo) {
	
	upObj.clearData();
	upObj.deleteAll();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[SheetNo, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		//fv_saveBtn.enable = true;
		upObj.updatecontrol = false;
		fn_ExcelMatching();
	}
    
    this.setWaitCursor(false, true);

}

/**
 * 엑셀 매칭
 */
function fn_ExcelMatching(){

	var sInsure = '';
	var sData = '';
	
	var TabGbn = Tab00.tabindex;
	
	// 20170511 s 체크비트
	bErrorYn = false;
	nRecCnt = 0;
	
	if(TabGbn == 0){

		for (var i=0; i<ds_tab00.getRowCount(); i++) {
		
			sInsure = ds_tab00.getColumn(i,"ISRCORPCD");
			sData = ds_tab00.getColumn(i,"AGENCY_CODE");
			
					fsp_clear();
					fsp_addSearch("pay:CommissionTheRestPayRowData_excel", false);
					// connect the server 
					fsp_callService(
						""
						,""
						,""	// inDs
						,"ds_excelData=ds_output"	// outDs
						,"TABINDEX="+TabGbn+" AGENCYCODE="+sData+" ISRCORPCD="+sInsure// args 
						,"fn_afterExcel"
						,true   //isErrorNotCall
						,false  //isNotShow
						,true  //isSync
						,i  //서비스요청 ID
						);
				}
				
		ds_tab00.updatecontrol = true;
	
	}else if(TabGbn == 1){
	
		for (var i=0; i<ds_tab01.getRowCount(); i++) {
		
			sInsure = ds_tab01.getColumn(i,"ISRCORPCD");
			sData = ds_tab01.getColumn(i,"JOIN_CODE");
			
					fsp_clear();
					fsp_addSearch("pay:CommissionTheRestPayRowData_excel", false);
					// connect the server 
					fsp_callService(
						""
						,""
						,""	// inDs
						,"ds_excelData=ds_output"	// outDs
						,"TABINDEX="+TabGbn+" ISRCORPCD="+sInsure+" JOINCODE="+sData// args 
						,"fn_afterExcel"
						,true   //isErrorNotCall
						,false  //isNotShow
						,true  //isSync
						,i  //서비스요청 ID
						);
				}
				
		ds_tab01.updatecontrol = true;
	
	}

}

// 그리드,점포리스트 콤보 셋팅가져오기
function fnc_getDept(){

    fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_All", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   					// inDs
		,"ds_DeptList=ds_output1"	// outDs
		,"사용여부=Y 점포레벨="			// args 
		,"fn_afterSearch1"
		,true
		);
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case 0:
			fnc_exUpload(ds_tab00,0);
			break;
		case 1:
			fnc_exUpload(ds_tab01,1);
			break;
			
	}
	
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	//comSys.exportExcel2(Grid00, "상품코드_양식", "상품코드_양식", false);
	comSys.ExportMultSheet("수수료외지급_양식", "Grid00::지점코드::TITLE1,Grid01::설계사코드::TITLE2"); //Sheet1 여러개일 때
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
	  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
