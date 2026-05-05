/********************************************************************************
 * Name		: SawonAppointedRequest.xfdl
 * Title	: 위촉신청(지점/사업단)
 * Desc		: 위촉신청(지점/사업단)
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
var gv_sawon_level	= ds_gds_UserInfo.getColumn(0, "조직권한코드");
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
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//2018.10.15 손혜진 : 이민희대리 요청 - FC에게 화면 권한 부여할것이기때문에 버튼 제어 요청
	if(gv_org_level_code == "99"){
		div_search.btn_schSawon.visible  = false; 	//사원코드
		div_search.btn_initSawon.visible = false; 	//사원코드 초기화
		div_search.edt_schSawonNm.enable = false;	//사원명
		div_search.edt_schSawonCd.value = gv_EmpCode;
		div_search.edt_schSawonNm.value = gv_EmpName;
		//div_search.btn_save.visible = false; 		//저장
		div_search.btn_exDown.visible = false; 		//엑셀
		div_search.btn_csvDown.visible = false;		//csv
		
		btn_01.visible = false;				//행추가
		btn_02.visible = false;				//행삭제
		
		Div00.cbo_procState.visible = false;//상태변경
		Div00.btn_proc.visible = false;		//상태변경
		Div00.btn_save.visible = false;		//저장
		Div00.btn_exDown.visible = false;	//엑셀
		Div00.btn_03.visible = false;		//행추가
		Div00.btn_04.visible = false;		//행삭제
		
		exGrid00.readonly = true;			//위촉사원리스트
		Div00.exGrid01.readonly = true;		//위촉신청리스트
	} else {
		div_search.btn_schSawon.visible  = true; 	//사원코드
		div_search.btn_initSawon.visible = true; 	//사원코드 초기화
		div_search.edt_schSawonNm.enable = true;	//사원코드
	}
	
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
	exGrid00.valid			= "사원코드|required^사원명|required^협회등록유무|required^영문명|required^경력구분|required^자격구분|required";
	Div00.exGrid01.valid	= "보험사지점코드|required^협회신청유무|required^변액신청여부|required^경력증명서제출여부|required";
	
	//공통코드 가져오기
	gfn_comCode([
        // {code:"HU212", dsName:"ds_HU212", selecttype:"A",targetObj:div_search.Combo00}
        {code:"IS01", dsName:"ds_schInsure", selecttype:"A", targetObj:""}
        ,{code:"IS01", dsName:"ds_insure", targetObj:""}
        
        ,{code:"HU203", dsName:"ds_rightGbn", targetObj:""} // 자격구분
        ,{code:"HU204", dsName:"ds_careerGbn", targetObj:""} // 경력유무
        ,{code:"HU218", dsName:"ds_licenseGbn", targetObj:""} // 자격증종류
        ,{code:"HU273", dsName:"ds_entProcGbn", targetObj:""} // 사업단처리상태
        ,{code:"HU273", dsName:"ds_procGbn", targetObj:""} // 사업단처리상태
        ,{code:"HU274", dsName:"ds_companyProcGbn", targetObj:""} // 본사처리상태
        ,{code:"HU275", dsName:"ds_chgPriceApply", targetObj:""} // 변액신청여부
        ,{code:"HU273"	, dsName:"ds_HU273"	, selecttype:"S", targetObj:Div00.Combo00} //사업단처리상태
		,{code:"HU274"	, dsName:"ds_HU274"	, selecttype:"S", targetObj:Div00.Combo01} //본사처리상테
		,{code:"HU276"	, dsName:"ds_empReqLv"	, selecttype:"", targetObj:""} // 신청자격
		
    ]);
    
    // 조회조건 - 보험사코드
    // PCA생명, 라이나생명, 현대라이프, 제일생명, 휴먼라이프, 손보사는 사용하지 않음
	// obj.filter("코드 != '00011' && 코드 != '00016' && 코드 != '00028' && 코드 != '00034' && 구분 != '손보'");
	// ds_schInsure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR114' && CD_CODE != 'ISR117' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	// 2020-05-19 변경, 라이나생명 사용가능하도록 변경
	// 2026.01.30 유정목 : 푸본현대 제외 조건 삭제
	ds_insure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	ds_schInsure.filter("CD_CODE != 'ISR115' && CD_CODE != 'ISR125' && STR_RELATION2 != 'N'");
	ds_schInsure.updateSortGroup("S:NM_CODE");
	div_search.cbo_schInsure.value = "";
	div_apptReq.div_search.cbo_schInsure.value = "";
	div_search.rdo_schInsureGbn.value = "";

	
	// gfn_searchComCode(ds_umGbn,				"25",	"00039");	// 협회등록유무
	fn_getCommonSet("00039","ds_umGbn=ds_output"); // 협회등록유무
	
	fn_setUserInterface();
	
	// 보험사 지점코드 조회 팝업 Div 기본 설정
	div_JijumMst.position2 = "absolute l:72 w:915 t:272 h:377";
	div_JijumMst.cb_schGubun.index = 0;
	
	// 위촉 관리 리스트 조회 팝업 Div 기본 설정
	div_apptReq.position2 = "absolute l:72 w:915 t:272 h:377";
	div_apptReq.div_search.cp_periodMonthCal.setData([fv_today, fv_eDate]);
	
	// 그리드 - 건수설정
	sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(ds_list)"; // 사원리스트
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
// 조회
function fn_search() {
	var nSDate		= div_search.cp_periodMonthCal_btn.getData()[0];
	var nEDate		= div_search.cp_periodMonthCal_btn.getData()[1];
	//var org = div_search.exOrg_dept.getData();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input.setColumn(0, "위촉시작년월", nSDate);
	ds_input.setColumn(0, "위촉종료년월", nEDate);
	ds_input.setColumn(0, "점포코드", sCd_Dept);
// 	ds_input.setColumn(0, "본부코드", org[0].code);
// 	ds_input.setColumn(0, "지사코드", org[1].code);
// 	ds_input.setColumn(0, "지점코드", org[2].code);
	ds_input.setColumn(0, "사원코드", comSys.transNullToEmpty(div_search.edt_schSawonCd.value));
	ds_input.setColumn(0, "보험사코드", comSys.transNullToEmpty(div_search.cbo_schInsure.value));

	fsp_clear();
	fsp_addSearch("insaorg:SawonAppointedRequest_s", false);
	fsp_addSearch("insaorg:SawonAppointedRequest_csv_s", false);
	
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"
		+ " ds_input=ds_input"			// inDs
		, "ds_list=ds_output"
		+ " ds_listCSV=ds_outputCSV"	// outDs
		, ""							// args
		, "fn_afterSearch"
		, true
	);
}

// 저장 호출
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
	// 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
	// 변액유무에 따른 필수 값 체크 로직 별도
	// if(!gfn_chkDsValidation(ds_list, exGrid00, "변액유무", "01", "변액취득일자|required^변액자격번호|required,minLength:9^변액자격증종류|required")) return;
	
	// 해당 사원이 위촉 신청 건 없을 때 저장 불가
	if(ds_detail.rowcount == 0 || ds_detail.getCaseCount("접수일련번호 == 0") > 0) {
		comSys.showMsg("유효한 위촉 신청건이 존재하는 경우에만 저장 가능합니다.\n위촉 신청을 먼저 저장한 후에 진행해주세요.", "I");
        return;
	}
	
	if(comSys.isDsUpdateChk(ds_detail)){
		if(!comSys.showMsg("위촉 '신청' 리스트가 수정중입니다.\n\n'사원' 리스트 저장 진행시 위촉 '신청' 리스트 입력내용이 초기화됩니다!!!!!\n\n'사원' 리스트를 저장을 진행하시겠습니까?", "Q")) return;
	}else{
		if(!comSys.showMsg("C0001", "Q")) return;
	}
	
	fsp_clear();
	fsp_addSave(
		"insaorg:SawonAppointedRequest_i"	// insert
		, "insaorg:SawonAppointedRequest_i"	// update
		, "insaorg:SawonAppointedRequest_d"	// delete
		, ""										// flag column 명
		, ""										// key sql id
		, 0											// key 증가 값
		, ""
		, 0
		, "N"										// 실행타입
	);
		
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_list:U"						// inDs
		, ""										// outDs
		, "등록사원코드=" + gv_EmpCode				// args
		, "fn_afterSave"
		, false
	);
}

// 출력
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "위촉사원리스트";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid_excel, sFileName, sSheetName);   
	}
}

// CSV 다운로드 호출
function fn_csv() {
	gfn_excel_down_csv("위촉사원리스트", ds_listCSV);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//ds_detail.deleteAll();
}

// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_search();
    }
}


// 신청자 조회 콜백
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);
}

// 찾는 사원코드, 사원명 자동셋팅
function fn_afterSearchSawon(ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;
	ds_list.setColumn(nRow, "본부코드",			ds_sawonSimple.getColumn(0, "본부코드"));
	ds_list.setColumn(nRow, "본부명",			ds_sawonSimple.getColumn(0, "본부명"));
	ds_list.setColumn(nRow, "지사코드",			ds_sawonSimple.getColumn(0, "지사코드"));
	ds_list.setColumn(nRow, "지사명",			ds_sawonSimple.getColumn(0, "지사명"));
	ds_list.setColumn(nRow, "지점코드",			ds_sawonSimple.getColumn(0, "지점코드"));
	ds_list.setColumn(nRow, "지점명",			ds_sawonSimple.getColumn(0, "지점명"));
	ds_list.setColumn(nRow, "사원코드",			ds_sawonSimple.getColumn(0, "사원코드"));
	ds_list.setColumn(nRow, "사원명",			ds_sawonSimple.getColumn(0, "사원명"));
	
	ds_list.setColumn(nRow, "협회등록유무",		ds_sawonSimple.getColumn(0, "협회등록유무"));
	ds_list.setColumn(nRow, "협회등록보험사",		ds_sawonSimple.getColumn(0, "협회등록보험사"));
	ds_list.setColumn(nRow, "협회등록일자",		ds_sawonSimple.getColumn(0, "협회등록일자"));
	
	ds_list.setColumn(nRow, "주민번호",			ds_sawonSimple.getColumn(0, "주민번호"));
	ds_list.setColumn(nRow, "핸드폰",			ds_sawonSimple.getColumn(0, "핸드폰"));
	ds_list.setColumn(nRow, "우편번호",			ds_sawonSimple.getColumn(0, "우편번호"));
	ds_list.setColumn(nRow, "주소",				ds_sawonSimple.getColumn(0, "주소"));
	ds_list.setColumn(nRow, "상세주소",			ds_sawonSimple.getColumn(0, "상세주소"));
	ds_list.setColumn(nRow, "이메일",			ds_sawonSimple.getColumn(0, "이메일"));
	ds_list.setColumn(nRow, "영문명",			ds_sawonSimple.getColumn(0, "영문명"));
	ds_list.setColumn(nRow, "경력구분",			ds_sawonSimple.getColumn(0, "경력구분"));
	ds_list.setColumn(nRow, "자격구분",			ds_sawonSimple.getColumn(0, "자격구분"));
	
	ds_list.setColumn(nRow, "변액유무",			ds_sawonSimple.getColumn(0, "변액유무"));
	ds_list.setColumn(nRow, "변액취득일자",		ds_sawonSimple.getColumn(0, "변액취득일자"));
	ds_list.setColumn(nRow, "변액자격번호",		ds_sawonSimple.getColumn(0, "변액자격번호"));
	ds_list.setColumn(nRow, "변액자격증종류",		ds_sawonSimple.getColumn(0, "변액자격증종류"));
}

// 보험사 지점코드 조회 콜백
function fn_afterSearchInsuJijumCd(ErrorCode, ErrorMsg) {
	var nRow = ds_detail.rowposition;
	ds_detail.setColumn(nRow, "보험사지점코드", ds_insuJijumCD.getColumn(0, "보험사지점코드"));
}

// 신청자 저장 콜백
function fn_afterSaveDetail(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		fn_save2();
    }
}

// 신청자 저장 콜백2
function fn_afterSaveDetail2(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_search();
		fn_searchDetail();
    }
}

// 신청자 접수 상태 일괄 처리 콜백
function fn_afterSaveState(ErrorCode, ErrorMsg) {
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);
	} else {
		comSys.showMsg("I0004","I",["저장"]);
		fn_searchDetail();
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
function fn_openEmpPop(){
    var pop = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", null);
    var rtn = null;
    
    if(Base.isEmpty(pop)) return rtn;
    
    return pop;
}

 /**
 * 주소찾기
 */
