/********************************************************************************
 * Name			: boheomsaOrgMove.xfdl
 * Title		: 보험사이동신청
 * Desc			: 보험사이동신청
 * 작성자		: 김정기
 * 작성일		: 2019.12.05
 * 변경사항	:  
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT 		= comSys.getUserInfo('지점');
var fv_NM_DEPT 		= comSys.getUserInfo('지점명');
var fv_NO_EMP     	= gv_userId;					// comSys.getUserInfo('NO_EMP');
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
var gv_fspGroup = "10.metlife/"
var gv_fspName 	= "insaorg:boheomsaOrgMove"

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
		// 날짜 변수 셋팅
		bToday = Base.date.addMonth(today, -1);										// 몇개월 전
		aToday = Base.date.addMonth(today, 1);										// 몇개월 후
		aToday2 = Base.date.addMonth(today, 0+1);								// 몇개월 후+1
		aToday3 = Base.date.addMonth(today, 1);										// 1개월 후
		firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
		firstDate2 = Base.date.getFirstDate(aToday3);								// 몇개월후 첫째날
		
		bFirstDate = Base.date.getFirstDate(bToday);								// 몇개월 전 첫째날
		bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 몇개월 전의 마지막날
		
		aFirstDate = Base.date.getFirstDate(aToday);								// 몇개월 후 첫째날
		aLastDate = aToday.substring(0, 6) + Base.date.getLastDayOfMonth(aToday);	// 몇개월 후의 마지막날
		
		aFirstDate2 = Base.date.getFirstDate(aToday2); 								// 몇개월 후의 첫째날+1
	
	div_search.cp_periodMonthCal_btn.setData([today, aToday]);
	
	//공통코드 설정
	var param = [
			 {code:"IS01"	,dsName:"ds_IS01"	, selecttype:"A",notCd:["ISR125"] ,targetObj:div_search.Combo00} //원수사
			,{code:"HU261"	, dsName:"ds_HU261"	, selecttype:"S", targetObj:Combo00} //사업단처리상태
			,{code:"HU262"	, dsName:"ds_HU262"	, selecttype:"S", targetObj:Combo01} //본사처리상테
// 			,{code:"HU261"	, dsName:"ds_HU261_3"	} //사업단처리상태
// 			,{code:"HU262"	, dsName:"ds_HU262_3"	} //본사처리상테
	        ,{code:"IS01" 	,dsName:"ds_IS01_2"					, targetObj:exGrid00,bindcolumn:"보험사코드",edit:false}
	        ,{code:"IS01" 	,dsName:"ds_IS01_2"					, targetObj:exGrid01,bindcolumn:"보험사코드",edit:false}
	        ,{code:"HU261" 	,dsName:"ds_HU261_2"				, targetObj:exGrid01,bindcolumn:"사업단_처리상태",edit:false}
	        ,{code:"HU262" 	,dsName:"ds_HU262_2"				, targetObj:exGrid01,bindcolumn:"본사_처리상태",edit:false}
	        ,{code:"HU268" 	,dsName:"ds_HU268_2"				, targetObj:exGrid01,bindcolumn:"동일사업단여부",edit:false}
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);
	ds_IS01.filter("STR_RELATION2 == 'L'");
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경

	//그리드 버튼 또는 기능 SetCellProperty 설정
	fn_gridSetCellProperty("F", "Body" ,0, "edittype"	 ,	"",	"none"	,"date" );		//일정년월
	fn_gridSetCellProperty("F", "Body" ,1, "edittype"	 ,	"",	"none"	,"combo");		//보험사코드
	fn_gridSetCellProperty("F", "Body" ,2, "edittype"	 ,	"",	"none"	,"masknumber");	//차수
	fn_gridSetCellProperty("F", "Body" ,3, "edittype"	 ,	"",	"none"	,"text");		//접수명
	fn_gridSetCellProperty("F", "Body" ,4, "edittype"	 ,	"",	"none"	,"date");		//처리일자
	fn_gridSetCellProperty("F", "Body" ,5, "edittype"	 ,	"",	"none"	,"date");		//시작일자
	fn_gridSetCellProperty("F", "Body" ,6, "edittype"	 ,	"",	"none"	,"date");		//종료일자
	fn_gridSetCellProperty("F", "Body" ,7, "edittype"	 ,	"",	"none"	,"text");		//비고
	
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
 	
	//그리드 0번 체크박스 공백 설정
	exGrid01.setCellProperty( "Head", 0, "text", "expr:0");
	

	
// 	// 밸리데이션 설정
// 	exGrid00.valid = "사원명|required^신청일자|required^활동상태구분|required^첨부파일명|required";
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	gds_comCode.filter("CL_CODE == 'HU261' || CL_CODE == 'HU262'");
	ds_handl_search.copyData(gds_comCode, true); //조회용
	ds_handl_change.copyData(gds_comCode, true); //상태변경용
	gds_comCode.filter("");
	
	if (gv_orgAuthCode == "00") { //조직권한코드 : 00 : 전체
		ds_handl_search.filter("");
		ds_handl_change.filter("");
		ds_handl_search.insertRow(0);
		ds_handl_search.setColumn(0, "NM_CODE", "- 전체 -");
	} else {
		//ds_handl_search.filter("STR_RELATION1 == '01'");
		ds_handl_change.filter("STR_RELATION1 == '01'");
		ds_handl_search.insertRow(0);
		ds_handl_search.setColumn(0, "NM_CODE", "- 전체 -");
	}
	
	cbo_procState2.index = 0;
	Combo00.index = 0;
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 마스터 조회
 */
