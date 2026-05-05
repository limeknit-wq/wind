/********************************************************************************
 * Name			: PayUpload.xfdl
 * Title		: 수입수수료 업로드 
 * Desc			: 보험사별, 수입수수료 추출 업로드.
 * 작성자		: IC,KIM
 * 작성일		: 2016.2.28
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = gv_DeptCode; // 회사전체..코드
 
 var fv_NO_EMP  =    gv_userId;
 var fv_ePos = '';   // 엑셀내린 column의 클릭 위치
 var fv_fName = '';  // 엑셀 선택..항목명...
 var fv_bindDataSet ="ds_output_list"; 
  // 조직변수 1~10개 생성...   
  var fv_deptCode01 = '';
  var fv_deptCode02 = '';
  var fv_deptCode03 = '';
  var fv_deptCode04 = '';
  var fv_deptCode05 = '';
  var fv_deptCode06 = '';
  var fv_deptCode07 = '';
  var fv_deptCode08 = '';
  var fv_deptCode09 = '';
  var fv_deptCode10 = '';
  
  var fv_chkExcelNewColumn = true;  // 엑셀항목추가로, 추출자릿수가 맞지 않을경우. 체크값.
  
  var fv_iDatsetCnt_org = 0;
  var fv_iDatsetCnt = 0;
  var fv_iRowDisplayCnt = 0;
  var fv_iProcCnt = 5000;  // DB에 한번에 올리는 처리건수 
  
  var fv_outHeadName,fv_outBodyName;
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
// 	div_detail.edt_cdProgram.valid = "required";
// 	div_detail.edt_nmProgram.valid = "required";
// 	div_detail.cbo_cdProgramGbn.valid = "required";
// 	div_detail.mae_noDisplay.valid = "required";
// 	div_detail.edt_noLevel.valid = "required,max:4";
// 	
    div_search.Combo00.valid = "required";
    div_addColumn.Edit00.valid = "required";
	//공통코드 설정
	var param = [
	       //  {code:"OG25", dsName:"ds_cdGbn1",  selecttype:"A",targetObj:div_search.cbo_cdAuthority} 
	           {code:"IS01", dsName:"ds_cdGbn",  selecttype:"S",targetObj:div_search.Combo00} // 보험사...
	       // ,{code:"OG02", dsName:"ds_OG02",    selecttype:"S",targetObj:div_detail00.Combo01} 
	       // ,{code:"IS20", dsName:"ds_IS20",    selecttype:"S",targetObj:div_detail00.Combo03} // 지역..  
	       // ,{code:"SY00", dsName:"ds_cdJobres",selecttype:"A",targetObj:div_search.cbo_cdJobres} 
	       // ,{code:"IS74", dsName:"ds_74",selecttype:"B",targetObj:div_search00.exGrid00,bindcolumn:"계약상세정보",edit:"false"} 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	
	ds_cdGbn.filter("STR_RELATION2 == 'L'");	
	ds_cdGbn.updateSortGroup("S:+NO_SORT");

    //계약구분 가져오기
	fn_getContractCD();

	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
	
	//엑셀내보내기
	fv_btnYN_excel ='T';
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
    div_search.Combo00.index=1;
    //fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{


    st_STitle.text = div_search.Combo00.text;
	fnc_getWorkList(div_search.Combo00.value,div_search.Combo00.text);
	
	div_RtnList.Tab00.tabpage1.Div00.visible=false;
	ds_RAW_data.clearData();
	ds_output_list.clearData();
	
	
    
  
  /*  
  var sCd_Dept = fn_ogranChoice(); // 선택한 최종조직코드
  if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
   
	fsp_clear();
	fsp_addSearch("organization:select_org_tree", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree=ds_output"	// outDs
		,"CD_DEPT="+sCd_Dept
		,"fn_afterSearch"
		,true
	);
	*/
}

/**
 * 메뉴설정 조회
 */
function fn_searchMnu()
{
    var sNoEmp = ds_userList.getColumn(ds_userList.rowposition,"NO_EMP");
	fsp_clear();
	fsp_addSearch("company:EmpAuthPgm_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"NO_EMP="+sNoEmp
		,"fn_afterSearchMnu"
		,true
	);    
}

/**
 * 신규 호출
 */
function fn_new()
{
   var nRow;
   var sInsuCode = div_search.Combo00.value;
   
   if(sInsuCode == ""){
     comSys.showMsg("보험사를 선택하세요","I");
     return false;
   } 
   
   nRow = ds_work_list.addRow();
   ds_work_list.setColumn(nRow,"보험사코드",sInsuCode);
   
   
}

/**
 * 삭제 호출
 */
function fn_delete()
{ 
     if(ds_work_list.rowcount == 0) return;
	 ds_work_list.enableevent = false;
	 ds_work_list.deleteRow(ds_work_list.rowposition);
	 ds_work_list.enableevent = true;
}

/**
 * 저장 호출
 */
function fn_save(tid)
{
   if(!comValid.isValid(div_search)) return;
   
   
   if( tid == '1'){										//테이블
		if(ds_work_list.rowcount == 0) return;
		
		if( comSys.isDsUpdateChk(ds_work_list)==true ){
			if(comSys.showMsg("C0001","Q")){         
							
				fn_save_WorkList();
			}	  
		}
		else
		{ 
			comSys.showMsg("I0010","I");        
			return;
		}  
   } else if (tid == '2') {								//패턴
		if(ds_pattern.rowcount == 0) return;
		
		if( comSys.isDsUpdateChk(ds_pattern)==true ){
			if(comSys.showMsg("C0001","Q")){         
											  
				fn_savePattern();
		  
			}	  
		}
		else
		{ 
			comSys.showMsg("I0010","I");        
			return;
		}
   }   

}

function fn_save_WorkList(){
 /*   if(ds_work_list.rowcount == 0) return;    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_work_list))
    {
        comSys.showMsg("I0010","I");        
        return;
    }        
    if(comSys.showMsg("C0001","Q"))
    {
*/
		//trace(ds_list.saveXML());		     
		fsp_clear();
		//fsp_addSave("pay:PayUpload_01_i", "", 0, "", "N");
		//fsp_addSingle("pay:PayUpload_01_i", "", 0, "N");
		fsp_addSave(
			  "pay:PayUpload_01_i"	// insert
			, "pay:PayUpload_01_i"	// update
			, "pay:PayUpload_01_d"	// delete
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
			,"ds_input=ds_work_list:U"	// inDs
			,""// outDs
			,"등록사원코드="+fv_NO_EMP		// args 
			,"fn_afterSave"
			,false
		);
	//}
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
   var sGrid;  // 그리드명
   var sDSName;
   var sISRName=div_search.Combo00.text;
   var sSheetName = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"); // 시트명
   sSheetName = sSheetName.replace("RAW_","");
   var sFileName = sSheetName; // 파일명
   
   if (div_RtnList.Tab00.tabindex==0) {
       sGrid= div_RtnList.Tab00.tabpage1.exGrid00;  // 그리드명
       sDSName=ds_output_list;
   } else {   
       sGrid= div_RtnList.Tab00.tabpage2.exGrid01;  // 그리드명
       sDSName=ds_rtnList;
   }
      // sGrid.selecttype = "row";
      
      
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
         
//    if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
//       comSys.exportExcel2(sGrid, sFileName,sSheetName,false); 
//       //sGrid.selecttype = "area";  
//      // comSys.exportExcel2(fv_Grd, pv_menuTitle, pv_menuTitle, false);
//    }   
   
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
 
/**
 * 화면 닫기 전 체크 함수 (필요없으면 함수를 없애거나 리턴값이 true를 적용)
 */
function fn_beforClose()
{
    if(comSys.isDsUpdateChk(ds_work_list))
    {
        return false;
    }
    else
    {
        return true;
    }   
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
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	//gfn_showMessage("1","04","","KR",[ds_list.rowcount]);	
	
	//trace(ds_list.saveXML());
	//comSys.showMsg("I0003","I",[ds_list.rowcount]);
	 grd_tree.setTreeStatus(0,true);
	 sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
}

function fn_afterSearchMnu(ErrorCode, ErrorMsg)
{

    sta_gridListCnt2.text = comSys.getGridRowCntText(ds_list);
}
/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["정산항목 저장"]);
        fnc_getWorkList(div_search.Combo00.value,div_search.Combo00.text);          
    }
}
function fn_afterSave_Fix(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        fnc_getRST();          
    }
}
function fn_afterUpload(ErrorCode, ErrorMsg) 
{ 
 
 
    if(ErrorCode == -1 )
    {
        comSys.showMsg("E0002","E",["업로드"]); 
        //alert(ErrorMsg);
    }
    else
    {        
        this.setWaitCursor(false,true);
        //var dt = new Date();    
        //trace("end upload ==>"+dt);
        comSys.showMsg("I0004","I",["업로드"]);        
        //fnc_getWorkList(div_search.Combo00.value);          
    }
}

