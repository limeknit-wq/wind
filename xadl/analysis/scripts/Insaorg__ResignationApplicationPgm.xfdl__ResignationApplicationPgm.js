/********************************************************************************
 * Name			: ResignationApplicationPgm.xfdl
 * Title		: 해촉신청서
 * Desc			: 해촉신청서
 * 작성자		: 김정기
 * 작성일		: 2019.02.21
 * 변경사항	:  
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 5;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT 		= comSys.getUserInfo('지점');
var fv_NM_DEPT 		= comSys.getUserInfo('지점명');
var fv_NO_EMP     	= gv_userId;				// comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME 	= gv_userName;				// comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("직책코드");
var fv_NM_JOBRES 	= comSys.getUserInfo("직책");
var fv_OrgAuthCode	= comSys.getUserInfo('조직권한코드');

// 승인권한
var sRight; 

var fv_Edit="F";

var fv_YN = "F"; //확인여부

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

//FPS설정
var fv_fspGroup = "10.metlife/"
var fv_fspName 	= "insaorg:resignationApplicationPgm"
  
var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	//공통코드 설정
	var param = [
			//{code:"SY35", dsName:"ds_SY35",  selecttype:"A", inCd:["00","04","05"],	targetObj:div_search.cbo_state} //처리상태
			//{code:"HU229", dsName:"ds_HU229",  selecttype:"A", targetObj:div_search.Combo00} //처리상태
			 {code:"HU201"	, dsName:"ds_HU201"		, selecttype:"A", targetObj:div_search.Combo02} //사원구분
			,{code:"HU261"	, dsName:"ds_HU261_3"	, selecttype:"A", targetObj:div_search.Combo04} //사업단처리상태
			,{code:"HU262"	, dsName:"ds_HU262_3"	, selecttype:"A", targetObj:div_search.Combo05} //본사처리상태
			,{code:"HU260"	, dsName:"ds_HU260_3"	, selecttype:"A", targetObj:div_search.Combo00} //퇴사구분
			,{code:"HU261"	, dsName:"ds_HU261"		, selecttype:"S", targetObj:Combo00} //사업단처리상태
			,{code:"HU262"	, dsName:"ds_HU262"		, selecttype:"S", targetObj:Combo01} //본사처리상테
			,{code:"HU201"	, dsName:"ds_HU201_2"					, targetObj:exGrid00,bindcolumn:"사원구분", edit:false} 
 	        ,{code:"IS10"	, dsName:"ds_IS10_2"					, targetObj:exGrid00,bindcolumn:"직책코드", edit:false} 
 	        ,{code:"HU260"	, dsName:"ds_HU260_2"					, targetObj:exGrid00,bindcolumn:"해촉구분", edit:false}
 	        ,{code:"HU271"	, dsName:"ds_HU271_2"					, targetObj:exGrid00,bindcolumn:"해촉상세구분", edit:false}
 	        ,{code:"HU261"	, dsName:"ds_HU261_2"					, targetObj:exGrid00,bindcolumn:"사업단_처리상태", edit:false}
 	        ,{code:"HU262"	, dsName:"ds_HU262_2"					, targetObj:exGrid00,bindcolumn:"본사_처리상태", edit:false}
 	        
 	        ,{code:"IS01"	, dsName:"ds_IS01_4"					, targetObj:exGrid01,bindcolumn:"협회등록보험사", edit:false}
 	        ,{code:"HU203"	, dsName:"ds_HU203_4"					, targetObj:exGrid01,bindcolumn:"협회등록자격", edit:false}
 	        
 	        ,{code:"HU201"	, dsName:"ds_HU201_4"					, targetObj:exGrid02,bindcolumn:"사원구분", edit:false} 
 	        ,{code:"IS10"	, dsName:"ds_IS10_4"					, targetObj:exGrid02,bindcolumn:"직책코드", edit:false} 
 	        ,{code:"HU260"	, dsName:"ds_HU260_4"					, targetObj:exGrid02,bindcolumn:"해촉구분", edit:false}
 	        ,{code:"HU271"	, dsName:"ds_HU271_4"					, targetObj:exGrid02,bindcolumn:"해촉상세구분", edit:false}
 	        ,{code:"HU261"	, dsName:"ds_HU261_4"					, targetObj:exGrid02,bindcolumn:"사업단_처리상태", edit:false}
 	        ,{code:"HU262"	, dsName:"ds_HU262_4"					, targetObj:exGrid02,bindcolumn:"본사_처리상태", edit:false}
 	        ,{code:"IS01"	, dsName:"ds_IS01_4"					, targetObj:exGrid02,bindcolumn:"협회등록보험사", edit:false}
 	        
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	//밸리데이션 설정
	exGrid00.valid = "사원명|required^해촉사유|required^해촉신청일|required^해촉요청일|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	//그리드 버튼 또는 기능 SetCellProperty 설정
// 	fn_gridSetCellProperty("F", "Body" 	,18	, "edittype"	,	""	,	"none"		,"checkbox");	//해촉신청서
// 	fn_gridSetCellProperty("F", "Body" 	,19	, "edittype"	,	""	,	"none"		,"checkbox");	//내용증명
// 	fn_gridSetCellProperty("F", "Body" 	,20	, "edittype"	,	""	,	"none"		,"checkbox");	//임직원원본발송

// 	fn_gridSetCellProperty("F", "Body" 	,20	, "edittype"		,	""	,	"none"		,"combo");	//사업단_처리상태
// 	fn_gridSetCellProperty("F", "Body" 	,24	, "edittype"		,	""	,	"none"		,"combo");	//본사_처리상태
	
	fn_gridSetCellProperty2();
	
	// 상위권한자만 사원검색 허용
	if(parseInt(fv_OrgAuthCode) < 99){
        div_search.btn_FPsc.enable = true;
        div_search.btn_reset.enable = true;
        div_search.edt_SawonNm.enable = true;
        
	} else {
        div_search.btn_FPsc.enable = false;
        div_search.btn_reset.enable = false;
        div_search.edt_SawonNm.enable = false;
	}
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
// 	if (gv_orgAuthCode == "00") { //조직권한코드 : 00 : 전체
// 		
// 		ds_HU229.filter("CD_CODE == '02' || CD_CODE == '05'");
// 		
// 	} else if (gv_orgAuthCode == "01") { //조직권한코드 : 01 : 사업단
// 		
// 		ds_HU229.filter("CD_CODE == '03' || CD_CODE == '04'"); 
// 		ds_HU229_2.filter("CD_CODE == '03' || CD_CODE == '04'");
// 		
// 	} else {
// 		ds_HU229.filter("CD_CODE == '01'"); 
// 		ds_HU229_2.filter("CD_CODE == '01'");
// 	}
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 마스터 조회
 */