function fn_search()
{
	ds_input.clearData();
	ds_list.clearData();	
	Combo00.index = 0; //사업단 상태초기화
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow		= ds_input.addRow();
	var nSDate		= div_search.cp_periodMonthCal_btn.getData()[0]; //시작년월
	var nEDate		= div_search.cp_periodMonthCal_btn.getData()[1]; //종료년월
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var boheomsaCD	= comSys.transNullToEmpty(div_search.Combo00.value); //보험사코드
	var receiptNM	= comSys.transNullToEmpty(div_search.Edit00.value); //접수명

	ds_input.setColumn(nRow,"시작년월"		,nSDate);
	ds_input.setColumn(nRow,"종료년월"		,nEDate);
	ds_input.setColumn(nRow,"보험사코드"	,boheomsaCD);
	ds_input.setColumn(nRow,"접수명"		,receiptNM);	
	ds_input.setColumn(nRow,"점포코드"		,sCd_Dept);
	ds_input.setColumn(nRow,"사원코드"		,sawonCD);

	fsp_clear();
	fsp_addSearch(gv_fspGroup+gv_fspName+"_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""						// args 
		,"fn_afterSearch" 		//callBack
		,true
	);

}

/**
 * 디테일 조회
 */
function fn_search2(handlGbn, handlValue)
{	
	ds_detail.clearData();
	exGrid01.clear();

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow	= ds_input.addRow();
	var cSeq	= ds_list.getColumn(ds_list.rowposition, "일련번호");
	
	fsp_clear();
	fsp_addSearch(gv_fspGroup+gv_fspName+"_dt_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""						// inDs
		,"ds_detail=ds_output"	// outDs
		,"신청일련번호="+cSeq+" 신청상태구분="+handlGbn+" 신청상태="+handlValue+" 점포코드="+sCd_Dept// args 
		,"fn_afterSearch2" 	//callBack
		,true
	);
}

/**
 * 행추가
 */
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	// 오늘날짜 가져오기
	var objDate 		= new Date();
	
	var endDate 		= div_search.cp_periodMonthCal_btn.getData()[1];
	var boheomsaCD		= comSys.transNullToEmpty(div_search.Combo00.value); //보험사코드
	var boheomsaCD_MST	= ds_list.getColumn(ds_list.rowposition, "보험사코드"); //마스터-보험사코드
	var serialNum		= ds_list.getColumn(ds_list.rowposition, "일련번호"); //마스터-보험사코드
	var eDate			= ds_list.getColumn(ds_list.rowposition, "신청종료일자"); //마스터-종료일자
	
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	if (obj.name == "btn_01") { // 마스터 행추가
		
		// 기본값 셋팅
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "일정년월", fv_sDate);
		
// 		var cRow	 = ds_list.rowposition;
// 		var cRowType = ds_list.getRowType(cRow);
// 		var	sSep	 = comSys.transNullToEmpty(ds_list.getColumn(cRow, "일련번호"));
		
