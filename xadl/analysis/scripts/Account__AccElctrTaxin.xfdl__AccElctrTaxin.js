/********************************************************************************
 * Name			: AccElctrTaxin.xfdl
 * Title		: 전자(세금)계산서
 * Desc			: 전자(세금)계산서
 * 작성자		: 박지영
 * 작성일		: 2020.01.22
 * 변경사항	:
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 1;  // 조직갯수...
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

// 로그인한 사용자 관련 정보 가져오기
//var gv_level_code	= ds_gds_UserInfo.getColumn(0, "권한코드");
var gv_sawon_level	= gv_orgAuthCode; //권한
var gv_EmpCode		= gv_userId; //사원코드
var gv_EmpName		= gv_userName; //사원명
var bonbuCd			= gv_DeptCode //점포코드(?)

var fv_curDs = "ds_tab1_list"; //현재 데이터셋
var fv_tabGbn = "본사업로드"; //탭구분

var fv_chkdulp = true;
var fv_chkdulp2 = true;

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
		
	Tab00.tabpage2.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	Tab00.tabpage3.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var nBToday		= Base.date.addMonth(today, -1); //1개월 전
	var nBFristToday	= Base.date.getFirstDate(nBToday); //직전월 1일
	var nBLasttToday	= nBToday.substring(0, 6) + Base.date.getLastDayOfMonth(nBToday); //직전월 마지막일
	
	div_search.cp_periodCal00.setData([nBFristToday, nBLasttToday]);
	div_search.cp_monthCal01.setData(nBToday);

	// 필수항목처리...
	Tab00.tabpage1.exGrid00.valid = "확정년월|required^작성일자|required^공급자사업자등록번호|required^공급자_상호|required^공급받는자사업자등록번호|required^합계금액|required^공급가액|required^전자세금계산서분류|required^품목명|required";
	Tab00.tabpage2.exGrid00.valid = "확정년월|required^작성일자|required^공급자사업자등록번호|required^공급자_상호|required^공급받는자사업자등록번호|required^합계금액|required^공급가액|required^전자세금계산서분류|required^품목명|required";
	
	//사업단조회
	fn_orgSearch();
	 
	if(gv_sawon_level != "00"){ //전체
		div_search.btn_allDelete.enable = false;
		Tab00.tabpage1.btn_Excel.visible = false;
		Tab00.tabpage1.btn_ExcelFormDown00.visible = false;
		Tab00.tabpage1.Button00.visible=false; // 중복체크.
		Tab00.tabpage1.Button03.visible=false; // 행추가
		Tab00.tabpage1.Button04.visible=false; // 행삭제
		
		Tab00.tabpage2.cb_Bonbu.enable=false;
		Tab00.tabpage3.cb_Bonbu.enable=false;
	}
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */
function fn_search() {
	var tabGbn = Tab00.tabindex;
	
	 switch(tabGbn) {
		case "0" :
			Tab00.tabpage1.exGrid01.visible = false;
		    bonbuCd = "";//comSys.transNullToEmpty(Tab00.tabpage1.cb_Bonbu.value);
			break;
		case "1" :
			var sDeptCode = fn_ogranLastVal();
			if (sDeptCode == "") sDeptCode = fv_deptCode;
			
			Tab00.tabpage2.exGrid01.visible = false;
			bonbuCd = sDeptCode; //comSys.transNullToEmpty(Tab00.tabpage2.exOrg_dept.value);
			break;
		case "2" :
			var sDeptCode = fn_ogranLastVal1();
			if (sDeptCode == "") sDeptCode = fv_deptCode;
			//Tab00.tabpage3.exGrid01.visible = false;
			bonbuCd = sDeptCode; //comSys.transNullToEmpty(Tab00.tabpage3.exOrg_dept.value);
			break;
	}

	var nFixDate = div_search.cp_monthCal01.getData();
	var sDateS	= div_search.cp_periodCal00.getData()[0];
	var sDateE	= div_search.cp_periodCal00.getData()[1];	
 
	
	ds_in_list.clearData();
	var nRow = ds_in_list.addRow();
	ds_in_list.setColumn(nRow, "탭구분", fv_tabGbn);
	ds_in_list.setColumn(nRow, "확정년월", nFixDate);
	ds_in_list.setColumn(nRow, "시작년월", sDateS);
	ds_in_list.setColumn(nRow, "종료년월", sDateE);
	ds_in_list.setColumn(nRow, "점포코드", bonbuCd);
	
	
	if(tabGbn=='2'){
	        fsp_clear();
			fsp_addSearch("2.mega/account:AccElctrTaxFile_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_in_list=ds_in_list"	// inDs
				, "ds_saup_file=ds_out_list"				// outDs
				, "DB명="+gv_DB		// args
				, "fn_afterSearch"
				, false
			);
	}
	else
	{
			fsp_clear();
			fsp_addSearch("2.mega/account:AccElctrTaxin_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, "ds_in_list=ds_in_list"	// inDs
				, fv_curDs+"=ds_out_list"				// outDs
				, "DB명="+gv_DB		// args
				, "fn_afterSearch"
				, false
			);
	}
}

