/********************************************************************************
 * Name			: AcSijaeMag.xfdl
 * Title		: 통장시재표관리
 * Desc			:  
 * 작성자		: IC,Kim
 * 작성일		: 2018.04.03
 * 변경사항		:
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
// include "lib::Lib_GaSupport.xjs";
// include "lib::lib_Date.xjs";

var fv_sCdDept = "";
var fv_deptLevel = 1;  // 조직갯수...
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

// // 로그인한 사용자 관련 정보 가져오기
// var gv_sawon_level	= gds_UserInfo.getColumn(0, "권한");
// var gv_bonbu_code	= gds_UserInfo.getColumn(0, "본부코드");
// var gv_bonbu_name	= gds_UserInfo.getColumn(0, "본부명");
// var gv_jisa_code	= gds_UserInfo.getColumn(0, "지사코드");
// var gv_jisa_name	= gds_UserInfo.getColumn(0, "지사명");
// var gv_jijum_code	= gds_UserInfo.getColumn(0, "지점코드");
// var gv_jijum_name	= gds_UserInfo.getColumn(0, "지점명");
// var gv_team_code	= gds_UserInfo.getColumn(0, "팀코드");
// var gv_team_name	= gds_UserInfo.getColumn(0, "팀명");
// 
// var gv_EmpCode		= gds_UserInfo.getColumn(0, "사원코드");
// var gv_EmpName		= gds_UserInfo.getColumn(0, "사원명");

var gv_sawon_level	= gv_orgAuthCode; //권한
var gv_EmpCode		= gv_userId; //사원코드
var gv_EmpName		= gv_userName; //사원명

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
			 {code:"IS1431", dsName:"ds_IS1431", selecttype:"A", targetObj:Tab00.tabpage1.Combo00} // 계정과목
			 ,{code:"IS1432", dsName:"ds_IS1432", selecttype:"A", targetObj:Tab00.tabpage1.Combo01} // 내역증빙
			 
			 ,{code:"IS1431", dsName:"ds_IS1431_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"계정과목" , edit: false} 
			 ,{code:"IS1432", dsName:"ds_IS1432_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"증빙" , edit: false} 
			 
			 ,{code:"IS1431", dsName:"ds_excel_cause1", targetObj:Tab00.tabpage1.Grid01} // 계정과목
			 ,{code:"IS1432", dsName:"ds_excel_cause2", targetObj:Tab00.tabpage1.Grid02} // 내역증빙
	];
	
	//공통코드 가져오기
	gfn_comCode(param);	
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var nBToday		= Base.date.addMonth(today, -1); //1개월 전
	var nBFristToday	= Base.date.getFirstDate(nBToday); //직전월 1일
	var nBLasttToday	= nBToday.substring(0, 6) + Base.date.getLastDayOfMonth(nBToday); //직전월 마지막일
	
	div_search00.cp_periodCal00.setData([nBFristToday, nBLasttToday]);
	div_search.cp_monthCal00.setData(nBToday);
	Tab00.tabpage1.cp_monthCal00.setData(nBToday);
	
	// Tab3의 메뉴리스트 불러오기
	//fn_MnuUserList();
     
	// 해당사업단 마감여부
	//fn_getDeptMagamChk(gv_bonbu_code);
 
 
    //Div00.exGrid01.valid	= "보험사지점코드|required^지점장명|required^변액신청여부|required^영문명|required^경력증명서제출여부|required";
	Tab00.tabpage1.exGrid00.valid = "시재년월|required^계정과목|required^거래일시|required^출금액|required^입금액|required^잔액|required";
}

/**                                                                                                                                                                                                                     
 * 공통코드 후처리
 */