function fn_addressPop(args){
    return comSys.openPopup("com::comAddrPopup.xfdl", "popup1",args);
}

// 권한에 따라 UI 컨트롤
function fn_setUserInterface() {
	var nVisible	= true;
    /*
    // 전체 권한이 아닐 때만 동작
	if(fv_AuthYN == "F"){
        var grd = Div00.exGrid01;
        
        var sidx = grd.getBindCellIndex("body","사업단처리상태");
        var stidx = grd.getBindCellIndex("body","사업단처리내용");
        
		nVisible = false;
		
		// 사업단 및 사업단스텝 권한은 사업단 처리 상태 Control 가능하도록 설정
        if(gv_org_level_code == "01"){
            grd.setCellProperty("body", sidx, "edittype",'expr:본사처리상태 != "01" ? "combo" : "none"');
            grd.setRealColSize(0, 30);
        } else {
            grd.setCellProperty("body", sidx, "edittype", "none");
            grd.setRealColSize(0, 0);
            
            nVisible = false;
        }
        
        grd.setCellProperty("body", stidx, "edittype", "none");
	}
	*/
	
// 	Div00.cbo_procState.visible	= nVisible;
// 	Div00.btn_proc.visible		= nVisible;
// 	Div00.Combo00.visible = nVisible;
// 	Div00.btn_11.visible = nVisible;
// 	Div00.Combo01.visible = nVisible;
// 	Div00.btn_12.visible = nVisible;
}