/**
 * 저장 호출
 */
function fn_save() {
	var tabGbn = Tab00.tabindex;
	
    switch(tabGbn) {
		case "0" :
			// 저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_tab1_list)) {
				comSys.showMsg("I0010","I");
				return;
			}
			// 승인번호 중복값 여부 처리 
			if(fv_chkdulp != true) {
				comSys.showMsg("  승인번호 중복체크를 먼저 진행해 주세요 !!");
				return;
			}
			 // 밸리데이션 체크
			if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
			     
			
			break;
		case "1" :
			// 저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_tab2_list)) {
				comSys.showMsg("I0010","I");
				return;
			}
			 // 밸리데이션 체크
			if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
			
			// 승인번호 중복값 여부 처리 
			if(fv_chkdulp2 != true) {
				comSys.showMsg("  승인번호 중복체크를 먼저 진행해 주세요 !!");
				return;
			}
			
			break;
			
		 case "2" :
			// 저장할(변경또는 추가) 데이터가 없으면 취소
			 if(!comSys.isDsUpdateChk(ds_saup_file)) {
			 	comSys.showMsg("I0010","I");
				 return;
			 }
			 // 밸리데이션 체크
			//if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
			 			
			break;
	}
    
    if (tabGbn == "2"){
    	// 저장하시겠습니까 질의
		if(comSys.showMsg("     저장 하시겠습니까?","Q")) {
			fsp_clear();
			fsp_addSave(
				  "2.mega/account:AccElctrTaxFile_iu"	// insert
				, "2.mega/account:AccElctrTaxFile_iu"						// update
				, "2.mega/account:AccElctrTaxFile_d"						// delete
				, ""						// flag column 명
				, ""						// key sql id
				, 0							// key 증가 값
				, "" 
				, 0 
				, "N"						// 실행타입
			);
			// 서버 호출
			
			fsp_callService(
				""
				, ""
				, "ds_input=ds_saup_file:A"		// inDs
				, ""						// outDs
				, "탭구분="+fv_tabGbn						// args 
				, "fn_afterSave"
				, false
			);
		}    
    }
    else {
		// 저장하시겠습니까 질의
		if(comSys.showMsg("     저장 하시겠습니까?","Q")) {
			fsp_clear();
			fsp_addSave(
				  "2.mega/account:AccElctrTaxin_iu"	// insert
				, "2.mega/account:AccElctrTaxin_iu"						// update
				, "2.mega/account:AccElctrTaxin_d"						// delete
				, ""						// flag column 명
				, ""						// key sql id
				, 0							// key 증가 값
				, "" 
				, 0 
				, "N"						// 실행타입
			);
			// 서버 호출
			
			fsp_callService(
				""
				, ""
				, "ds_in_list="+fv_curDs+":A"		// inDs
				, ""						// outDs
				, "탭구분="+fv_tabGbn						// args 
				, "fn_afterSave"
				, false
			);
		}
	}
}