// 		if (sSep == "") {
// 			return;
// 		}
// 		else {
// 			fn_search2();
// 		}
	}
	
	if (obj.name == "btn_03") { // 디테일 행추가
		
		if (ds_list.rowcount == 0) {
			comSys.showMsg("조회 후 사용 하시기 바랍니다.","E");
			return;
		}
		
		if (fv_sDate > eDate) {
			comSys.showMsg("신청기간이 종료되서 추가 할수없습니다. 본사에 문의하세요.","E");
			return;
		}
		
		if(comSys.isDsUpdateChk(ds_detail))
		{
			if(!comSys.showMsg("[보험사 소속이동신청 리스트]에 수정된 행이 있습니다.\n\n※저장 후 또는 재조회 후 추가 하셔야합니다.","I")){
			 
				return;
			}
		}
			fn_Employee();
	}
}

/**
 * 신청TAB - 행삭제
 */
function btn_MST_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	if (obj.name == "btn_02") {
		
		if (ds_detail.rowcount != 0) {
			comSys.showMsg("보험사 소속이동신청 리스트가 존재하여 삭제 불가능합니다.", "W");
			return;
		}
		
		ds_list.deleteRow(ds_list.rowposition);
	}
	
	if (obj.name == "btn_04") {
		
		var chkYN = 0;
		var state = "";
		var charterMonth = "";
		
		if (ds_detail.getCaseCount("선택 == '1'") == 0) {
			comSys.showMsg("선택된 항목이 없습니다.", "W");
			return;
		}
			
		for (var i = ds_detail.rowcount-1; i >= 0; i--) {
			state 		 = ds_detail.getColumn(i,"본사_처리상태");
			chkYN 		 = ds_detail.getColumn(i,"선택");
			
			if (chkYN == 1 && state == "02" ) {
				comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다. 삭제가 불가능합니다.", "E");
	// 			if(chkYN == 1 && state != "02"){
	// 				ds_list.setColumn(i, "선택", "");
	// 			}//end of if 
				return;
			}
		}	
		
		for (var i = ds_detail.rowcount-1; i >= 0; i--) {	
			
			if(ds_detail.getColumn(i, "선택") == "1"){
				ds_detail.deleteRow(i);
			}//end of if 
		}
	}
}

/**
 * 저장 호출
 */