// 인사정보저장 호출
function fn_save2() {
	fsp_clear();
	fsp_addSave(
		"insaorg:SawonAppointedRequest_i"	// insert
		, "insaorg:SawonAppointedRequest_i"	// update
		, "insaorg:SawonAppointedRequest_d"	// delete
		, ""										// flag column 명
		, ""										// key sql id
		, 0											// key 증가 값
		, ""
		, 0
		, "N"										// 실행타입
	);
		
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_list:U"						// inDs
		, ""										// outDs
		, "등록사원코드=" + gv_EmpCode				// args
		, "fn_afterSaveDetail2"
		, false
	);
}

 
// 사원코드로 사원 조회 및 결과값 Dataset에 즉시 셋팅
function fn_quickSawonSet(nSawonCD) {
	fsp_clear();
	fsp_addSearch("2.mega/insaorg:SawonSimple_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="					// inDs
		, "ds_sawonSimple=ds_output"	// outDs
		, "사원코드=" + nSawonCD			// args
		, "fn_afterSearchSawon"
		, true
	);
}
 
// 신청자 조회
function fn_searchDetail() {
	var nRow		= ds_list.rowposition;
	var nSawonCD	= ds_list.getColumn(nRow, "사원코드");
	
	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("insaorg:SawonAppointedRequest_detail_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="				// inDs
			, "ds_detail=ds_output"		// outDs
			, "사원코드=" + nSawonCD		// args 
			, "fn_afterSearchDetail"
			, true
		);
	}
}

