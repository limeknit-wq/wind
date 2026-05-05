/********************************************************************************
 * Name			: SawonWorkDayMng.xfdl
 * Title			: 사원출근(교육)관리
 * Desc			: 사원출근(교육)관리
 * 작성자		: 박지영
 * 작성일		: 2020.03.06
 * 변경사항		:  
	
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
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
	//exGrid00.valid = "수신자명|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);
	
	div_search.cp_monthCal00.setData(bToday);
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
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sDate	= div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", sDate);
	
    switch(TabGbn) {
		case "0" :
			fsp_clear();
			fsp_addSearch("insaorg:SawonWorkDayMng_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_list=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
			);
			break;
	 	
		case "1" :
			fsp_clear();
			fsp_addSearch("insaorg:SawonWorkDayMng_s2", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_list_tab=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
			);
			break;
	}
}

/**
 * 저장 호출
 */
function fn_save()
{	
	var sDeptCd = div_search.exOrg_dept.getData();

	if(Tab00.tabindex == 1){
		return;
	}
	
	var errorNum = 0;
	var bDayConfirm = ds_list.getCaseCount("영업일확인 == '오류'");
	var sawonConfirm = ds_list.getCaseCount("사원코드확인 == '오류'");
	var sawonOverlap = ds_list.getCaseCount("사원중복확인 == '오류'");
	
	errorNum = bDayConfirm+sawonConfirm+sawonOverlap;
	
	if(errorNum > 0) {
		alert("엑셀로 업로드 하신 자료에 오류가 " + errorNum + "건이 있으므로 저장할 수 없습니다.");
		return;
	}

	//저장할(변경또는 추가) 데이터가 없으면 취소
//     if(!comSys.isDsUpdateChk(ds_list)){
//         comSys.showMsg("I0010","I");
//         return;
//     }
 
	if(ds_list.rowcount == 0){
		comSys.showMsg("조회된 데이터가 없습니다.","I");
        return;
	}
    
	//밸리데이션 체크
	//if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
   
    //저장하시겠습니까 질의
    if(!comSys.showMsg("저장하시겠습니까? ※해당 마감월에 데이터 존재시 삭제 후 저장됩니다.","Q")) return;
    
	ds_in_del.clearData();
	var nRow = ds_in_del.addRow();
	ds_in_del.setColumn(nRow,"사업단코드",sDeptCd[0].code);
	ds_in_del.setColumn(nRow,"영업일",div_search.cp_monthCal00.getData());
	
	fsp_clear();
	fsp_addMulti(
			"insaorg:SawonWorkDayMng_d" //sqlId
			, ""// keySqlName
			, ""// keyIncrement
			, ""// callbackSql
			, ""// keyZeroLen
			, "N" //execType
	);
	
	fsp_addMulti(
			"insaorg:SawonWorkDayMng_i" //sqlId
			, ""// keySqlName
			, ""// keyIncrement
			, ""// callbackSql
			, ""// keyZeroLen
			, "N" //execType
	);
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_in_del=ds_in_del ds_input=ds_list:A"	// inDs
		,""	// outDs
		,"사업단코드="+sDeptCd[0].code	// args 
		,"fn_afterSave"
		,false
		
	);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	var TabGbn = Tab00.tabindex;
	
    switch(TabGbn) {
		case "0" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
				comSys.exportExcel2(Tab00.tabpage1.exGrid00, "","Sheet1",false);   
			}
		break;
		case "1" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
				comSys.exportExcel2(Tab00.tabpage2.exGrid00, "","Sheet1",false);   
			}
		break;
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
	
    switch(TabGbn) {
		case "0" :
			Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			
			var errorNum = 0;
			for(var i = 0; i < ds_list.rowcount; i++) {
				if(ds_list.getColumn(i, "영업일확인") == "오류") {
					errorNum = errorNum + 1;
				}
				
				if(ds_list.getColumn(i, "사원코드확인") == "오류") {
					errorNum = errorNum + 1;
				}
				
				if(ds_list.getColumn(i, "사원중복확인") == "오류") {
					errorNum = errorNum + 1;
				}
			}
			Tab00.tabpage1.sta_gridListCnt00.text = "오류 건수: <b v='true'>"+errorNum+"</b> 건";
			break;
	 	
		case "1" :
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_tab);
			break;
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	var TabGbn = Tab00.tabindex;
	
    switch(TabGbn) {
		case "0" :
			if(ErrorCode > -1)
			{
				comSys.showMsg("I0004","I");
				Tab00.tabindex = 1;
				fn_search();
			}
			break;
	 	
		case "1" :
			break;
	}
}