function fn_search()
{
	//그리드 0번 체크박스 공백 설정
	//exGrid00.setCellProperty( "Head", 0, "text", "expr:0");
	
	ds_input.clearData();
	ds_list.clearData();
	exGrid00.clear();
	Combo00.index = 0; //사업단 상태초기화
	Combo01.index = 0; //본사 상태초기화
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow	  = ds_input.addRow();
	var nSDate	  = div_search.cp_periodCal.getData()[0]; //해촉요청시작일자
	var nEDate	  = div_search.cp_periodCal.getData()[1]; //해촉요청종료일자
	var sawonCd	  = comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var sawonNm	  = comSys.transNullToEmpty(div_search.edt_SawonNm.value); //사원명
	//var status	  = comSys.transNullToEmpty(div_search.Combo00.value); //처리상태
	var searchGbn		= comSys.transNullToEmpty(div_search.Combo01.value); //조회일자구분
	var sawonGbn		= comSys.transNullToEmpty(div_search.Combo02.value); //사원구분
	var businessState 	= comSys.transNullToEmpty(div_search.Combo04.value); //사업단처리상태
	var bonsaState 		= comSys.transNullToEmpty(div_search.Combo05.value);//본사처리상태
	var associationNum	= comSys.transNullToEmpty(div_search.Edit00.value);	//협회고유번호
	var haechogGbn		= comSys.transNullToEmpty(div_search.Combo00.value);//해촉구분
	
	ds_input.setColumn(nRow,"구분"				,"S1");
	ds_input.setColumn(nRow,"점포코드"			,sCd_Dept);
	ds_input.setColumn(nRow,"해촉요청시작일자"	,nSDate);
	ds_input.setColumn(nRow,"해촉요청종료일자"	,nEDate);
	ds_input.setColumn(nRow,"사원코드"			,sawonCd);
	//ds_input.setColumn(nRow,"처리상태"			,status);
	ds_input.setColumn(nRow,"조회일자구분"		,searchGbn);
	ds_input.setColumn(nRow,"사원구분"			,sawonGbn);
	ds_input.setColumn(nRow,"사업단처리상태"	,businessState);
	ds_input.setColumn(nRow,"본사처리상태"		,bonsaState);
	ds_input.setColumn(nRow,"협회고유번호"		,associationNum);
	ds_input.setColumn(nRow,"해촉구분"			,haechogGbn);

	fsp_clear();
	fsp_addSearch(fv_fspGroup+fv_fspName+"_s", false);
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
 * 디테일 조회
 */
function fn_search2()
{	
	ds_detail.clearData();
	var choice = ds_list.getColumn(ds_list.rowposition,"해촉일련번호");
		
	if (Base.isEmpty(choice)) return; //해촉일련번호 없으면 리턴
		
	fsp_clear();
	fsp_addSearch(fv_fspGroup+fv_fspName+"_s_dt", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_detail=ds_output"	// outDs
		,"구분=S2 해촉일련번호="+choice// args 
		,"fn_afterSearch_DT"
		,true
	);
}

// // // // // /**
// // // // //  * 리포트 조회
// // // // //  */ 
// // // // // function fn_reportSearch()
// // // // // {  
// // // // // 	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
// // // // // 		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
// // // // // 	var nSDate	= cp_dayCal.getData();
// // // // // 	var sawonCd	= comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
// // // // // 	var status	= comSys.transNullToEmpty(div_search.Combo00.value); //처리상태
// // // // // 	
// // // // // 	ds_in_report.setColumn(0,"구분"			,"RE");
// // // // // 	ds_in_report.setColumn(0,"점포코드"		,sCd_Dept);
// // // // // 	ds_in_report.setColumn(0,"해촉요청일"	,nSDate);
// // // // // 	ds_in_report.setColumn(0,"사원코드"		,sawonCd);
// // // // // 	ds_in_report.setColumn(0,"처리상태"		,status);
// // // // //   
// // // // // 	fsp_clear();	
// // // // // 	fsp_addSearch("10.metlife/insaorg:resignationApplicationPgm_s", false);
// // // // // 	// connect the server 
// // // // // 	fsp_callService(
// // // // // 		""
// // // // // 		,""
// // // // // 		,"ds_input=ds_in_report"	// inDs
// // // // // 		,"ds_report=ds_output"	// outDs
// // // // // 		,""
// // // // // 		,"fn_afterSearch_report"
// // // // // 		,true
// // // // // 	);
// // // // // 	
// // // // // }

// 신규후보자 등록창 및 수정/상세내용보는 창...//////////////////////////////////////////////
function openNewMemberPop(vSNum) {  // 일련번호...를 넘겨서, 신규여부 판단.
    
	var oArgs = {pv_vSNum:vSNum};
	
	var rtn = comSys.openPopup("Insaorg::ResignationApplicationPgm_p01.xfdl", "ResignationApplicationPgm_p01", oArgs);
	
	
	if(comSys.transNullToEmpty(rtn) != "") { //성공		
		fn_search();
	}
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var vSNum	= '0'; // 신규추가...
		    
	openNewMemberPop(vSNum);
}

//더블클릭시 첨부파일명 띄우기
function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var vSNum	=  ds_list.getColumn(e.row, "해촉일련번호");  // 기존자료 호출..
	
// 	if (tooltip == "첨부파일") {
// 		
// 		var nFileNM = comSys.transNullToEmpty(ds_list.getColumn(e.row, "해촉서류_파일명"));
// 		
// 		if (nFileNM == "") {
// 			comSys.showMsg("파일이 없습니다.", "E");
// 			return;
// 		} else {
// 			
// 			system.execBrowser(FV_DOCU_ROOT+"FILE/Insa/HaechogPapers/" + nFileNM);
// 		}
// 		
// 	} else {
		openNewMemberPop(vSNum); 
//	}
    
}
//////////////////////////////////////////////////////////////////////////////////////////////


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	
	var chkYN = 0;
	var state = "";
	
	for (var i = ds_list.rowcount-1; i >= 0; i--) {
		state = ds_list.getColumn(i,"사업단_처리상태");
		chkYN = ds_list.getColumn(i,"선택");
		
		if (ds_list.getCaseCount("선택 == '1'") == 0) {
			comSys.showMsg("선택된 항목이 없습니다.", "W");
			return;
		}
		
		if (chkYN == 1 && state != "01" ) {
			comSys.showMsg("사업단 처리상태가 '신청'이 아니면 삭제가 불가능합니다.", "E");
			return;
		}
	}	
	
	for (var i = ds_list.rowcount-1; i >= 0; i--) {	
		
		if(ds_list.getColumn(i, "선택") == "1"){
			ds_list.deleteRow(i);
		}//end of if 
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
	if(!comValid.isValid(exGrid00)) return;
	
	var cRow = ds_list.rowposition;
	var rowCount = ds_detail.rowcount;
	var count = ds_detail.getCaseCount("comSys.transNullToEmpty(수금이관대상자_사용인코드) != ''");
	var count2 = ds_detail.getCaseCount("comSys.transNullToEmpty(사업단_승인사원코드) != ''");
	var count3 = ds_detail.getCaseCount("comSys.transNullToEmpty(수금이관_계약건수) == '0'");
	var bonsaState = comSys.transNullToEmpty(ds_list.getColumn(cRow,"본사_처리상태"));
	var businessState = comSys.transNullToEmpty(ds_list.getColumn(cRow,"사업단_처리상태"));
	
// 	if (businessState == "02" && count != rowCount) {
// 		comSys.showMsg("승인 전 퇴사자 보험사별 계약목록에서 아직 미입력된 수금이관대상자가 있습니다.", "E");
// 		return;
// 	}
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			""								// insert
			, fv_fspGroup+fv_fspName+"_u"	// update
			, fv_fspGroup+fv_fspName+"_d"	// delete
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
 * 디테일 저장
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_detail))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    for(var i = 0; i < ds_detail.getRowCount(); i++){
		var sawonCD = comSys.transNullToEmpty(ds_detail.getColumn(i, "수금이관대상자_사원코드"));
		var userCD	= comSys.transNullToEmpty(ds_detail.getColumn(i, "수금이관대상자_사용인코드"));
		var contCount = comSys.transNullToEmpty(ds_detail.getColumn(i, "수금이관_계약건수"));
		
		if (sawonCD != "" && userCD == "" && contCount != 0) {
			
			comSys.showMsg("계약건수가 '0'이상이고 수금이관사원이 입력되어있지만 사용인코드가 입력되지 않은 사원이 있습니다.","I");
			return;
		}
    }
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
		
			fv_fspGroup+fv_fspName+"_dt_i"	// insert
			, fv_fspGroup+fv_fspName+"_dt_u"	// update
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
			,"ds_input=ds_detail:A"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave_DT"
			,false
		);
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