function fn_afterSave_getPattern(ErrorCode, ErrorMsg) 
{ 
 //trace(ErrorMsg);
 
    if(ErrorCode == -1 )
    {
        comSys.showMsg("E0002","E",["추출패턴저장"]); 
        //alert(ErrorMsg);
    }
    else
    {        
         
        comSys.showMsg("I0004","I",["추출패턴저장"]);  
        fnc_getPattern();    
    }
}

function fn_afterSave_mkField(ErrorCode, ErrorMsg) 
{ 
 //trace(ErrorMsg);
 
    if(ErrorCode == -1 )
    {
        comSys.showMsg("E0002","E",[ErrorMsg]); 
        //alert(ErrorMsg);
    }
    else
    {        
         
        comSys.showMsg("I0004","I",["테이블 항목관리"]);  
        div_addColumn.visible=false; // 컬럼추가
        div_delColumn.visible=false; // 컬럼삭제
        fnc_getWorkList(div_search.Combo00.value,div_search.Combo00.text);
    }
}
function fn_afterDel(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["삭제"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["건삭제"]);
        //fnc_getWorkList(div_search.Combo00.value);          
    }
}
function fn_afterDel2(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["삭제"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["삭제"]);
        ds_rtnList.clearData();
        
        //fnc_getWorkList(div_search.Combo00.value);          
    }
}
//////////////////////////////////////////////////////////////////////////////

// 업로드 건별 리스트 가져오기...
function fn_AftergetUploadList(){ 
    
    // 컬럼항목 위치 찾기..
    var idx  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "증권번호");
    var idx2 = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "계약번호");
    
    
    // 해당컬럼의 DisplayType 변경하기..
    if ( idx >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idx, "displaytype", "text"); 
    if (idx2 >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idx2, "displaytype", "text"); 
     
    var tabNm = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
    
    //각 원장별로 설정
	var idxN = -1;
    if (tabNm == "RAW_PCA생명_모집고객SVC"){
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "마감월");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
		idxN = -1;
		
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "발생월");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
		idxN = -1;
		
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "응당월");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
    } else if ( tabNm == "RAW_교보생명_건별데이타") {
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "수금자");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
		idxN = -1;
		
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "모집자");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
	} else if ( tabNm == "RAW_메트라이프생명_인별") {
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "모집자코드");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
    } else if ( tabNm == "RAW_메트라이프생명_증번별") {
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "모집자코드");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
		
		idxN = -1;
		
		idxN  = div_RtnList.Tab00.tabpage2.exGrid01.getBindCellIndex("body", "수금자코드");
		if ( idxN >= 0) div_RtnList.Tab00.tabpage2.exGrid01.setCellProperty("body", idxN, "displaytype", "text");
    } 
}

// 패턴항목추출 리스트 포맷셋팅...
function fn_after_worklist(){ 

    var tblName = ds_work_list.getColumn(ds_work_list.rowposition,'테이블명');
    ds_basicCode.filter("테이블명=='"+tblName+"' ");
    var nRowCnt = ds_basicCode.rowcount; 
    
     
	//for(var k=0;k<ds_RAW_data.colcount;k++){  // 그리드 헤더 초기화..
    //  exGrid01.setCellProperty("head", k, "background", ""); 
    //}
    
    for(var j=0;j<ds_output_list.colcount;j++){  // 그리드 헤더 초기화..
      div_RtnList.Tab00.tabpage1.exGrid00.setCellProperty("head", j, "text", "");       
    } 
    for(var i =0;i<nRowCnt; i++){  
	    div_RtnList.Tab00.tabpage1.exGrid00.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
     }
            
}
 
/*
function fn_after_worklist(){ 
    // 테이블 레이아웃 가져오기..
     ds_excel.updatecontrol = false; 
	 var nColcnt = ds_excel.colcount;
	 
   // 사용안할 칼럼 삭제...	삭제시에는 뒤에..부터.. 
   for(var i=11;i>=0; i--){   
       ds_excel.deleteColumn(i); 
       //trace(i);
    }
    ds_excel.deleteColumn('등록자');
    ds_excel.deleteColumn('등록일자');
    ds_excel.deleteColumn('수정자');
    ds_excel.deleteColumn('수정일자');
     
    ds_excel.updatecontrol = true;
    exGrid00.binddataset="ds_excel";
    exGrid00.createFormat();
    
}*/

// 콤보에서 선택된 조직 맨 마지막값가져오기.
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
function fn_afterGetOrgDept(){  
    /*
    var sFromDt = ds_detail.getColumn(0,"NOTICEFROM");
	var sToDt = ds_detail.getColumn(0,"NOTICETO");
	if(!(Base.isEmpty(sFromDt) || Base.isEmpty(sToDt))) div_detail1.cp_periodCal00.setData([sFromDt,sToDt]);
	*/
	
    // 컴포지트(달력)에 값을 보여줄때, ds에서 가져오는 방법    
    var sDtFrom = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"DT_FROM"); 
    div_detail00.cp_monthCal00.setData(sDtFrom); 
    var sDtTo = ds_dept_mst.getColumn(0,"DT_TO");
    div_detail00.cp_monthCal01.setData(sDtTo); 
    
    var sDtChange = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"DT_CHANGE"); 
    div_detail00.cp_monthCal02.setData(sDtChange); 
    //trace(sDtChange); = undefined
    
//    var sSdate = ds_dept_mst.getColumn(0,"DT_TO");
//    div_detail00.cp_dayCal00.setData(sSdate); 
  //  var sCal01 = cp_dayCal00.
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 관리자용 원수사 가져오기
 */
function fn_getWSSCD(){

    fsp_clear();
	fsp_addSearch("company:IncomeCalItemMaster_Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_WSSCD=ds_output_insure"	// outDs
		,""	// args 
		,""
		,true
	);   	 
}

/////////////////////////////////////////////////////////////////////////////////////////
//////////  == 1만건 단위로 나워서 업로드 되게 //////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////

