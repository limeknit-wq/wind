/********************************************************************************
 * Name		: SawonAppointedRequestPgm.xfdl
 * Title	: 위촉신청관리(사업단/본사)
 * Desc		: 위촉신청관리(사업단/본사)
 * 작성자	: 
 * 작성일	: 2018.03.21
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs";

// 로그인한 사용자 관련 정보 가져오기
ds_gds_UserInfo.copyData(gds_userInfo);

var gv_level_code	= ds_gds_UserInfo.getColumn(0, "권한코드");
// var gv_sawon_level	= ds_gds_UserInfo.getColumn(0, "권한");
var gv_sawon_level	= ds_gds_UserInfo.getColumn(0, "권한명");
var gv_bonbu_code	= ds_gds_UserInfo.getColumn(0, "사업단");
var gv_bonbu_name	= ds_gds_UserInfo.getColumn(0, "사업단명");
var gv_jisa_code	= ds_gds_UserInfo.getColumn(0, "본부");
var gv_jisa_name	= ds_gds_UserInfo.getColumn(0, "본부명");
var gv_jijum_code	= ds_gds_UserInfo.getColumn(0, "지점");
var gv_jijum_name	= ds_gds_UserInfo.getColumn(0, "지점명");
var gv_team_code	= ds_gds_UserInfo.getColumn(0, "팀");
var gv_team_name	= ds_gds_UserInfo.getColumn(0, "팀명");
var gv_org_level_code	= ds_gds_UserInfo.getColumn(0, "조직권한코드");

var gv_EmpCode		= ds_gds_UserInfo.getColumn(0, "사원코드");
var gv_EmpName		= ds_gds_UserInfo.getColumn(0, "사원명");
 
var fv_today, fv_sDate, fv_eDate;

// 권한 관련 전역변수
var fv_AuthYN = "F";

var fv_deptCode  = gv_DeptCode; // 회사전체..코드

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 가져오기
	gfn_comCode([
        // {code:"HU212", dsName:"ds_HU212", selecttype:"A",targetObj:div_search.Combo00}
        {code:"IS01", dsName:"ds_schInsure", selecttype:"A", targetObj:""} // 보험사코드 - 조회조건
        ,{code:"IS01", dsName:"ds_insure", targetObj:""}
        ,{code:"IS01", dsName:"ds_excel_insure", targetObj:""}
        ,{code:"HU203", dsName:"ds_rightGbn", targetObj:""} // 자격구분
        ,{code:"HU204", dsName:"ds_careerGbn", targetObj:""} // 경력유무
        ,{code:"HU218", dsName:"ds_licenseGbn", targetObj:""} // 자격증종류
        ,{code:"HU273", dsName:"ds_entProcGbn", targetObj:""} // 사업단처리상태
        ,{code:"HU274", dsName:"ds_companyProcGbn", targetObj:""} // 본사처리상태
        ,{code:"HU275", dsName:"ds_chgPriceApply", targetObj:""} // 변액신청여부
        ,{code:"HU273"	, dsName:"ds_HU273"	, selecttype:"S", targetObj:Div00.Combo00} //사업단처리상태
		,{code:"HU274"	, dsName:"ds_HU274"	, selecttype:"S", targetObj:Div00.Combo01} //본사처리상테
		,{code:"HU276"	, dsName:"ds_empReqLv"	, selecttype:"", targetObj:""} // 신청자격
    ]);
    
    // PCA생명, 라이나생명, 현대라이프, 제일생명, 휴먼라이프, 손보사는 사용하지 않음
	// obj.filter("코드 != '00011' && 코드 != '00016' && 코드 != '00028' && 코드 != '00034' && 구분 != '손보'");
	// ds_schInsure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR114' && CD_CODE != 'ISR117' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	// 2020-05-19 변경, 라이나생명 사용가능하도록 변경
	// 2026.01.30 유정목 : 푸본현대 제외 조건 삭제
	ds_schInsure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	ds_schInsure.updateSortGroup("S:+NM_CODE");
	div_search.cbo_schInsure.value = "";
	
	// PCA생명, 라이나생명, 현대라이프, 제일생명, 휴먼라이프, 손보사는 사용하지 않음
	// obj.filter("코드 != '00011' && 코드 != '00016' && 코드 != '00028' && 코드 != '00034' && 구분 != '손보'");
	// ds_insure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR114' && CD_CODE != 'ISR117' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	// 2020-05-19 변경, 라이나생명 사용가능하도록 변경
	// 2026.01.30 유정목 : 푸본현대 제외 조건 삭제
	ds_insure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	ds_insure.updateSortGroup("S:+NM_CODE");
    
	// 권한에 따른 설정
	if(gv_org_level_code == "00") {
		fv_AuthYN = "T";
	} else {
		fv_AuthYN = "F";
	}
	
	fv_today = Base.date.getDate();
	
	fv_sDate = fv_today;
	fv_eDate = Base.date.addMonth(fv_today, +1);
	
	// 날짜설정
	div_search.cp_periodMonthCal_btn.setData([fv_sDate, fv_eDate]);
	
	// 밸리데이션 설정
	exGrid00.valid			= "보험사코드|required^위촉차수|required^위촉접수명|required^위촉일자|required";
	Div00.exGrid01.valid	= "사원명|required^영문명|required^경력증명서제출여부|required^보험사지점코드|required^변액신청여부|required";
	//Div00.exGrid01.valid	= "사원명|required^영문명|required^경력증명서제출여부|required^보험사지점코드|required^변액신청여부|required^변액취득일자|required^변액자격번호|required,minLength:9^변액자격증종류|required";
	
// 	if(fv_AuthYN == "T") {
//         // gfn_searchComCode(ds_procGbn,			"24_1",	"00034", "00035");	// 사업단 및 본사처리상태
//         // gfn_searchComCode(ds_procGbn2,			"24_2",	"00034", "00035");	// 사업단 및 본사처리상태(조회용)
//         // fn_getCommonSet("00034","ds_procGbn=ds_output"); // 사업단 및 본사처리상태
//         // fn_getCommonSet("00034","ds_procGbn2=ds_output"); // 사업단 및 본사처리상태(조회용)
//         
//         // 처리상태
//         gfn_comCode([
//             {code:"HU274", dsName:"ds_procGbn", targetObj:""} // 사업단 및 본사처리상태
//             ,{code:"HU274", dsName:"ds_procGbn2", targetObj:""} // 사업단 및 본사처리상태(조회용)
//         ]);
// 	} else {
//         // gfn_searchComCode(ds_procGbn,			"25",	"00034");			// 사업단처리상태
//         // gfn_searchComCode(ds_procGbn2,			"25_1",	"00034");			// 사업단처리상태(조회용)
//         // fn_getCommonSet("00034","ds_procGbn=ds_output"); // 사업단처리상태
//         // fn_getCommonSet("00034","ds_procGbn2=ds_output"); // 사업단처리상태(조회용)
//         
//         // 처리상태
//         gfn_comCode([
//             {code:"HU273", dsName:"ds_procGbn", targetObj:""} // 사업단 및 본사처리상태
//             ,{code:"HU273", dsName:"ds_procGbn2", targetObj:""} // 사업단 및 본사처리상태(조회용)
//         ]);
// 	} // End of if-else
	Div00.cbo_procState.index = 0;
	Div00.cbo_procState2.index = 0;
	
	div_search.rdo_schInsureGbn.index = 0;
	
	fn_setUserInterface();
	
	// 보험사 지점 조회 팝업 Div 위치 정렬
	div_JijumMst.position2 = "absolute l:72 w:915 t:272 h:377";
	
	div_JijumMst.cb_schGubun.index = 0;
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	gds_comCode.filter("CL_CODE == 'HU273' || CL_CODE == 'HU274'");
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
	
	Div00.cbo_procState2.index = 0;
	Div00.Combo00.index = 0;
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
/**
 * 조회
*/
function fn_search() {
	var nSDate	= div_search.cp_periodMonthCal_btn.getData()[0];
	var nEDate	= div_search.cp_periodMonthCal_btn.getData()[1];
	//var org = div_search.exorg_dept.getData(); // 조직
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0, "위촉시작년월",nSDate);
	ds_input.setColumn(0, "위촉종료년월",nEDate);
	ds_input.setColumn(0, "보험사코드",comSys.transNullToEmpty(div_search.cbo_schInsure.value));
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "위촉접수명", comSys.transNullToEmpty(div_search.edt_appName.value));
// 	ds_input.setColumn(0, "본부코드",comSys.transNullToEmpty(org[0].code));
// 	ds_input.setColumn(0, "지사코드",comSys.transNullToEmpty(org[1].code));
// 	ds_input.setColumn(0, "지점코드",comSys.transNullToEmpty(org[2].code));
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonAppointedRequestPgm_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
*/
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
	// 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"insaorg:SawonAppointedRequestPgm_i"		// insert
			, "insaorg:SawonAppointedRequestPgm_i"	// update
			, "insaorg:SawonAppointedRequestPgm_d"	// delete
			, ""											// flag column 명
			, ""											// key sql id
			, 0												// key 증가 값
			, ""
			, 0
			, "N"											// 실행타입
		);
			
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"							// inDs
			, ""											// outDs
			, "등록사원코드=" + gv_EmpCode					// args
			, "fn_afterSave"
			, false
		);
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
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "위촉관리리스트";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid_excel, sFileName, sSheetName);   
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
}

