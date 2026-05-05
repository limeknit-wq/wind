// /********************************************************************************
//  * Name			: JisaOrJijumDeductMaking.xfdl
//  * Title			: 지사(지점별)기본공제
//  * Desc			: 지사(지점별)기본공제
//  * 작성자		: S.H.J
//  * 작성일		: 2016.09.26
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
	
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
	

}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sGbn    = div_search.cbo_cdType.value;
	var sType   = comSys.transNullToEmpty(div_search.Combo00.value);// 반영유형
		
		fsp_clear();
		fsp_addSearch("pay:JisaOrJijumDivid_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_output_div"	// outDs
			,"점포코드="+sDeptCd+" 업적년월="+sYYMM+" 분담금대상여부="+sGbn+" 분담금반영유형s="+sType // args 
			,"fn_afterSearch"
			,true
			);

}

function fn_search_excel()
{	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sGbn    = div_search.cbo_cdType.value;
	var sType   = comSys.transNullToEmpty(div_search.Combo00.value);// 반영유형
		
		fsp_clear();
		fsp_addSearch("pay:JisaOrJijumDivid_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list_excel=ds_output_div"	// outDs
			,"점포코드="+sDeptCd+" 업적년월="+sYYMM+" 분담금대상여부="+sGbn+" 분담금반영유형s="+sType // args 
			,"fn_afterSearch_excel"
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
 
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "pay:JisaOrJijumDivid_u"	// update
			, "pay:JisaOrJijumDivid_d"	// delete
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

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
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
   sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
    
}

function fn_afterSearch_excel(ErrorCode, ErrorMsg)  // 엑셀양식 업로드용...
{	
   comSys.exportExcel2(Grid00, "지사분담금 양식", "Sheet1", false);
    
}

function fn_afterSave_upload(ErrorCode, ErrorMsg)  // 업로드 후....
{	
     if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
 
        fn_search();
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

function fn_afterSave_close(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        div_search.btn_02.enable=false;
        div_search.btn_01.enable=false;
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
/**
 * 공제자료생성
 */
function div_search_btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//저장하시겠습니까 질의
    if(comSys.showMsg("자료가 존재하면 기등록자료를 삭제하고 생성됩니다."+"\n\n 자료생성을 하시겠습니까?","Q"))
    {
		var sYYMM 	= div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSingle("pay:JisaOrJijumDivid_batch", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sYYMM// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 소계 설정
 */
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	switch(obj.value){
		case "T":
			ds_list.keystring = "G:본부+지사";
			break;
		default:
			ds_list.keystring = "";
	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_list.getRowType(ds_list.rowposition);
	
	if(e.col == 5) {
		fn_searchGrdSawon("swLD"); 
	}
}
function fn_searchGrdSawon(nType) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		var nRow = ds_list.rowposition;
	
		if(nType == "swLD") {
			ds_list.setColumn(nRow, "사원코드",	rtn[0]);
			ds_list.setColumn(nRow, "사원명",	rtn[1]);
		} else {
			ds_list.setColumn(nRow, "수금사원코드",	rtn[0]);
			ds_list.setColumn(nRow, "수금사원명",	rtn[1]);
			
			ds_list.setColumn(nRow, "본부코드",		rtn[5]);
			ds_list.setColumn(nRow, "본부명",		rtn[6]);
			ds_list.setColumn(nRow, "지사코드",		rtn[7]);
			ds_list.setColumn(nRow, "지사명",		rtn[8]);
			ds_list.setColumn(nRow, "지점코드",		rtn[9]);
			ds_list.setColumn(nRow, "지점명",		rtn[10]);
			ds_list.setColumn(nRow, "팀코드",		rtn[11]);
			ds_list.setColumn(nRow, "팀명",			rtn[12]);
		}
	}
}


function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo)
{
   if(ds_list.rowcount > 0)
     fn_search_excel();
   else {
     alert("  먼저 분담금 리스트를 조회하세요!");
     return; 
  }	
}

function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo)
{
   if(ds_list.rowcount > 0){
      ds_list_upload.clearData();
	  fn_uploadExcel();
	}
   else {
     alert("  먼저 분담금 리스트를 조회하세요!");
     return; 
  }	
  
	
}
function fn_uploadExcel() {
	var sPath = comSys.fileDialog("LOAD", "", "");
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
	//Grid00.redraw(false);
	 ds_list_upload.enableevent = false;
    
     
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, ds_list_upload.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	//sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_upload);
	
    for(var i = 0; i < ds_list_upload.rowcount; i++) { 
		ds_list_upload.setRowType(i,'i'); 
	 }
     
	
	 ds_list_upload.enableevent = true;
	//Grid00.redraw(true);	 
	this.setWaitCursor(false, true);
	
	fn_save_upload();
	// 로딩 커서 종료
	
}

function fn_save_upload()
{	

    
    //for(var i = 0; i < ds_list_upload.rowcount; i++) {  
	//	trace( ds_list_upload.getRowType(i)); 
	// }
	 
	 
     //저장할(변경또는 추가) 데이터가 없으면 취소
    if(ds_list_upload.rowcount == 0)
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
 
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"pay:JisaOrJijumDivid_upload"	// insert
			, "pay:JisaOrJijumDivid_upload"	// update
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
			,"ds_input=ds_list_upload:A"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave_upload"
			,false
		);
	}
}
 

function div_search_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
		//저장하시겠습니까 질의
    if(comSys.showMsg(" 지사분담금 작업이 마감됩니다. 이후 다시 생성하시려면, 전산실 문의하세요."+"\n\n 마감처리 하시겠습니까?","Q"))
    {
		var sYYMM 	= div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSingle("pay:pay_close_prc", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sYYMM+" 항목구분=지사분담금 마감구분=T"// args 
			,"fn_afterSave_close"
			,false
		);
	}
}
