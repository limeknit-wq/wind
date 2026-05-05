/********************************************************************************
 * Name			: PayUploadList.xfdl
 * Title		: 수수료 업로드 추출 결과 리스트
 * Desc			: 수수료 업로드 추출 결과 리스트
 * 작성자		: S.H.J
 * 작성일		: 2016.07.14
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_deptLevel = 3;
 var fv_WorkGbn;         //fv_WorkGbn : 01(조회), 02(구간조회)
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
	 
	           {code:"IS01", dsName:"ds_cdGbn",  selecttype:"S",targetObj:div_search.Combo00} // 보험사...
	      
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	ds_cdGbn.filter("STR_RELATION2 == 'L' && STR_RELATION4 == 'T'");	
	ds_cdGbn.updateSortGroup("S:+NO_SORT");

    //계약구분 가져오기
	fn_getContractCD();

	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	fnc_getWorkList(div_search.Combo00.value,div_search.Combo00.text);
	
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
	var jumpoNam = comSys.transNullToEmpty(div_search.edt_JumpoNm.text);
	var sInsure = div_search.Combo00.value;
	var sTblNm  = div_search.Combo01.value;
	
	if(Base.isEmpty(sInsure)){
		alert("보험사를 선택하세요.");
		return;
	}
	
	if(Base.isEmpty(sTblNm)){
		alert("정산항목을 선택하세요.");
		return;
	}
	
   fv_WorkGbn = "01";     //fv_WorkGbn : 01(조회), 02(구간조회)
   fn_DataSearch(sTblNm, fv_WorkGbn, jumpoNam);   	  	   
}

//구간조회
function div_search_Btn_Gugan_Search_onclick(obj:Button,  e:ClickEventInfo)
{
	var sInsure = div_search.Combo00.value;
	var sTblNm  = div_search.Combo01.value;
	
	if(Base.isEmpty(sInsure)){
		alert("보험사를 선택하세요.");
		return;
	}	
	
	if(Base.isEmpty(sTblNm)){
		alert("정산항목을 선택하세요.");
		return;
	}
	
   fv_WorkGbn = "02";     //fv_WorkGbn : 01(조회), 02(구간조회)
   fn_DataSearch(sTblNm, fv_WorkGbn);  	
}

//데이터 조회
function fn_DataSearch(sTblNm, sWorkGbn)
{
	var chkdate = div_search.cp_monthCal00.getData();  // 업적년월 
    var sTime_S = comSys.transNullToEmpty(div_search.edt_Time_s.text);  //시작 회차
 	var sTime_E = comSys.transNullToEmpty(div_search.edt_Time_e.text);  //종료 회차
    var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
    
    var sDeptCd   = fn_ogranLastVal();  // 점포코드
    
	var sYYMM_S = div_search.cp_periodMonthCal00.getData()[0];  //조회 시작년월
	var sYYMM_E = div_search.cp_periodMonthCal00.getData()[1];  //조회 종료년월
	
	// 20170322 s 점포추가
	var sJumpoNam = comSys.transNullToEmpty(div_search.edt_JumpoNm.text);
	    
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	
//  	trace("업적년월="+chkdate+" 테이블명="+sTblNm+" 매칭여부=00 시작회차="+sTime_S+
//  		 " 종료회차="+sTime_E+" 증권번호="+sContractNo+" 점포코드="+sDeptCd);
		   
	fsp_clear();
	fsp_addSearch("pay:PayUpload_rtnList_s", false); 
	// connect the server sChkGbn
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_rtnList=ds_output"	// outDs Multi...
		,"업적년월="+chkdate+" 테이블명="+sTblNm+" 매칭여부=00 시작회차="+sTime_S+
		 " 종료회차="+sTime_E+" 증권번호="+sContractNo+" 점포코드="+sDeptCd+" 조회구분="+sWorkGbn+
		 " 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 점포명="+sJumpoNam
		,"fn_AftergetUploadList"
		,true
	);  
}

/**
 * 출력 호출
 */