function fn_chkDulp(){

// 승인번호 중복체크 
	var icnt = ds_tab1_list.getRowCount();
	var sTmp = "";
	var sameVal = "N";
	var chkVal = "0";
	var chkCnt = 0;
	var chkCan = false;
	
	var conNumPos = 4;
	
	var schTxt = Tab00.tabpage1.exGrid00.getCellProperty("Head", conNumPos, "text");
	 
	if(schTxt.indexOf("▲") > -1 || schTxt.indexOf("▼") > -1) {
		chkCan = true;
	}
	
	if(!chkCan) {
		comSys.showMsg("승인번호를 먼저 정렬해주세요.!", "I");
		//fv_chkdulp = false;
		return;
	}
	
	for(var i = 0; i < icnt; i++) {
		if(sTmp == ds_tab1_list.getColumn(i, "승인번호")) {
			sameVal = "Y";
			chkVal = "1";
			
		
			//ds_tab1_list.setColumn(i - 1, "체크", chkVal); 
			// Tab00.tabpage1.exGrid00.setFormatRowProperty                                                                                                                                          
			//.setCellProperty("Body",4,"color","yellow"); 
			
			chkCnt = chkCnt + 1;
		} else {
			sameVal = "N";
			chkVal = "0";
		}
		
		sTmp = ds_tab1_list.getColumn(i, "승인번호");
		ds_tab1_list.setColumn(i, "체크", chkVal);
		//ds_tab1_list.setColumn(i, "승인번호중복여부", sameVal);
	}
	
	fv_chkdulp = true;
	
	if(chkCnt == 0) {
		comSys.showMsg("중복된 승인번호가 없습니다.", "I");
	} else {
		comSys.showMsg("중복된 승인번호가 " + chkCnt + "건 발견되었습니다.", "I");
	}
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	
	if(!comSys.showMsg("      엑셀 내려받기 작업을 진행하시겠습니까?","Q"))  return;
	
    switch(fv_tabGbn) {
		case "본사업로드" :
			comSys.exportExcel2(Tab00.tabpage1.exGrid00, "세금계산서","세금계산서",false);   
			break;
		case "사업단업로드" :
			comSys.exportExcel2(Tab00.tabpage2.exGrid00, "계산서","계산서",false);   
			break;
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {	
	
	switch(fv_tabGbn) {
		case "본사업로드" :
			Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1_list);
			//ds_bonbuCd.insertRow(0);	
            //ds_bonbuCd.setColumn(0,'점포코드','');
            //ds_bonbuCd.setColumn(0,'점포명','');
            //Tab00.tabpage1.Combo00.index=0;
   
			break;
		case "사업단업로드" :
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab2_list);
			
			break;
	}
}

function fn_afterSearch2(ErrorCode, ErrorMsg) {	
	  
	ds_bonbuCd.insertRow(0);	
	ds_bonbuCd.setColumn(0,'점포코드','');
	ds_bonbuCd.setColumn(0,'점포명','  -전체- ');
	  
	//Tab00.tabpage2.cb_Bonbu.value = gv_bonbu_code;
	//Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab2_list);
	if (gv_sawon_level =="00"){
		Tab00.tabpage2.exOrg_dept.index=0;	
	}
	else {
		Tab00.tabpage2.exOrg_dept.enable=false;
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode > -1) {
		comSys.showMsg("I0004","I");
		fn_search();
    }
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
  //탭 2 조직코드
function fn_ogranLastVal(){
   var aData = Tab00.tabpage2.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
//    if(sDeptCd ==''){
//       sDeptCd = '0000000000';  /// 회사전체..
//    }
   return sDeptCd;
}

//조직명 탭2
function fn_ogranLastVal2(){
   var aData = Tab00.tabpage2.exOrg_dept.getData();
   var sDeptNm = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].data))  sDeptNm = aData[i].data;
   }
   
   if(sDeptNm ==''){
      sDeptNm = '전체';  /// 회사전체..
   }
   return sDeptNm;
}


//탭 3 조직코드
function fn_ogranLastVal1(){
   var aData = Tab00.tabpage3.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체..
   }
   return sDeptCd;
}

/**
 * 파일다운로드 - 단일
 * @param filepath {String} 파일경로
 * @param filename {String} 파일명
 * @param callback {Function} 파일 업로드 후 실핼될 콜백함수 객체
 
 * ex ) fn_downSingleFile("파일경로","파일명",function(errorCode,errorMsg,rtn){ trace(rtn) });
*/