// 보험사 지점코드 조회
function fn_seachInsuJijumCd(nbonbuCd,nJisaCd,nJijumCd, nInsuCd) {
    var org = [nbonbuCd,nJisaCd,nJijumCd];
    var deptCode = "";
    
    // 점포코드 설정
    for(var i = 0; i < org.length; i++){
        if(comSys.transNullToEmpty(org[i]) != ""){
            deptCode = org[i];
        } // End of if
    } // End of for

	fsp_clear();
	fsp_addSearch("insaorg:insureJijumCode_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="					// inDs
		, "ds_insuJijumCD=ds_output"	// outDs
		,   "점포코드="		+ deptCode
		  + " 보험사코드="	+ nInsuCd	// args
		, "fn_afterSearchInsuJijumCd"
		, true
	);
}

// 수정 및 삭제 불가 메세지 처리
function fn_showCannotMsg(nMsgGbn) {
	if(fv_AuthYN == "F" && gv_sawon_level != "01") {
		if(ds_detail.getColumn(ds_detail.rowposition, "사업단처리상태") == "02") {
			comSys.showMsg("해당 신청건은 \"사업단승인\"이 되어 " + nMsgGbn + " 하실 수 없습니다.", "I");
			return false;
		} else {
			return true;
		}
	}else if(ds_detail.getColumn(ds_detail.rowposition, "본사처리상태") == "01"){
        comSys.showMsg("해당 신청건은 \"본사승인\"이 되어 " + nMsgGbn + " 하실 수 없습니다.", "I");
        return false;
	} else {
		return true;
	}
}