function fn_print()
{
   alert("출력");
}

/**
 * 엑셀 호출
 */
function fn_excel()
{
   var sGrid = exGrid01;  // 그리드명
   var sDSName = ds_rtnList;
   var sISRName=div_search.Combo00.text;
   var sSheetName = div_search.Combo01.text; // 시트명
   var sFileName = sISRName+'_'+sSheetName+'_원장건별'; // 파일명
        
      
   if (sDSName.rowcount < 5000 ){
	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(sGrid, sFileName,sSheetName,true);   
		  
	   }	
   } else {
	   if(comSys.showMsg(" [속도향상] [CSV]화일로 내문서 폴더에 작업을 진행하시겠습니까?  [취소버튼] 선택시 [엑셀Export] 작업됩니다.","Q")){ 
	      excel_down_csv(sFileName,sGrid);		  
	   } else {
	     comSys.exportExcel2(sGrid, sFileName,sSheetName,true);   
	   }
   }
    
   
}


// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";
    
    var csvdata=  "";
	
	//Head추가
	var nCount = dsNam.getCellCount("Head");
	
	for(var i=0;i<nCount;i++){
		//trace(i+' '+dsNam.getCellText(-1,i));
		
		csvdata= csvdata+ "\""+dsNam.getCellText(-1,i)+"\"";
		if(i!=nCount-1){
			csvdata=csvdata+",";
		}
	}
	
	//return;
	
	//body추가
	 csvdata = csvdata + "\n" +  dsNam.getCsvData() 
	
// 	//Summary추가
//      nCount = dsNam.getCellCount("Summary");
//      if(nCount>0){
//       csvdata = csvdata + "\n";
//      }
//  	for(var i=0;i<nCount;i++){
//  		csvdata= csvdata+ "\""+dsNam.getCellText(-2,i)+"\"";
//  		if(i!=nCount-1){
//  		csvdata=csvdata+",";
//  		}
//  	}
		

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
 	
    /*
		170517 FileDialog00생성 방법 변경.송하나
		var virtualFile = FileDialog00.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
	*/
 	var fdlg = new FileDialog;    
    var virtualFile =  fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;     
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(csvdata);
	vfile.close();
	
}
 

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

// 업로드 건별 리스트 가져오기...
function fn_AftergetUploadList(){ 

	
	
	 exGrid01.setCellProperty("Body",0, "subsumtext", "<소계>");
   // 첫번째 라인 색깔넣기 
   for(var i=0;i<ds_rtnList.colcount;i++){ 
   
	  if(i < 8){
		exGrid01.setFormatColProperty(i,"band","left");
	  }
   
      exGrid01.setCellProperty("Body",i, "background", "expr:currow==0?'#DAEBFC': getRowLevel(currow) > 0 ? 'lavender' : ''");
      exGrid01.setCellProperty("Body",i, "background2", "expr:getRowLevel(currow) > 0 ? 'lavender' : ''");
      exGrid01.setCellProperty("Head",i, "wordwrap", "char");  
     // exGrid01.setCellProperty("Body",i, "selectbackground", "red");
        
      //합계가 있는 항목 align = right 로 설정
      if ( !Base.isEmpty(ds_rtnList.getColumn(0,i))) {
			exGrid01.setCellProperty("body", i, "align", "right"); 
      }
   }  
   
    exGrid01.setFormatRowProperty(0, "size",60, "head"); //그리드 헤드사이즈 수정
    
    var nRow = exGrid01.getFormatColCount(); // 그리드 col 갯수
    exGrid01.deleteContentsCol(nRow-9); // 그리드 col 삭제
   
//    
// 	ds_rtnList.enableevent = false;
// 	ds_rtnList.deleteRow(1); // 합계의 소계 제거
// 	ds_rtnList.enableevent = true;
// 	
   
   
	//trace(ds_rtnList.saveXML());
  
    // 컬럼항목 위치 찾기..
    var idx  = exGrid01.getBindCellIndex("body", "증권번호");
    var idx2 = exGrid01.getBindCellIndex("body", "계약번호");
    var idx3 = exGrid01.getBindCellIndex("body", "계약일자");

    
    // 해당컬럼의 DisplayType 변경하기..
    if ( idx >= 0) exGrid01.setCellProperty("body", idx, "displaytype", "text"); 
    if (idx2 >= 0) exGrid01.setCellProperty("body", idx2, "displaytype", "text");
    if (idx3 >= 0) exGrid01.setCellProperty("body", idx3, "mask", "expr:comSys.transNullToEmpty(계약일자) != '' ? '####-##-##' : ''");

    
   fn_napbang();
     
}