function fn_downSingleFile(filepath,filename,callback){
    var fd = new FileDialog();
    var target = fd.open("File Download", FileDialog.SAVE, "%MYDOCUMENT%", filename);
    var httpObject = null; // 파일 다운로드 객체
    var fn = callback;
    
    // 파일 첨부를 취소한 경우
    if(Base.isEmpty(target)) {
        return;
    }
    
    httpObject = new HttpObject();
    
    // 온로드 이벤트 등록
    httpObject.onload.addHandler(function(obj,e){
        this.setWaitCursor(false);

        try{
            if(e.errorcode == 0){
                fn(
                    e.errorcode
                    ,e.errormsg
                    ,{
                        filePath : filepath
                        ,fileName : filename
                    }
                );
            }else{
                fn(e.errorcode,e.errormsg,null);
            } // End of if
        }catch(error){
            fn(e.errorcode,e.errormsg,null);
        }
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    });
    
    this.setWaitCursor(true);

    try{
        httpObject.download(
            encodeURI(filepath+filename)
            ,target
            ,true
        );
    }catch(error){
        // trace("실패");
        this.setWaitCursor(false);
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 
 /**
 * 조직 조회
 */
function fn_orgSearch() {
	
	fsp_clear();
	fsp_addSearch("2.mega/account:AccElctrTaxin_orgCombo", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_bonbuCd=ds_out_bonbu"				// outDs
		, "DB명="+gv_DB		// args
		, "fn_afterSearch2"
		, false
	);
}


/**
* 엑셀 양식 다운로드 
**/
function Tab00_tabpage1_btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(fv_tabGbn) {
		case "본사업로드" :
			comSys.ExportMultSheet("본사_업로드_양식", "Tab00.tabpage1.Grid00::업로드폼::TITLE1"); //Sheet1 여러개일 때
			break;
		case "사업단업로드" :
			comSys.ExportMultSheet("사업단_업로드_양식", "Tab00.tabpage2.Grid00::사업단업로드양식::TITLE1"); //Sheet1 여러개일 때
			break;
	}
}

/**
* 엑셀 업로드
**/
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    var sBonbuCode = gv_DeptCode;
    
    if(upObj.rowcount > 0) {
		
		var fixDate = div_search.cp_monthCal01.getData();
		
		if(upObj.name == "ds_tab1_list"){
			//Tab00.tabpage1.exGrid01.position2 = "absolute l:1 r:1 t:37 b:1"; 
			//Tab00.tabpage1.exGrid01.visible = true;
			
			for(var i=0; i<ds_tab1_list.rowcount; i++){
			   ds_tab1_list.setColumn(i,"확정년월",fixDate);
				
			   ds_tab1_list.setRowType(i, Dataset.ROWTYPE_INSERT); 
			   // 사업단...
               nRow = ds_bonbuCd.findRow("점포명", ds_tab1_list.getColumn(i, "사업단"));
               ds_tab1_list.setColumn(i, "점포코드", ds_bonbuCd.getColumn(nRow, "점포코드"));  
            
			}
			
			Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
			
		}else{  // 사업단 업로드...
		
			//Tab00.tabpage2.exGrid01.position2 = "absolute l:1 r:1 t:37 b:1";
			//Tab00.tabpage2.exGrid01.visible = true;
		    var sDeptCode = fn_ogranLastVal();
		
			for(var i=0; i<ds_tab2_list.rowcount; i++){
			
			    ds_tab2_list.setRowType(i, Dataset.ROWTYPE_INSERT); 
				ds_tab2_list.setColumn(i,"확정년월",fixDate);
				ds_tab2_list.setColumn(i, "점포코드", sDeptCode); 
			}
			
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
		}
  	}
    this.setWaitCursor(false, true);
}

/**
* 세금계산서 - 엑셀파일열기
**/
function Tab00_tabpage1_btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	var fixDate = div_search.cp_monthCal01.getData();
	if(!comSys.showMsg("      확정년월: '" +fixDate+ "' "+fv_tabGbn+" 엑셀업로드 하시겠습니까?", "Q")) return;
	
	switch(fv_tabGbn) {
		case "본사업로드" :
			fnc_exUpload(ds_tab1_list);
			break;
			
		case "사업단업로드" :
			fnc_exUpload(ds_tab2_list);
			break;
	}
	
}