function fn_afterOnload() {

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */
 function fn_search() {
	var TabGbn = Tab00.tabindex;
	var sOutds;
	var sFsp;
    var sArg;
    var sDeptCode = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sDeptCode == "") sDeptCode = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
//    var sDeptCode = div_search.cb_Bonbu.value; // 본부코드
    
    switch(TabGbn) {
		case "0" :
			sOutds	= "ds_tab1_list=ds_output";
			sFsp	= "account:AccSijaeMag_s";
			sArg    = "구분=s";
			break;
	 	
		case "1" :  // 통계자료보기.
			sOutds	= "ds_static=ds_output";
			sFsp	= "account:AccSijaeMag_s";
			sArg    = "구분=t";
			break;
		 	
		 
	}
	
	/*
	var sDeptCd = fn_ogranLastVal(); 
	if(Base.isEmpty(sDeptCd)) sDeptCd = "0000000001";
	*/
	
	var nSDate = div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0, "시재년월", nSDate); 
	ds_input.setColumn(0, "본부코드", sDeptCode);
	
	fsp_clear();
	fsp_addSearch(sFsp, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, sOutds				// outDs
		, sArg		// args
		, "fn_afterSearch"
		, true
	);
}

function fn_search2() {  // 조회구간별 , 계좌조회 
	var TabGbn = Tab00.tabindex;
	var sOutds; 
	var sFsp;
	var sArg;
    
    switch(TabGbn) {
		case "0" :
			sOutds	= "ds_tab1_list=ds_output";
			sFsp	= "account:AccSijaeMag_s";
			sArg    = "구분=a";
			break;
		 
		 
	}
	
	/*
	var sDeptCd = fn_ogranLastVal(); 
	if(Base.isEmpty(sDeptCd)) sDeptCd = "0000000001";
	*/
	 var sDeptCode = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sDeptCode == "") sDeptCode = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
	//var sBonbuCode = div_search.cb_Bonbu.value; 
	
	var sDateS	= div_search00.cp_periodCal00.getData()[0];
	var sDateE	= div_search00.cp_periodCal00.getData()[1];
	var nSDate	= div_search00.edt_useNm.value;
	  
	
	ds_input2.setColumn(0, "본부코드", sDeptCode);  //점포코드
	ds_input2.setColumn(0, "시작년월", sDateS); 
	ds_input2.setColumn(0, "종료년월", sDateE); 
	ds_input2.setColumn(0, "계좌번호", nSDate); 
	
	fsp_clear();
	fsp_addSearch(sFsp, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input2"	// inDs
		, sOutds				// outDs
		, sArg 		// args
		, "fn_afterSearch"
		, true
	);
}

function fn_getDeptMagamChk(deptCode){  // 사업단 마감체크.

    var nYYMM =  Tab00.tabpage1.cp_monthCal00.getData();  
    
			fsp_clear();
			fsp_addSearch("2.mega/common:MagamF_sijae_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, ""	// inDs
				, "ds_deptMagam=ds_output1"				// outDs
				, "구분=k 시재구분=통장 마감년월=" + nYYMM +" 점포코드="+	deptCode	// args
				, "fn_afterMagam"
				, true
			);
  }
 function fn_afterMagam(){
     
     var bonSaMagam = ds_deptMagam.getColumn(0,"본사마감");
     
     if (bonSaMagam == 'T') {
     
        Tab00.tabpage1.Div00.Combo00.enable=false;
        Tab00.tabpage1.Div00.Button00.enable=false;
             
     } else {
        Tab00.tabpage1.Div00.Combo00.enable=true;
        Tab00.tabpage1.Div00.Button00.enable=true;
     }
 
 
 }


/**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {	
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn) {
		case "0" :
			Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1_list);
			Tab00.tabpage1.exGrid00.formatid='f_search'
			ds_tab1_list.rowposition = -1;
			break;
			
		case "1" :
			//Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list5);
			//fn_setGrid();
			ds_static.rowposition = -1;
			break;
			
		/*
		case "1" :
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list2);
			break;
			
		case "2" :
			sOutds = "";
			break;
			
		case "3" :
			Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list4);
			break;
		*/
				
		default :
			break;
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
   /**
 * 선택된 조직 최종값
 */
 //조직코드
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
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