function fn_save(obj:Button,  e:ClickEventInfo)
{	    
    var btnName = obj.name;
	var I;
	var U;
	var D;
	var inDs;
	var	TrId;
    
	if (btnName == "BTN_SAVE") { //마스터 저장
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_list)) {
			comSys.showMsg("I0010","I");
			
			return;
		}
		
		I = "_i";
		U = "_u";
		D = "_d";
		inDs = "ds_input=ds_list:U";
		TrId = "MST";
	}
	
	if (btnName == "btn_05") { //디테일 저장
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_detail)) {
			comSys.showMsg("I0010","I");
			
			return;
		}
		
		I = "_dt_i";
		U = "_dt_u";
		D = "_dt_d";
		inDs = "ds_input=ds_detail:U";
		TrId = "DT"
	}
    

	//밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			gv_fspGroup+gv_fspName+I	// insert
			, gv_fspGroup+gv_fspName+U	// update
			, gv_fspGroup+gv_fspName+D	// delete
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
			,inDs	// inDs
			,""		// outDs
			,""		// args 
			,"fn_afterSave"
			,true
			,false
			,true                  // 비동기화
			,TrId
		);
	}
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel(obj:Button,  e:MouseEventInfo) {

    var btnName = obj.name;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		if (btnName == "BTN_EXCEL") {
			comSys.exportExcel2(exGrid00, "","Sheet1",false);   
		} else {
			comSys.exportExcel2(exGrid01, "","Sheet1",false);   
		}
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
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{	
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
	if (trId == "MST") {
		if(ErrorCode <> 0) {
			comSys.showMsg("E0002","E",["저장"]); 
		} else {
			comSys.showMsg("I0004", "I");
			fn_search();
		}
	}
	
	if (trId == "DT") {
		if(ErrorCode <> 0) {
			comSys.showMsg("E0002","E",["저장"]); 
		} else {
			comSys.showMsg("I0004", "I");
			fn_search2("","");
		}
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
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "채널명"			, rtn[46]);
			nDataset.setColumn(nRow, "본부명"			, rtn[6]);
			nDataset.setColumn(nRow, "팀명"				, rtn[12]);
			nDataset.setColumn(nRow, "신청자사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "신청자명"			, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
		div_search.edt_SawonCd.value = "";
		div_search.edt_SawonNm.value = "";
    }
}

/**
 * 조직조회 POP-UP
 */
function fnc_searchOrg() {
	
// 	var positionGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"변경후_직책"));
// 	var oArgs = {pv_deptCode:"0000000180"}; //본사만
	var oArgs = "";  
	
	var rtn = comSys.openPopup("Insaorg::OrgList_p05.xfdl", "OrgList_p05", oArgs);
	
	if(!Base.isEmpty(rtn)) {
		
		var nRow = ds_changeOrg.rowposition;
		
		if(!Base.isEmpty(rtn)){
			
			ds_changeOrg.setColumn(nRow, "변경후지점코드",	 rtn[2]);
			ds_changeOrg.setColumn(nRow, "변경후지점명",	 rtn[3]);
		}		
	}
}

/**
 * 사원 사용인코드조회 POP - UP
 */
function fn_schBoheomsaCd(nDataset:Dataset, boheomsaCd) {

	var oArgs = {
		pv_boheomsaCd:boheomsaCd
	};
	
	var rtn		= comSys.openPopup("Insaorg::SawonList_p03.xfdl", "SawonList_p03", oArgs);

	if(!Base.isEmpty(rtn)) {
		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_사원코드",		rtn[0]);
		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_사원명", 		rtn[1]);
		nDataset.setColumn(nDataset.rowposition, "수금이관대상자_사용인코드", 	rtn[37]);
		nDataset.setColumn(nDataset.rowposition, "수금인변액자격", 				rtn[38]);
	}
}

/**
 * 디테일 신청사원추가 POP - UP
 */
function fn_Employee() {

	var rowCut		= ds_detail.rowcount;
	var cRow		= ds_list.rowposition;
	var boheomsaCD 	= ds_list.getColumn(cRow, "보험사코드");
	var chasu 		= ds_list.getColumn(cRow, "차수");
	var	sSep		 = comSys.transNullToEmpty(ds_list.getColumn(cRow, "일련번호"));
	var objDate 	= new Date();
		fv_sDate 	= objDate.toFormatString("%Y%m%d");
	
	var oArgs = {
					pv_sNoEmp:ds_detail.getColumn(ds_detail.rowposition,"사원코드")
					,pv_sNoEmpNm:ds_detail.getColumn(ds_detail.rowposition,"사원명")
					,pv_boheomsaCD:ds_list.getColumn(ds_list.rowposition,"보험사코드")
					//,pv_serialNum:serialNum
				};
				
	var rtn = comSys.openPopup("Insaorg::boheomsaOrgMove_p01.xfdl", "boheomsaOrgMove_p01", oArgs);	
	
	if(!Base.isEmpty(rtn))
	{		
		for(var i = 0; i < rtn[0].rowCnt; i++){
			CHANNEL_CD		= rtn[i].CHANNEL_CD
			CHANNEL_NM		= rtn[i].CHANNEL_NM
			BONBU_CD		= rtn[i].BONBU_CD
			BONBU_NM		= rtn[i].BONBU_NM
			JISA_CD			= rtn[i].JISA_CD
			JISA_NM			= rtn[i].JISA_NM
			JAEJIG_CD		= rtn[i].JAEJIG_CD
			JAEJIG_NM		= rtn[i].JAEJIG_NM
			POSITION_CD 	= rtn[i].POSITION_CD
			POSITION_NM 	= rtn[i].POSITION_NM
			NO_EMP			= rtn[i].NO_EMP
			NM_KORNAME		= rtn[i].NM_KORNAME
			USER_CD			= rtn[i].USER_CD
			JUMIN_NUM		= rtn[i].JUMIN_NUM
			AFTER_JISA_CD	= rtn[i].AFTER_JISA_CD
			AFTER_JISA_NM	= rtn[i].AFTER_JISA_NM
			
			ds_detail.addRow();
			ds_detail.setColumn(rowCut+i, "신청일련번호",		sSep);
			ds_detail.setColumn(rowCut+i, "신청일자",			fv_sDate);
			ds_detail.setColumn(rowCut+i, "사업단_처리상태",	"01");
			
			ds_detail.setColumn(rowCut+i, "사업단명",			CHANNEL_NM);
			ds_detail.setColumn(rowCut+i, "본부명", 			BONBU_NM);
			ds_detail.setColumn(rowCut+i, "지점명", 			JISA_NM);
			ds_detail.setColumn(rowCut+i, "사원코드",			NO_EMP);
			ds_detail.setColumn(rowCut+i, "사원명", 			NM_KORNAME);
			ds_detail.setColumn(rowCut+i, "주민번호", 			JUMIN_NUM);
			ds_detail.setColumn(rowCut+i, "사용인코드",			USER_CD);
			ds_detail.setColumn(rowCut+i, "현소속지점코드",		JISA_CD);
			ds_detail.setColumn(rowCut+i, "현소속지점명",		JISA_NM);
			
			ds_detail.setColumn(rowCut+i, "보험사코드",			boheomsaCD);
			ds_detail.setColumn(rowCut+i, "차수",				chasu);
			
			ds_detail.setColumn(rowCut+i, "변경후지점코드",		AFTER_JISA_CD);
			ds_detail.setColumn(rowCut+i, "변경후지점명",		AFTER_JISA_NM);
		}
	} 	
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
								+"(gv_orgAuthCode != '00') ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								, nCellIdx
								, strPropID
								, "expr:"
								+"(gv_orgAuthCode != '00') ? '"+type+"' : '"+component+"'");
	}
}