/**
* 전체삭제
**/
function fn_allDelete(obj:Button,  e:ClickEventInfo)
{
	var fixDate = div_search.cp_monthCal01.getData();
	
	switch(fv_tabGbn) {
		case "본사업로드" :
			var bonbuNm = '';
			break;
			
		case "사업단업로드" :
			var bonbuNm = fn_ogranLastVal2();
			break;
	}
	
	
	if(!comSys.showMsg("      확정년월: '" +fixDate+ "' "+bonbuNm+" 데이터 삭제 하시겠습니까?", "Q")) return;
	
	ds_in_list.clearData();
	var nRow = ds_in_list.addRow();
	ds_in_list.setColumn(nRow,"탭구분",fv_tabGbn);
	ds_in_list.setColumn(nRow,"확정년월",fixDate);
	ds_in_list.setColumn(nRow, "점포코드", bonbuCd);
	
	fsp_clear();
	fsp_addMulti("2.mega/account:AccElctrTaxin_ad", "", 0, "", "N");
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_in_ad=ds_in_list:U"		// inDs
		, ""		// outDs
		, "" // args 
		, "fn_afterSave"
		, false
	);
}

/**
* 탭 변경시
**/
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
    switch(e.postindex) {
		case "0" :
			fv_curDs	= "ds_tab1_list";
			fv_tabGbn  = "본사업로드";
			break;
		case "1" :
			fv_curDs	= "ds_tab2_list";
			fv_tabGbn	= "사업단업로드";
			break;
		case "1" :
			fv_curDs	= "ds_saup_file";
			fv_tabGbn	= "종이계산서(파일첨부)";
			break;
	}
    
}

function Tab00_tabpage1_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 확정년월 
    var sMagamYM = div_search.cp_monthCal01.getData();
     
			
	if(ds_tab1_list.rowcount == 0) {
	   var nRow = ds_tab1_list.addRow();
	   ds_tab1_list.setColumn(nRow,'확정년월', sMagamYM);
	  // ds_tab1_list.setColumn(nRow,'등록사원코드',gv_EmpCode);
	  // ds_tab1_list.setColumn(nRow,'점포코드',sBonbuCode);
	  // ds_tab1_list.setColumn(nRow,'본부명',sBonbuName);
	}
	else { 
		var nRow = ds_tab1_list.rowposition;  
		if (nRow == -1) nRow = 0;
		ds_tab1_list.insertRow(nRow); 
		ds_tab1_list.setColumn(nRow,'확정년월', sMagamYM);
		//ds_tab1_list.setColumn(nRow,'등록사원코드',gv_EmpCode);
	    //ds_tab1_list.setColumn(nRow,'점포코드',sBonbuCode);
	    //ds_tab1_list.setColumn(nRow,'본부명',sBonbuName);
	}
	ds_tab1_list.rowposition = nRow;
	
}

function Tab00_tabpage1_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_tab1_list.deleteRow(ds_tab1_list.rowposition);
}

function Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_chkDulp();  // 중복체크...
}

function Tab00_tabpage2_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
 
    //ds_tab2_list.setRowType(ds_tab2_list.rowposition,Dataset.ROWTYPE_DELETE);
	ds_tab2_list.deleteRow(ds_tab2_list.rowposition);
	
}

function Tab00_tabpage2_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 확정년월 
    var sMagamYM = div_search.cp_monthCal01.getData();
    var sBonbuCode = fn_ogranLastVal();
		if (sBonbuCode == "") sBonbuCode = '';
			
	if(ds_tab2_list.rowcount == 0) {
	   var nRow = ds_tab2_list.addRow();
	   ds_tab2_list.setColumn(nRow,'확정년월', sMagamYM);
	   ds_tab2_list.setColumn(nRow,'점포코드',sBonbuCode);
	}
	else { 
		var nRow = ds_tab2_list.rowposition;  
		if (nRow == -1) nRow = 0;
		ds_tab2_list.insertRow(nRow); 
		ds_tab2_list.setColumn(nRow,'확정년월', sMagamYM);
	     ds_tab2_list.setColumn(nRow,'점포코드',sBonbuCode);
	}
	ds_tab2_list.rowposition = nRow;
}

function Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_chkDulp2();  // 중복체크...사업단업로드
}