//조직명
function fn_ogranLastVal2(){
   var aData = div_search.exOrg_dept.getData();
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
 
// 날짜..
function str_date(str) {
	var temp = "";
	temp += str;
	str = temp.substr(0, 14);
	var dt = Base.date.strToDate(str);
	return Base.date.getMaskFormatString(dt, "yyyy-MM-dd HH:mm:ss");
}
 
// 사원 정보 팝업으로 보기
function fnc_popUPSawonInfo(sEmpCode) {
	var oArgs = {pv_sEmpCode:sEmpCode};    
    var rtn = comSys.openPopup("Insaorg::SawonRegMain.xfdl", "sawonView_login", oArgs);	
}


// 메뉴 조회
function fn_MnuUserList() {
	fsp_clear();
	fsp_addSearch("company:MenuMasterE_02_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""						// inDs
		, "ds_list3_tree=ds_output"	// outDs
		, "cdProgramGbn="
		  + " nmProgram="
		  + " url="
		  + " ynUse=1"				// args
		, "fn_afterSearch"
		, true
	);
}

// 메뉴명에 따른 유저리스트 조회
function fnc_GetMnuUserList(cd_program) {
	fsp_clear();
	fsp_addSearch("company:SysLoginUserList_s3", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_list3=ds_output3"	// outDs
		, "메뉴코드="+cd_program	// args 
		, "fn_afterSearch"
		, true
	);    
}


// 조회구분에 따른 Grid 변경
function fn_setGrid() {
	var nGbn = div_search.rdo_schGbn.value;
	
	switch(nGbn) {
		case "0" :
			Tab00.tabpage5.exGrid00.setFormatColProperty(0, "size", 120);
			Tab00.tabpage5.exGrid00.setFormatColProperty(1, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(2, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(3, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(4, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(5, "size", 0);
			break;
			
		case "1" :
			Tab00.tabpage5.exGrid00.setFormatColProperty(0, "size", 120);
			Tab00.tabpage5.exGrid00.setFormatColProperty(1, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(2, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(3, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(4, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(5, "size", 0);
			break;
			
		case "2" :
			Tab00.tabpage5.exGrid00.setFormatColProperty(0, "size", 120);
			Tab00.tabpage5.exGrid00.setFormatColProperty(1, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(2, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(3, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(4, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(5, "size", 0);
			break;
			
		case "3" :
			Tab00.tabpage5.exGrid00.setFormatColProperty(0, "size", 120);
			Tab00.tabpage5.exGrid00.setFormatColProperty(1, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(2, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(3, "size", 80);
			Tab00.tabpage5.exGrid00.setFormatColProperty(4, "size", 0);
			Tab00.tabpage5.exGrid00.setFormatColProperty(5, "size", 0);
			break;
			
		case "4" :
			Tab00.tabpage5.exGrid00.setFormatColProperty(0, "size", 120);
			Tab00.tabpage5.exGrid00.setFormatColProperty(1, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(2, "size", 140);
			Tab00.tabpage5.exGrid00.setFormatColProperty(3, "size", 80);
			Tab00.tabpage5.exGrid00.setFormatColProperty(4, "size", 80);
			Tab00.tabpage5.exGrid00.setFormatColProperty(5, "size", 80);
			break;
	}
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
/* 공통 상단 영역 시작 */
// 본부코드 조회 후
function ds_Bonbu_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "사업단" || gv_sawon_level == "사업단스텝") { 
		var nRow = obj.findRow("코드", gv_bonbu_code);
		div_search.cb_Bonbu.index = nRow;
	}
}

// 사원번호 엔터 키 입력 시
function div_search_edt_FPcd_onkeydown(obj:Edit, e:KeyEventInfo) {
	if(e.keycode == 13) {
		fn_search();
	}
}


// Tab 변경 시
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	switch(obj.tabindex) {
		case 1 : 
			div_search00.btn_search.visible = false;
			break;
			
		default : 
			div_search00.btn_search.visible = true;
			break;
	}
}
/* 공통 상단 영역 끝 */ 


/* "로그인 사용자 리스트" Tab 영역 시작 */
// Grid 더블 클릭 시
function Tab00_tabpage1_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	//var sEmpCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
	//fnc_popUPSawonInfo(sEmpCode); // 팝업...
}
/* "로그인 사용자 리스트" Tab 영역 끝 */


/* "접속메뉴로그" Tab 영역 시작 */
// Grid 더블 클릭 시
function Tab00_tabpage2_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var sEmpCode = ds_list2.getColumn(ds_list2.rowposition,"사원코드");
	fnc_popUPSawonInfo(sEmpCode); // 팝업...
}
/* "접속메뉴로그" Tab 영역 끝 */


/* "메뉴권한부여" Tab 영역 시작 */
// 좌측 Grid 클릭 시
function Tab00_tabpage3_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.clickitem != "treebutton") {
		if(obj.isTreeLeafRow(e.row)) {
			var cd_program = ds_list3_tree.getColumn(e.row, "CD_PROGRAM");  // GET 메뉴코드

			if(!Base.isEmpty(cd_program)) { 
				fnc_GetMnuUserList(cd_program);
			}
		} else {
		    var nTreeRow = obj.getTreeRow(e.row);
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;

	        obj.setTreeStatus(nTreeRow,bStatus);
		}
	}
}
/* "메뉴권한부여" Tab 영역 끝 */


/* "메뉴버전관리" Tab 영역 시작 */
function btnA_01_onclick(obj:Button,  e:ClickEventInfo) {
	if(ds_list4.rowcount == 0) return;
	
	var nRow = ds_list4.rowposition; 
	ds_list4.insertRow(nRow); 
	ds_list4.setColumn(nRow, "사용여부", "T");
	ds_list4.setColumn(nRow, "알림메시지", "변경[수정]된 프로그램이 존재 합니다!!  원활한 사용을 위하여 재로그인 하시기 바랍니다."); 
	ds_list4.setColumn(nRow, "등록사원코드", gv_userId);
	ds_list4.rowposition = nRow;
}

function Tab00_tabpage4_btnA_02_onclick(obj:Button,  e:ClickEventInfo) {
	if(ds_list4.rowcount == 0) return;
	ds_list4.enableevent = false;
	ds_list4.deleteRow(ds_list4.rowposition);
	ds_list4.enableevent = true;
}
/* "메뉴버전관리" Tab 영역 끝 */

function Tab00_tabpage1_btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("은행거래내역_업로드_양식", "Tab00.tabpage1.Grid00::업로드폼::TITLE1,Tab00.tabpage1.Grid01::(참고)계정과목::TITLE2,Tab00.tabpage1.Grid02::(참고)증빙(선택)::TITLE2"); //Sheet1 여러개일 때
}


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
    var sBonbuCode = fn_ogranLastVal();
    
    if(upObj.rowcount > 0) {
  		fn_MatchSearch(sBonbuCode);
  	}
    
    this.setWaitCursor(false, true);
    
}

/**
 * 엑셀 매칭
 */
function fn_MatchSearch(sBonbuCode) {  // 계정과목, 사업단, 증빙선택   => 셋팅...
	var sCode = "";
	var sCrt  = "";
	var sRow = -1; 
     
     
	for(var i = 0; i < ds_tab1_list.getRowCount(); i++) {
		sCode = comSys.transNullToEmpty(ds_tab1_list.getColumn(i, "계정과목"));
		sCode = sCode.trim();  // 공백제거...
		
		sCrt = comSys.transNullToEmpty(ds_tab1_list.getColumn(i, "증빙"));
		sCrt = sCrt.trim(); // 공백제거 
		
		ds_tab1_list.setColumn(i,'등록사원코드',gv_EmpCode);
	    ds_tab1_list.setColumn(i,'점포코드',sBonbuCode);
	
		if(!Base.isEmpty(sCode)){
			ds_tab1_list.setRowType(i, Dataset.ROWTYPE_INSERT);
			
			// 계정과목
			sRow = ds_IS1431_1.findRow( "NM_CODE", ds_tab1_list.getColumn(i,"계정과목") );
            ds_tab1_list.setColumn(i,"계정과목"  ,ds_IS1431_1.getColumn(sRow,"CD_CODE"));
            
            // 증빙선택
			sRow = ds_IS1432_1.findRow( "NM_CODE", ds_tab1_list.getColumn(i,"증빙"));
			
			if(sCrt != '' && sRow == -1){
				ds_tab1_list.setColumn(i,"증빙"  ,"미매칭");
            }else{
				ds_tab1_list.setColumn(i,"증빙"  ,ds_IS1432_1.getColumn(sRow,"CD_CODE"));
            }
		}
	}
}



function Tab00_tabpage1_btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
    // 사업단 선택 체크
	var sBonbuCode = fn_ogranLastVal();
    var sBonbuName = fn_ogranLastVal2(); 
 
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "0000000000")
	{
	    alert('   ' + " 사업단을 먼저 선택하세요.");
		return false;
	}
	
	Tab00.tabpage1.exGrid00.formatid='default'
	// 엑셀업로드 호출
	fnc_exUpload(ds_tab1_list);
}

/**
 * 저장 호출
 */
function fn_save() {
	
	// 사업단 선택 체크
	var sBonbuCode = fn_ogranLastVal();  
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "0000000000")
	{
	    alert('   ' + " 사업단을 먼저 선택하세요.");
		return false;
	}
    
    // 밸리데이션 체크
	if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_tab1_list)) {
		comSys.showMsg("I0010","I");
        return;
    }
    
    var yymm = div_search.cp_monthCal00.getData();
    var fRow = ds_tab1_list.findRowExpr(" 시재년월 <> '"+yymm+"'");
    
    if(fRow > -1){
		alert("상단 시재년월과 엑셀의 시재년월이 다른 건이 있습니다. 확인 후 진행하세요.");
		ds_tab1_list.rowposition = fRow;
		return;
    }
    
    fRow = ds_tab1_list.findRowExpr(" 증빙 == '미매칭'");
    if(fRow > -1){
    
		alert("증빙이 잘못 입력되어 저장이 불가합니다. 증빙항목 수정 후 진행하세요.");
		ds_tab1_list.rowposition = fRow;
		return;
    }

    
    // 저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			  "account:AccSijaeMag_i"	// insert
			, "account:AccSijaeMag_i"	// update
			, "account:AccSijaeMag_d"	// delete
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
			, "ds_input=ds_tab1_list:U"		// inDs
			, ""						// outDs
			, ""						// args 
			, "fn_afterSave"
			, false
		);
	}
}


function Tab00_tabpage1_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_tab1_list.deleteRow(ds_tab1_list.rowposition);
}

