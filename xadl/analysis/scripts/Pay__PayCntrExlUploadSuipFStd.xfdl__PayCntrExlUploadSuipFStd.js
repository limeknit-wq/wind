/********************************************************************************
 * Name			: PayCntrExlUploadSuipFStd.xfdl
 * Title		: 수수료계약업로드(표준)
 * Desc			: 수수료계약업로드(표준)
 * 작성자		: 손혜진
 * 작성일		: 2020.01.22
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

// 날짜 변수 설정
var today;
var sday;
var lstday;
var lstMonth;
var arrTimes;
var startTime;
var nMsg = "     ";

var gv_sawon_level;
var gv_bonbu_code;
var gv_bonbu_name;
var gv_jisa_code;
var gv_jisa_name;
var gv_jijum_code;
var gv_jijum_name;
var gv_EmpCode;
var lv_userCode   = gds_userInfo.getColumn(gds_userInfo.rowposition, 0);
var lv_pattern = false;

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
			 {code:"IS16", dsName:"ds_ItmKnd", selecttype:"", targetObj:null} //상품종류
			,{code:"IS39", dsName:"ds_InCat" , selecttype:"", targetObj:null} //납입방법
			,{code:"IS01", dsName:"ds_insureCode", selecttype:"A", targetObj:null}
			
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	

	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

	gv_sawon_level = gds_userInfo.getColumn(0,'조직권한코드');
    gv_bonbu_code  = gds_userInfo.getColumn(0,'사업단');
    gv_bonbu_name  = gds_userInfo.getColumn(0,'사업단명');
	gv_jisa_code   = gds_userInfo.getColumn(0,'본부');
	gv_jisa_name   = gds_userInfo.getColumn(0,'본부명');
	gv_jijum_code  = gds_userInfo.getColumn(0,'지점');
	gv_jijum_name  = gds_userInfo.getColumn(0,'지점명');
	gv_EmpCode     = gds_userInfo.getColumn(0,'사원코드');
	/*********************************************************************************************/
	// User Function 
	/*********************************************************************************************/

    Tab00.tabpage1.Div03.edate.value = bLastDate;
    Tab00.tabpage2.Div03.edate.value = bLastDate;
    
    var bcNm = gds_userInfo.getColumn(0,"사업단명");
    var bcCd = gds_userInfo.getColumn(0,"사업단");
    Tab00.tabpage1.Div03.edt_bonbu.value = bcNm;
    Tab00.tabpage2.Div00.edt_bonbu.value = bcNm;
		
	fsp_clear();
	fsp_addSearch("pay:PayExUploa_P_S",false);
	
	// 서버 호출 
	fsp_callService(
		"" // actionName
		, "" // cmdName
		, "" // inDs
		, "ds_pattern=ds_output" // outDs
		, "본부코드="+bcCd // args
		, "" // callback
		, false // isErrorNotCall 
		, false // isNotShow 
		, false // isSync 
		, "" // trId
	);
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
// 	div_input.cbo_goodsGbn.codecolumn = "STR_RELATION1";
// 	div_input.cbo_goodsGbn.datacolumn = "STR_RELATION2";
	//ds_IS10.filter("CD_CODE == '' || STR_RELATION4 > '00'");
	Tab00.tabpage2.Div00.cb_insure.index = 0;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