// 보험사 지점코드 조회 (팝업)
function fn_searchJijum() {
	
	// var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	var sCd_Dept = div_search.exOrg_dept.getData()[0].code; // 사업단코드
    if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.

	var nSelInsuCD	= ds_detail.getColumn(ds_detail.rowposition, "보험사코드");
	var nSearchGbn	= div_JijumMst.cb_schGubun.value;
	var nSearchNm	= div_JijumMst.edt_schName.value;

	ds_input2.setColumn(0, "점포코드",		sCd_Dept);
	ds_input2.setColumn(0, "보험사코드",	nSelInsuCD);
	ds_input2.setColumn(0, "검색구분",		nSearchGbn);
	ds_input2.setColumn(0, "검색명",		nSearchNm);
	
	
	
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

// 위촉 신청 관리 리스트 조회 (팝업)
function fn_searchMaster() {
	var nFSDate	= div_search.cp_periodMonthCal_btn.getData()[0];
	var nFEDate	= div_search.cp_periodMonthCal_btn.getData()[1];
	
	div_apptReq.div_search.cp_periodMonthCal.setData([nFSDate, nFEDate]);

	var nSDate	= div_apptReq.div_search.cp_periodMonthCal.getData()[0];
	var nEDate	= div_apptReq.div_search.cp_periodMonthCal.getData()[1];
	
	ds_input3.setColumn(0, "위촉시작년월",	nSDate);
	ds_input3.setColumn(0, "위촉종료년월",	nEDate);
	ds_input3.setColumn(0, "위촉종료년월",	nEDate);
	//ds_input3.setColumn(0, "조회구분",		"1");
	
	var nm = div_apptReq.div_search.edt_appName.value;
	ds_input3.setColumn(0, "위촉접수명",	nm);
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonAppointedRequest_p01_s", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input3"	// inDs
		, "ds_list3=ds_output"	// outDs
		, ""					// args
		, ""
		, true
	);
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
 // 사원코드 검색조건 조회
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	var rtn = fn_openEmpPop();
	
	if(Base.isEmpty(rtn)){
        return;
	} // End of if
	
	ds_input.setColumn(0, "사원코드",rtn[0]);
    ds_input.setColumn(0, "사원명",rtn[1]);
}