/**
 * 조회 콜백
 */
function fn_afterSearch_DT(ErrorCode, ErrorMsg) 
{	
	ds_detail.updatecontrol = false;

	for(var i = 0; i < ds_detail.getRowCount(); i++){
		chogiYN = ds_detail.getColumn(i,"수금이관대상자_초기여부");
			
		if(chogiYN == "Y"){
			ds_detail.setRowType(i, Dataset.ROWTYPE_INSERT);
		}//end of if
		
	}
	ds_detail.updatecontrol = true;

	sta_gridListCnt2.text = comSys.getGridRowCntText(ds_detail);
}

// // // // // /**
// // // // //  * 조회 콜백
// // // // //  */
// // // // // function fn_afterSearch_report(ErrorCode, ErrorMsg) 
// // // // // {
// // // // // 	var nSDate		= cp_dayCal.getData();
// // // // // 	var nSDateYY	= nSDate.substring(0,4);
// // // // // 	var nSDateMM	= nSDate.substring(4,6);
// // // // // 	var nSDateDD	= nSDate.substring(6,8);
// // // // // 		nSDate		= nSDateYY+"년 "+nSDateMM+"월 "+nSDateDD+"일"
// // // // // 	
// // // // // 	var args = { popJrfName:"인사_해촉내신서"
// // // // // 				 ,popArgs:"nSDate#"+nSDate
// // // // // 				 ,popTitle:"해촉내신서 출력"
// // // // // 				 ,popDataList:[ds_report]
// // // // // 				 ,popCnt:0 //여러건 출력아니면 : 0
// // // // // 			   };  
// // // // // 
// // // // // 	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
// // // // // 	
// // // // // }

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, trId)
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/**
 * 저장 콜백  
 */