/**
 * 그리드 setCellProperty 설정 특이케이스
 */
function fn_gridSetCellProperty2(){

// 	/******사업단 동일여부 시작******///(특이케이스라 따로 뺴놈)
// 	exGrid01.setCellProperty( "Body"
// 							  , 14
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(comSys.transNullToEmpty(사업단_처리상태일자) != '') ? 'none' : 'combo'");
// 	/******사업단 동일여부 시작******/
// 	
// 	/******사업단 동일사유 시작******///(특이케이스라 따로 뺴놈)
// 	exGrid01.setCellProperty( "Body"
// 							  , 15
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(comSys.transNullToEmpty(사업단_처리상태일자) != '') ? 'none' : 'text'");
// 	/******사업단 동일사유 시작******/
	
	/******사업단 처리상태 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid01.setCellProperty( "Body"
							  , 14
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) == '')"	
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) == '')"
								+" ? 'combo' : 'none'");
	/******사업단 처리상태 버튼 시작******/
		
	/******사업단 처리내용 시작******///(특이케이스라 따로 뺴놈)
	exGrid01.setCellProperty( "Body"
							  , 15
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) == '')"		
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) == '')"
								+" ? 'text' : 'none'");
	/******사업단 처리내용 시작******/


	/******본사 처리상태 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid01.setCellProperty( "Body"
							  , 16
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_처리상태일자) == '')"
								+"? 'combo' : 'none'");
	/******본사 처리상태 버튼 시작******/
	
	/******본사 처리내용 시작******///(특이케이스라 따로 뺴놈)
	exGrid01.setCellProperty( "Body"
							  , 17
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_처리상태일자) == '')"	
								+"? 'text' : 'none'");
	/******본사 처리내용 시작******/
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 사원 찾기
 */
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

/**
 * 사원 초기화
 */
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

/**
 * 로우포지션 변경시 계약목록 조회
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var objDate 		= new Date();
	var cRow	 = ds_list.rowposition;
	var cRowType = ds_list.getRowType(cRow);
	var	sSep	 = comSys.transNullToEmpty(ds_list.getColumn(cRow, "일련번호"));
	var eDate	 = ds_list.getColumn(ds_list.rowposition, "신청종료일자");

	fv_sDate = objDate.toFormatString("%Y%m%d");

	if (sSep == "") {
		return;
	} else {
		fn_search2("","");
	}
	
	//현재일자 <= 마스터종료일자 && 
	if (fv_sDate <= eDate && cRowType == Dataset.ROWTYPE_NORMAL) {
		//Button01.enable	= true;
// 		Combo00.enable = true;
// 		btn_03.enable = true;
// 		btn_04.enable = true;
//		btn_05.enable = true;
// 		btn_11.enable = true;
// 		btn_12.enable = true;
	} else {
		//Button01.enable	= false;
// 		Combo00.enable = false;
// 		btn_03.enable = false;
// 		btn_04.enable = false;
//		btn_05.enable = false;
// 		btn_11.enable = false;
// 		btn_12.enable = false;/
	}
	
// 	if (gv_orgAuthCode != "00") {
// 		btn_12.enable = false;
// 	}
	
	
}

/**
 * 신청TAB - 디테일그리드 클릭시
 */