/**
 * 저장 콜백
*/
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_search();
    }
}

/**
 * 신청자 조회 콜백
*/
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);
}

/**
 * 보험사 지점코드 조회 콜백
*/
function fn_afterSearchInsuJijumCd(ErrorCode, ErrorMsg) {
	var nRow = ds_detail.rowposition;
	ds_detail.setColumn(nRow, "보험사지점코드", ds_insuJijumCD.getColumn(0, "보험사지점코드"));
}

/** 
 * 신청자 저장 콜백
*/
function fn_afterSaveDetail(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_searchDetail("","");
    }
}

/**
 * 신청자 접수 상태 일괄 처리 콜백
*/
function fn_afterSaveState(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_searchDetail("","");
    }
}

/**
 * 공용코드 콜백
*/
function fn_commonSetCallback(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",[""]);
		return;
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
 * 공용코드 조회
*/
function fn_getCommonSet(sDcode, ds_set){  
    fsp_clear();
	fsp_addSearch("account:AccSijaeMag_s1",	false);
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , ds_set // outDs
        , "대표코드="+sDcode // args
        , "fn_commonSetCallback" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , true // isSync 
        , sDcode // trId
    );
}

/**
 * 사원검색팝업
*/
function fn_openEmpPop(popId){
    return comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", null);
}

