/********************************************************************************
 * Name			: HypotheticalAccIncomeList.xfdl
 * Title		: 가상계좌수금현황
 * Desc			: 가상계좌수금현황
 * 작성자		: S.H.J
 * 작성일		: 2016.10.05
 * 변경사항	:
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_excelYn = "F";
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	
 
	//밸리데이션 설정
	Tab00.tabpage2.exGrid00.valid = "업적년월|required^보험사코드|required^증권번호|required^수금설계사코드|required^최종납입월도|required";
    
    //공통코드 설정
	var param = [
				  {code:"IS01", dsName:"ds_IS01",selecttype:"S",targetObj:div_search.cbo_insure}
				 
				 ,{code:"IS01", dsName:"ds_IS01_2",targetObj:Tab00.tabpage1.exGrid01,bindcolumn:"보험사코드",edit:"false"}
				 ,{code:"HU108", dsName:"ds_HU108_2",targetObj:Tab00.tabpage1.exGrid01,bindcolumn:"전산등록납입방법",edit:"false"}
				 ,{code:"HU108", dsName:"ds_HU108_3",targetObj:Tab00.tabpage1.exGrid01,bindcolumn:"실제납입방법",edit:"false"}
				 ,{code:"IS01", dsName:"ds_IS01_3",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드",edit:"false"}
				 ,{code:"HU108", dsName:"ds_HU108_4",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"전산등록납입방법",edit:"false"}
				 ,{code:"HU108", dsName:"ds_HU108_5",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"실제납입방법",edit:"false"}
	                                                                                       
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
	
	fn_searchData(TabGbn,"F");
		
		
}

function fn_searchData(sGbn, sYN){

	var sDsGbn = "";
	var sNO_EMP = comSys.transNullToEmpty(div_search.edt_FPcd.value); // 사원코드
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);//보험사코드
	
	if(sGbn == 0){
	
		sDsGbn = "ds_list=ds_output_HAIL";
		
		if(sYN == "T"){ //상세조회
			
			sNO_EMP = ds_list.getColumn(ds_list.rowposition,"수금사원코드");
			sInsure = "";
			sGbn = 1;
			
			sDsGbn = "ds_detail=ds_output_HAIL";
			
		}
	
	}else if(sGbn == 1){
	
		if(Base.isEmpty(sInsure)){
			
			alert("조회할 보험사를 선택하세요");
			return;
		}
		
		sDsGbn = "ds_excelUpload=ds_output_HAIL";
		fv_excelYn = "F";
	}
	
	
	var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
	var sDate_S = div_search.cp_periodMonthCal00.getData()[0]; //시작년월
	var sDate_E = div_search.cp_periodMonthCal00.getData()[1]; //종료년월
	

		ds_input.setColumn(0,"점포코드",sCd_Dept);  
		ds_input.setColumn(0,"시작년월",sDate_S); 
		ds_input.setColumn(0,"종료년월",sDate_E); 
		ds_input.setColumn(0,"사원코드",sNO_EMP); 
		ds_input.setColumn(0,"보험사코드",sInsure); 
 
		fsp_clear();
		fsp_addCSVSearch("risk:HypotheticalAccIncomeList_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_HAIL=ds_input"	// inDs
			,sDsGbn // outDs
			,"TABINDEX="+sGbn// args 
			,""
			,true
			);
	


}

/**
 * 저장 호출
 */