function Tab00_tabpage1_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip	= obj.getCellProperty("body",e.col,"tooltiptext");
	var cRow	= ds_detail.rowposition;
	var rowType = ds_detail.getRowType(cRow);
	
	if (tooltip == "사원찾기" && deunglogGbn != "01") {
		
		fn_schBoheomsaCd(ds_detail, boheomsaCd);
		
	}
	
	if (tooltip == "지점찾기" && rowType == Dataset.ROWTYPE_INSERT) {
		fnc_searchOrg(); // 조직찾기
	}
}

/**
 * 일광승인 이벤트
 */
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var today 				= Base.date.getDate();
	var businessState 		= comSys.transNullToEmpty(Combo00.value);
	var bonsaState 			= comSys.transNullToEmpty(Combo01.value);
	var businessStateText 	= comSys.transNullToEmpty(Combo00.text);
	var bonsaStateText 		= comSys.transNullToEmpty(Combo01.text);
	
	if(ds_detail.rowcount == 0) {
		comSys.showMsg("조회 된 항목이 없습니다.", "I");
		return;
	}
	
	if (ds_detail.getCaseCount("선택 == 1") == 0) {
		comSys.showMsg("선택 된 항목이 없습니다.", "I");
		return;
	}
	
	if (obj.name == "btn_11"){ //사업단승인
		
		if (businessState == "") {
			comSys.showMsg("변경할 사업단 차리상태값을 선택해주세요.", "I");
			Combo00.setFocus();
			return;
		}		
		
		if(comSys.showMsg("선택된 [ "+ds_detail.getCaseCount("선택 == 1")+ " 건 ]을 '"+businessStateText+"' 처리 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				state = ds_detail.getColumn(i,"본사_처리상태");
				chkYN = ds_detail.getColumn(i,"선택");
				
				if (chkYN == 1 && state != "" ) {
					comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다.", "E");
					return;
				}
			}
			
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				state = ds_detail.getColumn(i,"사업단_처리상태");
				chkYN = ds_detail.getColumn(i,"선택");
				
				if(chkYN == 1){
					ds_detail.setColumn(i,"사업단_처리상태", businessState);
				}//end of if 
			}
		}
		
	} 
	
	if (obj.name == "btn_12"){ //본사승인
		
		if (bonsaState == "") {
			bonsaStateText = "본사처리상태값 초기화";
		}
		
		if(comSys.showMsg("선택된 [ "+ds_detail.getCaseCount("선택 == 1")+ " 건 ]을 '"+bonsaStateText+"' 처리 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			var cbo_state = Combo01.value;
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				businessState = ds_detail.getColumn(i,"사업단_처리상태");
				businessStateSawonCD = ds_detail.getColumn(i,"사업단_처리상태일자");
				state = ds_detail.getColumn(i,"본사_처리상태");
				chkYN = ds_detail.getColumn(i,"선택");
				
				if (chkYN == 1 && businessState == "01" && !Base.isEmpty(cbo_state)) {
					comSys.showMsg("선택된 사원중에 사업단처리상태값이 '신청'인 사원이 있습니다.", "E");
					return;
				}
				
// 				if (chkYN == 1 && state == "02" ) {
// 					comSys.showMsg("선택된 사원중에 이미 '본사승인'처리 된 사원이 있습니다.", "E");
// 					return;
// 				}
			}
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				businessState = ds_detail.getColumn(i,"사업단_처리상태");
				businessStateSawonCD = ds_detail.getColumn(i,"사업단_처리상태일자");
				state = ds_detail.getColumn(i,"본사_처리상태");
				chkYN = ds_detail.getColumn(i,"선택");
				
				if (chkYN == 1) {
					ds_detail.setColumn(i,"본사_처리상태", bonsaState);
				}
			}
		}
	}
}

/**
 * 조회조건 사원명 엔터시 사원검색
 */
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

/**
 * 디테일조회 클릭시
 */
function btn_07_onclick(obj:Button,  e:ClickEventInfo)
{
	var comboValue	= comSys.transNullToEmpty(cbo_procState2.text);
	var findRow		= comSys.transNullToEmpty(ds_handl_search.findRow("NM_CODE", comboValue));
	var handlGbn	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CL_CODE"));
	var handlValue	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CD_CODE"));
	
	if (ds_list.rowcount == 0) {
		comSys.showMsg("보험사 신청 리스트를 조회 후 조회가능합니다.", "E");
		return;
	}
	
	fn_search2(handlGbn, handlValue);
}