/**
 * 권한에 따른 Grid 설정
*/
function fn_setUserInterface() {
	var nVisible = true;
	
	if(fv_AuthYN == "F") {
		nVisible = false;
		
// 		// 위촉 관리 리스트 Grid 셋팅
// 		exGrid00.setCellProperty("body", 0, "edittype", "none");
// 		exGrid00.setCellProperty("body", 1, "edittype", "none");
// 		exGrid00.setCellProperty("body", 2, "edittype", "none");
// 		exGrid00.setCellProperty("body", 3, "edittype", "none");
// 		exGrid00.setCellProperty("body", 4, "edittype", "none");
// 		exGrid00.setCellProperty("body", 5, "edittype", "none");
// 		exGrid00.setCellProperty("body", 6, "edittype", "none");
// 		exGrid00.setCellProperty("body", 7, "edittype", "none");
// 		
// 		// 위촉 신청 리스트 Grid 셋팅
// 		// 사업단 및 사업단스텝 권한은 사업단 처리 상태 Control 가능하도록 설정
// 		if(gv_level_code == "02") {
// 			Div00.exGrid01.setRealColSize(34, 80);
// 			Div00.exGrid01.setCellProperty("body", 34, "edittype", "combo");
// 		} else {
// 			Div00.exGrid01.setRealColSize(34, 0);
// 			Div00.exGrid01.setCellProperty("body", 34, "edittype", "none");
// 		}
// 		
// 		Div00.exGrid01.setRealColSize(35, 0);
// 		Div00.exGrid01.setCellProperty("body", 35, "edittype", "none");
	}
	
	// btn_ExcelUP.visible			= nVisible;
	// btn_ExcelFormDown.visible	= nVisible;
// // // // // 	btn_01.visible				= nVisible;
// // // // // 	btn_02.visible				= nVisible;
}

/**
 * Excel Upload 함수
*/
function fnc_exUpload(nDataset:Dataset) {
	ds_detail.clearData();
	ds_detail.deleteAll();

	nDataset.clearData();
	nDataset.deleteAll();
    
	var sPath		= FileDialog00.open("FileOpen", FileDialog00.LOAD, "%MYDOCUMENT%"); 	
    var objImport	= new ExtCommon();
    var skipcol		= 1;
    var startRow	= 2;  // row 시작위치.. 컬럼제목부터..  
    
    if(Base.isEmpty(sPath)){
        return;
    }
    
    this.setWaitCursor(true, true);
    
    objImport.excelImportByIndex(
        sPath.fullpath
        , 0				// sheet index Num
        , nDataset.name	// 데이타셋 명..					
        , 1				// 데이터셋의 컬럼정보 사용여부..( 사용1, 무시0 )
        , 1				// 1:일반숫자형식, 0:지수형식추출
        , 1				// 소숫점자리수 지점
        , startRow		// row 불러올 위치...: 1번 제목 라인..
        , 1				// numcheck
        , skipcol		// skipcol : 첫번째 열이 비었어도..전체행(row) 생략하지 않기.. 첫번째 컬럼에 데이타가 있어야함.. 
        , 1
    ); // intColStart : Column 시작 위치 지정
    
    sta_gridListCnt.text = comSys.getGridRowCntText(nDataset);
    
    for(var i = 0; i < nDataset.rowcount; i++) {
        nFndRow = ds_insure.findRow("NM_CODE", nDataset.getColumn(i, "보험사코드"));
        nFndVal = ds_insure.getColumn(nFndRow, "CD_CODE");
    
        nDataset.setColumn(i, "보험사코드", nFndVal);
    }
    
    this.setWaitCursor(false, true);
}

/**
 * 신청자 조회
*/
function fn_searchDetail(handlGbn, handlValue) {
    var org = div_search.exOrg_dept.getData();

	var nRow		= ds_list.rowposition;
	var nSeq		= ds_list.getColumn(nRow, "일련번호");
// 	var nBonbuCd	= comSys.transNullToEmpty(org[0].code);
// 	var nJisaCd		= comSys.transNullToEmpty(org[1].code);
// 	var nJijumCd	= comSys.transNullToEmpty(org[2].code);
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var nSawonCd	= comSys.transNullToEmpty(div_search.edt_schSawonCd.value);
	var nArrState	= null;
	var nStateGbn	= "";
	var nStateVal	= "";
	
	if(nRow < 0) {
		return;
	}
	
// 	if(!Base.isEmpty(nState)) {
//         nArrState	= nState.split("|");
//         nStateGbn	= nArrState[0];
//         nStateVal	= nArrState[1];
//     }

    if(!Base.isEmpty(nSeq) && nSeq > 0) {
        fsp_clear();
        fsp_addSearch("insaorg:SawonAppointedRequestPgm_detail_s", false);
        // fsp_addSearch("2.mega/insaorg:SawonAppointedRequestPgm_detail_excel_s", false);
        // fsp_addSearch("2.mega/insaorg:SawonAppointedRequestPgm_detail_csv_s", false);
        // connect the server 
        fsp_callService(
            ""
            , ""
            , "ds_input="						// inDs
            , "ds_detail=ds_output"
            // + " ds_detailExcel=ds_outputExcel"
            // + " ds_detailCSV=ds_outputCSV"		// outDs
            , "신청일련번호="	+ nSeq
               + " 점포코드="		+ sCd_Dept
//               + " 본부코드="		+ nBonbuCd
//               + " 지사코드="		+ nJisaCd
//               + " 지점코드="		+ nJijumCd
              + " 사원코드="		+ nSawonCd
//               + " 신청상태구분="	+ nStateGbn
//               + " 신청상태="		+ nStateVal		
              + " 신청상태구분="	+ handlGbn
              + " 신청상태="		+ handlValue	// args 
            , "fn_afterSearchDetail"
            , true
        );
    }
}