// 동적으로 데이터 셋 생성 
function fnc_createDS(){

	
   
    var iRowCnt = div_RtnList.Tab00.tabpage1.exGrid00.rowcount; 
    //trace(iRowCnt);
    
    var iDbGridCnt = parseInt(iRowCnt / fv_iProcCnt);  
      //trace(iDbGridCnt);
    var sLastGbn = "";
    var sDelGbn  = "Y";
    var iRowRealCnt = 0;
    fv_iRowDatsetCnt = 0;
     
    fv_iDatsetCnt = iDbGridCnt;
    fv_iDatsetCnt_org = iDbGridCnt;
    //if (iDbGridCnt == 0) iDbGridCnt = 1;
    div_RtnList.Tab00.tabpage1.Div00.visible=true;
    
    //trace('2');
    
     for( var k=0;k<=iDbGridCnt;k++){
        fv_iRowDatsetCnt = 0;
        sDelGbn = "";
        sLastGbn = "";
		strDsName ="dsRAW_"+k;
		objDataset = new Dataset();
		objDataset.name = strDsName;
		this.addChild(strDsName, objDataset);      
		for(var i =0;i<100; i++){
			objDataset.addColumn("column"+i,"String",120);
		}
		var row = objDataset.addRow();
		//Grid00.binddataset = strDsName;
		//for(var i =0; i<3; i++){
		//	objDataset.setColumn(row,"column0"+i,"테스트"+i);
		//	Grid00.setCellProperty("body",i,"text","bind:column0"+i);
		//}
		
		//trace(objDataset.saveXML());
		iRowCnt  = fv_iProcCnt * (k);
		iRowCnt2 = fv_iProcCnt * (k+1);
		
		if(iDbGridCnt==0){
		  ds_output_list.filter("currow<"+iRowCnt2);  
		  objDataset.copyData(ds_output_list,true);
		  sLastGbn = 'Y';
		  sDelGbn = 'Y';
		}  
		else {
		  ds_output_list.filter("currow>="+iRowCnt+"&&currow<"+iRowCnt2);
		  objDataset.copyData(ds_output_list,true);
		  if(k==iDbGridCnt) sLastGbn = 'Y';
		  if(k==0) sDelGbn = 'Y';
		  
		} 
	  } 
	  
	  //trace('3');
	  
	 var chkgbn = div_RtnList.Tab00.tabpage1.chkgbn.value;  // 기존 항목에 추가로 업로드시 체크 
	 ds_output_list.filter("");
	 ds_output_list.clearData(); 
	 
	 //trace(chkgbn);
	 
	 fnc_dbproc(chkgbn,'N',"dsRAW_0",dsRAW_0); // 첫번째 디비등록은 여기서 부터시작...
	  
	 div_RtnList.Tab00.tabpage1.Div00.visible=true;
	 div_RtnList.Tab00.tabpage1.Div00.Grid00.visible=true;    
}	


function fnc_dbproc(sDelGbn,sLastGbn,strDsName,objDataSet){ //( 처리Row건수, 당월삭제여부(첫번째건),마지막건여부,데이터셋명)
 
var chkdate = div_search.cp_monthCal00.getData();  
var tbName  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
var spName = "P_"+tbName;  
var insuCode = div_search.Combo00.value;
var sCallback ="upload233";
var totCnt = objDataSet.rowcount; 
   
 // trace("totCnt: "+totCnt+'-fv_iRowDisplayCnt: '+fv_iRowDisplayCnt);
  fv_iRowDisplayCnt = totCnt;  
  //trace(totCnt+"-"+sDelGbn+"-"+sLastGbn+"-"+strDsName);
  //trace("totCnt2: "+totCnt+'-fv_iRowDisplayCnt2: '+fv_iRowDisplayCnt);
  transaction(strDsName
	          , "FSPService::Jsp/save_upload.jsp?gbn=01&tbName="+tbName+
	            "&spName="+spName+
	            "&chkdate="+chkdate+
	            "&insuCode="+insuCode+
	            "&totCnt="+totCnt+
	            "&sLastGbn="+sLastGbn+
	            "&chkgbn="+sDelGbn+
	            "&sNoEmp="+fv_NO_EMP
	          ,	"input="+strDsName+":A",  "out_ds=output", "in_var2=2"
	          , "fn_callback_upload"
	          , true, 0, false ); 
}
function fn_callback_upload(strSvcId, nErrorCode, strErrorMsg)
{        
	    //this.setWaitCursor(false,true);
		if( nErrorCode < 0 ){
			 comSys.showMsg("E0002","E",[strErrorMsg]); 
			 this.setWaitCursor(false,true);
			 
			 for(var i=0;i<=fv_iDatsetCnt_org;i++){
			 strDsName ="dsRAW_"+i;
             var v_rtnObj  = this.removeChild(strDsName);   
		     }		    
		      
		      
		}	 
		else {
		    //trace(fv_iRowDisplayCnt+" 건 처리되었습니다");
            //this.setWaitCursor(false,true);
            
            //strSvcId // 기존디비제거..  
            var v_rtnObj  = this.removeChild(strSvcId);   
                       
             fv_iDatsetCnt = fv_iDatsetCnt -1;  // 디비처리횟수 - 1
		     var iDsSeq = fv_iDatsetCnt_org - fv_iDatsetCnt; // 디비처리횟수(org) - (디비처리횟수 - 1)		  
		     strDsName ="dsRAW_"+iDsSeq;  // dsRAW_1 부터시작, dsRAW_0 은 위에서 첫번째로 처리함.		     
		     var oDs = this.objects[strDsName];
		     var iCnt = 0;
		      
		     if(iDsSeq==0) iDsSeq=1;
		     if(fv_iRowDisplayCnt < fv_iProcCnt) {
		         iCnt = ds_RAW_data.rowcount-1;
		       }
		     else   
		         iCnt = (fv_iRowDisplayCnt * iDsSeq);
		    // if(fv_iDatsetCnt > 0) 
		     var nRow = ds_result_txt.addRow();
             ds_result_txt.setColumn(nRow,'결과',iCnt+" 번째 자료 업로드 되었습니다"); 
		       
		     		    
		    if(fv_iDatsetCnt < 0) {  // 완료...		    		        
		          	
					var chkdate = div_search.cp_monthCal00.getData();  
					var tbName  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"); 
					var insuCode = div_search.Combo00.value;  
	     	         	     	         
					fnc_after_callback_upload(chkdate,tbName,insuCode);	// 최종완료후 처리...////				
			  
		    }
		   // DB처리..  
		   if(fv_iDatsetCnt >= 0) {		  
				fnc_dbproc('','',strDsName,oDs);                
			  }
			 
		}	 
    
 }  
 
 // 최종업로드후, 업데이트 작업....
 function fnc_after_callback_upload(chkdate,tbName,insuCode){
      //  exec P_PayUpload_수입자료업데이트 '"+chkdate+"','"+insuCode+"','"+tbName+"'  ";
	  //	 SQL = SQL + " exec P_PayUpload_보험사별_업로드_정산항목 'C','"+insuCode+"', '"+tbName+"','','','','', '"+chkdate+"'  ";
		
		var nRow = ds_input_raw.addRow();
		ds_input_raw.setColumn(0,"업적년월",chkdate);
	    ds_input_raw.setColumn(0,"보험사코드",insuCode);	
	    ds_input_raw.setColumn(0,"테이블명",tbName);
	    
	    //trace(ds_input_raw.saveXML());
	                 
		fsp_clear();
		fsp_addSingle("pay:PayUpload_updateList", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input_raw:A"	// inDs
			,""// outDs 
 			,"업적년월="+chkdate+		// args 
  			 " 보험사코드="+insuCode+
 			 " 테이블명="+tbName 
			,"fn_callback_upload_final"
			,false
		);
	}

 function fn_callback_upload_final(strSvcId, nErrorCode, strErrorMsg){
  
      if( nErrorCode < 0 ){
			 comSys.showMsg("E0002","E",[strErrorMsg]);  
			 return;
		}	 
		else {
				fn_callback_upload_final_check();
				
// 		     comSys.showMsg("원수사 건별자료 업로드 완료! ","I");
// 		    // if (Base.isEmpty(ds_work_list.getColumn(ds_work_list.rowposition,'업로드횟수'))) iCnt = 0; 
// 		    // else iCnt = ds_work_list.getColumn(ds_work_list.rowposition,'업로드횟수') + 1;
// 		     
// 		     //ds_work_list.setColumn(ds_work_list.rowposition,'업로드횟수',iCnt);
// 		     ds_work_list.setColumn(ds_work_list.rowposition,'업적년월',div_search.cp_monthCal00.getData());
// 		     return;
		}        
 }
 