function fn_callback(strSvcId, nErrorCode, strErrorMsg) {
	alert(" EXCEL 업로드 작업이 완료되었습니다.");
	fn_chkDataSelect(ds_list);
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
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}

// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
     if(upObj.rowcount > 0) {	
		fn_XsDisplay(ds_ExUpWorkDay, ds_chkData);
   	}
  	
    this.setWaitCursor(false, true);
}

function fn_XsDisplay(ObObj:Dataset, TgObj:Dataset) {
    for(var i = 0; i < ObObj.rowcount; i++) {
		var nRCnt = TgObj.addRow(); // Target DS Row 증가
		var edate = div_search.cp_monthCal00.getData();
		TgObj.setColumn(nRCnt, "작업일자",		edate.substr(0, 6));
		TgObj.setColumn(nRCnt, "검증항목1",	edate.substr(0, 6));//edate.text.replace("-", "").substr(0, 6));
		
		TgObj.setColumn(nRCnt, "입력항목1",	ObObj.getColumn(i, "영업일").substr(0, 8));
		TgObj.setColumn(nRCnt, "입력항목2",	ObObj.getColumn(i, "사원코드"));
		TgObj.setColumn(nRCnt, "입력항목3",	ObObj.getColumn(i, "사원명"));
		TgObj.setColumn(nRCnt, "입력항목4",	ObObj.getColumn(i, "출근여부"));
		TgObj.setColumn(nRCnt, "입력항목5",	ObObj.getColumn(i, "교육참석"));
		TgObj.setColumn(nRCnt, "입력항목6",	ObObj.getColumn(i, "비고"));
	} // end of for
	
	fn_DataCheckSave();
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	// Excel file upload
	ds_list.clearData();
	ds_list.deleteAll();

	ds_ExUpWorkDay.clearData();
	ds_ExUpWorkDay.deleteAll();
	
	ds_chkData.clearData();
	ds_chkData.deleteAll();
	
	fn_DataCheckDel();
	
	//fnc_exUpload(ds_ExUpWorkDay);
}

//양식다운
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("사원출근(교육)_양식", "Tab00.tabpage1.exGrid03::업로드폼::TITLE1"); //Sheet1
}


//======================================//======================================엑셀검증..
// 검증용 Data 삭제
function fn_DataCheckDel() {
	var sDate	= div_search.cp_monthCal00.getData();
	ds_input.setColumn(0, "기준년월", sDate);
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonWorkDayMng_ex_d", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,""//"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterDataCheckDel"//"fn_afterSearch"
		,true
	);
}

function fn_afterDataCheckDel(ErrorCode, ErrorMsg)
{
	fnc_exUpload(ds_ExUpWorkDay); 
}

// 검증용 Temp 테이블에 Insert
function fn_DataCheckSave() {
	fsp_clear();
	fsp_addSave(
		  "insaorg:SawonWorkDayMng_ex_i"	// insert
		, ""	// update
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
		,"ds_input=ds_chkData:U"	// inDs
		,""	// outDs
		,""	// args 
		,"fn_callback"
		,false
	);
}

// 검증데이터 조회
function fn_chkDataSelect(obj:Dataset) {
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sDate	= div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", sDate);
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonWorkDayMng_ex_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
	);
			
}
// 
// // CallBack
// function fn_callback3(strSvcId, nErrorCode, strErrorMsg) {
// 	if(nErrorCode < 0) { 
// 		alert(gMsg + "데이터 처리에 오류가 발생 하였습니다.![" + strErrorMsg + "]");
// 		ds_WorkDay.clearData();
// 		ds_WorkDay.deleteAll();
// 		return;
// 	}
// 
// 	switch(strSvcId) {
// 		case "INSERT":
// 			alert(gMsg + "데이터 저장이 완료되었습니다.");
// 			Tab00.tabindex = 1;
// 			fn_DataSelect(ds_selectSawon, "02");
// 			break;
// 		case "CHECKDATA":
// 			alert(gMsg + "EXCEL 업로드 작업이 완료되었습니다.");
// 			fn_chkDataSelect(ds_WorkDay);
// 			break;
// 		case "DELETE":
// 			alert(gMsg + "삭제되었습니다.");
// 			ds_WorkDay.clearData();
// 			ds_WorkDay.deleteAll();
// 			break;
// 		default:;
// 	} //end of switch
// }