// 보험사 지점코드 조회
function fn_seachInsuJijumCd(nJijumCd, nInsuCd) {
	fsp_clear();
	fsp_addSearch("insaorg:insureJijumCode_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="					// inDs
		, "ds_insuJijumCD=ds_output"	// outDs
		, "점포코드="		+ nJijumCd
		  + " 보험사코드="	+ nInsuCd	// args
		, "fn_afterSearchInsuJijumCd"
		, true
	);
}

/**
 * 보험사 지점코드 조회 (팝업)
*/
function fn_searchJijum() {
	var nSelInsuCD	= ds_detail.getColumn(ds_detail.rowposition, "보험사코드");
	
	ds_input2.setColumn(0, "보험사코드",nSelInsuCD);
	ds_input2.setColumn(0, "점포코드",ds_detail.getColumn(ds_detail.rowposition,"본부코드"));
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonAppointedRequestPgm_org_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input2"			// inDs
		, "ds_insureJijumD=ds_output"	// outDs
		, ""							// args
		, ""
		, true
	);
}

 /**
 * 주소찾기
 */
function fn_addressPop(args){
    return comSys.openPopup("com::comAddrPopup.xfdl", "popup1",args);
}

/**
 * 사원정보
*/
function fn_getEmpInfo(empCode){
    ds_empInfo.clearData();

    fsp_clear();
	fsp_addSearch("insaorg:SawonAppointedRequest_empInfo_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, ""			// inDs
		, "ds_empInfo=ds_output"	// outDs
		, "empCode="+empCode							// args
		, ""
		, true
		,false
		,true
	);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 권한에 따른 조직 콤보박스 자동 선택처리
function ds_Bonbu_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "사업단" || gv_sawon_level == "사업단스텝") {
		// 본부
		var nRow1 = ds_Bonbu.findRow("코드", gv_bonbu_code);

		if(nRow1 > -1) {
			div_search.cb_Bonbu.index	= nRow1;
		}
	}
}

function ds_Jisa_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "본부" || gv_sawon_level == "본부스텝") {
		// 본부
		var nRow1 = ds_Bonbu.findRow("코드", gv_bonbu_code);

		if(nRow1 > -1) {
			div_search.cb_Bonbu.index	= nRow1;
		}
		
		// 지사
		var nRow2 = ds_Jisa.findRow("코드", gv_jisa_code);

		if(nRow2 > -1) {
			div_search.cb_Jisa.index	= nRow2;
		}
	}
}

function ds_Jijum_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "지점" || gv_sawon_level == "지점스텝") {
		// 본부
		var nRow1 = ds_Bonbu.findRow("코드", gv_bonbu_code);

		if(nRow1 > -1) {
			div_search.cb_Bonbu.index	= nRow1;
		}
		
		// 지사
		var nRow2 = ds_Jisa.findRow("코드", gv_jisa_code);

		if(nRow2 > -1) {
			div_search.cb_Jisa.index	= nRow2;
		}
		
		// 지점
		var nRow3 = ds_Jijum.findRow("코드", gv_jijum_code);

		if(nRow3 > -1) {
			div_search.cb_Jijum.index	= nRow3;
		}
	}
}


function ds_Bonbu2_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "사업단" || gv_sawon_level == "사업단스텝") {
		// 본부
		var nRow1 = ds_Bonbu2.findRow("코드", gv_bonbu_code);

		if(nRow1 > -1) {
			div_JijumMst.cb_Bonbu.index	= nRow1;
		}
	}
}

function ds_Jisa2_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "본부" || gv_sawon_level == "본부스텝") {
		// 본부
		var nRow1 = ds_Bonbu2.findRow("코드", gv_bonbu_code);

		if(nRow1 > -1) {
			div_JijumMst.cb_Bonbu.index	= nRow1;
		}
		
		// 지사
		var nRow2 = ds_Jisa2.findRow("코드", gv_jisa_code);

		if(nRow2 > -1) {
			div_JijumMst.cb_Jisa.index	= nRow2;
		}
	}
}

function ds_Jijum2_onload(obj:Dataset, e:DSLoadEventInfo) {
	if(gv_sawon_level == "지점" || gv_sawon_level == "지점스텝") {
		// 본부
		var nRow1 = ds_Bonbu2.findRow("코드", gv_bonbu_code);

		if(nRow1 > -1) {
			div_JijumMst.cb_Bonbu.index	= nRow1;
		}
		
		// 지사
		var nRow2 = ds_Jisa2.findRow("코드", gv_jisa_code);

		if(nRow2 > -1) {
			div_JijumMst.cb_Jisa.index	= nRow2;
		}
		
		// 지점
		var nRow3 = ds_Jijum2.findRow("코드", gv_jijum_code);

		if(nRow3 > -1) {
			div_JijumMst.cb_Jijum.index	= nRow3;
		}
	}
}

 
// 사원코드 검색조건 조회
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	// fn_searchSawon("schSawon");
	
	var rtn = fn_openEmpPop();
	
	if(Base.isEmpty(rtn)){
        return;
	}
	
	div_search.edt_schSawonCd.value = rtn[0];
    div_search.edt_schSawonNm.value = rtn[1];
}