function fn_callback_upload_final_check()
{
	
	var chkdate = div_search.cp_monthCal00.getData();  
	var tbName  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"); 
	
	ds_upload_input.setColumn(0,"업적년월",chkdate);
	ds_upload_input.setColumn(0,"테이블명",tbName);
	    
	trace(ds_upload_input.saveXML());
	                 
	fsp_clear();
	fsp_addSingle("pay:PayUpload_check", "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_upload_input:A"	// inDs
		,"ds_upload_result=ds_output"	// outDs 
 		,""
		,"fn_callback_upload_final_check_result"
		,false
	);
}

function fn_callback_upload_final_check_result(strSvcId, nErrorCode, strErrorMsg)
{
	if( nErrorCode < 0 ){
		comSys.showMsg("E0002","E",[strErrorMsg]);  
		return;
	}	 
	else {
				
		var r1 = ds_upload_result.getColumn(0,"증번미매칭");
		var r2 = ds_upload_result.getColumn(0,"계약상태미매칭");
		var rX = false;
				
		if (r1 == "0"){
			r1 = '없음';
		} else {
			rX = true;
		}
		
		if (r2 == "0"){
			r2 = '없음';
		} else {
			rX = true;
		}
		
		
		if(rX == true){
			comSys.showMsg("보험사 건별자료 업로드를 완료하였으나 미매칭 건이 있습니다!!!\n\n" + 
						"추출결과조회에서 확인하세요!!\n\n" +
						"[미매칭건]" +
						"\n\n증번미매칭= " + r1 +
						"\n\n계약상태미매칭= " + r2,"I");
						
			div_RtnList.Tab00.tabindex = 1;
			
		} else {
			comSys.showMsg("보험사 건별자료 업로드를 완료!" ,"I");
		}
		// if (Base.isEmpty(ds_work_list.getColumn(ds_work_list.rowposition,'업로드횟수'))) iCnt = 0; 
		// else iCnt = ds_work_list.getColumn(ds_work_list.rowposition,'업로드횟수') + 1;
		     
		//ds_work_list.setColumn(ds_work_list.rowposition,'업로드횟수',iCnt);
		ds_work_list.setColumn(ds_work_list.rowposition,'업적년월',div_search.cp_monthCal00.getData());
		return;
		}    
}
 
////////////////////////////////////////////////////////////////////////////////////
////////////// 동적저장처리..end ///////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////

function fnc_getWorkList(sInsuCode,objVal){ // 조회...작업리스트...보험사별..
    
    var tblNm = 'RAW_지급_'+objVal;
	fsp_clear();
	fsp_addSearch("pay:PayUpload_PayOut_01_s", false);
	fsp_addSearch("pay:PayUpload_02_s", false); // 업로드할 테이블 정보가져오기... 
	fsp_addSearch("pay:PayUpload_PayOut_02_s", false); // 추출 테이블 정보가져오기... 
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_work_list=ds_output ds_basicCode=ds_output2 ds_table=ds_output3"	// outDs Multi...
		,"보험사코드="+sInsuCode+" 테이블명="+tblNm
		,"after_getWorkList"
		,true
	);    
	
} 
 function after_getWorkList(){
 
    div_RtnList.Tab00.tabpage1.Div00.visible=false;
    var sRowType = ds_work_list.getRowType(ds_work_list.rowposition);       
    ds_RAW_data.clearData();
	ds_output_list.clearData();	 
	ds_rtnList.clearData();
	
	div_RtnList.Tab00.tabpage1.sta_gridListCnt00.text=0; 
	div_RtnList.Tab00.tabpage2.sta_gridListCnt00.text=0; 
	    	 
   //if (sRowType !='2'){  // Dataset.ROWTYPE_INSERT
     fn_after_worklist();
     fnc_getPattern();     
  //}
  
}   
function fnc_getPattern(){ // 조회...패턴가져오기...보험사코드, 테이블명.. 

    var sInsuCode = div_search.Combo00.value;
    var sTblNm = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"); 
    
	fsp_clear();
	fsp_addSearch("pay:PayUpload_pattern_s", false); // 업로드할 테이블 정보가져오기...
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_pattern=ds_output"	// outDs Multi...
		,"보험사코드="+sInsuCode+" 테이블명="+sTblNm
		,""  // fn_getUploadList
		,true
	);    
	
}  
function fn_savePattern()
{ 
		     
		fsp_clear();
		//fsp_addSave("pay:PayUpload_01_i", "", 0, "", "N");
		//fsp_addSingle("pay:PayUpload_01_i", "", 0, "N");
		fsp_addSave(
			  "pay:PayUpload_pattern"	// insert
			, "pay:PayUpload_pattern"	// update
			, "pay:PayUpload_pattern_d"	// delete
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
			,"ds_input=ds_pattern:U"	// inDs
			,""// outDs
			,"보험사코드="+div_search.Combo00.value+	
			 " 테이블명="+ds_work_list.getColumn(ds_work_list.rowposition,"테이블명")+		
			 " 등록사원코드="+fv_NO_EMP		// args 
			,"fn_afterSave_getPattern"
			,false
		);
	//}
}

function fnc_getRST(){  
 
  if ( ds_work_list.rowcount == 0 ) return;
  
  sbindDataSet ="ds_rtnList";
  div_RtnList.Tab00.tabpage2.exGrid01.binddataset=sbindDataSet;	
    
  fnc_getRtnList(); // 결과리스트 호출
}
function fnc_getRtnList(){ // 

    var chkdate = div_search.cp_monthCal00.getData();  // 업적년월 
    var sTblNm  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"); 
    
    var sChkGbn = div_RtnList.Tab00.tabpage2.Radio00.value;  // 전체(00), 증번미매칭(01), 계약상태미매칭(02)
    
    var sTime_S = comSys.transNullToEmpty(div_search.edt_Time_s.text);  //시작 회차
 	var sTime_E = comSys.transNullToEmpty(div_search.edt_Time_e.text);  //종료 회차
    var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
    
    var sDeptCd   = fn_ogranLastVal();  // 점포코드
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	   
	fsp_clear();
	fsp_addSearch("pay:PayUpload_rtnList_s", false); 
	// connect the server sChkGbn
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_rtnList=ds_output"	// outDs Multi...
		,"업적년월="+chkdate+" 테이블명="+sTblNm+" 매칭여부="+sChkGbn+" 시작회차="+sTime_S+
		 " 종료회차="+sTime_E+" 증권번호="+sContractNo+" 점포코드="+sDeptCd
		,"fn_AftergetUploadList"
		,true
	);    
	
} 

 /* 엑셀파일의 항목과 패턴저장된 항목과 일치하지 않을때...
    엑셀항목명 자릿수로 위치 체크함, 색깔로 표현해주기... */
function fnc_chkExcelNewColumn(){
  
   var sExcelNm = '';   
   var sDbFieldNm = ''; 
   var iPos = '0';
   var iPosFnm='';
   
   for(var j=0; j < ds_pattern.rowcount;j++){
    	
       iPos = ds_pattern.getColumn(j,"엑셀위치");
       iPosFnm = 'Column'+iPos;
       
       sDbFieldNm = ds_pattern.getColumn(j,"엑셀항목명");    // 디비에 저장된 패턴..  
       if (!Base.isEmpty(sDbFieldNm)) {  
         sDbFieldNm = sDbFieldNm.replace(" ", "");
       }  
       
       sExcelNm   = ds_RAW_data.getColumn(0,iPosFnm);           // 실제 엑셀 파일, 필드명...
       //var v_regExp = new RegExp("'");
       if (!Base.isEmpty(sExcelNm)) {       
		  sExcelNm = sExcelNm.replace(" ", "");
	   }
	   	   
       if (sDbFieldNm != 'undefined'){
		  if (sExcelNm != sDbFieldNm){ 
		      exGrid01.setCellProperty("head", iPos, "background", "yellow");
		      fv_chkExcelNewColumn = false;
		      //trace(j+") sExcelNm :"+ sExcelNm +" , sDbFieldNm="+sDbFieldNm);
		      		  
          }
       }       
   }

}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


