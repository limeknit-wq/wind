/********************************************************************************
 * Name			: AddPayUploadPgm.xfdl
 * Title		: 추가수수료 업로드(본사)
 * Desc			: 추가수수료 업로드(본사)
 * 작성자		: S.H.J
 * 작성일		: 2016.04.17
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 

 var fv_sDate, fv_sDateY;
 var gv_IsGridCheckAll = 0; // 그리드 전체 체크

 var fv_excelErr = "F";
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
 * 조회
 */
function fn_search()
{
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sDeptCd = fn_ogranLastVal(); 
	var sNo_Emp	= comSys.transNullToEmpty(div_search.edt_FPcd.text);
	
	
		ds_input.setColumn(0,"MOD","M");
		ds_input.setColumn(0,"ACCYYMM",sYYMM);
		ds_input.setColumn(0,"CD_DEPT",sDeptCd);
		ds_input.setColumn(0,"NO_EMP",sNo_Emp);
		
		
		fsp_clear();
		fsp_addSearch("pay:AddPayUploadPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""// args 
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
    
    //밸리데이션 체크
   
   //if(!comValid.isValid(exGrid00)) return;
   
   
   if(fv_excelErr == "T"){
		alert("엑셀 자료가 잘못되었습니다. 수정 후 다시 업로드 하세요. \n\n※노란 색상 표시 참고");
		return;
   }

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
        
		fsp_clear();
		fsp_addSave(
			"pay:AddPayUploadPgm_iu"	// insert
			, "pay:AddPayUploadPgm_iu"	// update
			, "pay:AddPayUploadPgm_d"	// delete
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
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{

	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	
	var sColor = "";
	
	fv_excelErr = "F";
	for(var i = 0; i < ds_list.getRowCount(); i++){
		
		sColor = ds_list.getColumn(i,"color");
		
		if(sColor == "yellow"){
			
			fv_excelErr = "T"; //엑셀 자료 오류 여부
			
		}
	}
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
	fv_excelErr = "F";
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);	
	
}




function fn_afterSearch2(ErrorCode, ErrorMsg, TrId)
{	
	
		
	
}


/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	fv_excelErr = "F";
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
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
	
	obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);

	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	if(e.col == 1 && gv_IsGridCheckAll==0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "CHECKED", "0");
		}
	}
	
	if(e.col == 1 && gv_IsGridCheckAll == 1){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "CHECKED", "1");
		}
	}
		
	dsObj.enableevent = true;
		
		
}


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
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	ds_info.deleteAll();
	
	var oArgs = "" 
	/*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
    var rtn = comSys.openPopup("Insaorg::SawonFPList_p01.xfdl", "SawonFPList_p01", oArgs);	
    
		

			if(!Base.isEmpty(rtn))
			{	
				ds_info.addRow();
				ds_info.setColumn(ds_info.rowposition,"NO_EMP",rtn[1]);
				ds_info.setColumn(ds_info.rowposition,"NM_EMP",rtn[2]);

			} 

}


// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		//fv_saveBtn.enable = true;
		
		fn_excelMatching();
		
	}
    
    this.setWaitCursor(false, true);
    
   
}

 /**
 * 엑셀 데이터 매칭
 */
function fn_excelMatching(){
 
	var sTAX_YN = "";
	var sDDT_YN = "";
	
	var sCount = 0;
	var sYYYYMM = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y%m");
	
	//return;
	
	for(var i=0; i < ds_list.getRowCount(); i++){

		ds_dept.filter( "사원코드 == '" + ds_list.getColumn(i,"NO_EMP") + "'" );
		
		sCount = ds_dept.getRowCount();
		
		if(sCount > 0){
		 
			ds_list.setColumn(i,"CD_BRANCH",ds_dept.getColumn(0,"점포코드"));
			ds_list.setColumn(i,"지점명",ds_dept.getColumn(0,"지점명"));

			ds_list.setColumn(i,"color","");
			
		}else{
			fv_excelErr = "T"; //엑셀 자료 오류 여부
			ds_list.setColumn(i,"color","yellow");
		}
	
		
		ds_list.setColumn(i,"ACCITEMCODE","F9990");
		
		sTAX_YN = ds_list.getColumn(i,"TAX_YN");
		sDDT_YN = ds_list.getColumn(i,"DDT_YN");
		
		ds_list.setColumn(i,"TAX_YN",sTAX_YN);
		ds_list.setColumn(i,"DDT_YN",sDDT_YN);

		if(sTAX_YN == "T" || sTAX_YN == "예"){
			sTAX_YN = 1;
		}else{
			sTAX_YN = 0;
		}
		
		if(sDDT_YN == "T" || sDDT_YN == "예"){
			sDDT_YN = 1;
		}else{
			sDDT_YN = 0;
		}
		
		ds_list.setColumn(i,"TAX_YN",sTAX_YN);
		ds_list.setColumn(i,"DDT_YN",sDDT_YN);
		ds_list.setColumn(i,"ACCYYMM",sYYYYMM);

	}
	
	ds_dept.filter("");
	

}

 /**
 * 엑셀 업로드시 사원의 소속정보 가져오기
 */
function fn_DeptSearch(){
	
	var sCD_DEPT = fn_ogranLastVal();
	var sYYMM = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y%m");
	
	fsp_clear();
	fsp_addSearch("pay:AddPayUploadPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_dept=ds_output"	// outDs
		,"MOD=EX ACCYYMM=" + sYYMM + " CD_DEPT="+sCD_DEPT// args 
		,"fn_afterDeptSearch"
		);
		
}

function fn_afterDeptSearch(ErrorCode, ErrorMsg){

	fnc_exUpload(ds_list);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg("엑셀 양식을 확인하세요!! 양식에 맞게 업로드 바랍니다. \n\n※업적년월 필드가 있다면 삭제 후 업로드하세요.","Q")){ 
		//엑셀 매칭자료..
		fn_DeptSearch();
	}
	
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(grd_list00, "통합FP정산_추가수수료_양식", "Sheet1", false);
}


/**
 * 정산대상 전체 선택
 */
function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 0) {
		gf_SetGridCheckAll(obj, e);
	}
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	exGrid00.redraw(false);
	ds_list.enableevent = false;

	for(var i = ds_list.rowcount; i >= 0; i--) {
		if(ds_list.getColumn(i, "CHECKED") == "1") {
			ds_list.deleteRow(i);
		}
	}
	
	exGrid00.redraw(true);
	
	ds_list.enableevent = true;
	
	var sColor = "";
	fv_excelErr = "F";
	for(var i = 0; i < ds_list.getRowCount(); i++){
		
		sColor = ds_list.getColumn(i,"color");
		
		if(sColor == "yellow"){
			
			fv_excelErr = "T"; //엑셀 자료 오류 여부
			
		}
	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