function fn_afterSave_DT(ErrorCode, ErrorMsg, trId)
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search2();
	}
}

// 첨부파일 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(nRow,	"해촉서류_파일명",	"");
		ds_list.setColumn(nRow,	"해촉서류_파일경로",		"");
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
   
	if(sDeptCd == ""){
		sDeptCd = '0000000000';  /// 회사전체...
		//comSys.showMsg("E0002","W",["조직을 선택하세요"]);
	}
	return sDeptCd;
} 

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		}   
		
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_fire.xfdl", "SawonList_p01_fire", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			//EP,MP,AMP,MENTOR 만 알림표시
			if((rtn[34] == "00009" || rtn[34] == "00021" || rtn[34] == "00022" || rtn[34] == "00023") && rtn[45] > 0){// EP, MP, MENTOR 산하아래에 사원이 있으면 알림
				comSys.showMsg("산하조직 아래 팀원이 존재합니다.", "I");
			}
			
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "직책",		rtn[35]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[26]);
//			nDataset.setColumn(nRow, "직상점포코드",rtn[25]);
		}
    } else if(nActType == "G2") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_fire.xfdl", "SawonList_p01_fire", oArgs);
		
		var nRow = nDataset.rowposition;
			
			nDataset.setColumn(nRow, "생보수금사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "생보수금사원명",		rtn[1]);
			
    } else if(nActType == "G3") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_fire.xfdl", "SawonList_p01_fire", oArgs);
		
		var nRow = nDataset.rowposition;
			
			nDataset.setColumn(nRow, "손보수금사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "손보수금사원명",		rtn[1]);
			
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
		div_search.edt_SawonCd.value = "";
		div_search.edt_SawonNm.value = "";
    }
}