/*

function ds_authority_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_search();
}
*/
function ds_userList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{ 
   //저장할(변경또는 추가) 데이터가 없으면 취소
	if(comSys.isDsUpdateChk(ds_rtnList)==true)
	{
		if(comSys.showMsg("추출결과조회에서 변경된 데이터가 있습니다.\n\n 저장 하시겠습니까?","Q"))
		{
			fn_saveResults('Y');
			
		} else {
			div_RtnList.Tab00.tabpage1.Div00.visible=false;
		   div_RtnList.Tab00.tabpage1.Div00.Grid00.visible=false;
		   ds_result_txt.clearData();
		   
			var sRowType = ds_work_list.getRowType(ds_work_list.rowposition);       
			ds_RAW_data.clearData();
			ds_output_list.clearData();	 
			ds_rtnList.clearData();
			
			div_RtnList.Tab00.tabpage1.sta_gridListCnt00.text=0; 
			div_RtnList.Tab00.tabpage2.sta_gridListCnt00.text=0; 
					 
		   if (sRowType !='2'){  // Dataset.ROWTYPE_INSERT
			 fn_after_worklist();
			 fnc_getPattern();     
			}
		} 

	} else {
	
		div_RtnList.Tab00.tabpage1.Div00.visible=false;
		   div_RtnList.Tab00.tabpage1.Div00.Grid00.visible=false;
		   ds_result_txt.clearData();
		   
			var sRowType = ds_work_list.getRowType(ds_work_list.rowposition);       
			ds_RAW_data.clearData();
			ds_output_list.clearData();	 
			ds_rtnList.clearData();
			
			div_RtnList.Tab00.tabpage1.sta_gridListCnt00.text=0; 
			div_RtnList.Tab00.tabpage2.sta_gridListCnt00.text=0; 
					 
		   if (sRowType !='2'){  // Dataset.ROWTYPE_INSERT
			 fn_after_worklist();
			 fnc_getPattern();     
			}
	}
}
  
 
 
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
 /*
   switch
   {
       case 0 : ds_list.addRow(); 
       default : break;
     
   }
	if(Tab00.tabindex = 0)
	{
	
	}
	*/
}

function div_detail00_btn_09_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p01", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        ds_dept_mst.setColumn(0,"CD_DIVISION",rtn[0]);
        div_detail00.upOrg.value = rtn[1];
    }    
}

function div_detail00_btn_10_onclick(obj:Button,  e:ClickEventInfo)
{ 
	var sDtChange = div_detail00.cp_monthCal02.getData();   
	if(sDtChange == '' ) {
	   comSys.showMsg(" 개편일자를 확인하세요","w");
	    return;
	} 		
	//ds_dept_mst.setColumn(0,"DT_CHANGE",sDtChange);
	ds_dept_mst.setColumn(0,"DT_CHANGE",sDtChange);
	ds_dept_mst.setColumn(0,"NO_REGIST",gv_userId);	
	ds_dept_mst.setColumn(0,"GBN","P");
	
	if(ds_dept_mst.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_dept_mst))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
        
    if(comSys.showMsg("C0001","Q"))
    {
        //var sNoEmp = ds_person_mst.getColumn(ds_userList.rowposition,"NO_EMP");
        // trace("sNoEmp ==>"+sNoEmp);
		fsp_clear();
		fsp_addMulti("insaorg:OrgRegPgm_02_i", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_dept_mst:U"	// inDs
			,""// outDs
			,""		// args 
			,"fn_afterSave"
			,false
		);
	}	
}
function Radio00_canitemchange(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='0'){
	   grd_tree.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_tree.treeinitstatus= "collapse,all";
	   grd_tree.setTreeStatus(0,true);
	}
}

function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value; 
	ds_cdGbn.filter("STR_RELATION2 == '"+rdoVal+"'" ); 
	st_STitle.text = "보험사";
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
    ds_output_list.filter("");
	ds_output_list.clearData(); 
	
	ds_RAW_data.filter("");
	ds_RAW_data.clearData();
	 
	var sPath = comSys.fileDialog("LOAD","","");
	var sSheetName = ds_work_list.getColumn(ds_work_list.rowposition,"시트명"); 
    this.setWaitCursor(true,true);
    fv_chkExcelNewColumn = true;  // 엑셀항목추가로 패턴 변경여부 체크 
    div_RtnList.Tab00.tabindex=0; // 수수료추출탭열기..
    div_RtnList.Tab00.tabpage1.Div00.visible=true;
     
    exGrid01.redraw(false);	 
	ds_RAW_data.enableevent = false; 
	ds_output_list.enableevent = false; 
    //var bSucc = comSys.oExtComp.excelMultiImportByIndex (
    var bSucc = comSys.oExtComp.excelImportByName (
        sPath, 
		sSheetName,        // sheet 명
		"ds_RAW_data",  // 데이타셋 명..					
		1,                // 데이터셋의 컬럼정보 사용여부..( 사용1, 무시0 )
		1,                // 1:일반숫자형식, 0:지수형식추출
		1,                // 소숫점자리수 지점
		1,         // row 불러올 위치...: 1번 제목 라인..
		1,                // numcheck
		1,               /* /skipcol*/
		1);              //intColStart : Column 시작 위치 지정
     
     exGrid01.redraw(true);	 
	 ds_RAW_data.enableevent = true; 
	
     if (bSucc==-1){
         comSys.showMsg(" sheet 명이 맞지 않거나, 파일에 문제가 있습니다.","I");  
         this.setWaitCursor(false,true);
         return false;
     } 
    
    // objExtCommon.excelImportByIndex(file.fullpath,0,"ds_RAW_data",1);
    // exGrid01.redraw(false);
	// exGrid01.createFormat(); 
	 //exGrid01.setRealColSize(0, 0);
	//trace(exGrid01.getCurFormatString());
	// exGrid01.redraw(true);
	
	// drag 를 위하여, 사전에 자리를 만들어 놓는다.      
	//ds_output_list.copyData(ds_RAW_data,true);
	  
   // div_RtnList.Tab00.tabpage1.exGrid00.redraw(false);	 
	 
	 // 잡아놓은 자리 clear 시킨다...	 	 
	    
	 	 for(var j=0; j < ds_RAW_data.rowcount ;j++){ 	
	 	 	  var nRow = ds_output_list.addRow();
	//		  for(var k=0;k< ds_output_list.colcount;k++){
				 ds_output_list.setColumn(nRow,"Column0",''); 
	//		  }
		 } 
		 
	//div_RtnList.Tab00.tabpage1.exGrid00.redraw(true);	
	ds_output_list.deleteRow(ds_RAW_data.rowcount-1)			  
	ds_output_list.enableevent = true; 			  
	
	if(ds_pattern.rowcount<1){ // 패턴셋팅을 위한 자리 생성..
      // fnc_out_pattern();
    }
	// 컬럼정보 안맞는거 체킹	
	fnc_chkExcelNewColumn();
				 	   
    // 계약상세정보 셋팅
    fnc_ordDetailSet();
    //trace("ds_list01 rowtype ==>"+ds_excel_data.getRowType(0));
    sta_gridListCnt1.text = comSys.getGridRowCntText(ds_RAW_data);    
    div_RtnList.Tab00.tabpage1.Div00.visible=false;
    this.setWaitCursor(false,true);
    div_RtnList.Tab00.tabpage1.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_output_list); 
    
    
    if(!fv_chkExcelNewColumn) {
		   comSys.showMsg("엑셀자료의 변경으로 패턴이 변경되었습니다.[패턴 재설정 필요]","I");        
           return;
	}
			
}