function fn_afternapbang(){ 
	//return;

	var idx  = exGrid01.getBindCellIndex("body", "납입방법");
	if ( idx >= 0) {
		exGrid01.setCellProperty("body", idx, "displaytype", "combo"); 
		exGrid01.setCellProperty("body", idx, "combodataset",ds_napbang.name);
		exGrid01.setCellProperty("body", idx, "combocodecol",'CODE');
		exGrid01.setCellProperty("body", idx, "combodatacol",'NAME');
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
   return sDeptCd;
 } 


/**
* 계약구분 가져오기
*/
function fn_getContractCD(){

    fsp_clear();
	fsp_addSearch("company:CommonCode_01_s", false);
	// connect the server 
	fsp_callService(
		 ""
		,""
		,""	                    // inDs
		,"ds_IS74=ds_output"    // outDs
		,"MOD=CONT_ALL CL_CODE=IS74"  // args 
 		,""	  // 데이터셋 후처리..		
 		,true
	);  
}


/**
* 납방
*/
function fn_napbang(){

	var sInsure = div_search.Combo00.value;

    fsp_clear();
	fsp_addSearch("pay:PayUpload_Napbang", false);
	// connect the server 
	fsp_callService(
		 ""
		,""
		,""	                    // inDs
		,"ds_napbang=ds_output"    // outDs
		,"보험사코드="+sInsure  // args 
 		,"fn_afternapbang"	  // 데이터셋 후처리..		
 		,true
	);  
}

/**
* 정산항목 가져오기..
*/
function fnc_getWorkList(sInsuCode,objVal){ // 조회...작업리스트...보험사별..
    
    var tblNm = 'RAW_'+objVal;
	fsp_clear();
	fsp_addSearch("pay:PayUpload_01_s", false);
	//fsp_addSearch("pay:PayUpload_02_s", false); // 업로드할 테이블 정보가져오기... 
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_work_list=ds_output"// ds_basicCode=ds_output2"	// outDs Multi...
		,"보험사코드="+sInsuCode+" 테이블명="+tblNm
		,""
		,true
	);    
	
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	
	ds_rtnList.clear();
	ds_work_list.clearData();
	div_search.Combo01.value = "";
	
	fnc_getWorkList(obj.value,obj.text);
	
	exGrid01.createFormat();
	
}

/**
* 추출결과리스트 조회
*/
function ds_rtnList_onload(obj:Dataset, e:DSLoadEventInfo)
{ 
	exGrid01.createFormat(); 

	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_rtnList);
	 
}
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
    var sInsuGbn = obj.value;
	ds_cdGbn.filter("STR_RELATION2 == '"+sInsuGbn+"' && STR_RELATION4 == 'T' ");	
	ds_cdGbn.updateSortGroup("S:+NO_SORT");
}
 
function div_search_Combo01_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	ds_rtnList.clear();
	exGrid01.createFormat();
}


function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid01; 
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}


//소계(보기, 숨김)
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	switch(e.postvalue){
		case "숨김":
			ds_rtnList.keystring = "";
			break;
		case "보기":
			ds_rtnList.keystring = "G:점포코드";
			break;
	}

}

