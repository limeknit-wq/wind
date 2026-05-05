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

// 로그인한 사용자 관련 정보 가져오기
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

// var sday  = gfn_sday();
// var lstMonth = gfn_addMonth(sday, -1) // -1 개월전
// var nowMonth = gfn_addMonth(sday, 0)  // 0 개월전
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	
	// Tab3의 메뉴리스트 불러오기
	//fn_MnuUserList();	  
	
	if (gv_sawon_level == '00'){
	   div_search.sta_FPCode00.visible=true;
	   div_search.cp_monthCal00.visible=true;	   
	   div_search.btn_search02.visible=true;
	   div_search.Static00.visible=true;
	}
	
	// 공용코드 셋팅 
	// 계정과목, 증빙(선택) 
	//fn_getCommonSet("06101","ds_06101=ds_output");
	//fn_getCommonSet2("06102","ds_06102=ds_output");
 
     
	// 해당사업단 마감여부
	//fn_getDeptMagamChk(gv_bonbu_code);
 
 
    //Div00.exGrid01.valid	= "보험사지점코드|required^지점장명|required^변액신청여부|required^영문명|required^경력증명서제출여부|required";
	//Tab00.tabpage1.exGrid00.valid = "계정과목|required^거래일시|required^출금액|required^입금액|required^잔액|required";
	 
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
function fn_getCommonSet(sDcode, ds_set){ // // 계정과목, 증빙(선택) 
  
    fsp_clear();
	fsp_addSearch("account:AccSijaeMag_s1",	false);	// 계정과목
	//fsp_addSearch("2.mega/account:AccSijaeMag_s1",	false);	// 증빙(선택)
	
	fsp_callService(
		""
		, ""
		, ""						// inDs
		, ds_set  //"ds_06101=ds_output"	// outDs
		, "대표코드="+sDcode 	// args
		, "fn_afterCommonSet"
		, true
	);
	
	
}
function fn_afterCommonSet(){
    
   ds_06101.insertRow(0);	
   ds_06101.setColumn(0,'상세코드','');
   ds_06101.setColumn(0,'상세명칭','  - 전체 -');
   Tab00.tabpage1.Combo00.index=0;
   
}

function fn_getCommonSet2(sDcode, ds_set){ // // 계정과목, 증빙(선택) 
  
    fsp_clear();
	fsp_addSearch("account:AccSijaeMag_s1",	false);	// 계정과목
	//fsp_addSearch("2.mega/account:AccSijaeMag_s1",	false);	// 증빙(선택)
	
	fsp_callService(
		""
		, ""
		, ""						// inDs
		, ds_set  //"ds_06101=ds_output"	// outDs
		, "대표코드="+sDcode 	// args
		, ""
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
 
function fn_search() { 
    //var sDeptCode = div_search.cb_Bonbu.value; // 본부 
    var sDeptCode = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sDeptCode == "") sDeptCode = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
     
// 			sOutds	= "ds_list=ds_output";
// 			sFsp	= "2.mega/account:AccProfitMag_s";
// 			sArg    = "구분=S";
			   
	var sDateS	= div_search.cp_periodCal.getData()[0];
	var sDateE	= div_search.cp_periodCal.getData()[1];
	
	ds_input.setColumn(0, "시작년월", sDateS); 
	ds_input.setColumn(0, "종료년월", sDateE); 
	ds_input.setColumn(0, "점포코드", sDeptCode);
	
	fsp_clear();
	fsp_addSearch("account:AccProfitMag_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, "구분=S" 	// args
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
	
	var sBonbuCode = sBonbuCode = div_search.cb_Bonbu.value;
	var sDate = div_search00.cp_periodMonthCal00.getData();
	  
	
	ds_input2.setColumn(0, "본부코드", sBonbuCode); 
	ds_input2.setColumn(0, "시작년월", sDate[0]); 
	ds_input2.setColumn(0, "종료년월", sDate[1]); 
	//ds_input2.setColumn(0, "계좌번호", nSDate); 
	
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
		comSys.exportExcel2(exGrid00, "","당기순익집계",false);   
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list); 
	ds_list.rowposition = -1; 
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
			break;
			
		default : 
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
	 
	//var sPath = comSys.fileDialog("LOAD", "", "");
	var sPath = FileDialog00.open("FileOpen", FileDialog00.LOAD, "%MYDOCUMENT%"); 	
    var objImport = new ExtCommon();
    var skipcol = 1;
    var startRow = 2;  // row 시작위치.. 컬럼제목부터..  
    
    if ( gfn_isEmpty(sPath) == false){
    
		this.setWaitCursor(true, true);
		
		objImport.excelImportByIndex(sPath.fullpath,
					0,               // sheet index Num
					upObj.name,      // 데이타셋 명..					
					1,               // 데이터셋의 컬럼정보 사용여부..( 사용1, 무시0 )
					1,               // 1:일반숫자형식, 0:지수형식추출
					1,               // 소숫점자리수 지점
					startRow,        // row 불러올 위치...: 1번 제목 라인..
					1,               // numcheck
				    skipcol,         // /skipcol : 첫번째 열이 비었어도..전체행(row) 생략하지 않기.. 첫번째 컬럼에 데이타가 있어야함.. 
					1);              //intColStart : Column 시작 위치 지정 
					//GridCnt = ds_excel00.getRowCount(); 
					
					
		//var bSucc = comSys.oExtComp.excelMultiImportByIndex(
		//	sPath
		//	,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		//);
		
		
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
		var sBonbuCode = div_search.cb_Bonbu.value;  
    
		if(upObj.rowcount > 0) {
			fn_MatchSearch(sBonbuCode);
		}
		
        this.setWaitCursor(false, true);
    }
}

/**
 * 엑셀 매칭
 */
function fn_MatchSearch(sBonbuCode) {  // 계정과목, 사업단, 증빙선택   => 셋팅...
	var sCode = "";
	var nRow;
     
	for(var i = 0; i < ds_tab1_list.getRowCount(); i++) {
		sCode = comSys.transNullToEmpty(ds_tab1_list.getColumn(i, "계정과목"));
		
		ds_tab1_list.setColumn(i,'등록사원코드',gv_EmpCode);
	    ds_tab1_list.setColumn(i,'점포코드',sBonbuCode);
	
		if(!Base.isEmpty(sCode)){
			ds_tab1_list.setRowType(i, Dataset.ROWTYPE_INSERT);
			
			//ds_excel.filter("사원코드 == '" + ds_list.getColumn(i, "사원코드") + "'");
			//ds_tab1_list.setColumn(i, "본부", ds_excel.getColumn(0, "본부명"));
			//ds_tab1_list.setColumn(i, "지사", ds_excel.getColumn(0, "지사명"));
			//ds_tab1_list.setColumn(i, "지점", ds_excel.getColumn(0, "지점명"));
			
			// 계정과목
            nRow = ds_06101.findRow("상세명칭", ds_tab1_list.getColumn(i, "계정과목"));
            ds_tab1_list.setColumn(i, "계정과목", ds_06101.getColumn(nRow, "상세코드")); 
            
            // 증빙선택
            nRow = ds_06102.findRow("상세명칭", ds_tab1_list.getColumn(i, "증빙"));
            ds_tab1_list.setColumn(i, "증빙", ds_06102.getColumn(nRow, "상세코드")); 
		}
	}
}
function Tab00_tabpage1_btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{

      // 사업단 선택 체크
	var sBonbuCode = div_search.cb_Bonbu.value;  
    var sBonbuName = div_search.cb_Bonbu.text;
 
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "00000")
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
	 
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
        return;
    }
    
    // 저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			  "account:AccProfitMag_i"	// insert
			, "account:AccProfitMag_i"	// update
			, ""						// delete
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
			, "ds_input=ds_list:U"		// inDs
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
	var sBonbuCode = div_search.cb_Bonbu.value;  
    var sBonbuName = div_search.cb_Bonbu.text;
    var sMagamYM = div_search.cp_monthCal00.getData();
    
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "00000")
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
		comSys.exportExcel2(Tab00.tabpage1.exGrid00, "", "통장시재표", false);   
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
	var sBonbuCode = div_search.cb_Bonbu.value; 
	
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
	var sBonbuCode = div_search.cb_Bonbu.value;  
    var sBonbuName = div_search.cb_Bonbu.text;
 
	if (Base.isEmpty(sBonbuCode) || sBonbuCode == "00000")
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
	
	var sDate = div_search.cp_monthCal00.getData();
	
	if(!comSys.showMsg("      업적년월: '" +sDate+ "' 의 당기순익 집계작업을 진행 하시겠습니까?", "Q")) return;
	 fn_Batch(sDate); // 당기순익 집계작업
	  
}