function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	st_STitle.text = div_search.Combo00.text;
	fnc_getWorkList(obj.value,obj.text);
	
	div_RtnList.Tab00.tabpage1.Div00.visible=false;
	ds_RAW_data.clearData();
	ds_output_list.clearData();
	
	//fnc_getTblInfo(obj.text);
}
 function div_search00_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) 
{

//   trace("aaa");
//   alert("dddd");
   //div_RtnList.Tab00.tabpage1.Div00.visible=false;
   //div_RtnList.Tab00.tabpage1.Div00.Grid00.visible=false;
   //ds_result_txt.clearData();
/*   
   var sRowType = ds_work_list.getRowType(ds_work_list.rowposition);       
    ds_RAW_data.clearData();
	ds_output_list.clearData();	 
	ds_rtnList.clearData();
	
	div_RtnList.Tab00.tabpage1.sta_gridListCnt00.text=0; 
	div_RtnList.Tab00.tabpage2.sta_gridListCnt00.text=0; 
	    	 
   if (sRowType !='2'){  // Dataset.ROWTYPE_INSERT
     fn_after_worklist();
     fnc_getPattern();     
  }
  */
}

function fn_RawUpload()
{
  //저장할 데이터가 없으면 취소
    if(ds_output_list.rowcount > 0)
    {		
         if(comSys.showMsg("C0001","Q")==true)
         {
            fnc_createDS();  //fn_dbproc();  // 업로드 처리... 
         }       
    }
    else { 
	    comSys.showMsg("I0010","I");        
        return;
	}
}
 
function div_search00_btn_12_onclick(obj:Button,  e:ClickEventInfo)
{
        var tbName  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
        var spName = "P_"+tbName;
        
        if(ds_work_list.rowcount > 0)        
			if(comSys.showMsg("프로시져를 생성하시겠습니까?","Q")){
				// sp 변경처리...         
				fsp_clear();		
				fsp_addSingle("pay:PayUpload_03_i", "", 0, "");
				// 서버 호출 
				fsp_callService(
					""
					,""
					,"ds_input =ds_input"	// inDs
					,"" // outDs
					," SP="+spName		// args 
					,"fn_afterSave"
					,false
				);
			 }
			 else {
			   return false;
			 }	
		else {
		   comSys.showMsg("생성할 정산항목을 선택하세요!","I");       
		   return;
		 }		 
}
	
  

function ds_rtnList_onload(obj:Dataset, e:DSLoadEventInfo)
{ 
  div_RtnList.Tab00.tabpage2.exGrid01.createFormat(); 
  div_RtnList.Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_rtnList);
	 
}

function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
 	fv_ePos   = e.col;                           // 위치값. 
	fv_fName  = ds_RAW_data.getColumn(0,e.col); // 필드제목명.
 
    
    
	// trace("fv_fName=> "+fv_fName);
	
	// 체크한거 색깔넣기
	//obj.setCellProperty("body", e.col, "background", 'papayawhip');
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//div_upExcel.Edit02.value = e.col;
	
	
	 var x = fv_ePos;  // 엑셀에서 클릭한 col
     var y = e.col;  // 표준포맷에서 클릭한  col
     
     fv_outHeadName = obj.getCellProperty("head", y, "text");
     fv_outBodyName = obj.getCellProperty("body", y, "text").replace("bind:","");
     
     var xNam = fv_fName;  // 엑셀에서 클릭한 col head 명
     
    if(xNam!='') {
      fnc_moveExcelRow(x,y);
      fnc_setPattern(x,y,xNam); // 패턴셋팅     
    }
}
function fnc_moveExcelRow(x,y){   // 위치선정 data 추출..
 
          ds_output_list.enableevent=false;
          div_search00.exGrid00.redraw(false);
          
		  for(var j=1; j < ds_RAW_data.rowcount ;j++){ 								  
			 								
				 //##  ' 제거하는 부분..
				  var strText = ds_RAW_data.getColumn(j,x);
				  if(strText == null || strText == ""){
										     
				  }
				  else {
				    var v_ret = null;
				    strText = comSys.transNullToEmpty(strText); // 공백제거...
					var v_regExp = new RegExp("'");
					v_ret = strText.replace(v_regExp, "");
					v_ret = v_ret.replace('[', ""); 
					v_ret = v_ret.replace(']', "");
					v_ret = v_ret.replace(',', ""); 
					 
       			     ds_output_list.setColumn(j-1,y,v_ret); 
					
				  }
		   } // end of for 
		  ds_output_list.enableevent=true;  
		  div_search00.exGrid00.redraw(true);
	     div_RtnList.Tab00.tabpage1.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_output_list);
	     fv_fName = '';
	//}	
}  

// 패턴셋팅...============================================================================
function fnc_setPattern(x,y,xNam){  // y:수납위치..
     
    //var insuCode = fnc_insuCode();	// 보험사코드  
    var tblName = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"); 
    // var colName = ds_format.getColumn(0,y);
    var colName = div_RtnList.Tab00.tabpage1.exGrid00.getCellProperty("head",y,"text");     
     
     // 먼저 등록된 패턴이 있는지 체크..
     var colNameYN = 'N';
     for(var i=0;i<ds_pattern.rowcount;i++){ 
        if (colName == ds_pattern.getColumn(i,'항목명')){
            ds_pattern.setColumn(i,'엑셀위치',x);
            ds_pattern.setColumn(i,'수입위치',y);
            ds_pattern.setColumn(i,'엑셀항목명',xNam);
            colNameYN = 'Y';
        }                
     }
     if(colNameYN == 'N') {
		 var nRow = ds_pattern.addRow(); 
		 ds_pattern.setColumn(nRow,'보험사코드',div_search.Combo00.value);  // 보험사코드
		 ds_pattern.setColumn(nRow,'테이블명',tblName);     // 테이블명
		 ds_pattern.setColumn(nRow,'항목명',colName);       // 추출항목명
		 ds_pattern.setColumn(nRow,'엑셀위치',x);               // 엑셀좌표
		 ds_pattern.setColumn(nRow,'수입위치',y);               // 추출좌표   
		 ds_pattern.setColumn(nRow,'엑셀항목명',xNam);      // 엑셀추출항목명.
     }
     
}

function div_search00_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_savePattern();
}

function div_search00_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{ 
     if(ds_pattern.rowcount == 0) return;
	 ds_pattern.enableevent = false;
	 ds_pattern.deleteRow(ds_pattern.rowposition);
	 ds_pattern.enableevent = true;   
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
   var nRow;
   var sInsuCode = div_search.Combo00.value;
   
   if(sInsuCode == ""){
     comSys.showMsg("보험사를 선택하세요","I");
     return false;
   } 
   
   nRow = ds_work_list.addRow();
   ds_work_list.setColumn(nRow,"보험사코드",sInsuCode);
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	 if(ds_work_list.rowcount == 0) return;
	 ds_work_list.enableevent = false;
	 ds_work_list.deleteRow(ds_work_list.rowposition);
	 ds_work_list.enableevent = true;
}