function Tab00_tabpage1_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
     // 사업단 선택 체크
	var sBonbuCode = fn_ogranLastVal();
    var sBonbuName = fn_ogranLastVal2();
    var sMagamYM = div_search.cp_monthCal00.getData();
    
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "0000000000")
	{
	    alert('   ' + " 사업단을 먼저 선택하세요.");
		return false;
	}
	
	Tab00.tabpage1.exGrid00.formatid='default'
	//ds_tab1_list.rowposition = -1;
			
	if(ds_tab1_list.rowcount == 0) {
	   var nRow = ds_tab1_list.addRow();
	   ds_tab1_list.setColumn(nRow,'시재년월', sMagamYM);
	   ds_tab1_list.setColumn(nRow,'등록사원코드',gv_EmpCode);
	   ds_tab1_list.setColumn(nRow,'점포코드',sBonbuCode);
	   ds_tab1_list.setColumn(nRow,'본부명',sBonbuName);
	}
	else { 
		var nRow = ds_tab1_list.rowposition; 
		trace("nRow==>"+nRow);
		
		if (nRow == -1) nRow = 0;
		ds_tab1_list.insertRow(nRow); 
		ds_tab1_list.setColumn(nRow,'시재년월', sMagamYM);
		ds_tab1_list.setColumn(nRow,'등록사원코드',gv_EmpCode);
	    ds_tab1_list.setColumn(nRow,'점포코드',sBonbuCode);
	    ds_tab1_list.setColumn(nRow,'본부명',sBonbuName);
	}
	ds_tab1_list.rowposition = nRow;
	
	
	//var nRow = ds_tab1_list.addRow();
	//ds_tab1_list.setColumn(nRow,'등록사원코드',gv_EmpCode);
	//ds_tab1_list.setColumn(nRow,'점포코드',sBonbuCode);
}