function fn_chkDulp2(){

// 승인번호 중복체크 , 사업단 업로드.
	var icnt = ds_tab2_list.getRowCount();
	var sTmp = "";
	var sameVal = "N";
	var chkVal = "0";
	var chkCnt = 0;
	var chkCan = false;
	
	var conNumPos = 4;
	
	var schTxt = Tab00.tabpage2.exGrid00.getCellProperty("Head", conNumPos, "text");
 
	 
	if(schTxt.indexOf("▲") > -1 || schTxt.indexOf("▼") > -1) {
		chkCan = true;
	}
	
	if(!chkCan) {
		comSys.showMsg("승인번호를 먼저 정렬해주세요.!", "I");
		//fv_chkdulp = false;
		return;
	}
	
	for(var i = 0; i < icnt; i++) {
		if(sTmp == ds_tab2_list.getColumn(i, "승인번호")) {
			sameVal = "Y";
			chkVal = "1";
			
		
			//ds_tab1_list.setColumn(i - 1, "체크", chkVal); 
			// Tab00.tabpage1.exGrid00.setFormatRowProperty                                                                                                                                          
			//.setCellProperty("Body",4,"color","yellow"); 
			
			chkCnt = chkCnt + 1;
		} else {
			sameVal = "N";
			chkVal = "0";
		}
		
		sTmp = ds_tab2_list.getColumn(i, "승인번호");
		ds_tab2_list.setColumn(i, "체크", chkVal);
		//ds_tab1_list.setColumn(i, "승인번호중복여부", sameVal);
	}
	
	fv_chkdulp2 = true;
	
	if(chkCnt == 0) {
		comSys.showMsg("중복된 승인번호가 없습니다.", "I");
	} else {
		comSys.showMsg("중복된 승인번호가 " + chkCnt + "건 발견되었습니다.", "I");
	}
}

function Tab00_tabpage1_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var cb = comSys.transNullToEmpty(obj.value); 
    
    if (cb == ''){
       ds_tab1_list.filterstr = '';
    }
    else {
	   ds_tab1_list.filterstr = "계산서구분=='"+cb+"'";
	}
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1_list);
}
  
function Tab00_tabpage2_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var cb = comSys.transNullToEmpty(obj.value); 
    
    if (cb == ''){
       ds_tab2_list.filterstr = '';
    }
    else {
	   ds_tab2_list.filterstr = "계산서구분=='"+cb+"'";
	}
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab2_list);
}

function Tab00_tabpage3_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 확정년월 
    var sMagamYM = div_search.cp_monthCal01.getData();
     		
	if(ds_saup_file.rowcount == 0) {
	   var nRow = ds_saup_file.addRow();
	   var DeptCD = gds_userInfo.getColumn(0, "사업단");
	   
	   ds_saup_file.setColumn(nRow,'확정년월', sMagamYM);
	   ds_saup_file.setColumn(nRow,'점포코드',DeptCD);
	   //ds_saup_file.setColumn(nRow,'점포명'  ,DeptNM); 
	}
	else { 
		var nRow = ds_saup_file.rowposition;  
		var DeptCD = gds_userInfo.getColumn(0, "사업단");
		
		if (nRow == -1) nRow = 0;
		ds_saup_file.insertRow(nRow); 
		ds_saup_file.setColumn(nRow,'확정년월', sMagamYM);
		ds_saup_file.setColumn(nRow,'점포코드',DeptCD);
	    //ds_saup_file.setColumn(nRow,'점포명'  ,DeptNM);
	}
	ds_saup_file.rowposition = nRow;
}

function Tab00_tabpage3_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	   var nRow = ds_saup_file.rowposition; 
	
	// 파일보기 & 다운로드
	if(e.col == 2 ) {
	
	   var nFileNM = comSys.transNullToEmpty(ds_saup_file.getColumn(nRow, "파일명"));
		
		if (nFileNM == ''){
		   alert("  파일이 없습니다 ! ");
		   return;
		}
		else {
		   fn_downSingleFile(
				 FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=account/account_tax/"
				,nFileNM
				,function(errorCode,errorMsg,rtn){ // 콜백
					//alert(errorCode);
					if(rtn == null){
						comSys.showMsg("다운로드 실패["+errorCode+"] : "+errorMsg,"E",null);
						return;
					}
					comSys.showMsg("다운로드 완료","I",null);
					
				}
			); // 파일다운로드
	    }
	}
	
	
	// 사진 파일 첨부
	if(e.col == 3) { 
		var objFileList	= FileDialog00.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
		
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			// 파일 용량 체크를 위해 읽기
			var vObj	= new VirtualFile(filePath, VirtualFile.openRead | VirtualFile.openBinary);
			var objArr	= fn_getFileSize(vObj.getFileSize()).split("|");
			
			//trace(objArr[0] + " " + objArr[1]);
			
			if(objArr[1] == "MB" && parseFloat(objArr[0]) > 10) {
				comSys.showMsg(" 파일은 10MB를 넘을 수 없습니다.", "I");
				return;
			} else {
				if(!Base.isEmpty(fileName)) {
					var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
				
					try {
						if(vFile_up) {
							var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/account/account_tax&FILE="  + fileName, FileDialog.LOAD, vFile_up, true);
							//trace(" 파일 업로드 : " + rtn); 
							// 디비에 자동저장...
						}
					} catch(ex) {
						alert("  파일 업로드 오류");
						return;
					}
				}
			}
			
			break;
		}
	}
	
	// 사진 파일 삭제
	if(e.col == 554) { 
		var nFileNM		= comSys.transNullToEmpty(ds_saup_file.getColumn(nRow, "파일명"));
		
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg(" 파일을 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/account/account_tax&FILE=" + nFileNM
					, ""
					, "out_ds=output"
					, "in_var2=2"
					, "fn_callback_fileDel"
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
			return;
		}
	}
}	