//조회 
function fn_search()
{
		var nFirstcount, nNextcount, nTotalcount ;
		nFirst = true;

		ds_CntrData01.clearData();

		nFirstcount = 100; //spn_firstcount.value ;
		nNextcount =  10000; //spn_nextcount.value ;
		nTotalcount = 1000000;  //spn_totalcount.value ;

		ds_CntrData.firefirstcount = nFirstcount;
		ds_CntrData.firenextcount = nNextcount;
		arrTimes = new Array() ;
		startTime = new Date ; 
		
		var certCode    = Tab00.tabpage2.Div03.certNo.value;      //증권번호
		var insureCode  = Tab00.tabpage2.Div00.cb_insure.value;   //보험사코드
        var StrVerifGbn = Tab00.tabpage2.Div00.cb_VerifGbn.value; //검증결과(00/01/05/10/20/30)
        
        ds_input.clearData();
        ds_input.addRow();
        ds_input.setColumn(0,"gbn","S");
        ds_input.setColumn(0,"마감일자",Tab00.tabpage2.Div03.edate.value);
        ds_input.setColumn(0,"본부코드",gv_bonbu_code);
        ds_input.setColumn(0,"사원코드",Tab00.tabpage2.Div03.edt_EmpCode.value);
        ds_input.setColumn(0,"증권번호",certCode);
        ds_input.setColumn(0,"보험사코드",insureCode);
        ds_input.setColumn(0,"검증결과",StrVerifGbn);
        
        fsp_clear();
		fsp_addSearch("pay:PayExUpload_S",false);
	
		// 서버 호출 
		fsp_callService(
			"" // actionName
			, "" // cmdName
			, "ds_input=ds_input" // inDs
			, "ds_CntrData01=ds_output" // outDs
			, "" // args
			, "fn_callback" // callback
			, false // isErrorNotCall 
			, false // isNotShow 
			, false // isSync 
			, "SEPARATE" // trId
		);
}

function fn_excel(){
	
	if(Tab00.tabindex <> 1) return;
	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(Tab00.tabpage2.Div02.grd_CntrExlData, "","수수료계약업로드(표준)",false);   

}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 //Excel 업로드
function btn_ExlUp_onclick(obj:Button,  e:ClickEventInfo)
{
		//Excel file upload
		btn_new_onclick(); //clear
		fn_uploadExcel(Tab00.tabpage1.Div01.grid_Excel, ds_ExcelData, ds_CntrData); 
}

//Clear 
function btn_new_onclick(obj:Button,  e:ClickEventInfo)
{
		ds_ExcelData.deleteAll();
		ds_CntrData.deleteAll();
		
		for(var i=0 ; i < ds_ExcelData.colcount ; i++){
			Tab00.tabpage1.Div01.grid_Excel.setCellProperty("head",i,"text","");
		}
		Tab00.tabpage1.Div01.grid_Excel.autoSizeCol("col",-1);
		
		//stat_FNm.text = "";
		Tab00.tabpage1.Div01.strTotCnt.text = "0";
		Tab00.tabpage1.Div02.edt_RowCnt.text = 0;
		
		lv_pattern = false;
}

function fn_uploadExcel(objGrid:Grid, objDS:Dataset, objDS2:Dataset)
{ 
		var nFile;	
		nFile = ExlFileDlg.open("FileOpen", ExlFileDlg.LOAD, "%MYDOCUMENT%"); 	
		var objImport = new ExtCommon();

		var GridCnt, arr, startRow;

		// Excel - import ---------------------------------------------------------		
		arr = objImport.excelGetSheetList(nFile.fullpath); // sheet 갯수 array 로	  
		startRow = 1;  // row 시작위치.. 컬럼제목부터..  
		GridCnt  = 0;  

        objDS.enableevent = false;
        try{
            objImport.excelImportByIndex(nFile.fullpath,0,objDS.name,1,1,1,startRow,1,0,1);			
        }catch(error){
            objDS.enableevent = true;
        }
        objDS.enableevent = true;
        
		GridCnt = objDS.getRowCount();
	
		//Excell File Open check	
		if (GridCnt>0){  FOpenChk = true; }
	
		objImport=null;	
		Tab00.tabpage1.Div01.strTotCnt.text = GridCnt-1;
		//stat_FNm.text = nFile.fullpath;		
		
		//Target DS -Row 생성 및 Clear ----------------------------------------------
		objDS2.enableevent = false;
		try{
            for(var i=0; i < objDS.rowcount-1 ;i++){
                objDS2.addRow();
                objDS2.setColumn(i,"적용월",Tab00.tabpage1.Div03.edate.value);
            }
        }catch(error){
            objDS2.enableevent = true;
        }
		objDS2.enableevent = true;
				
		//Data Show -------------------------------------------------------------
		fn_GridToExcelAppend(objGrid, objDS);
}