// function div_search00_btn_13_onclick(obj:Button,  e:ClickEventInfo)
// {
//    div_RtnList.Tab00.tabpage1.Div00.visible=false;
//    fnc_filterData('N');
// 
// }
/* 패턴으로 추출... */
function fnc_filterData(sGbn){  
	 var x;
     var y;
     var strNam;
     var strNam2;
     var strText;
     var bGbn=false;
     
      if(ds_RAW_data.rowcount == 0){
        alert("   엑셀파일을 먼저 불러오세요. ");
        return false;
      }  
     
     if(ds_pattern.rowcount == 0){
        alert("  등록된 추출 패턴이 없습니다! ");
        return false;
      }  
     
     if(sGbn=='Y'){
      //  if(comSys.showMsg(" 일괄 패턴추출을 진행하시겠습니까?","Q")){   
           bGbn = true;           
        }
        else {
           bGbn = false;
           return;
        }
     //}     
      
     for(var z=0;z < ds_pattern.rowcount;z++){
        strNam = ds_pattern.getColumn(z,'항목명');
        x = parseInt(ds_pattern.getColumn(z,'엑셀위치'),10); // int 변환...
        y = parseInt(ds_pattern.getColumn(z,'수입위치'),10);
        //strNam2 = ds_pattern00.getColumn(z,'엑셀항목명');
        strNam2 = ds_RAW_data.getColumn(0,x);
	    
	  	if(sGbn=='Y'){
	  	  
	  	     fnc_moveExcelRow(x,y);	
	  	      	      
	  	 
	  	}
	  	else {
			 if(confirm("    "+ strNam + " = "+strNam2+" (엑셀:"+x+"행)을 추출 하시겠습니까?", "Question", "question") ) {
			 // 추출해서 아래로 내리기...
			 fnc_moveExcelRow(x,y);		 	      
			 }
			 else {
			   return false;
			 }
		} 
	 }
	 this.setWaitCursor(false,true);	 
} 
function div_RtnList_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	var tbName    = comSys.transNullToEmpty(ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"));
	var chkdate   = comSys.transNullToEmpty(div_search.cp_monthCal00.getData());  //업적년월 
	var sInsuCode = comSys.transNullToEmpty(div_search.Combo00.value);            //보험사코드
	
	if(comSys.showMsg(" 증권번호 매칭작업을 진행하시겠습니까?","Q")){           
		fsp_clear();		
		fsp_addSearch("pay:PayUpload_matching_u", false);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	 //inDs
			,""  //outDs
			,"업적년월="+chkdate+" 보험사코드="+sInsuCode+" 테이블명="+tbName	//args
			,"fn_afterSave_Fix"
			,false
		);
	}
}

function btn_07_onclick(obj:Button,  e:ClickEventInfo)
{
	 if(ds_RAW_data.rowcount == 0) return;
	 ds_RAW_data.enableevent = false;
	 ds_RAW_data.deleteRow(ds_RAW_data.rowposition);
	 ds_RAW_data.enableevent = true;
	 
	 ds_output_list.deleteRow(1);
	 
}

function div_RtnList_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    if(obj.text=="크게보기"){
		obj.text ="원래대로"; 
		div_RtnList.position2 ="absolute l:0px r:0px t:306px b:1"; 
	}
	else {
	    obj.text ="크게보기";
		div_RtnList.position2 ="absolute l:0px r:0px t:564px b:1"; 
	}
}

function div_search00_btn_14_onclick(obj:Button,  e:ClickEventInfo)
{
	// 테이블 컬럼추가...
	div_addColumn.position2 = "absolute l:752 w:221 t:157 h:115";
	div_addColumn.Edit00.setFocus();
	div_addColumn.visible=true;
	
}

function div_addColumn_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    div_addColumn.Edit00.value='';
	div_addColumn.visible=false;
}

function div_addColumn_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	//밸리데이션 체크
    if(!comValid.isValid(div_addColumn)) return;
    if(!comValid.isValid(div_search)) return;
    var sTblNm = comSys.transNullToEmpty(ds_work_list.getColumn(ds_work_list.rowposition,"테이블명"));
    if (sTblNm==""){
        comSys.showMsg("추출항목을 선택하세요!","E"); 
        return;
    }
    else {
     if(comSys.showMsg(" 해당항목(테이블)에 컬럼을 추가하시겠습니까?","Q")){  
        var sTbName    = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
        var sFieldNm   = div_addColumn.Edit00.value;
        var sFieldType = div_addColumn.Combo00.value;  // 항목타입.
        
	    fsp_clear();		
		fsp_addSingle("pay:PayUpload_mkField_i", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"" //"ds_input=ds_input"	// inDs
			,"" // outDs
			,"테이블명="+sTbName+" 항목명="+sFieldNm+" 항목타입="+sFieldType		// args 
			,"fn_afterSave_mkField"
			,false   // 콜백함수 호출이 필요하지 않을 경우 true
		);
		
		/*
		fsp_addSearch("pay:PayUpload_04_d", false); 
	   fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"tbl="+sTblNm+
		 " edate="+sEdate
		,"fn_afterDel2"
		,true
		);
		*/
		

	  }	
    }
}
 

function div_search00_btn_15_onclick(obj:Button,  e:ClickEventInfo)
{
   if(ds_RAW_data.rowcount > 0 && ds_pattern.rowcount > 0){
	   if(comSys.showMsg(" 일괄 패턴추출을 진행하시겠습니까?","Q")){   
		   div_RtnList.Tab00.tabpage1.Div00.visible=false;
		   div_RtnList.Tab00.tabpage1.Div00.Grid00.visible=false;
		   ds_result_txt.clearData();
		   
			this.setWaitCursor(true,true);
			
			// 다시, 패턴을 일괄로 추출하기 위해...작업.../////////////////////////////////////////
			// drag 를 위하여, 사전에 자리를 만들어 놓는다.      
			//fnc_out_pattern();
			//////////////////////////////////////////////////////////////////////////////////////		 
						
			//-- 패턴으로 내리는부분...
			fnc_filterData('Y');
			//this.setWaitCursor(false,true);
		}
	}
}
// 패턴추출을위한 사전 데이터셋 셋팅..
function fnc_ordDetailSet(){         
	div_RtnList.Tab00.tabpage1.exGrid00.redraw(false);	 
	ds_output_list.enableevent = false;
	
		// 계약상세정보 셋팅 
		var sOrdNam =  ds_work_list.getColumn(ds_work_list.rowposition,'계약상세정보');	  						    
		sOrdNam = ds_IS74.lookup("CD_CODE",sOrdNam,"NM_CODE"); 						   
		 
		if (!Base.isEmpty(sOrdNam))						  	  	
			  for(var k=0;k< ds_output_list.rowcount;k++){ 
				  ds_output_list.setColumn(k,0,sOrdNam); 								     
			  }
		 
	ds_output_list.enableevent = true;	 
	div_RtnList.Tab00.tabpage1.exGrid00.redraw(true); 		  
}

// 패턴추출을위한 사전 데이터셋 셋팅..
function fnc_out_pattern(){

    // 다시, 패턴을 일괄로 추출하기 위해...작업.../////////////////////////////////////////
    // drag 를 위하여, 사전에 자리를 만들어 놓는다.      
	ds_output_list.copyData(ds_RAW_data,true);
	  
	div_RtnList.Tab00.tabpage1.exGrid00.redraw(false);	 
	ds_output_list.enableevent = false;
	
	// 계약상세정보 셋팅 
	var sOrdNam =  ds_work_list.getColumn(ds_work_list.rowposition,'계약상세정보');	  						    
	sOrdNam = ds_74.lookup("CD_CODE",sOrdNam,"NM_CODE"); 						   
		
	 // 잡아놓은 자리 clear 시킨다...	 	 
	 for(var j=0; j < ds_RAW_data.rowcount ;j++){ 		
		  for(var k=0;k< ds_output_list.colcount;k++){
			if(k==0 && !Base.isEmpty(sOrdNam))
			  ds_output_list.setColumn(j,k,sOrdNam); 
			else
			  ds_output_list.setColumn(j,k,''); 
		  }
	 } 
	 
	ds_output_list.enableevent = true;	 
	div_RtnList.Tab00.tabpage1.exGrid00.redraw(true);	
	ds_output_list.deleteRow(ds_RAW_data.rowcount-1)			  

    div_RtnList.Tab00.tabpage1.Div00.visible=false;
}