function fn_getFileSize(nSize) {
    nSize = parseInt(nSize);  

    var sVal	= 0;
    var sType	= "";
    
    if(nSize > 0) {
		if(nSize > (1 * 1024 * 1024)) {
			sVal = Math.round((nSize / 1024) / 1024, 2);
			sType = "MB";
		} else {
			sVal = Math.round((nSize / 1024), 2);
			sType = "KB";
		}
    }
   
    return sVal + "|" + sType;
}


function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo)
{
 
  //if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_saup_file.rowposition;
	
		ds_saup_file.setColumn(nRow,	"파일명",	e.errormsg);
		ds_saup_file.setColumn(nRow,	"파일경로", FV_DOCU_ROOT+"FILE/account/account_tax/" + e.errormsg);
		
		// DB 반영처리...
	/*	ds_file_data.clearData();
		var newRow = ds_file_data.addRow();
		ds_file_data.setColumn(newRow,"일련번호",ds_tab1_list.getColumn(nRow,"일련번호"));
		ds_file_data.setColumn(newRow,"파일명",  e.errormsg);
		ds_file_data.setColumn(newRow,"파일URL", "http://182.162.100.21:6010/fsp/FILE/mega/account/" + e.errormsg);
		
		fn_file_dbproc();
		*/
		//ds_tab1_list.setColumn(nRow,	"사진유무",		"T");
	//} else {
	//	comSys.showMsg(" 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	//}
}

function fn_callback_fileDel(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_saup_file.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
	
		fsp_clear();
		fsp_addMulti("2.mega/account:AccElctrTaxFile_delfile", "", 0, "", "N");
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_saup_file:U"		// inDs
			, ""		// outDs
			, "" // args 
			, "fn_afterSaveFile"
			, false
		);
		
	}
}

function fn_file_dbproc(){  // 첨부파일 추가 , 삭제.
 	
	fsp_clear();
	fsp_addMulti("2.mega/account:AccElctrTaxFile_delfile", "", 0, "", "N");
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_saup_file:U"		// inDs
		, ""		// outDs
		, "" // args 
		, "fn_afterSaveFile"
		, false
	);

}
function fn_afterSaveFile(ErrorCode, ErrorMsg){
    if(ErrorCode > -1) {
		comSys.showMsg("I0004","I"); 
    }
    else {
        comSys.showMsg("E0002","E",["저장"]);
    }
}

 
function Tab00_tabpage3_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_saup_file.deleteRow(ds_saup_file.rowposition);
}

function Tab00_tabpage1_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_tab2_list.deleteRow(ds_tab2_list.rowposition);
}


function div_search_cp_monthCal01_onkillfocus(obj:cp_monthCal, e:KillFocusEventInfo)
{
	var sMonth = div_search.cp_monthCal01.getData();
	var sDate = div_search.cp_periodCal00.getData().toString();
	
	if( sMonth != sDate.substring(0,6) ){
		var fromDate	= Base.date.getFirstDate(sMonth);
		var toDate	= sMonth.substring(0, 6) + Base.date.getLastDayOfMonth(sMonth);
		
		div_search.cp_periodCal00.setData([fromDate, toDate]);
	}
}