// 사원코드 검색조건 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	ds_input.setColumn(0, "사원코드",	"");
	ds_input.setColumn(0, "사원명",		"");
}

// 보험사구분 선택 후
function div_search_rdo_schInsureGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	if(obj.index > 0) {
		ds_schInsure.filter("코드 != '00011' && 코드 != '00016' && 코드 != '00028' && 코드 != '00034' && (구분 == '' || 구분 == '" + obj.value + "')");
	} else {
		ds_schInsure.filter("코드 != '00011' && 코드 != '00016' && 코드 != '00028' && 코드 != '00034'");
	}
}

// 사업단처리상태 및 본사처리상태(조건 조회 용) 조회 후
function ds_procGbn2_onload(obj:Dataset, e:DSLoadEventInfo) {
	Div00.cbo_procState2.index = 0;
}

// 사업단처리상태 및 본사처리상태 조회 후
function ds_procGbn_onload(obj:Dataset, e:DSLoadEventInfo) {
	Div00.cbo_procState.index = 0;
}


// 엑셀 업로드
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_exUpload(ds_list);
}

function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.ExportMultSheet("위촉관리리스트_양식", "Grid00::업로드폼::TITLE1,Grid01::(참고)보험사명::TITLE2"); //Sheet1 여러개일 때
}


// 리스트 클릭
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchDetail("");
}


// 행추가 및 삭제
function fn_new_detail(obj:Button,  e:ClickEventInfo) {
	if(obj.name == "btn_01") {
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "일련번호",		0);
		ds_list.setColumn(nRow, "위촉년월",		fv_today.substring(0, 6));
		ds_list.setColumn(nRow, "위촉일자",		fv_today);
		ds_list.setColumn(nRow, "신청시작일자",	fv_today);
		ds_list.setColumn(nRow, "신청종료일자",	fv_today);
	} else if(obj.name == "btn_02") {
		if(ds_detail.rowcount > 0) {
			comSys.showMsg("신청 리스트가 있으면, 삭제할 수 없습니다!", "I");
			return;
		}
		
		ds_list.deleteRow(ds_list.rowposition);
	} else if(obj.name == "btn_03") {
		if(ds_list.rowcount == 0) {
			comSys.showMsg("신청할 위촉내역이 없습니다.", "I");
			return;
		}
		
		var nRow	= ds_list.rowposition;
		var nSeq	= ds_list.getColumn(nRow, "일련번호");
		var nYearM	= ds_list.getColumn(nRow, "위촉년월");
		var nInsuCd	= ds_list.getColumn(nRow, "보험사코드");
		var nTerm	= ds_list.getColumn(nRow, "위촉차수");
		var nDate	= ds_list.getColumn(nRow, "위촉일자");
		var nSDate	= ds_list.getColumn(nRow, "신청시작일자");
		var nEDate	= ds_list.getColumn(nRow, "신청종료일자");
		
		if(fv_AuthYN == "F") {
			if(fv_today < nSDate || fv_today > nEDate) {
				comSys.showMsg("신청 기간이 아닙니다.", "I");
				return;
			}
		}
		
		var nAddRow = ds_detail.addRow();
		ds_detail.setColumn(nAddRow, "접수일련번호",		"0");
		ds_detail.setColumn(nAddRow, "신청일련번호",		nSeq);
		ds_detail.setColumn(nAddRow, "위촉년월",			nYearM);
		ds_detail.setColumn(nAddRow, "보험사코드",		nInsuCd);
		ds_detail.setColumn(nAddRow, "위촉차수",			nTerm);
		ds_detail.setColumn(nAddRow, "위촉일자",			nDate);
		ds_detail.setColumn(nAddRow, "사업단처리상태",	"01");
		ds_detail.setColumn(nAddRow, "협회신청유무","N");
		ds_detail.setColumn(nAddRow, "변액신청여부","02");
		ds_detail.setColumn(nAddRow, "경력증명서제출여부","F");
		ds_detail.setColumn(nAddRow, "신청자격","01");
	} else if(obj.name == "btn_04") {
		var chkYN = 0;
		var state = "";
		var charterMonth = "";
		
		if (ds_detail.getCaseCount("CHK == '1'") == 0) {
			comSys.showMsg("선택된 항목이 없습니다.", "W");
			return;
		}
		
		for (var i = ds_detail.rowcount-1; i >= 0; i--) {
			state 		 = ds_detail.getColumn(i,"사업단처리상태");
			chkYN 		 = ds_detail.getColumn(i,"CHK");
			
			if (chkYN == 1 && state != "01" ) {
				comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다. 삭제가 불가능합니다.", "E");
				return;
			}
		}	
		
		for (var i = ds_detail.rowcount-1; i >= 0; i--) {	
		
			if(ds_detail.getColumn(i, "CHK") == "1"){
				ds_detail.deleteRow(i);
			}//end of if 
		}
	}
}


// 조회
function Div00_btn_search_onclick(obj:Button,  e:ClickEventInfo) {
	//fn_searchDetail(Div00.cbo_procState2.value);
	
	var comboValue	= comSys.transNullToEmpty(Div00.cbo_procState2.text);
	var findRow		= comSys.transNullToEmpty(ds_handl_search.findRow("NM_CODE", comboValue));
	var handlGbn	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CL_CODE"));
	var handlValue	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CD_CODE"));
	
	if (ds_list.rowcount == 0) {
		comSys.showMsg("보험사 신청 리스트를 조회 후 조회가능합니다.", "E");
		return;
	}
	
	fn_searchDetail(handlGbn, handlValue);
}