function fn_GridToExcelAppend(objGrid:Grid, objDS:Dataset)
{
		var nRowVal;
		var nSize;

		// HEAD - Title 셋팅 & Garbage - Data 삭제
		objDS.enableevent = false;
		try{
            for(var i=0 ; i < objDS.colcount ; i++){
                nRowVal = comSys.transNullToEmpty(objDS.getColumn(0,i));

                if (nRowVal == "") {
                    objGrid.setCellProperty("head",i,"text","");					
                }
                else {
                    objGrid.setCellProperty("head",i,"text",nRowVal);				
                }		
            
                nSize = objGrid.getFormatColSize(i);			
                objGrid.setRealColSize(i, nSize+35);
            } //end of for : Col
        }catch(error){
            objDS.enableevent = true;
        }
        objDS.enableevent = true;
		Tab00.tabpage1.Div02.edt_RowCnt.text = ds_CntrData.getRowCount();
		objDS.deleteRow(0);
}

//패턴 추출
function fnc_getPattern(obj:Button,  e:ClickEventInfo)
{
	fnc_filterData('N');
}

//일괄 패턴 추출
function Div01_btn_extractAll_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_ExcelData.rowcount > 0 && ds_pattern.rowcount > 0){
	   if(confirm("일괄 패턴추출을 진행하시겠습니까?","Q")){   
		   
			this.setWaitCursor(true,true);
						
			//-- 패턴으로 내리는부분...
			fnc_filterData('Y');
			this.setWaitCursor(false,true);
		}
	}
}

/* 패턴으로 추출... */
function fnc_filterData(sGbn){  
     var x;
     var y;
     var strNam;
     var strNam2;
     var strText;
     
      if(ds_ExcelData.rowcount == 0){
        alert(nMsg+"엑셀파일을 먼저 불러오세요. ");
        return false;
      }  
     
     if(ds_pattern.rowcount == 0){
        alert(nMsg+"등록된 추출 패턴이 없습니다! ");
        return false;
      }  
        
     for(var z=0;z < ds_pattern.rowcount;z++){
        strNam = ds_pattern.getColumn(z,'항목명');
        x = parseInt(ds_pattern.getColumn(z,'엑셀'),10); // int 변환...
        y = parseInt(ds_pattern.getColumn(z,'수수료'),10);

        strNam2 = ds_ExcelData.getColumn(0,x);
	    
	  	 if(sGbn=='Y'){
	  	  
	  	     fnc_moveExcelRow(x,y);		  	      	      
	  	 
	  	}
	  	else {   
	     if(confirm("    "+ strNam + " = "+strNam2+" (엑셀:"+x+"행)을 추출 하시겠습니까?", "Question", "question") ) {
	     // 추출해서 아래로 내리기...
	     fnc_moveExcelRow(x,y);			     
	     //alert("     "+ strNam + " - 추출완료 (x:"+x+" y:"+y+")" );
	     }
		 else {
			   return false;
			 }
		} 
	 }
}



// 공백제거
function fn_Trim(sValue)
{
    if (sValue == null) return "";
    if (new String(sValue).valueOf() == "undefined") return "";
    if (new String(sValue) == null) return "";

    var retVal = (new String(sValue)).replace(/^\s+|\s+$/g, '');

    return retVal;
}

function fnc_moveExcelRow(x,y)	 // 위치선정 수수료추출..
{  

	ds_CntrData.enableevent=false;
	for(var j=0; j < ds_ExcelData.rowcount ;j++){ 								  
			 								
		//##  ' 제거하는 부분..
		var strText = ds_ExcelData.getColumn(j,x);
				
		if(strText == null || strText == ""){
										     
		}
		else {
			var v_ret = null;
			strText = fn_Trim(strText); // 공백제거...
			var v_regExp = new RegExp("'");
			v_ret = strText.replace(v_regExp, "");
			v_ret = v_ret.replace('[', ""); 
			v_ret = v_ret.replace(']', "");
			v_ret = v_ret.replace(',', ""); 
			
			ds_CntrData.setColumn(j,y,v_ret); 
					
		}
	} // end of for
	ds_CntrData.enableevent=true;  
	Tab00.tabpage1.Div02.edt_RowCnt.text = ds_CntrData.getRowCount();
	
	lv_pattern = true;
	ds_CntrData.rowposition = ds_ExcelData.rowposition;

}
  