// 사원사용인코드조회 팝업
function fn_schBoheomsaCd(nDataset:Dataset, boheomsaCd) {

	var oArgs = {
		pv_boheomsaCd:boheomsaCd
	};
	
	var rtn		= comSys.openPopup("Insaorg::SawonList_p03.xfdl", "SawonList_p03", oArgs);

	if(!Base.isEmpty(rtn)) {
	trace(comSys.transNullToEmpty(rtn[60]));
	trace(nDataset.getColumn(nDataset.rowposition, "변액자격"));
		if (comSys.transNullToEmpty(rtn[60]) == "N" && comSys.transNullToEmpty(rtn[60]) != nDataset.getColumn(nDataset.rowposition, "변액자격")) {
			//comSys.showMsg("변경후 수금자가 변액자격이 없습니다. \n\n다시 입력해주세요.","E");
			comSys.showMsg("변경후 수금자가 변액자격이 없습니다. \n\n입력 후 계약데이터를 확인해주세요.","E"); //변액자격 없이도 저장되게 처리
			
			//Div00.btn_lifeSawonSeach.setFocus();
			//return;
		}
		
		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_사원코드",		rtn[0]);
		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_사원명", 		rtn[1]);
		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_사용인코드", 	rtn[38]);
		nDataset.setColumn(nDataset.rowposition, "수금인변액자격", 				rtn[60]);
		
// 		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_보험사코드", 	nDataset.getColumn(nDataset.rowposition,"보험사코드"));
// 		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_계약건수", 	nDataset.getColumn(nDataset.rowposition,"계약건수"));
	}
}