// // 신청자 리스트 상태 일괄처리
// function Div00_btn_proc_onclick(obj:Button,  e:ClickEventInfo) {
// 	var nCount = ds_detail.getCaseCount("CHK == '1'");
// 	
// 	if(nCount == 0) {
// 		comSys.showMsg("처리할 항목을 선택해주세요.", "I");
// 		return;
// 	}
// 	
// 	var nCode		= Div00.cbo_procState.value;
// 	var nName		= Div00.cbo_procState.text;
// 	var nArrCode;
// 	
// 	var nFspNM		= "";
// 	
// 	if(nCount == 0) {
// 		comSys.showMsg("처리할 항목을 선택해주세요.", "I");
// 		return;
// 	}
// 	
// 	if(fv_AuthYN == "F") {
// 		nFspNM = "SawonAppointedRequestPgm_detail_sa";
// 	} else {
// 		nArrCode = nCode.split("|");
// 	
// 		if(nArrCode[0] == "00034") {
// 			nFspNM = "SawonAppointedRequestPgm_detail_sa";
// 		} else {
// 			nFspNM = "SawonAppointedRequestPgm_detail_bs";
// 		}
// 	}
// 	
// 	if(comSys.showMsg("선택한 항목을 \"" + nName + "\" 처리하시겠습니까?", "Q")) {
// 		fsp_clear();
// 		fsp_addSave(
// 			""								// insert
// 			, "insaorg:" + nFspNM	// update
// 			, ""							// delete
// 			, ""							// flag column 명
// 			, ""							// key sql id
// 			, 0								// key 증가 값
// 			, ""
// 			, 0
// 			, "N"							// 실행타입
// 		);
// 			
// 		// 서버 호출 
// 		fsp_callService(
// 			""
// 			, ""
// 			, "ds_input=ds_detail:U"		// inDs
// 			, ""							// outDs
// 			, "처리상태=" + nArrCode[1]		// args 
// 			, "fn_afterSaveState"
// 			, false
// 		);
// 	}
// }

/**
 * 일광승인 이벤트
 */
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var today 			= Base.date.getDate();
	var businessState 	= comSys.transNullToEmpty(Div00.Combo00.value);
	var bonsaState 		= comSys.transNullToEmpty(Div00.Combo01.value);
	var businessStateText 	= comSys.transNullToEmpty(Div00.Combo00.text);
	var bonsaStateText 		= comSys.transNullToEmpty(Div00.Combo01.text);
	
	if(ds_detail.rowcount == 0) {
		comSys.showMsg("조회 된 항목이 없습니다.", "I");
		return;
	}
	
	if (ds_detail.getCaseCount("CHK == 1") == 0) {
		comSys.showMsg("선택 된 항목이 없습니다.", "I");
		return;
	}
	
	if (obj.name == "btn_11"){ //사업단승인
		
		if (businessState == "") {
			comSys.showMsg("변경할 사업단 상태값을 선택해주세요.", "I");
			Div00.Combo00.setFocus();
			return;
		}
		
		if(comSys.showMsg("선택된 [ "+ds_detail.getCaseCount("CHK == 1")+ " 건 ]을 '"+businessStateText+"' 처리 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				state = comSys.transNullToEmpty(ds_detail.getColumn(i,"본사처리상태"));
				chkYN = ds_detail.getColumn(i,"CHK");
				
				if (chkYN == 1 && state != "" ) {
					comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다.", "E");
					return;
				}
			}
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				state = ds_detail.getColumn(i,"사업단처리상태");
				chkYN = ds_detail.getColumn(i,"CHK");
				
				if(chkYN == 1){
					ds_detail.setColumn(i,"사업단처리상태", businessState);
				}//end of if 
			}
		}
		
	} 
	
	if (obj.name == "btn_12"){ //본사승인
		
		if (bonsaState == "") {
			bonsaStateText = "본사처리상태값 초기화";
		}
		
		if(comSys.showMsg("선택된 [ "+ds_detail.getCaseCount("CHK == 1")+ " 건 ]을 '"+bonsaStateText+"' 처리 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				businessState = ds_detail.getColumn(i,"사업단처리상태");

				state = ds_detail.getColumn(i,"본사처리상태");
				chkYN = ds_detail.getColumn(i,"CHK");
				
				if (chkYN == 1 && businessState == "01") {
					comSys.showMsg("선택된 사원중에 사업단처리상태값이 '신청'인 사원이 있습니다.", "E");
					return;
				}
				
// 				if (chkYN == 1 && state == "02" ) {
// 					comSys.showMsg("선택된 사원중에 이미 '본사승인'처리 된 사원이 있습니다.", "E");
// 					return;
// 				}
			}
			
			for(var i = 0; i < ds_detail.getRowCount(); i++){
				businessState = ds_detail.getColumn(i,"사업단처리상태");
				state = ds_detail.getColumn(i,"본사처리상태");
				chkYN = ds_detail.getColumn(i,"CHK");
				
				if (chkYN == 1) {
					ds_detail.setColumn(i,"본사처리상태", bonsaState);
				}
			}
		}
	}
}