function Tab00_tabpage1_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(' ' + "엑셀Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(Tab00.tabpage1.exGrid01, "", "통장시재표", false);   
	}
}

 
 

function Tab00_tabpage1_Div00_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	Tab00.tabpage1.Div00.visible=false;
}
   

function Tab00_tabpage1_Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_magam();
}

function fn_save_magam()
{	
	var sYN=false;
	var sBonbuCode = fn_ogranLastVal(); 
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	 if(!comSys.isDsUpdateChk(ds_deptMagam))
	 {
	 	comSys.showMsg("I0010","I"); 
	    return;
	 }
		
	/*for(var i = 0; i < ds_tab2_acc.rowcount; i++)
	{
		if (ds_tab2_acc.getColumn(i,"YN_CLOSE") == "F")
		{
			sYN = true;
		}
	}
    */
    
    /*if ( sYN == true){
		comSys.showMsg("미마감 처리를 하시면 계좌이체요청 레코드가 자동 삭제됩니다!!!","W");
    }*/
    
    
    var nYYMM =  Tab00.tabpage1.cp_monthCal00.getData();  
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "2.mega/common:MagamF_sijae_i"	// insert
			, "2.mega/common:MagamF_sijae_i"	// update
			, "" // delete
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
			,"ds_input=ds_deptMagam:U" 	// inDs
			,""	// outDs
			,"작업사원="+gv_EmpCode+" 시재구분=통장 마감년월="+nYYMM+" 점포코드="+sBonbuCode	// args 
			,"fn_afterSave2"
			,false
		);
	}
}
/**
 * 저장 콜백
 */