// 파일 사이즈 체크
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

/**
 * 그리드 setCellProperty 설정
 * @uniqueness	{string} 특이사항
 * @strBand 	{string} 설정하고자 하는 셀의 영역입니다.'Head'/'Body'/'Summ'('Summary')를 지정합니다.
 * @nCellIdx	{number} 설정하고자 하는 셀의 인덱스입니다.
 * @strPropID	{string} 설정하고자 하는 셀의 속성명입니다.
 * @varValue	{string} 설정할 속성값입니다.
 * @type		{string} none OR normal
 * @component	{string} button,combo 등등....
 */
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){

	if (uniqueness == "F") {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
								   +" ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
								   +" ? '' : '"+component+"'");
	}
}

//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){

// 	/******사업단 처리상태 버튼 시작******///(특이케이스라 따로 뺴놈)
// 	exGrid00.setCellProperty( "Body"
// 							  , 21
// 							  , "edittype"
// 							  , "expr:"
// 								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
// 								+"&&"
// 								+"(getRowType(currow) != Dataset.ROWTYPE_INSERT)" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) == '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
// 								+" ? 'combo' : 'none'");
// 	/******사업단 처리상태 버튼 시작******/
	
	/******본사처리상태 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 19
							  , "edittype"
							  , "expr:"
							    +"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
								+"&&"
								+"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
								+"&&"
								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
								+" ? 'combo' : 'none'");
	/******본사처리상태 콤보 끝******///
	
	/******전권이관여부시작******///(특이케이스라 따로 뺴놈)
	exGrid01.setCellProperty( "Body"
							  , 8
							  , "displaytype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(사업단_승인여부) != 'N') ? 'normal' : 'combo'");
							   
	exGrid01.setCellProperty( "Body"
							  , 8
							  , "edittype"
							  , "expr:"
								+"(comSys.transNullToEmpty(사업단_승인여부) != 'N') ? 'none' : 'combo'");
							   
	/******전권이관여부 끝******///
	
	/******디테일 사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid01.setCellProperty( "Body"
							  , 11
							  , "displaytype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(사업단_승인여부) != 'N') ? 'normal' : 'button'");
							   
	exGrid01.setCellProperty( "Body"
							  , 11
							  , "edittype"
							  , "expr:"
								+"(comSys.transNullToEmpty(사업단_승인여부) != 'N') ? 'none' : 'button'");
							   
	/******디테일 사원찾기 버튼 끝******///

// 	/******생보사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
// 	exGrid00.setCellProperty( "Body"
// 							  , 20
// 							  , "displaytype"
// 							  , "expr:"
// 							   +"(gv_orgAuthCode == '00')"
// 							   +"||"
// 							   +"(처리상태 != '02')"
//  							   +"||"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
// 							   +"? 'button' : 'normal'");
// 							   
// 	exGrid00.setCellProperty( "Body"
// 							  , 20
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(gv_orgAuthCode == '00')"
// 							   +"||"
// 							   +"(처리상태 != '02')"
//  							   +"||"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
// 							   +"? 'button' : 'normal'");
// 							   
// 	/******생보사원찾기 버튼 끝******///
// 	
// 	/******손보사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
// 	exGrid00.setCellProperty( "Body"
// 							  , 23
// 							  , "displaytype"
// 							  , "expr:"
// 							   +"(gv_orgAuthCode == '00')"
// 							   +"||"
// 							   +"(처리상태 != '02')"
//  							   +"||"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
// 							   +"? 'button' : 'normal'");
// 							   
// 	exGrid00.setCellProperty( "Body"
// 							  , 23
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(gv_orgAuthCode == '00')"
// 							   +"||"
// 							   +"(처리상태 != '02')"
//  							   +"||"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
// 							   +"? 'button' : 'normal'");
// 							   
// 	/******손보사원찾기 버튼 끝******///

}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

// 로우포지션 변경시 계약목록 조회
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_search2();
}

// 해촉요청일 변경시 1일 15일만 입력 가능하게
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	var chkVal = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"해촉요청일"));
	var CUT = toNumber(Right(chkVal,2));
	var today = Base.date.getDate();
	