//불필요한 행 제거
function Div01_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_ExcelData.deleteRow(ds_ExcelData.rowposition);
	ds_CntrData.deleteRow(ds_CntrData.rowposition);
	
	Tab00.tabpage1.Div01.strTotCnt.text = ds_ExcelData.rowcount;
	Tab00.tabpage1.Div02.edt_RowCnt.text = ds_CntrData.rowcount;
}

//엑셀 행 선택시 - 드래그 데이터 셋팅
function grid_Excel_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	Edit00.value = e.col;
	Edit03.value = obj.getCellProperty("head", e.col, "text");
	 
	obj.setCellProperty("body", e.col, "background", 'papayawhip');
		
	if ( ds_CntrData.rowcount > 0 && lv_pattern == true ) {		//행 삭제용
		ds_CntrData.rowposition = ds_ExcelData.rowposition;
	}
}

//grid - drag
function grid_Excel_ondrag(obj:Grid, e:GridDragEventInfo)
{
		if(e.cell==-1){	return; }
    
		var nId = ds_ExcelData.getColumn(e.col, e.row);
		
		Edit00.value = e.col;
		Edit03.value = obj.getCellProperty("head", e.col, "text");

		obj.setCellProperty("body", e.col, "background", 'papayawhip');
			
		var objDragData = new DragDataObject();
		objDragData.setData( DragDataFormats.CSV, nId);
		
		e.dragimage= edt_drag.saveToImageObject();
		e.dragdata = objDragData;
		
		return true;
}

//grid - drop
function grd_CntrExlData_ondrop(obj:Grid, e:GridDragEventInfo)
{
	var nSrcRow = e.dragdata.getData(DragDataFormats.CSV);
	var nDrgCol = Edit00.value;
	var nRowData, nInData;
	    
	if (e.cell == 0){
		alert(nMsg+"[확인] 항목에는 데이터를 Drag&Drop을 할 수 없습니다.!");
		return;
	}	     
	     
	for(var i=0 ; i < ds_ExcelData.rowcount ; i++){
		nRowData = ds_ExcelData.getColumn(i, nDrgCol);
				
		//컬럼별 데이터 정합성 체크
		nRowData = comSys.transNullToEmpty(nRowData);
								
		//drop data
		ds_CntrData.setColumn(i, e.cell, nRowData); 
	} //end of for
	        
	fnc_setPattern(nDrgCol,e.cell,Edit03.value);
}

// 패턴셋팅...============================================================================
function fnc_setPattern(x,y,xNam){  // y:수납위치..
     
    // var colName = ds_format.getColumn(0,y);
    var eXcolName = Tab00.tabpage1.Div01.grid_Excel.getCellProperty("head",x,"text");
    var colName = Tab00.tabpage1.Div02.grd_CntrExlData.getCellProperty("head",y,"text"); 
    
     
     // 먼저 등록된 패턴이 있는지 체크..
     var colNameYN = 'N';
     for(var i=0;i<ds_pattern.rowcount;i++){ 
        if (eXcolName == ds_pattern.getColumn(i,'엑셀항목명')){
            ds_pattern.setColumn(i,'엑셀',x);
            ds_pattern.setColumn(i,'수수료',y);
            //ds_pattern.setColumn(i,'엑셀항목명',xNam);
            ds_pattern.setColumn(i,'항목명',colName);       // 추출항목명
            colNameYN = 'Y';
        }                
     }
     if(colNameYN == 'N') {
		 var nRow = ds_pattern.addRow(); 
		 ds_pattern.setColumn(nRow,'본부코드',gv_bonbu_code);  // 본부코드
		 ds_pattern.setColumn(nRow,'항목명',colName);       // 추출항목명
		 ds_pattern.setColumn(nRow,'엑셀',x);               // 엑셀좌표
		 ds_pattern.setColumn(nRow,"회사코드","mega"); 	//회사코드
		 ds_pattern.setColumn(nRow,"사원코드",lv_userCode);  //등록사원코드
		 ds_pattern.setColumn(nRow,'수수료',y);             // 추출좌표   
		 ds_pattern.setColumn(nRow,'엑셀항목명',xNam);      // 엑셀추출항목명.
     }
     
}