// 사원코드 검색조건 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	ds_input.setColumn(0, "사원코드",	"");
	ds_input.setColumn(0, "사원명",		"");
}

// 사업단처리상태 조회 후
function ds_procGbn_onload(obj:Dataset, e:DSLoadEventInfo) {
	Div00.cbo_procState.index = 0;
}


// 리스트 클릭
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(gv_org_level_code == "99") return;
	
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(tooltip == "사원찾기"){
        var rtn = fn_openEmpPop();
        
        if(Base.isEmpty(rtn)){
            return;
        }

        var nRow = ds_list.rowposition;
		ds_list.setColumn(nRow, "본부코드",rtn[45]);
		ds_list.setColumn(nRow, "본부명",rtn[46]);
		ds_list.setColumn(nRow, "지사코드",rtn[5]);
		ds_list.setColumn(nRow, "지사명",rtn[6]);
		ds_list.setColumn(nRow, "지점코드",rtn[9]);
		ds_list.setColumn(nRow, "지점명",rtn[10]);
		ds_list.setColumn(nRow, "사원코드",rtn[0]);
		ds_list.setColumn(nRow, "사원명",rtn[1]);
        ds_list.setColumn(nRow, "재직구분",rtn[22]);
        
        ds_list.setColumn(nRow,"주민번호",rtn[18]);
        ds_list.setColumn(nRow,"핸드폰",rtn[17]);
        ds_list.setColumn(nRow,"우편번호",rtn[31]);
        ds_list.setColumn(nRow,"주소",rtn[32]);
        ds_list.setColumn(nRow,"상세주소",rtn[33]);
        ds_list.setColumn(nRow,"이메일",rtn[16]);
        
        fn_getEmpInfo(rtn[0]); // 사원정보
        ds_list.setColumn(nRow,"영문명",ds_empInfo.getColumn(0,"사원명_영문"));
		ds_list.setColumn(nRow, "협회등록유무",ds_empInfo.getColumn(0,"협회등록상태"));
        ds_list.setColumn(nRow, "협회등록보험사",ds_empInfo.getColumn(0,"생보협회보험사"));
        ds_list.setColumn(nRow, "협회등록일자",ds_empInfo.getColumn(0,"생보협회등록일자"));
        ds_list.setColumn(nRow,"경력구분",ds_empInfo.getColumn(0,"생보협회경력여부"));
        ds_list.setColumn(nRow,"자격구분",ds_empInfo.getColumn(0,"생보자격구분"));
        ds_list.setColumn(nRow, "내외국인",ds_empInfo.getColumn(0,"외국인여부"));
        ds_list.setColumn(nRow, "국적명",ds_empInfo.getColumn(0,"국적"));
        ds_list.setColumn(nRow,"변액유무",ds_empInfo.getColumn(0,"변액자격"));
        ds_list.setColumn(nRow,"변액취득일자",ds_empInfo.getColumn(0,"변액일자"));
        ds_list.setColumn(nRow,"변액자격번호",ds_empInfo.getColumn(0,"변액번호"));
        ds_list.setColumn(nRow,"변액자격증종류",ds_empInfo.getColumn(0,"변액자격증종류"));
		
		if(ds_list.setColumn(nRow, "내외국인") == "") ds_list.setColumn(nRow, "내외국인","0");
		
		fn_searchDetail();
	} // End of if
	
	if(tooltip == "주소찾기"){
        // fn_searchPost("address");
        
        var rtn = fn_addressPop();
        
        if(Base.isEmpty(rtn)){
            return;
        }
       
        ds_list.setColumn(nRow, "우편번호",	rtn.zipNo);
        ds_list.setColumn(nRow, "주소",		rtn.roadAddrPart1);
        ds_list.setColumn(nRow, "상세주소",	rtn.addrDetail + " " + rtn.roadAddrPart2);
	} // End of if
}