// 	if (e.columnid == "해촉요청일"){
// 		if (gv_orgAuthCode != "00") {
// 			if (e.columnid == "해촉요청일") {
// 				
// 				//현재보다 과거 입력 불가능하게
// 				if(Base.isStringDate(today) == true && Base.isStringDate(chkVal) == true){
// 					var retVal = comSys.compareDate(today, chkVal);
// 						if(retVal > 0){
// 							comSys.showMsg("현재날자 보다 '해촉요청일'이 작을수 없습니다.", "W");
// 							ds_list.setColumn(ds_list.rowposition,"해촉요청일","");
// 							exGrid00.setFocus();
// 							exGrid00.setCellPos(12);
// 							exGrid00.showEditor(true);
// 							return false;
// 						}
// 				}else{
// 					alert("The date format is not.");
// 					return false;
// 				}
// 					
// // 				if (CUT == 1 || CUT == 15) {
// // 					ds_list.setColumn(ds_list.rowposition,"최종해촉일",chkVal);
// // 					return;
// // 					
// // 				} else {
// // 					
// // 					comSys.showMsg("해촉요청일은 1일과 15일만 가능합니다.", "W");
// // 					ds_list.setColumn(ds_list.rowposition,"해촉요청일","");
// // 					exGrid00.setFocus();
// // 					exGrid00.setCellPos(12);
// // 					exGrid00.showEditor(true);
// // 					return;
// // 				}
// 			}
// 		} else {
// 			ds_list.setColumn(ds_list.rowposition,"최종해촉일",chkVal);
// 		}
// 	}
}

// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_list.setColumn(nRow,	"해촉서류_파일명"	,	e.errormsg);
		ds_list.setColumn(nRow,	"해촉서류_파일경로"	,	FV_DOCU_ROOT+"Insa/HaechogPapers/" + e.errormsg);
	} else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	}
}

//디테일 그리드 더블클릭시
function exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip 		= obj.getCellProperty("body",e.col,"tooltiptext");
	var nRow	   		= ds_detail.rowposition;
	var choiceRow  		= ds_detail.getRowType(nRow);
	var boheomsaCd 		= comSys.transNullToEmpty(ds_detail.getColumn(nRow, "보험사코드"));
	var businessState 	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사업단_처리상태"));
	var businessSawonCD	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사업단_승인사원코드"));
	var bonsaState		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "본사_처리상태"));
	var empCode 		= comSys.transNullToEmpty(ds_detail.getColumn(ds_detail.rowposition, "해촉사원코드"));
	var sugeumSawonCd 	= comSys.transNullToEmpty(ds_detail.getColumn(nRow,"수금이관대상자_사원코드"));
	var contractCount 	= comSys.transNullToEmpty(ds_detail.getColumn(nRow,"수금이관_계약건수"));
	
	if(tooltip == "계약건수" && contractCount != 0) {
			
		var oArgs = {
				pv_empCode				: empCode			//해촉사원코드
				,pv_boheomsaCd			: boheomsaCd		//보험사코드
		};
		
		var rtn = comSys.openPopup("Insaorg::ContractList_popup1.xfdl", "ContractList_popup1", oArgs);
		
	}
}

//디테일 그리드 클릭시
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip 		= obj.getCellProperty("body",e.col,"tooltiptext");
	var nRow	   		= ds_detail.rowposition;
	var choiceRow  		= ds_detail.getRowType(nRow);
	var boheomsaCd 		= comSys.transNullToEmpty(ds_detail.getColumn(nRow, "보험사코드"));
	var businessState 	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사업단_처리상태"));
	var businessSawonCD	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사업단_승인사원코드"));
	var bonsaState		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "본사_처리상태"));
	var empCode 		= comSys.transNullToEmpty(ds_detail.getColumn(ds_detail.rowposition, "해촉사원코드"));
	var sugeumSawonCd 	= comSys.transNullToEmpty(ds_detail.getColumn(nRow,"수금이관대상자_사원코드"));
	
	if(tooltip == "수금이관사원" && businessSawonCD == "") {
		
		fn_schBoheomsaCd(ds_detail, boheomsaCd);
		
	}
	

}