function Div02_grd_CntrExlData_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if ( lv_pattern == true ) {		//행 삭제용
		 ds_ExcelData.rowposition =ds_CntrData.rowposition;
	}
}

//DS - onload
function ds_CntrData_onload(obj:Dataset, e:DSLoadEventInfo)
{
		if(e.reason == 1 && nFirst==true) {
			nFirst = false;
		}

		var objDate = new Date ;
	
		try{
			arrTimes.push(objDate) ;
		}catch(e){
			//trace("Error catch:"+e);
		} //end of try~catch
}

//tab2 - 조회후
function ds_CntrData01_onload(obj:Dataset, e:DSLoadEventInfo)
{
	

}

// 패턴 - 행삭제
function Div00_btn_delPatRow_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_pattern.deleteRow(ds_pattern.rowposition);
}

// 패턴 - 저장
function pattern_save_onclick(obj:Button,  e:ClickEventInfo)
{
	 var rowCnt   = ds_pattern.rowcount;
	 
	 if(confirm("    수수료추출 패턴을 저장(수정) 하시겠습니까?", "Question", "question") ) {
		
		fsp_clear();
		fsp_addSave(
		   "pay:PayExUpload_P"	// insert
			,"pay:PayExUpload_P"	// update
			, "pay:PayExUpload_P_d"	// delete
			, ""										// flag column 명
			, ""										// key sql id
			, 0											// key 증가 값
			, "" 
			, 0 
			, "N"										// 실행타입
		);
		
		// 서버 호출
		fsp_callService(
			"" // actionName
			, "" // cmdName
			, "ds_input=ds_pattern:U" // inDs
			, "" // outDs
			, "회사코드=mega"//+gv_bonbu_code // args
			, "fn_callback" // callback
			, false // isErrorNotCall 
			, false // isNotShow 
			, false // isSync 
			, "save17" // trId
		);
	
     } 
}

//저장버튼
function btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	if ( ds_CntrData.rowcount == 0 ){
		alert(nMsg+"저장할 데이터가 없습니다!");
		return;
	}
	
	var result = false;
	var tempV = "";
	//추출전 체크 - 모두 공백 ---------------------------------------
	ds_CntrData.enableevent = false;
	try{
        for(var i=0 ; i < ds_CntrData.colcount ; i++){
            tempV = ds_CntrData.getColumn(0,i);
            tempV = comSys.transNullToEmpty(tempV);
            if ( tempV <> "") { result = true; }
        }
    }catch(error){
        ds_CntrData.enableevent = true;
    }
	ds_CntrData.enableevent = true;
	
	if ( result == false ) {
		alert(nMsg+"추출 후 저장하세요!");
		return;
	}
	
	//수금사원 체크  ---------------------------------------
	ds_CntrData.enableevent = false;
	var tRow = -1;
    try{
        for(var i=0 ; i < ds_CntrData.rowcount ; i++){
            tempV = ds_CntrData.getColumn(i,"수금사원");
            tempV = comSys.transNullToEmpty(tempV);
            if ( tempV == "") { tRow = i; }
        }
    }catch(error){
        ds_CntrData.enableevent = true;
    }
    ds_CntrData.enableevent = true;
	
	if ( tRow > -1 ) {
		alert(nMsg+"[" + tRow + "]행의 수금사원을 체크 하세요!");
		ds_CntrData.rowposition = tRow;
		return;
	}
	
	if ( confirm(nMsg+"Excel 업로드된 데이터를 저장 하시 겠습니까?") == false){ return; }
	
	//확인  --------------------------------------
	//var nChk = fn_ChkVal(ds_CntrData);	
	//if (!nChk) { return; }
		
	//저장 ---------------------------------------
	fn_DataSave();
}