// 리스트에서 엔터 클릭
function exGrid00_onenterdown(obj:Grid, e:GridEditEventInfo) {
	
	if(gv_sawon_level == "99") return;

	var nSawonCd = String(e.value).trim();
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(tooltip == "사원코드" && !Base.isEmpty(nSawonCd)) {
		fn_quickSawonSet(nSawonCd);
	}
}


// 행추가 및 삭제
function fn_new_detail(obj:Button,  e:ClickEventInfo) {
	if(obj.name == "btn_01") {
		ds_list.addRow();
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

		var nRow		= ds_list.rowposition;
		var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
		var nAddRow 	= ds_detail.addRow();
		
		ds_detail.setColumn(nAddRow, "접수일련번호",		"0");
		ds_detail.setColumn(nAddRow, "사원코드",			nSawonCd);
		ds_detail.setColumn(nAddRow, "사업단처리상태",	"01");
		ds_detail.setColumn(nAddRow, "협회신청유무","N");
		ds_detail.setColumn(nAddRow, "변액신청여부","02");
		ds_detail.setColumn(nAddRow, "경력증명서제출여부","F");
		ds_detail.setColumn(nAddRow, "신청자격","01");
	} else if(obj.name == "btn_04") {
		
// 		if(fn_showCannotMsg("삭제")) {
// 			ds_detail.deleteRow(ds_detail.rowposition);
// 		}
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

/**
 * 일광승인 이벤트
 */
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var today 				= Base.date.getDate();
	var businessState 		= comSys.transNullToEmpty(Div00.Combo00.value);
	var bonsaState 			= comSys.transNullToEmpty(Div00.Combo01.value);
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
			comSys.showMsg("변경할 사업단 차리상태값을 선택해주세요.", "I");
			Combo00.setFocus();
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
function Div00_btn_save02_onclick(obj:Button,  e:ClickEventInfo) {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_detail)) {
		comSys.showMsg("I0010", "I");
		return;
	}
    
	// 밸리데이션 체크
	//if(!comValid.isValid(exGrid00)) return;
	
	// 변액유무에 따른 필수 값 체크 로직 별도
	// if(!gfn_chkDsValidation(ds_list, exGrid00, "변액유무", "01", "변액취득일자|required^변액자격번호|required,minLength:9^변액자격증종류|required")) return;
	
	if(!comValid.isValid(Div00.exGrid01)) return;
	
	
	if(!comSys.showMsg("위촉 '신청' 리스트의 변경된 내용을 저장하시겠습니까?", "Q")) return;
	
	
	fsp_clear();
	fsp_addSave(
		"insaorg:SawonAppointedRequest_detail_i"		// insert
		, "insaorg:SawonAppointedRequest_detail_i"	// update
		, "insaorg:SawonAppointedRequest_detail_d"	// delete
		, ""												// flag column 명
		, ""												// key sql id
		, 0													// key 증가 값
		, ""
		, 0
		, "N"												// 실행타입
	);
		
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_detail:U"							// inDs
		, ""												// outDs
		, "등록사원코드=" + gv_EmpCode						// args
		, "fn_afterSaveDetail"
		, false
	);
}

// 신청 리스트 엑셀 다운
function Div00_btn_exDown_onclick(obj:Button,  e:ClickEventInfo) {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "위촉신청리스트";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(Div00.exGrid_excel, sFileName, sSheetName);   
	}
}


// 신청자 리스트 클릭
function Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(gv_sawon_level == "99") return;
	
    var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(tooltip == "위촉리스트찾기" || tooltip == "보험사지점코드찾기"){
        if(!fn_showCannotMsg("수정")){
            return;
        }
        
        switch(tooltip) {
            case "위촉리스트찾기" :
                div_apptReq.visible = true;
                fn_searchMaster();
                break;
            case "보험사지점코드찾기" :
                if(comSys.transNullToEmpty(ds_detail.getColumn(ds_detail.rowposition, "보험사코드")) == "") { 
                    comSys.showMsg("위촉신청을 먼저 선택후 조회해주세요.", "I")
                    return;
                }
                
                div_JijumMst.visible = true;
                fn_searchJijum();
                break;
        } // End of switch
	} // End of if
}