// //그리드에서 파일명 더블 클릭 시
// function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
// {
// 	var nRow = ds_list.rowposition;
// 	
// 	if(e.col == 14) {
// 		
// 		var nFileNM = comSys.transNullToEmpty(ds_list.getColumn(nRow, "해촉서류_파일명"));
// 		
// 		if (nFileNM == "") {
// 			comSys.showMsg("파일이 없습니다.", "E");
// 			return;
// 		} else {
// 			system.execBrowser(FV_DOCU_ROOT+"Insa/HaechogPapers/" + nFileNM);
// 		}
// 	}
// }

/**
 * 일광승인 이벤트
 */
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var today 			= Base.date.getDate();
	var businessState 	= comSys.transNullToEmpty(Combo00.value);
	var bonsaState 		= comSys.transNullToEmpty(Combo01.value);
	
	if(ds_list.rowcount == 0) {
		comSys.showMsg("조회 된 항목이 없습니다.", "I");
		return;
	}
	
	if (ds_list.getCaseCount("선택 == 1") == 0) {
		comSys.showMsg("선택 된 항목이 없습니다.", "I");
		return;
	}
	
	if (obj.name == "btn_11"){ //사업단승인
		
		if (businessState == "") {
			comSys.showMsg("변경할 사업단 상태값을 선택해주세요.", "I");
			Combo00.setFocus();
			return;
		}
		
		if(comSys.showMsg("[ "+ds_list.getCaseCount("선택 == 1")+ " 건]을 사업단일괄 상태변경 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				state = ds_list.getColumn(i,"사업단_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if (chkYN == 1 && state == "02" ) {
					comSys.showMsg("선택된 사원중에 이미 '사업단승인'처리 된 사원이 있습니다.", "E");
					return;
				}
				
				if(chkYN == 1){
					ds_list.setColumn(i,"사업단_처리상태", businessState);
				}//end of if 
			}
		}
		
	} 
	
	if (obj.name == "btn_12"){ //본사승인
		
		if (bonsaState == "") {
			comSys.showMsg("변경할 본사 상태값을 선택해주세요.", "I");
			Combo01.setFocus();
			return;
		}
		
		if(comSys.showMsg("[ "+ds_list.getCaseCount("선택 == 1")+ " 건]을 본사일괄 상태변경 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				businessState = ds_list.getColumn(i,"사업단_처리상태");
				businessStateSawonCD = ds_list.getColumn(i,"사업단_승인사원코드");
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if (chkYN == 1 && businessState != "02" && businessStateSawonCD != "") {
					comSys.showMsg("선택된 사원중에 '사업단승인'처리 안된 사원이 있습니다.", "E");
					return;
				}
				
				if (chkYN == 1 && state == "02" ) {
					comSys.showMsg("선택된 사원중에 이미 '본사승인'처리 된 사원이 있습니다.", "E");
					return;
				}
			}
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				businessState = ds_list.getColumn(i,"사업단_처리상태");
				businessStateSawonCD = ds_list.getColumn(i,"사업단_승인사원코드");
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if (chkYN == 1) {
					ds_list.setColumn(i,"본사_처리상태", bonsaState);
				}
			}
		}
	}
}

// 엑셀 다운로드 호출
function fn_excel(obj:Button,  e:ClickEventInfo) {
	
	if (obj.name == "BTN_EXCEL") {
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
			comSys.exportExcel2(exGrid02, "", "Sheet1", false);
		}
	}
	
	if (obj.name == "btn_03") {
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
			comSys.exportExcel2(exGrid04, "", "Sheet1", false);
		}
	}
}



function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip 		= obj.getCellProperty("body",e.col,"tooltiptext");
	var empCode 		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원코드"));
	
	if(tooltip == "계약건수") {
			
		var oArgs = {
				pv_empCode				: empCode			//해촉사원코드
				,pv_boheomsaCd			: ""		//보험사코드
		};
		
		var rtn = comSys.openPopup("Insaorg::ContractList_popup1.xfdl", "ContractList_popup1", oArgs);
		
	}
}

//조회조건 사원명 엔터시 사원검색
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
					div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}


function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}
}