// 신청자 리스트 변경사항 저장
function Div00_btn_save_onclick(obj:Button,  e:ClickEventInfo) {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_detail)) {
		comSys.showMsg("I0010", "I");
		return;
	}
    
	// 밸리데이션 체크
	if(!comValid.isValid(Div00.exGrid01)) return;

	// 변액유무에 따른 필수 값 체크 로직 별도
	// if(!gfn_chkDsValidation(ds_detail, Div00.exGrid01, "변액유무", "01", "변액취득일자|required^변액자격번호|required,minLength:9^변액자격증종류|required")) return;
	
	if(comSys.showMsg("위촉 신청 리스트의 변경된 내용을 저장하시겠습니까?", "Q")) {
		
		fsp_clear();
		fsp_addSave(
			"insaorg:SawonAppointedRequestPgm_detail_i"		// insert
			, "insaorg:SawonAppointedRequestPgm_detail_i"	// update
			, "insaorg:SawonAppointedRequestPgm_detail_d"	// delete
			, ""													// flag column 명
			, ""													// key sql id
			, 0														// key 증가 값
			, ""
			, 0
			, "N"													// 실행타입
		);
			
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_detail:U"								// inDs
			, ""													// outDs
			, "등록사원코드=" + gv_EmpCode							// args
			, "fn_afterSaveDetail"
			, false
		);
	}
}

// 신청 리스트 엑셀 다운
function Div00_btn_exDown_onclick(obj:Button,  e:ClickEventInfo) {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "위촉신청리스트";	// 파일명
	
	if(ds_detail.getCaseCount("CHK == 1") == 0) {
		comSys.showMsg("엑셀 추출할 항목을 선택해주세요.", "I");
		return;
	}
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		
		ds_detail.filter("CHK == 1");
		ds_detailExcel.copyData(ds_detail,true);
		ds_detail.filter("");
		
		comSys.exportExcel2(Div00.exGrid_excel, sFileName, sSheetName);
	}
}

// 신청 리스트 엑셀 다운(CSV)
function Div00_btn_csvDown_onclick(obj:Button,  e:ClickEventInfo) {
	var nFilterStr = "";

	if(ds_detail.getCaseCount("CHK == 1") == 0) {
		comSys.showMsg("엑셀 추출할 항목을 선택해주세요.", "I");
		return;
	}

	if(comSys.showMsg("엑셀 CSV Export 작업을 진행하시겠습니까?", "Q")) {
		var nRow;
		var nLoopNum = 0;
	
		for(var i = 0; i < ds_detail.rowcount; i++) {
			if(ds_detail.getColumn(i, "CHK") == "1") {
				if(nLoopNum > 0) {
					nFilterStr += " || ";
				}
				
				nFilterStr += "currow == " + i;
				nLoopNum = nLoopNum + 1;
			}
		}
		
		ds_detailCSV.filter(nFilterStr);
		
		gfn_excel_down_csv("위촉신청리스트", ds_detailCSV);
	}
}


// 신청자 리스트 클릭
function Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
    var tootip = obj.getCellProperty("body",e.col,"tooltiptext");
	var state = ds_detail.getColumn(e.row,"본사처리상태");
	
	state = (comSys.transNullToEmpty(state) == "" ? '00' : state)
	
	if(state != "00") return;
	
	/*
	switch(e.col) {
		case 7 :	// 사원 찾기
			fn_searchSawon("sawon");
			break;
			
		case 18 :	// 보험사 지점코드 찾기
			div_JijumMst.visible = true;
			fn_searchJijum();
			break;
			
		case 25 :	// 우편번호 찾기
			fn_searchPost("address");
			break;
	}
	*/
	
	switch(tootip) {
		case "사원찾기" :
			//fn_searchSawon("sawon");

            var rtn = fn_openEmpPop();
        
            if(Base.isEmpty(rtn)){
                return;
            }

            var nRow = ds_detail.rowposition;
            ds_detail.setColumn(nRow, "본부코드",rtn[45]);
            ds_detail.setColumn(nRow, "본부명",rtn[46]);
            ds_detail.setColumn(nRow, "지사코드",rtn[5]);
            ds_detail.setColumn(nRow, "지사명",rtn[6]);
            ds_detail.setColumn(nRow, "지점코드",rtn[9]);
            ds_detail.setColumn(nRow, "지점명",rtn[10]);
            ds_detail.setColumn(nRow, "사원코드",rtn[0]);
            ds_detail.setColumn(nRow, "사원명",rtn[1]);
            ds_detail.setColumn(nRow, "재직구분",rtn[22]);
            
            ds_detail.setColumn(nRow,"주민번호",rtn[18]);
            ds_detail.setColumn(nRow,"핸드폰",rtn[17]);
            ds_detail.setColumn(nRow,"우편번호",rtn[31]);
            ds_detail.setColumn(nRow,"주소",rtn[32]);
            ds_detail.setColumn(nRow,"상세주소",rtn[33]);
            ds_detail.setColumn(nRow,"이메일",rtn[16]);
            
            fn_getEmpInfo(rtn[0]); // 사원정보
            ds_detail.setColumn(nRow,"영문명",ds_empInfo.getColumn(0,"사원명_영문"));
            ds_detail.setColumn(nRow, "협회등록유무",ds_empInfo.getColumn(0,"협회등록상태"));
            ds_detail.setColumn(nRow, "협회등록보험사",ds_empInfo.getColumn(0,"생보협회보험사"));
            ds_detail.setColumn(nRow, "협회등록일자",ds_empInfo.getColumn(0,"생보협회등록일자"));
            ds_detail.setColumn(nRow,"경력구분",ds_empInfo.getColumn(0,"생보협회경력여부"));
            ds_detail.setColumn(nRow,"자격구분",ds_empInfo.getColumn(0,"생보자격구분"));
            ds_detail.setColumn(nRow, "내외국인",ds_empInfo.getColumn(0,"외국인여부"));
            ds_detail.setColumn(nRow, "국적명",ds_empInfo.getColumn(0,"국적"));
            ds_detail.setColumn(nRow,"변액유무",ds_empInfo.getColumn(0,"변액자격"));
            ds_detail.setColumn(nRow,"변액취득일자",ds_empInfo.getColumn(0,"변액일자"));
            ds_detail.setColumn(nRow,"변액자격번호",ds_empInfo.getColumn(0,"변액번호"));
            ds_detail.setColumn(nRow,"변액자격증종류",ds_empInfo.getColumn(0,"변액자격증종류"));
            
            if(ds_detail.setColumn(nRow, "내외국인") == "") ds_detail.setColumn(nRow, "내외국인","0");
            
            fn_seachInsuJijumCd(rtn[9], ds_detail.getColumn(nRow, "보험사코드"));
			break;
		case "지점찾기" :	// 보험사 지점코드 찾기
			div_JijumMst.visible = true;
			fn_searchJijum();
			break;
		case "주소찾기" :	// 우편번호 찾기
			// fn_searchPost("address");
			var rtn = fn_addressPop(null);
			
			if(Base.isEmpty(rtn)){
                return;
			}
			
			ds_detail.setColumn(nRow, "우편번호",	rtn.zipNo);
			ds_detail.setColumn(nRow, "주소",		rtn.roadAddrPart1);
			ds_detail.setColumn(nRow, "상세주소",	rtn.addrDetail + " " + rtb.roadAddrPart2);
			break;
	} // End of switch
}