// 위촉 사원 리스트 체인지
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchDetail();
}

// 위촉 사원 리스트에서 변액유무 값 변경 시
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo) {
	/*
	if(e.columnid == "변액유무") {
		var nRow = obj.rowposition;
		var nVal = obj.getColumn(nRow, "변액유무");
	
		if(nVal == "01") {
			exGrid00.valid = "사원명|required^변액취득일자|required^변액자격번호|required,minLength:9^변액자격증종류|required";
		} else {
			exGrid00.valid = "사원명|required";
		}
		
		//trace(exGrid00.valid);
	}
	*/
}

// 위촉 신청 리스트 추가 및 삭제 시
function ds_detail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


/* 보험사 지점코드 조회 Div 팝업 부분 시작 */
// 엔터 입력
function div_JijumMst_edt_schName_onkeydown(obj:Edit, e:KeyEventInfo) {
	if(e.keycode == 13) {
		fn_searchJijum();
	}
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


/* 위촉 관리 리스트 조회 Div 팝업 부분 시작 */
// 조회
function div_apptReq_div_search_btn_search_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchMaster();
}

// Grid 더블 클릭 시
function div_apptReq_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var nRow	= ds_detail.rowposition;
	var nRow2	= ds_list3.rowposition;
	
	// 이미 신청한 보험사 및 차수인지 체크
	for(var i = 0; i < ds_detail.rowcount; i++) {
		if(ds_list3.getColumn(nRow2, "일련번호") == ds_detail.getColumn(i, "신청일련번호")) {
			comSys.showMsg("동일차수로 기신청건이 존재합니다.", "I");
			return;
		}
	}
	
	ds_detail.setColumn(nRow, "신청일련번호",	ds_list3.getColumn(nRow2, "일련번호"));
	ds_detail.setColumn(nRow, "위촉년월",		ds_list3.getColumn(nRow2, "위촉년월"));
	ds_detail.setColumn(nRow, "보험사코드",		ds_list3.getColumn(nRow2, "보험사코드"));
	ds_detail.setColumn(nRow, "위촉차수",		ds_list3.getColumn(nRow2, "위촉차수"));
	ds_detail.setColumn(nRow, "위촉일자",		ds_list3.getColumn(nRow2, "위촉일자"));
	ds_detail.setColumn(nRow, "신청시작일자",	ds_list3.getColumn(nRow2, "신청시작일자"));
	ds_detail.setColumn(nRow, "신청종료일자",	ds_list3.getColumn(nRow2, "신청종료일자"));
	
	// 보험사 지점코드 자동셋팅 (사원의 지점과 보험사코드로 찾음)
	var bonbuCd = ds_list.getColumn(ds_list.rowposition, "본부코드");
	var jisaCd = ds_list.getColumn(ds_list.rowposition, "지사코드");
	var jijumCd = ds_list.getColumn(ds_list.rowposition, "지점코드");
	fn_seachInsuJijumCd(bonbuCd,jisaCd,jijumCd, ds_detail.getColumn(nRow, "보험사코드"));

	div_apptReq.visible = false;
}

// 닫기
function div_apptReq_btn_close_onclick(obj:Button,  e:ClickEventInfo) {
	div_apptReq.visible = false;
}
/* 위촉 관리 리스트 조회 Div 팝업 부분 끝 */

/**
* 지점코드 직접입력시 팝업 발생
**/
function Div00_exGrid01_ontextchange(obj:Grid, e:GridEditTextChangeEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if(tooltip <> "지점코드") return;
	 
	 
	 div_JijumMst.visible = true;
	 fn_searchJijum();
	 
	 return false;
}

//조회조건 사원명 엔터시 사원검색
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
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