function fn_afterSave2(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        Tab00.tabpage1.Div00.visible=false;
        
    }
} 

function Tab00_tabpage1_btn_search01_onclick(obj:Button,  e:ClickEventInfo)
{
    // 사업단 선택 체크
	var sBonbuCode = fn_ogranLastVal();  
    var sBonbuName = fn_ogranLastVal2();
 
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "0000000000")
	{
	    alert('   ' + " 사업단을 먼저 선택하세요.");
		return false;
	}
	
	  Tab00.tabpage1.Div00.visible=true;
      Tab00.tabpage1.Div00.Static02.text =	sBonbuName;
      Tab00.tabpage1.Div00.Static03.text = Tab00.tabpage1.cp_monthCal00.getData();
      
      // 해당사업단 마감여부
	  fn_getDeptMagamChk(sBonbuCode);
}
 
function Tab00_tabpage1_btn_search00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save();
}

 
function div_search_btn_search02_onclick(obj:Button,  e:ClickEventInfo)
{
	// 사업단 선택 체크
	var sBonbuCode = fn_ogranLastVal();  
 
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "0000000000")
	{
	    alert('   ' + " 사업단을 먼저 선택하세요.");
		return false;
	}
	
	var sDate = div_search.cp_monthCal00.getData();
	
	if(!comSys.showMsg("      시재년월: '" +sDate+ "' 전체삭제 하시겠습니까?", "Q")) return;
	fn_allDelete(sBonbuCode,sDate);
}


/**
* 전체삭제
**/
function fn_allDelete(sBonbuCode,sDate)
{ 
	
	ds_input_del.clearData();
	var nRow = ds_input_del.addRow();
	ds_input_del.setColumn(nRow,"구분",'d');
	ds_input_del.setColumn(nRow,"시재년월",sDate);
	ds_input_del.setColumn(nRow, "본부코드", sBonbuCode);
	
	fsp_clear();
	fsp_addMulti("2.mega/account:AccSijaeMag_d2", "", 0, "", "N");
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input_del:U"		// inDs
		, ""		// outDs
		, "" // args 
		, "fn_afterSave"
		, false
	);
}

function Tab00_tabpage1_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{ 
    var cb02 = comSys.transNullToEmpty(Tab00.tabpage1.Combo01.value); 
    var cb01 = comSys.transNullToEmpty(obj.value);
    
    if (cb02 == ''){
        ds_tab1_list.filterstr = '계정과목=='+obj.value;
    }
    else {
       if (cb01 == ''){
         ds_tab1_list.filterstr = '증빙=='+cb02;
       }
       else {
	     ds_tab1_list.filterstr = '계정과목=='+obj.value+' && 증빙=='+cb02;
	   }
	 }
	//ds_tab1_list.filterstr = '증빙=='+cb02;
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1_list);
}
 

function Tab00_tabpage1_Combo01_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{  
    var cb01 = comSys.transNullToEmpty(Tab00.tabpage1.Combo00.value);
    var cb02 = comSys.transNullToEmpty(obj.value);
    if (cb01 == ''){
       ds_tab1_list.filterstr = '증빙=='+obj.value;
    }
    else {
    
		 if (cb02 == ''){
		   ds_tab1_list.filterstr = '계정과목=='+cb01;     
		 }
		 else {
		   ds_tab1_list.filterstr = '증빙=='+obj.value+' && 계정과목=='+cb01;
		 }
   }
	//ds_tab1_list.filterstr = '계정과목=='+obj.value;
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1_list);
}