/**
* 당기순익, 집계작업...
**/
function fn_Batch(sDate)
{ 
	
	ds_input_B.clearData();
	var nRow = ds_input_B.addRow();
	ds_input_B.setColumn(nRow,"구분",'B');
	ds_input_B.setColumn(nRow,"업적년월",sDate); 
	
	fsp_clear();
	fsp_addMulti("account:AccProfitMag_B", "", 0, "", "N");
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input_B:U"		// inDs
		, ""		// outDs
		, "" // args 
		, "fn_afterSave"
		, false
	);
}

function Tab00_tabpage1_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
    trace(obj.value);
	ds_tab1_list.filterstr = '계정과목=='+obj.value;
}


function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
    var totalAmt  = 0;  // 합계
    var transAmt  = 0;  // 이전자금
    var cashAmt   = 0;  // 현금시상
    var goodAmt   = 0;  // 물품
    var saupAmt   = 0;  // 사업소득
    var saupYul   = 0;  // 사업소득_비율 = 사업소득 / 합계
    var workAmt   = 0;  // 근로소득
    var workYul   = 0;  // 근로소득_비율 = 근로소득 / 합계
    var magAmt    = 0;  // 판매관리비
    var magYul    = 0;  // 판매관리비_비율 = 판매관리비 / 사업소득
    var etcAmt    = 0;  // 영업외손익
    var soonAmt   = 0;  // 당기순이익 = 합계 - 사업소득 - 근로소득 - 판매관리비 + 영업외손익
    
    transAmt = obj.getColumn(e.row,"이전자금");
    cashAmt  = obj.getColumn(e.row,"현금시상");
    goodAmt  = obj.getColumn(e.row,"물품");
    totalAmt = transAmt + cashAmt + goodAmt;
    obj.setColumn(e.row,"합계",totalAmt);
    

    saupAmt = obj.getColumn(e.row,"사업소득");
    saupYul = ((saupAmt / totalAmt ) * 100).toFixed(1); 
    obj.setColumn(e.row,"사업소득_비율", saupYul);
    
    workAmt = obj.getColumn(e.row,"근로소득");
    workYul = ((workAmt / totalAmt ) * 100).toFixed(1);;
    obj.setColumn(e.row,"근로소득_비율", workYul);
    
    magAmt  = obj.getColumn(e.row,"판매관리비");
    magYul  = ((magAmt / saupAmt) * 100).toFixed(1);;
    obj.setColumn(e.row,"판매관리비_비율", magYul);
    
    etcAmt  = obj.getColumn(e.row,"영업외손익");
    soonAmt = totalAmt - saupAmt - workAmt - magAmt + etcAmt;
    obj.setColumn(e.row,"당기순이익", soonAmt);
     
	
}