function div_RtnList_btn_rowdel_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_rtnList.deleteRow(ds_rtnList.rowposition);
}

function div_RtnList_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='0'){
	   grd_tree.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_tree.treeinitstatus= "collapse,all";
	   grd_tree.setTreeStatus(0,true);
	}
}

function fn_saveResults(tId)
{
	var tStatus = false;
	
	if(tId == 'Y')
	{
		tStatus = true;
		
	} else {
		
		// 자료삭제된거 반영.... => 테이블명, 일련번호 로 삭제할것...
		// if(ds_SQL.rowcount == 0) return; 
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_rtnList))
		{
			comSys.showMsg("I0010","I"); 
			return;
		} 
		if(comSys.showMsg("C0001","Q"))
		{
			tStatus = true;
		}
	
	}
	
	if (tStatus == true) {
	
        var sTblNm  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
        var iSeqNo  = ds_rtnList.getColumn(ds_rtnList.rowposition,"일련번호");
         
        fsp_clear();
		
		
		if (ds_rtnList.rowcount == 0)
		{
			var sTblNm  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
			var sEdate  = div_search.cp_monthCal00.getData(); 
				
			if(comSys.showMsg("전체 삭제를 진행 하시겠습니까?\n\n테이블명 : "+sTblNm+
								"\n\n업적년월 : " + sEdate,"Q"))
			{

			   fsp_clear();
			   fsp_addSearch("pay:PayUpload_04_d", false); 
			   fsp_callService(
				""
				,""
				,""   //"ds_input=ds_input"	// inDs
				,"ds_list=ds_output"	// outDs
				,"tbl="+sTblNm+
				 " edate="+sEdate
				,"fn_afterDel2"
				,true
				);
			}			
			
		} else {
		
			fsp_addSave(
				  ""	// insert 
				, ""	// update
				, "pay:PayUpload_rtnList_d"	// delete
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
				,"ds_input=ds_rtnList:U" 	// inDs
				,""	// outDs
				,"테이블명="+sTblNm+	// args 
				 " 일련번호"+iSeqNo
				,"fn_afterDel"
				,false
			);
		
		}
		
		
	}

}

 
 

function fn_deleteTbl(){

	ds_rtnList.deleteAll();
	
         
//   if(comSys.showMsg("삭제하시겠습니까?","Q"))
//     {
//         var sTblNm  = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");
//         var sEdate  = div_search.cp_monthCal00.getData();          
//        // ds_input.clearData();
//        // var nRow = ds_input.addRow();
//        // ds_input.setColumn(nRow,'테이블명',sTblNm);
//        // ds_input.setColumn(nRow,'업적년월',sEdate);
//           
//           
//        fsp_clear();
// 	   fsp_addSearch("pay:PayUpload_04_d", false); 
// 	   fsp_callService(
// 		""
// 		,""
// 		,""   //"ds_input=ds_input"	// inDs
// 		,"ds_list=ds_output"	// outDs
// 		,"tbl="+sTblNm+
// 		 " edate="+sEdate
// 		,"fn_afterDel2"
// 		,true
// 		);
// 		
// 		 
// 	} 
}

function fn_deleteBlank()
{
	var delCount = 0;
	
	for(var i=ds_rtnList.rowcount-1; i>0; i--){
		
		if(ds_rtnList.getColumn(i,"점포코드") == ''){
			ds_rtnList.deleteRow(i);
			delCount = delCount + 1;
		}
	}
	
	if( delCount > 0 )
	{
		comSys.showMsg("점포코드가 없는 빈행이 ( "+delCount+" ) 행 삭제되었습니다!","I");
	} else {
		comSys.showMsg("점포코드가 없는 빈행이 없습니다.","I");
	}	
	
}
 


function div_search00_Button20_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_createDS();
}

function ds_work_list_onload(obj:Dataset, e:DSLoadEventInfo)
{
	 ds_work_list.rowposition=-1;
	 
}

function div_RtnList_Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	// 테이블 컬럼추가...
	if(ds_work_list.rowcount > 0){  
		div_addColumn.position2 = "absolute l:523 w:221 t:632 h:115";
		div_addColumn.Edit00.setFocus();
		div_addColumn.visible=true;
	}
}

function div_RtnList_Tab00_tabpage1_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	fv_fName = '';
}

function div_RtnList_Tab00_tabpage1_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	 if(ds_work_list.rowcount > 0){        
		// 테이블 컬럼 drop.
		div_delColumn.position2 = "absolute l:755 w:217 t:612 h:212";	
		div_delColumn.visible=true;
	 }	
}

function div_delColumn_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	div_delColumn.visible=false;
}

function ds_basicCode_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{	 
	obj.setColumn(e.oldrow, "컬럼_체크", false ); 
} 
 

function div_delColumn_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 해당항목(테이블)에 컬럼을 삭제 하시겠습니까?","Q")){  
	    var sFieldNm = "";
	    for(var j=0; j<ds_basicCode.rowcount;j++){
	      if(ds_basicCode.getColumn(j,"컬럼_체크")==true){
	        sFieldNm = ds_basicCode.getColumn(j,"컬럼명");	        
	      }  
	    }
        var sTbName    = ds_work_list.getColumn(ds_work_list.rowposition,"테이블명");   
             
	    fsp_clear();		
		fsp_addSingle("pay:PayUpload_mkField_i", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"" //"ds_input=ds_input"	// inDs
			,"" // outDs
			,"테이블명="+sTbName+" 항목명="+sFieldNm+" 항목타입=DEL"		// args 
			,"fn_afterSave_mkField"
			,false
		);
		
	  }	  
}

function div_search00_ButtonTEST_onclick(obj:Button,  e:ClickEventInfo)
{
	var fd = new FileDialog;

	var file = fd.open("open", FileDialog.LOAD,"%MYDOCUMENT%");
	file.open(VirtualFile.openRead | VirtualFile.openBinary);

	file.close();

	var objExtCommon = new ExtCommon();
	ds_RAW_data.clearData();
	objExtCommon.excelImportByIndex(file.fullpath,0,"ds_RAW_data",1);
	//trace(DS_SHEET.saveXML());
	exGrid01.redraw(false);
	exGrid01.createFormat();
	//DS_SHEET.addColumn("chk","string",256);
	//Grid00.insertContentsCol(0);
	//Grid00.setCellProperty("body",0,"text","bind:chk");
	//Grid00.setCellProperty("body",0,"col","0");
	//Grid00.setCellProperty("body",0,"edittype","checkbox");
	//Grid00.setCellProperty("body",0,"displaytype","checkbox");
	exGrid01.setRealColSize(0, 0);
	trace(exGrid01.getCurFormatString());
	exGrid01.redraw(true);
	
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_RAW_data); 
}
 

function div_search00_Div00_btn_11_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save('1');
}

function div_search00_Div00_btn_13_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save('2');
}

function div_RtnList_btn_coldel_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!Base.isEmpty(fv_outHeadName) && new String().valueOf(fv_outHeadName) != 'undefined' && comSys.showMsg("'" + fv_outHeadName + "' 열의 데이터를 삭제하시겠습니까?", "Q")) {
		div_RtnList.Tab00.tabpage1.exGrid00.redraw(false);
		ds_output_list.enableevent = false;
		
		//trace(fv_outBodyName);
	
		for(var i = 0; i < ds_output_list.rowcount; i++) {
			ds_output_list.setColumn(i, fv_outBodyName, "");
		}
		
		div_RtnList.Tab00.tabpage1.exGrid00.redraw(true);
		ds_output_list.enableevent = true;
		
		fv_outHeadName = "";
		fv_outBodyName = "";
	}
}