// 위촉 리스트 체인지
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail("","");
}

// 위촉 리스트 추가 및 삭제 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 위촉 신청 리스트 추가 및 삭제 시
function ds_detail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 위촉 신청 리스트에서 변액유무 값 변경 시
function ds_detail_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo) {
	/*
	if(e.columnid == "변액유무") {
		var nRow = obj.rowposition;
		var nVal = obj.getColumn(nRow, "변액유무");
	
		if(nVal == "01") {
			Div00.exGrid01.valid = "사원명|required^영문명|required^경력증명서제출여부|required^보험사지점코드|required^변액신청여부|required^변액취득일자|required^변액자격번호|required,minLength:9^변액자격증종류|required";
		} else {
			Div00.exGrid01.valid = "사원명|required^영문명|required^경력증명서제출여부|required^보험사지점코드|required^변액신청여부|required";
		}
	}
	*/
}


/* 보험사 지점코드 조회 Div 팝업 부분 시작 */
// 본부 ComboBox onchange
function div_Jijum_div_JijumMst_cb_bonbu_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	ds_Jisa.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=07&Gbn1=" + obj.value + "&cmpNam=" + gv_DB;
	ds_Jisa.load(true, false);
  
	div_JijumMst.cb_jisa.index	= 0;	
	div_JijumMst.cb_jijum.index	= 0;  
    
	ds_insureJijumD.clearData();   
}

// 지사 ComboBox onchange
function div_Jijum_div_JijumMst_cb_jisa_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	var StrBonbu = div_JijumMst.cb_bonbu.value;

	ds_Jijum.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=08&Gbn1=" + StrBonbu + "&Gbn2=" + obj.value + "&cmpNam=" + gv_DB;
	ds_Jijum.load(true, false);

	div_JijumMst.cb_jijum.index = 0;
	
	ds_insureJijumD.clearData();
}

// 조회
function btn_select_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchJijum();
}

// Grid 더블 클릭 시
function div_JijumMst_grd_detail_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var nRow	= ds_detail.rowposition;
	var nRow2	= ds_insureJijumD.rowposition;

	ds_detail.setColumn(nRow, "보험사지점코드", ds_insureJijumD.getColumn(nRow2, "관리지점코드"));
	ds_detail.setColumn(nRow, "보험사지점명", ds_insureJijumD.getColumn(nRow2, "지점명"));

	div_JijumMst.visible = false;
}

// 닫기
function div_JijumMst_btn_close_onclick(obj:Button,  e:ClickEventInfo) {
	div_JijumMst.visible = false;
}
/* 보험사 지점코드 조회 Div 팝업 부분 끝 */

/**
* 지점코드 직접입력시 팝업 발생
**/
function Div00_exGrid01_ontextchange(obj:Grid, e:GridEditTextChangeEventInfo)
{
	var col = obj.getBindCellIndex("body","보험사지점코드");
	
	if(e.col == col){
		div_JijumMst.visible = true;
		fn_searchJijum();
	
		return false;
	}
}

function ds_companyProcGbn_onload(obj:Dataset, e:DSLoadEventInfo)
{
	ds_companyProcGbn.insertRow(0);
	ds_companyProcGbn.setColumn(0,"코드","");
	ds_companyProcGbn.setColumn(0,"명칭","");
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
					div_search.edt_schSawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_schSawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}

function div_search_edt_appName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        fn_search();
	}
}