function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{

    var nRow = ds_tab1_list.rowposition; 
	
	
	if(e.col == 15 ) { // 클릭으로 바로 보기...
	    
	    var nFileNM = comSys.transNullToEmpty(ds_tab1_list.getColumn(nRow, "파일명"));
	    var encodeName = encodeURIComponent(nFileNM); 
        var vFilePath = ""; 
      
        var FILE_URL = "/FILE/account/sijea";
      
		vFilePath = gv_fileDownloadUrl+FILE_URL+'/'+encodeName; 
			//vFilePath = "http://www.gasupport.co.kr/MBBS/data/"+sBOARD_ID+'/'+FILENM; 
		 
		system.execBrowser(vFilePath); 
		
		return false;
	  
	}
	// 파일보기 & 다운로드
	if(e.col == 16 ) {
	
	   var nFileNM = comSys.transNullToEmpty(ds_tab1_list.getColumn(nRow, "파일명"));
		
		if (nFileNM == ''){
		   alert("  파일이 없습니다 ! ");
		   return;
		}
		else {
			fn_downSingleFile(
				 FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=account/sijea/"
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
	if(e.col == 17) { 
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
							var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/account/sijea&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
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
	if(e.col == 18) { 
		var nFileNM		= comSys.transNullToEmpty(ds_tab1_list.getColumn(nRow, "파일명"));

		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg(" 파일을 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/account/sijea&FILE=" + nFileNM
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

	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_tab1_list.rowposition;
	
		ds_tab1_list.setColumn(nRow,	"파일명",	e.errormsg);
		ds_tab1_list.setColumn(nRow,	"파일URL",	FV_DOCU_ROOT+"FILE/account/sijea/" + e.errormsg);
		
		// DB 반영처리...
		ds_file_data.clearData();
		var newRow = ds_file_data.addRow();
		ds_file_data.setColumn(newRow,"일련번호",ds_tab1_list.getColumn(nRow,"일련번호"));
		ds_file_data.setColumn(newRow,"파일명",  e.errormsg);
		ds_file_data.setColumn(newRow,"파일URL", FV_DOCU_ROOT+"FILE/account/sijea/" + e.errormsg);
		
		fn_file_dbproc();
		
		//ds_tab1_list.setColumn(nRow,	"사진유무",		"T");
	} else {
		comSys.showMsg(" 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	}
}

function fn_callback_fileDel(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_tab1_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_tab1_list.setColumn(nRow,	"파일명",	"");
		ds_tab1_list.setColumn(nRow,	"파일URL",		""); 
		comSys.showMsg(" 파일이 삭제 되었습니다. \n", "I");
		
		// 디비반영처리
		ds_file_data.clearData();
		var newRow = ds_file_data.addRow();
		ds_file_data.setColumn(newRow,"일련번호",ds_tab1_list.getColumn(nRow,"일련번호"));
		ds_file_data.setColumn(newRow,"파일명",  "");
		ds_file_data.setColumn(newRow,"파일URL", "");
		
		fn_file_dbproc();
		
	}
}

function fn_file_dbproc(){  // 첨부파일 추가 , 삭제.
 	
	fsp_clear();
	fsp_addMulti("2.mega/account:AccSijaeMag_file", "", 0, "", "N");
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_file_data:U"		// inDs
		, ""		// outDs
		, "" // args 
		, "fn_afterSaveFile"
		, false
	);

}
function fn_afterSaveFile(ErrorCode, ErrorMsg){
    if(ErrorCode > -1) {
		//comSys.showMsg("I0004","I"); 
    }
    else {
        comSys.showMsg("E0002","E",["저장"]);
    }
}


function div_search_cp_monthCal00_onkillfocus(obj:cp_monthCal, e:KillFocusEventInfo)
{
	var sMonth = div_search.cp_monthCal00.getData();
	var sDate = div_search00.cp_periodCal00.getData().toString();
	
	if( sMonth != sDate.substring(0,6) ){
		var fromDate	= Base.date.getFirstDate(sMonth);
		var toDate	= sMonth.substring(0, 6) + Base.date.getLastDayOfMonth(sMonth);
		
		div_search00.cp_periodCal00.setData([fromDate, toDate]);
	}
}