function fn_save()
{	
 
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_excelUpload))
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
    
    
    //밸리데이션 체크
	if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
 
  

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		var sDate_S = div_search.cp_periodMonthCal00.getData()[0]; //시작년월
		var sDate_E = div_search.cp_periodMonthCal00.getData()[1]; //종료년월
		
		fsp_clear();
		fsp_addSingle("risk:HypotheticalAccIncomeList_ed", "", 0, "", "B");
		fsp_addSave(
			  "risk:HypotheticalAccIncomeList_iu"	// insert
			, "risk:HypotheticalAccIncomeList_iu"	// update
			, "risk:HypotheticalAccIncomeList_d" // delete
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
			,"ds_input_HAIL=ds_excelUpload:U" 	// inDs
			,""	// outDs
			,"시작년월="+sDate_S+" 종료년월="+sDate_E	// args 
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
	//기본값 셋팅
	var sInsure = div_search.cbo_insure.value;
	
	if(Base.isEmpty(sInsure)){
		
		alert("추가할 보험사를 선택하세요");
		return;
	}
	
	//var sDate = div_search.cp_monthCal00.getData(); //업적년월
	
	
	var nRow = ds_excelUpload.addRow();
	
	//	ds_excelUpload.setColumn(nRow,"업적년월",sDate);
		ds_excelUpload.setColumn(nRow,"보험사코드",sInsure);
		ds_excelUpload.setColumn(nRow,"전산등록납입방법","01");
		ds_excelUpload.setColumn(nRow,"실제납입방법","08");
		
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{

	ds_excelUpload.enableevent = false;
	ds_excelUpload.deleteRow(ds_excelUpload.rowposition);
	ds_excelUpload.enableevent = true;
	
	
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
 
 /**
 * 엑셀 업로드용 사원 정보 가져오기
 */
function fn_SawonData(sData)
{
	 
	fsp_clear();
	fsp_addSearch("risk:HypotheticalAccIncomeList_excel_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_matching=ds_output_HAIL_excel"// outDs
		,"보험사코드="+sData// args 
		,""
		,true   //isErrorNotCall
		);

}


/**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(sGbn){

	var oArgs = "" 
 
    var rtn;
    
    
    switch(sGbn){
		case "S":
			rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs); 
			break;
		case "E":
			rtn = comSys.openPopup("Insaorg::SawonFPList_p01.xfdl", "SawonFPList_p01", oArgs); 		 
	     	break;
	     
	}
    
		if(!Base.isEmpty(rtn))
		{
			switch(sGbn){
				case "S":
					div_search.edt_FPcd.value = rtn[0];
					div_search.edt_FPnm.value = rtn[1];
					break;
				case "E":
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"수금설계사코드",rtn[0]);
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"수금사원코드",rtn[1]);
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"사원명",rtn[2]);
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"점포명",rtn[5]);					 
			     	break;
			}
			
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
    
    Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		ds_excelUpload.updatecontrol = false;
		fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
    
    
}


/**
 * 엑셀 매칭
 */
function fn_excelMatching(){

	var sNo_Emp = '';
	var sData = div_search.cbo_insure.value;
	
	var sYYMM_data =""; // 업적년월
	var sYYMM ="";
	
	var sDate = "";	//계약일
	var sDate_af = "";
	
	for (var i=0; i<ds_excelUpload.getRowCount(); i++) {
	
	 sNo_Emp = comSys.transNullToEmpty(ds_excelUpload.getColumn(i,"수금설계사코드"));
		
		if(!Base.isEmpty(sNo_Emp)){
			ds_excelUpload.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			ds_matching.filter( "사용인코드 == '" + ds_excelUpload.getColumn(i,"수금설계사코드") + "'" );
			
			//공통코드 불러올때 동적으로 생성된 데이터셋
			ds_HU108_2.filter( "NM_CODE == '" + ds_excelUpload.getColumn(i,"전산등록납입방법") + "'" ); 
			ds_HU108_3.filter( "NM_CODE == '" + ds_excelUpload.getColumn(i,"실제납입방법") + "'" ); 
			//------------------------------------------------
			
			sYYMM_data = ds_excelUpload.getColumn(i,"업적년월");
			sYYMM = gfn_dateReplace(sYYMM_data);
				
			ds_excelUpload.setColumn(i,"업적년월",sYYMM);
			
			ds_excelUpload.setColumn(i,"수금사원코드",ds_matching.getColumn(0,"사원코드"));
			ds_excelUpload.setColumn(i,"점포명",ds_matching.getColumn(0,"점포명"));
			ds_excelUpload.setColumn(i,"사원명",ds_matching.getColumn(0,"사원명"));
			ds_excelUpload.setColumn(i,"보험사코드",sData);
			ds_excelUpload.setColumn(i,"전산등록납입방법",ds_HU108_2.getColumn(0,"CD_CODE"));
			ds_excelUpload.setColumn(i,"실제납입방법",ds_HU108_3.getColumn(0,"CD_CODE"));
			
			sDate = comSys.transNullToEmpty(ds_excelUpload.getColumn(i,"계약일"));
			sDate_af = ds_excelUpload.getColumn(i,"최종납입월도");
			if(sDate.length == 2){
				
				ds_excelUpload.setColumn(i,"계약일",sDate_af+sDate);
				
			}
 
		}
	}
	
	ds_excelUpload.updatecontrol = true;
	fv_excelYn = "T";
}

 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	var  sData = div_search.cbo_insure.value;
	
	
	if(Base.isEmpty(sData)){
		
		alert("업로드할 보험사를 선택하세요");
		return;
	}
	
	var sDate_S = div_search.cp_periodMonthCal00.getData()[0];
	var sDate_E = div_search.cp_periodMonthCal00.getData()[1];
	var  sData_text = div_search.cbo_insure.text;
	if(comSys.showMsg("'"+sDate_S+"'년월 부터 '"+sDate_E+"'년월까지의 '"+sData_text+"' 엑셀 데이터를 업로드 하시겠습니까? \n\n※해당 기등록건은 삭제됩니다","Q"))
    {
		//엑셀매칭에 필요한 정보 조회	
		fn_SawonData(sData);
		
		fnc_exUpload(ds_excelUpload);
	}
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Tab00.tabpage2.Grid00, "가상계좌현황_양식", "Sheet1", false);
}


/**
 * 탭별 그리드내 사번찾기 버튼클릭시 
 */
  function Tab00_tabpage2_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	var nRowType = ds_excelUpload.getRowType(ds_excelUpload.rowposition);
		
	if(e.col==5 && nRowType == 2){	// 4번째...col

		fnc_grd_btn_click("E");
		
	}  
	
 }

   
/**
 *  탭이동시  
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{

	var TabGbn = Tab00.tabindex;   
	switch(TabGbn){
		case "0":
			Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			div_search.sta_insure.visible = false;
			div_search.cbo_insure.visible = false;
			break;
		case "1":
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_excelUpload);
			div_search.sta_insure.visible = true;
			div_search.cbo_insure.visible = true;
			break; 
	}
		 
}

 /**
 * 사번찾기 버튼클릭시 
 */
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";
	fnc_grd_btn_click("S");
}
 

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_searchData(0,"T");
}


/**
 * 조회 후 처리
 */
function ds_excelUpload_onload(obj:Dataset, e:DSLoadEventInfo)
{
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_excelUpload);
}

function ds_list_onload(obj:Dataset, e:DSLoadEventInfo)
{
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

function ds_detail_onload(obj:Dataset, e:DSLoadEventInfo)
{
	Tab00.tabpage1.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
}