// 수수료계약데이터 저장 
function fn_DataSave()
{
	ds_input_Pay.clearData();
	ds_input_Pay.addRow();
	ds_input_Pay.setColumn(0,"마감일자",Tab00.tabpage1.Div03.edate.value);
	ds_input_Pay.setColumn(0,"본부코드",gv_bonbu_code);
	ds_input_Pay.setColumn(0,"기자료삭제",Tab00.tabpage1.Div02.cb_add.value);
	
	fsp_clear();
	//표준삭제
	
	fsp_addSingle("pay:PayExUpload_D", "", 0, "", "N");
	
	//임시
	fsp_addSave(
       "pay:PayExUpload_temp_I"	// insert
        ,"pay:PayExUpload_temp_I"	// update
        , ""	// delete
        , ""										// flag column 명
        , ""										// key sql id
        , 0											// key 증가 값
        , "" 
        , 0 
        , "N"										// 실행타입
    );
	//표준 
	fsp_addSingle("pay:PayExUpload_I", "", 0, "", "N");
    
    // 서버 호출
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input_d=ds_input_Pay ds_input_temp=ds_CntrData:U ds_input_i=ds_input_Pay" // inDs
        , "" // outDs
        , "본부코드_CD="+gv_bonbu_code // args
        , "fn_callback" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "INSERT" // trId
    );
}

//1.[계약검증]
function Tab00_tabpage2_Div03_btn_ContVerif_onclick(obj:Button,  e:ClickEventInfo)
{
	//자료생성 Process Start
	fnc_save_Calc("CalcContVerif","계약검증","계약검증"); //"CalcContState" : Call Back시 사용되는 구분값 	
}

//자료생성 Process Start
function fnc_save_Calc(strSvcId, StrWrkNaeyong, StrRemark)
{
	var magamDate  = comSys.transNullToEmpty(String(Tab00.tabpage2.Div03.edate.value)); //마감일자
	var magamYYMM  = comSys.transNullToEmpty(magamDate.substr(0,6)); //마감월
	
	//마감체크
	
    if(!confirm("     업적마감년월 : [ "+magamYYMM+" ] 월  \n\n "+
                "     [ "+StrWrkNaeyong+" ] : [ 보험사규정/사원지급율 ] 작업을 진행하시겠습니까?")){
        return;
    }
    
    ds_input_Pay.clearData();
	ds_input_Pay.addRow();
	ds_input_Pay.setColumn(0,"마감일자",Tab00.tabpage1.Div03.edate.value);
	ds_input_Pay.setColumn(0,"본부코드",gv_bonbu_code); 	
     	
    fsp_clear();
	//사용SP : P_수수료계약업로드_표준_검증
	fsp_addSingle("pay:PayExUpload_M", "", 0, "", "N");
    
    // 서버 호출
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input=ds_input_Pay" // inDs
        , "" // outDs
        , "" // args
        , "fn_callback" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "CalcContVerif" // trId
    );  
   
}

//CallBack
function fn_callback( nErrorCode, strErrorMsg, TrId)
{
	if( nErrorCode < 0 ) { 
		alert(nMsg+"데이터 처리에 오류가 발생 하였습니다.![" + strErrorMsg + "]");
		return;
	}

	switch (TrId){
		case "INSERT": 
// 				btn_new_onclick();		
// 				fn_DataSelect();
				alert(nMsg+"수수료 데이터 저장이 완료 되었습니다!");
				break;
		case "DELETE": break;
		case "SEPARATE":
				if (ds_CntrData01.rowcount > 0) {
					Tab00.tabpage2.Div02.st_cnt.text = "조회건수 : " + ds_CntrData01.rowcount + " 건";
					alert(nMsg+"데이터 조회가 완료 되었습니다.!");
				} else{
					alert(nMsg+"데이터가 존재 하지 않습니다.!");
				} //end of if
				
				break;
		case "save17":
			alert(nMsg+"수입추출 패턴 저장 완료!!!" );
			ds_pattern.load(true, false); 
			break;

		case "CalcContVerif":  //계약검증
				alert(nMsg+"[계약검증]이 완료 되었습니다!");
				break;			
		default:;
	} //end of switch
	
}

function Tab00_tabpage2_Div00_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	switch(e.postvalue) {		
		case "": // 전체.
			ds_insureCode.filter("");
			break;	    
			   
		default:
			ds_insureCode.filter("STR_RELATION2=='"+e.postvalue+"'");
	}

	Tab00.tabpage2.Div00.cb_insure.index = 0;
	Tab00.tabpage2.Div00.cb_insure.value = "";
}
