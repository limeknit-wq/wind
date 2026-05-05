/********************************************************************************
 * Name			: CertificateIssuePgm_NEW.xfdl
 * Title		: 증명서 신청 및 발급
 * Desc			: 증명서 신청 및 발급
 * 작성자		: 김정기
 * 작성일		: 2019.04.17
 * 변경사항		:
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 // 오늘날짜 가져오기
var objDate = new Date(); 
 
var fv_sDate;
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드
  
// 로그인 사원정보 가져오기
var fv_NO_EMP      			= gv_userId;	 // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  			= gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
var fv_NM_SAWONGBN 			= gds_userInfo.getColumn(0,"사원구분");
var fv_OrgAuthCode 			= gv_orgAuthCode;//권한코드
var fv_CD_RESPONSIBILITIES	= gds_userInfo.getColumn(0,"CD_AUTHORITY");
var fv_CD_RANK				= gds_userInfo.getColumn(0,"직책코드");
var fv_retirement			= gds_userInfo.getColumn(0,"퇴직여부");
var fv_retirement2			= gds_userInfo.getColumn(0,"재직여부");
var fv_retirement3			= gds_userInfo.getColumn(0,"재직구분명");
var fv_associationYN		= gds_userInfo.getColumn(0,"협회등록상태_현재일자기준NO");

//구입사일자 구퇴사일자
var fv_SawonSDate;
var fv_SawonEDate;

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// fv_OrgAuthCode == FP = 99, OM = 05, 본사 = 00
// fv_CD_RESPONSIBILITIES == 임원 = 00001, OM = 00024, admin = 00002
//var programID = gds_openMenu.getColumn(gds_openMenu.rowposition, "CD_PROGRAM");
var programID = parent.pv_menuId;
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
// 	if (fv_OrgAuthCode == "99") { // 설계사
// 		//공통코드 설정
// 		var param = [
// 			 {code:"SY06",	dsName:"ds_type",	selecttype:"A",	inCd:["C102","C105"],		 targetObj:div_search.cbo_type} //증명서종류
// 			,{code:"SY06",	dsName:"ds_type2",					inCd:["C102","C105","C107"], targetObj:exGrid00,bindcolumn:"증명서종류",edit:false} //증명서종류
// 			,{code:"SY35",	dsName:"ds_SY35_2",					inCd:["00","04"], 			 targetObj:exGrid00,bindcolumn:"신청및승인상태",edit:false} //증명서종류
// 			,{code:"SY35",	dsName:"ds_SY35",	selecttype:"A", inCd:["00","04"],			 targetObj:div_search.cbo_state} // 증명서신청승인상태
// 			,{code:"HU201", dsName:"ds_HU201_2", 											 targetObj:exGrid00,bindcolumn:"발급대상자사원구분",edit:false} //사원구분
// 		];
// 	} else {
		//공통코드 설정
		var param = [
			 {code:"SY06",	dsName:"ds_type",  selecttype:"A"					,			 targetObj:div_search.cbo_type} //증명서종류
			,{code:"IS10",	dsName:"ds_IS10_2"									,			 targetObj:exGrid00,bindcolumn:"발급대상직책",edit:false} //증명서종류
			,{code:"SY06",	dsName:"ds_type2"									,			 targetObj:exGrid00,bindcolumn:"증명서종류",edit:false} //증명서종류
			,{code:"SY35",	dsName:"ds_SY35_2", 				inCd:["00","04","05"],		 targetObj:exGrid00,bindcolumn:"신청및승인상태",edit:false} //증명서종류
			,{code:"SY35",	dsName:"ds_SY35",  selecttype:"A",	inCd:["00","04","05"],		 targetObj:div_search.cbo_state} // 증명서신청승인상태
			,{code:"HU201",	dsName:"ds_HU201_2", 							   				 targetObj:exGrid00,bindcolumn:"발급대상자사원구분",edit:false} //사원구분
			,{code:"HU284",	dsName:"ds_HU284_2", 							   				 targetObj:exGrid00,bindcolumn:"원천징수소득여부",edit:false}
		];
//	}
	
	//공통코드 가져오기
	gfn_comCode(param);

	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
    
    if(!(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')){
		var cellIdx = exGrid00.getBindCellIndex("body","발행일자");
		exGrid00.deleteContentsCol(cellIdx+1);
    }
    
    // 권한, 조직권한 가져오기.
	fnc_getComboData();
	
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
	
// 	if(programID == "MN030909") {//직원관리 > 증명서발급관리 오픈시
// 		div_search.sta_FP.text = "내근사원"	
// 	} else {
// 		div_search.sta_FP.text = "발급인(FP)"	
// 	}
	
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_FPsc.enable = true;
        div_search.btn_reset.enable = true;
        div_search.edt_FPnm.enable = true;
        
	} else {
        div_search.btn_FPsc.enable = false;
        div_search.btn_reset.enable = false;
        div_search.edt_FPnm.enable = false;
	}
	
	if(programID == "MN0101025") {//My메가 > 마이페이지 > 증명서신청발급
		div_search.edt_FPcd.value = fv_NO_EMP;
		div_search.edt_FPnm.value = fv_NM_KORNAME;
		div_search.btn_FPsc.visible = false;
		div_search.btn_reset.visible = false;
		div_search.edt_FPnm.enable = false;
		//ds_SY35.filter("CD_CODE == 'C104'");
	} 

	//FP일경우 신청인fp 고정
	if(fv_OrgAuthCode == "99"){
		div_search.edt_FPcd.value = fv_NO_EMP;
		div_search.edt_FPnm.value = fv_NM_KORNAME;
		div_search.btn_FPsc.enable = false;
		div_search.btn_reset.enable = false;
		div_search.edt_FPnm.enable = false;
	}
	
	//그리드 버튼 또는 기능 SetCellProperty 설정
//	fn_gridSetCellProperty("F", "Body" ,11, "edittype"	 ,	"",	"none"	,"combo");		//증명서종류
// 	fn_gridSetCellProperty("F", "Body" ,12, "edittype"	 ,	"",	"none"	,"text");		//발급용도
// 	fn_gridSetCellProperty("F", "Body" ,13, "edittype"	 ,	"",	"none"	,"text");		//제출처

	var cellIdx = exGrid00.getBindCellIndex("body","비고");
	fn_gridSetCellProperty("F", "Body" ,cellIdx, "edittype"	 ,	"",	"none"	,"text");		//비고
	
	
	
	
	fn_gridSetCellProperty2();
	
	// 밸리데이션 설정
	exGrid00.valid = "발급대상사번|required^발급대상성명|required^신청일자|required^증명서종류|required";
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	ds_SY35.setColumn(2,"NM_CODE","승인");
	ds_SY35_2.setColumn(1,"NM_CODE","승인");	
	
	if(programID == "MN0101025") { //My메가 > 마이페이지 > 증명서신청발급
		ds_type.filter("CD_CODE  <> 'C104'");
		
		var cellIdx = exGrid00.getBindCellIndex("body","귀속종료년월");
		exGrid00.deleteContentsCol(cellIdx);
		cellIdx = exGrid00.getBindCellIndex("body","귀속시작년월");
		exGrid00.deleteContentsCol(cellIdx);
		cellIdx = exGrid00.getBindCellIndex("body","원천징수소득여부");
		exGrid00.deleteContentsCol(cellIdx);

		
	}
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	exGrid00.clear();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
	var sDateS = div_search.cp_periodCal00.getData()[0];
	var sDateE = div_search.cp_periodCal00.getData()[1];
 	var sFPcd = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	var gbnType = comSys.transNullToEmpty(div_search.cbo_type.value);
	var sState = comSys.transNullToEmpty(div_search.cbo_state.value);
	var sIssue = comSys.transNullToEmpty(div_search.cbo_issue.value);
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"시작일자",sDateS);
	ds_input.setColumn(0,"종료일자",sDateE);
	ds_input.setColumn(0,"증명서종류",gbnType);
	ds_input.setColumn(0,"발급대상사번",sFPcd);
	ds_input.setColumn(0,"신청및승인상태",sState);
	ds_input.setColumn(0,"발행여부",sIssue);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:CertificateIssuePgm_NEW_s", false);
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
 * 유비리포트로 보낼 데이터셋조회
 */
function fn_certificateSearch(Gbn,documentNum, certificateCD)
{
// 	ds_report.clearData();
// 	ds_career.clearData();
// 	
	var juminNum = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"발급대상주민번호"));
	var sDateS	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"귀속시작년월"));
	var sDateE	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"귀속종료년월"));
	var empCode = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"발급대상사번"));
	var empName = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"발급대상성명"));
	
	if (Gbn == "원천징수영수증외") {
	
		fsp_clear();
		fsp_addSearch("10.metlife/insaorg:CertificateIssuePgm_NEW_s_re", false);
		fsp_addSearch("10.metlife/insaorg:CertificateIssuePgm_NEW_s_re2", false);
		
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_report=ds_output2 ds_career=ds_output3"	// outDs
			,"증명서코드="+certificateCD+" 문서번호="+documentNum+" 주민번호="+juminNum// args 
			,"fn_afterSearch_report"
			,true
			);
	} else { // 원청징수용(정보) 리포트조회
		fsp_clear();
		fsp_addSearch("pay:PremiumSaupList_list_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_report2=ds_output"	// outDs
			,"구분=REPORT_INFO 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode// args 
			,"fn_certificateSearch2"
			,true
			);
	}
}

 /**
 * 원청징수용(내역) 리포트조회
 */
function fn_certificateSearch2()
{
	var sDateS	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"귀속시작년월"));
	var sDateE	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"귀속종료년월"));
	var empCode = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"발급대상사번"));
	var empName = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"발급대상성명"));
	var withholdingTaxGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"원천징수소득여부"));
	
	//if (withholdingTaxGbn == "N") { //원천징수 내역 미소득자인데 원하는 귀속년월 만큼 출력
		args = "구분=REPORT_LIST_ALL 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode
// 	} else {
// 		args = "구분=REPORT_LIST 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode
// 	}
	
	fsp_clear();
	fsp_addSearch("pay:PremiumSaupList_list_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_report3=ds_output"	// outDs
		, args 
		,"fn_afterSearch_report"
		,true
		);
}

 /**
 * 리포트 팝업 출력
 */
function fn_afterSearch_report(ErrorCode, ErrorMsg)
{
	var cRow 			= ds_list.rowposition;
	var documentNum		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"문서번호"));
	var certificateCD	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"증명서종류"));
	var certificateNM	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"증명서명"));
	var sDateS			= comSys.transNullToEmpty(ds_list.getColumn(cRow,"귀속시작년월"));
	var sDateE			= comSys.transNullToEmpty(ds_list.getColumn(cRow,"귀속종료년월"));
	var empCode			= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상사번"));
	var empName			= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상성명"));
	var withholdingTaxGbn = comSys.transNullToEmpty(ds_list.getColumn(cRow,"원천징수소득여부"));
// 	var seq = ds_list.getColumn(cRow, "일련번호");
// 	trace("seq == "+seq);
// 	ds_report.copyRow(0,ds_list,seq); // 리포트로 보낼 데이터 셋팅
	
	var args = { popJrfName:popJrfName
				 ,popArgs:"documentNum#"+documentNum//+"#"
				 ,popTitle:"증명서 출력"
				 ,popDataList:[ds_report,ds_career,ds_report2,ds_report3]
				 ,popCnt:0 //여러건 출력아니면 : 0
				 ,popJrfGbn:certificateCD
				 ,gwisogStartDate:sDateS
				 ,gwisogEndDate:sDateE
				 ,issuedSawonCD:empCode
				 ,issuedSawonNM:empName
				 ,screenGbn:"증명서발급관리"
				 ,pv_withholdingTaxGbn:withholdingTaxGbn
				 
			   };  
// 	if (certificateCD == "C104" && withholdingTaxGbn == "N"){
// 		var rtn = comSys.openPopup("Report::popReportViewerF4_NEW_withholdingTax.xfdl", "popReportViewerF4_NEW_withholdingTax", args);
// 	} else {
		var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
//	}
	
	
	ds_report.clearData(); // 리포트 팝업 후 데이터셋 클리어
	ds_career.clearData(); // 리포트 팝업 후 데이터셋 클리어
	ds_report2.clearData(); // 리포트 팝업 후 데이터셋 클리어
	ds_report3.clearData(); // 리포트 팝업 후 데이터셋 클리어
	
	if(rtn == 0) { //성공		
		ds_list.setColumn(cRow, "발행여부", "T");
		fn_afterPrint();//발행여부 저장
	} else {
		ds_list.setColumn(cRow, "발행여부", "F");
	}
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
    
    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
	var fRow = ds_list.findRowExpr("(comSys.transNullToEmpty(발급수신처) == ''|| comSys.transNullToEmpty(발급용도) == '') && getRowType(currow) == Dataset.ROWTYPE_INSERT");

	if(fRow > -1){
		alert("발급용도와 제출처는 필수 입력값 입니다.");
		ds_list.rowposition = fRow;
		return;
		
	}
	
	var cRow					= ds_list.rowposition;
	var certificateCD			= comSys.transNullToEmpty(ds_list.getColumn(cRow,"증명서종류"));
	var bigo					= comSys.transNullToEmpty(ds_list.getColumn(cRow,"비고"));
	var applicantSawonCD		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"신청자사번"));	
	var issuanceTargetSawonCD	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상사번"));	
	
	var sDateS	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"귀속시작년월"));
	var sDateE	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"귀속종료년월"));
	
	if (certificateCD == "C108" && bigo == "") {
		comSys.showMsg("해촉증명서(말소용)선택시 비고는 필수 입력 값입니다.", "E");
		return;
	}
	

	if (certificateCD == "C104") {
		var cellIdx = -1;
		if (sDateS.substr(0,4) != sDateE.substr(0,4)) {
			comSys.showMsg("귀속년월 From ~ To 에 귀속년도가 다르면 저장불가합니다.","E");
			exGrid00.setFocus();
			cellIdx = exGrid00.getBindCellIndex("body","귀속시작년월");
			exGrid00.setCellPos(cellIdx); //특정 cell을 
			return;
		}
		
		if (toNumber(sDateS.substr(4,2)) > toNumber(sDateE.substr(4,2))) {
			comSys.showMsg("귀속년월 From date 보다 To date가 작을수 없습니다","E");
			exGrid00.setFocus();
			cellIdx = exGrid00.getBindCellIndex("body","귀속종료년월");
			exGrid00.setCellPos(cellIdx); //특정 cell을 
			return;
		}
		
		if (toNumber(sDateE.substr(4,2)) - toNumber(sDateS.substr(4,2)) < -13) {
			comSys.showMsg("귀속년월은 1년 이내만 저장 가능합니다.","E");
			exGrid00.setFocus();
			cellIdx = exGrid00.getBindCellIndex("body","귀속종료년월");
			exGrid00.setCellPos(cellIdx); //특정 cell을 
			return;
		}
		
		if (sDateS == "" || sDateE == "") {
			comSys.showMsg("원천징수영주증 선택시 귀속년월은 필수 입력 값입니다.","E");
			exGrid00.setFocus();
			cellIdx = exGrid00.getBindCellIndex("body","귀속시작년월");
			exGrid00.setCellPos(cellIdx); //특정 cell을 
			return;
		}
		
		//if(programID == "MN0101025" && issuanceTargetSawonCD == applicantSawonCD) {//My메가 > 마이페이지 > 증명서신청발급
		if(issuanceTargetSawonCD == applicantSawonCD) { // 본인이 본인꺼 원천징수영수증 출력 못함 FC신고 출력화면가서 직접 출력
			comSys.showMsg("본인 원천징수영수증은 'My메가 > 마이페이지 > 증명서신청발급' 화면에서 출력가능합니다.","E");
			return;
		}
	}
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:CertificateIssuePgm_NEW_i"	// insert
			, "10.metlife/insaorg:CertificateIssuePgm_NEW_u"	// update
			, "10.metlife/insaorg:CertificateIssuePgm_NEW_d"	// delete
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
			,""// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
* 출력시 저장
*/
 function fn_afterPrint(){
 
	fsp_clear();
	fsp_addSave(
		""	// insert
		, "10.metlife/insaorg:CertificateIssuePgm_NEW_u2"	// update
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
		,"ds_input=ds_list:U"	// inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave"
		,false
	)
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	//신규중복시 안되게
	if(ds_list.rowposition != -1 ){
		if(comSys.isDsUpdateChk(ds_list)) {
			if(comSys.showMsg("추가 신규시 데이터값이 초기화됩니다.\n\n※'확인'시 입력값이 삭제됩니다.","Q")){
				ds_list.deleteRow(ds_list.rowposition);
			}
			else{
				return; 
			}
		}
	}
	
	// 오늘날짜 가져오기
	var objDate = new Date();
	
	fv_sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow; 
		nRow = ds_list.addRow();
		
		ds_list.setColumn(nRow,"신청일자",fv_sDate);
		ds_list.setColumn(nRow,"신청및승인상태","00"); 
		ds_list.setColumn(nRow,"신청자사번",fv_NO_EMP);
		ds_list.setColumn(nRow,"신청자사원명",fv_NM_KORNAME);
		ds_list.setColumn(nRow,"발행여부","F");
		
		if(programID == "MN0101025"){ //My메가 > 마이페이지 > 증명서신청발급
			
			ds_list.setColumn(nRow,"발급대상사번",fv_NO_EMP);
			ds_list.setColumn(nRow,"발급대상성명",fv_NM_KORNAME);
			ds_list.setColumn(nRow,"발급대상자사원구분",fv_NM_SAWONGBN);
			
			if (fv_NM_SAWONGBN == "001") { //영업사원이면
				ds_type2.filter("STR_RELATION5 == 'T'");
				
				if (fv_retirement3 == "재직" || fv_retirement3 == "위촉") {
					ds_type2.filter("CD_CODE == 'C105'" //위촉
								+"|| CD_CODE == 'C201'" //재직_영문
					//			+"|| CD_CODE == 'C108'" //해촉_말소
					//			+"|| CD_CODE == 'C104'" //원천징수
								+"|| CD_CODE == 'C103'" //경력_현재
								+"|| CD_CODE == 'C203'"); //경력_전체
				} else if (fv_retirement3 == "퇴직" || fv_retirement3 == "해촉") { //퇴직
					ds_type2.filter("CD_CODE == 'C102'" //해촉 
					//			+"|| CD_CODE == 'C104'" //원천징수
								+"|| CD_CODE == 'C103'" //경력_현재
								+"|| CD_CODE == 'C203'");//경력_전체
				}
				
			} else {
				ds_type2.filter("STR_RELATION4 == 'T'"); 
				
				if (fv_retirement3 == "재직" || fv_retirement3 == "위촉") {
					if (fv_associationYN == "N") { //협회등록상태
						ds_type2.filter("CD_CODE == 'C101'" //재직
									+"|| CD_CODE == 'C201'" //재직_영문
									//+"|| CD_CODE == 'C102'" //해촉
									//+"|| CD_CODE == 'C108'"	//해촉_말소
					//				+"|| CD_CODE == 'C104'" //원천징수
									+"|| CD_CODE == 'C103'" //경력_현재
									+"|| CD_CODE == 'C203'"); //경력_전체
					} else {
						ds_type2.filter("CD_CODE == 'C101'" //재직
									+"|| CD_CODE == 'C201'" //재직_영문
									+"|| CD_CODE == 'C105'" //위촉
						//			+"|| CD_CODE == 'C108'" //해촉_말소
						//			+"|| CD_CODE == 'C104'" //원천징수
									+"|| CD_CODE == 'C103'" //경력_현재
									+"|| CD_CODE == 'C203'"); //경력_전체
					}
					
				} else if (fv_retirement3 == "퇴직" || fv_retirement3 == "해촉") { //퇴직
					ds_type2.filter("CD_CODE == 'C102'" //해촉
						//		+"|| CD_CODE == 'C104'" //원천징수
								+"|| CD_CODE == 'C103'" //경력_현재
								+"|| CD_CODE == 'C203'"); //경력_전체
				}
			}
		}
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var cRow = ds_list.rowposition;
	var approvalStatus = ds_list.getColumn(cRow, "신청및승인상태");
	
	if (approvalStatus == "04" && gv_orgAuthCode != "00") {
		comSys.showMsg("승인 처리된 사원은 삭제 불가능합니다.","I");
		return;
	}
	
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

/**
* 출력
*/
function fn_print()
{
	this. print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"" //---- 콜백
					,true);
						
     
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
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
// // // // //     if(ErrorCode > -1)
// // // // //     {
// // // // // 		fv_delete = 'F';
// // // // //         comSys.showMsg("I0004","I");
// // // // //      
// // // // //         fn_search();
// // // // //         
// // // // //     }
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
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

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    //trace(obj);
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		
		oArgs = {pv_sNoEmp:fv_NO_EMP, pv_sNoEmpNm:fv_NM_KORNAME, pv_sCdDept:fv_OrgAuthCode};
		
		rtn = comSys.openPopup("Insaorg::SawonList_p06.xfdl", "SawonList_p06", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow,"발급대상사번",rtn[0]);
			nDataset.setColumn(nRow,"발급대상성명",rtn[1]);
			nDataset.setColumn(nRow,"발급대상직책",rtn[13]);
			//nDataset.setColumn(nRow,"발급대상직책",rtn[34]);
			nDataset.setColumn(nRow,"발급대상자소속",rtn[14]);
			nDataset.setColumn(nRow,"발급대상주민번호",rtn[18]);
			
			if(!Base.isEmpty(rtn[23])){//최초협회등록일
				nDataset.setColumn(nRow,"발급대상입사일자",rtn[23]);
				fv_SawonSDate = rtn[23];
			}else{
				nDataset.setColumn(nRow,"발급대상입사일자",rtn[19]);
				fv_SawonSDate = rtn[19];
			}
			
			if(!Base.isEmpty(rtn[23])){//최초협회등록일
				nDataset.setColumn(nRow,"발급대상퇴사일자",rtn[24]);
				fv_SawonEDate = rtn[24];
			}else{
				nDataset.setColumn(nRow,"발급대상퇴사일자",rtn[20]);
				fv_SawonEDate = rtn[20];
			}
			nDataset.setColumn(nRow,"발급대상주소",rtn[21]);
			nDataset.setColumn(nRow,"발급대상자사원구분",rtn[40]);
			nDataset.setColumn(nRow,"신청및승인상태","00");
			//증명서종류 필터 (검색한 사원에 맞게)
			var sawonGdn = rtn[40];//comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"발급대상자사원구분"));
			var retirement = rtn[15];
			if(gv_orgAuthCode == '01' || gv_orgAuthCode == '00'){ //열람자 조직권한이 사업단/본사 
				if (fv_OrgAuthCode == "01" || fv_OrgAuthCode == "00") {//신청자조직권한이 사업단,본사
					if (sawonGdn == "001") { //영업사원이면
					
						ds_type2.filter("STR_RELATION5 == 'T'");
						
						if (rtn[22] == "재직" || rtn[22] == "위촉") {
							ds_type2.filter("CD_CODE == 'C105'" //위촉
										+"|| CD_CODE == 'C201'" //재직_영문
										+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'");//경력_전체
						}
						
				} else { // 임직원이면
					
					ds_type2.filter("STR_RELATION4 == 'T'"); 
					
					if (rtn[22] == "재직" || rtn[22] == "위촉") {
						if (rtn[61] == "N") { //협회등록상태
							ds_type2.filter("CD_CODE == 'C101'" //재직
										+"|| CD_CODE == 'C201'" //재직_영문
										//+"|| CD_CODE == 'C102'" //해촉
										//+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
										
						} else {
							ds_type2.filter("CD_CODE == 'C101'"	//재직
										+"|| CD_CODE == 'C201'" //재직_영문
										+"|| CD_CODE == 'C105'" //위촉
										+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
										
						}
							
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'");//경력_전체
						}
					}				
				} else { // 조직권한이 사업단,본사 아니면
					
					if (sawonGdn == "001") { //영업사원이면
						ds_type2.filter("STR_RELATION5 == 'T'");
						
						if (rtn[22] == "재직" || rtn[22] == "위촉") { //재직
							ds_type2.filter("CD_CODE == 'C105'" //위촉
										+"|| CD_CODE == 'C201'" //재직_영문
										+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
						}
						
					} else {
					
						ds_type2.filter("STR_RELATION4 == 'T'"); 
						
						if (rtn[22] == "재직" || rtn[22] == "위촉") {
							if (rtn[61] == "N") { //협회등록상태
								ds_type2.filter("CD_CODE == 'C101'" //재직
											+"|| CD_CODE == 'C201'" //재직_영문
											+"|| CD_CODE == 'C102'" //해촉
											//+"|| CD_CODE == 'C108'"	//해촉_말소
											+"|| CD_CODE == 'C104'" //원청징수
											+"|| CD_CODE == 'C103'" //경력_현재
											+"|| CD_CODE == 'C203'"); //경력_전체
											
							} else {
								ds_type2.filter("CD_CODE == 'C101'"	//재직
											+"|| CD_CODE == 'C201'" //재직_영문
											+"|| CD_CODE == 'C105'" //위촉
											+"|| CD_CODE == 'C108'" //해촉_말소
											+"|| CD_CODE == 'C104'" //원천징수
											+"|| CD_CODE == 'C103'" //경력_현재
											+"|| CD_CODE == 'C203'"); //경력_전체
											
							}
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'");//경력_전체
						}
					}
				}// 신청자조직권한
			} //열람자조직권한이 사업단/본사 
			
			else if(gv_orgAuthCode <> '01' && gv_orgAuthCode <> '00'){ //열람자 조직권한이 사업단레벨 아래
				if (fv_OrgAuthCode == "01" || fv_OrgAuthCode == "00") {//신청자조직권한이 사업단,본사
					if (sawonGdn == "001") { //영업사원이면
					
						ds_type2.filter("STR_RELATION5 == 'T'");
						
						if (rtn[22] == "재직" || rtn[22] == "위촉") {
							ds_type2.filter("CD_CODE == 'C105'" //위촉
										+"|| CD_CODE == 'C201'" //재직_영문
									//	+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'");//경력_전체
						}
						
				} else { // 임직원이면
					
					ds_type2.filter("STR_RELATION4 == 'T'"); 
					
					if (rtn[22] == "재직" || rtn[22] == "위촉") {
						if (rtn[61] == "N") { //협회등록상태
							ds_type2.filter("CD_CODE == 'C101'" //재직
										+"|| CD_CODE == 'C201'" //재직_영문
										//+"|| CD_CODE == 'C102'" //해촉
										//+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
										
						} else {
							ds_type2.filter("CD_CODE == 'C101'"	//재직
										+"|| CD_CODE == 'C201'" //재직_영문
										+"|| CD_CODE == 'C105'" //위촉
									//	+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
										
						}
							
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'");//경력_전체
						}
					}				
				} else { // 조직권한이 사업단,본사 아니면
					
					if (sawonGdn == "001") { //영업사원이면
						ds_type2.filter("STR_RELATION5 == 'T'");
						
						if (rtn[22] == "재직" || rtn[22] == "위촉") { //재직
							ds_type2.filter("CD_CODE == 'C105'" //위촉
										+"|| CD_CODE == 'C201'" //재직_영문
									//	+"|| CD_CODE == 'C108'" //해촉_말소
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'"); //경력_전체
						}
						
					} else {
					
						ds_type2.filter("STR_RELATION4 == 'T'"); 
						
						if (rtn[22] == "재직" || rtn[22] == "위촉") {
							if (rtn[61] == "N") { //협회등록상태
								ds_type2.filter("CD_CODE == 'C101'" //재직
											+"|| CD_CODE == 'C201'" //재직_영문
											+"|| CD_CODE == 'C102'" //해촉
											//+"|| CD_CODE == 'C108'"	//해촉_말소
											+"|| CD_CODE == 'C104'" //원청징수
											+"|| CD_CODE == 'C103'" //경력_현재
											+"|| CD_CODE == 'C203'"); //경력_전체
											
							} else {
								ds_type2.filter("CD_CODE == 'C101'"	//재직
											+"|| CD_CODE == 'C201'" //재직_영문
											+"|| CD_CODE == 'C105'" //위촉
									//		+"|| CD_CODE == 'C108'" //해촉_말소
											+"|| CD_CODE == 'C104'" //원천징수
											+"|| CD_CODE == 'C103'" //경력_현재
											+"|| CD_CODE == 'C203'"); //경력_전체
											
							}
						} else if (rtn[22] == "퇴직" || rtn[22] == "해촉") { //퇴직
							ds_type2.filter("CD_CODE == 'C102'" //해촉
										+"|| CD_CODE == 'C104'" //원천징수
										+"|| CD_CODE == 'C103'" //경력_현재
										+"|| CD_CODE == 'C203'");//경력_전체
						}
					}
				}// 신청자조직권한
			} //열람자조직권한
			
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/**
 * 인쇄
 */
function fn_ReportOutput()
{
	var rtn;
	
	if(ds_list.getColumn(ds_list.rowposition,"발행여부") == "T") return;

	var cRow = ds_list.rowposition;
	var documentNum = ds_list.getColumn(cRow,"문서번호");
	var certificateCD = ds_list.getColumn(cRow,"증명서종류");
	var certificateNM = ds_list.getColumn(cRow,"증명서명");
	
	switch(certificateCD){
        case "C101" : 
            popJrfName = "인사_재직증명서";
            break;
		case "C201" : 
            popJrfName = "인사_재직증명서_영문";
            break;
        case "C104" : 
            popJrfName = "인사_원천징수증명서";
            break;
        case "C105" : 
            popJrfName = "인사_위촉증명서";
            break;
		case "C102" : 
            popJrfName = "인사_해촉증명서";
            break;
        case "C108" : 
            popJrfName = "인사_해촉증명서_말소용";
            break;
		case "C103" : 
            popJrfName = "인사_경력증명서_현재";
            break;
        case "C203" : 
            popJrfName = "인사_경력증명서_전체";
            break;
        case "C104" : 
            popJrfName = "회계_원천징수영수증";
            break;                  
        default :;
	}
	
	if (certificateCD != "C104") {
		fn_certificateSearch("원천징수영수증외",documentNum, certificateCD); // 출력사원
	} else {
		fn_certificateSearch("원천징수영수증",documentNum, certificateCD); // 출력사원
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
								   +"(comSys.transNullToEmpty(승인_담당사번) != '') ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(승인_담당사번) != '') ? '' : '"+component+"'");
	}
}

//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){
	
	
	var cellIdx = exGrid00.getBindCellIndex("body","발급대상성명");
	/******사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , cellIdx+1
							  , "displaytype"
							  , "expr:"
							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
							   +"&&"
							   +"(programID != 'MN0101025')" //My메가 > 마이페이지 > 증명서신청발급
							   +"? 'button' : 'normal'");
							   
	exGrid00.setCellProperty( "Body"
							  , cellIdx+1
							  , "edittype"
							  , "expr:"
							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
							   +"&&"
							   +"(programID != 'MN0101025')" //My메가 > 마이페이지 > 증명서신청발급
							   +"? 'button' : 'none'");
							   
	/******사원찾기 버튼 끝******///
	
	//trace("gv_orgAuthCode == "+gv_orgAuthCode);
	
	cellIdx = exGrid00.getBindCellIndex("body","발급대상입사일자");
	/******입사일 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , cellIdx
							  , "edittype"
							  , "expr:"
							   +"((comSys.transNullToEmpty(증명서종류) == 'C102') || (comSys.transNullToEmpty(증명서종류) == 'C103') || (comSys.transNullToEmpty(증명서종류) == 'C101'))"
							   +"&&"
							   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
							   +"&&"
							   +"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')"
							   +"&& 신청및승인상태 != '05' "
							   +"? 'date' : 'none'");
							   
						   
	/******입사일자 끝******///
	
	cellIdx = exGrid00.getBindCellIndex("body","발급대상퇴사일자");
	/******퇴사일자 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , cellIdx
							  , "edittype"
							  , "expr:"
							   +"((comSys.transNullToEmpty(증명서종류) == 'C102') || (comSys.transNullToEmpty(증명서종류) == 'C103'))"
							   +"&&"
							   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
							   +"&&"
							   +"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')"
							   +"? 'date' : 'none'");
							   
	/******퇴사일자 끝******///
	
	cellIdx = exGrid00.getBindCellIndex("body","증명서종류");
	/******증명서종류 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , cellIdx
							  , "edittype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(발급대상사번) != '')"
							   +"&&"
							   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
							   +"&&"
							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)"
							   +"? 'combo' : 'none'");
							   
	/******증명서종류 끝******///
	
	if(programID <> "MN0101025") { //My메가 > 마이페이지 > 증명서신청발급
		cellIdx = exGrid00.getBindCellIndex("body","귀속시작년월");
		/******귀속시작년월 From 시작******///(특이케이스라 따로 뺴놈)
		exGrid00.setCellProperty( "Body"
								  , cellIdx
								  , "edittype"
								  , "expr:"
								   +"(comSys.transNullToEmpty(증명서종류) == 'C104')"
								   +"&&"
								   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
								   +"? 'date' : 'none'");
								   
		/******귀속시작년월 to 끝******///
		
		cellIdx = exGrid00.getBindCellIndex("body","귀속종료년월");
		/******귀속종료년월 From 시작******///(특이케이스라 따로 뺴놈)
		exGrid00.setCellProperty( "Body"
								  , cellIdx
								  , "edittype"
								  , "expr:"
								   +"(comSys.transNullToEmpty(증명서종류) == 'C104')"
								   +"&&"
								   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
								   +"? 'date' : 'none'");
								   
		/******귀속종료년월 끝******///
	}
		
	cellIdx = exGrid00.getBindCellIndex("body","발급용도");
	/******발급용도 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , cellIdx
							  , "edittype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(증명서종류) != 'C108')"
							   +"&&"
							   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
							   //+"&&( 신청및승인상태 != '05' && getRowType(currow) != Dataset.ROWTYPE_NORMAL)"
							   +"? 'text' : 'none'");
	/******발급용도 끝******///
	
	cellIdx = exGrid00.getBindCellIndex("body","발급수신처");
	/******제출처 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , cellIdx
							  , "edittype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(증명서종류) != 'C108')"
							   +"&&"
							   +"(comSys.transNullToEmpty(승인_담당사번) == '')"
							   +"? 'text' : 'none'");
	/******제출처 끝******///
	
	cellIdx = exGrid00.getBindCellIndex("body","신청및승인상태");
	/******승인상태 시작******///(특이케이스라 따로 뺴놈)
	
	exGrid00.setCellProperty( "Body", cellIdx, "edittype"
	, "expr: (신청및승인상태 == '00' && getRowType(currow) == Dataset.ROWTYPE_NORMAL && (gv_orgAuthCode == '00' || gv_orgAuthCode == '01' || gv_userId == 'M090228'))"  // 신청상태건중 전체, 사업단 조직권한 및 M090228(jk사업단)은 수정 가능
	+ "|| (증명서종류 == 'C104' && 신청및승인상태 == '05' &&  (gv_AuthCode == '00001' || gv_AuthCode == '00005' || gv_AuthCode == '00003'))" //원천징수 반려된 경우 본사_전체,관리자,회계팀 권한은 수정 가능
	+ "|| (증명서종류 == 'C104' && getRowType(currow) == Dataset.ROWTYPE_INSERT && (gv_orgAuthCode == '00' || gv_orgAuthCode == '01'))" // 원천징수의 경우 신규 입력시 전체, 사업단 조직권한은 수정 가능
	+ " ? 'combo' : 'none'");
	
	/*
	exGrid00.setCellProperty( "Body"
							  , cellIdx
							  , "edittype"
							  , "expr: ((신청및승인상태 == '00' || comSys.transNullToEmpty(승인_담당사번) == '') "
							   +"&& 신청및승인상태 != '05' && (gv_orgAuthCode == '00' || gv_orgAuthCode == '01' || gv_userId == 'M090228') " //2020.06.08 M090228 메가제이케이 별도 권한
							   +"&& getRowType(currow) == Dataset.ROWTYPE_NORMAL)"
							   +"|| ((신청및승인상태 == '00' || comSys.transNullToEmpty(승인_담당사번) == '')"
							   +"&& 신청및승인상태 != '05' && (gv_orgAuthCode == '00' || gv_orgAuthCode == '01') "
							   +"&& 증명서종류 == 'C104') && getRowType(currow) == Dataset.ROWTYPE_INSERT ? 'combo' : 'none'");
							   
	*/					
	// 	변경전 조건
	// 	   (gv_orgAuthCode == '00' && programID != 'MN0101025') 
	// 	|| (gv_orgAuthCode == '01' && programID != 'MN0101025') ? (((신청및승인상태 == '04' && getRowType(currow) == Dataset.ROWTYPE_NORMAL)
	// 																 || (comSys.transNullToEmpty(승인_담당사번) != '')
	// 																 || (getRowType(currow) == Dataset.ROWTYPE_INSERT)
	// 																 || (신청및승인상태 == '05' && gv_orgAuthCode != '00')) ? 'none' : 'combo') 
	// 																 
	// 																 : 'none'"	
	
	/******승인상태 끝******/
	

	
	/******출력 버튼 시작******///(특이케이스라 따로 뺴놈)
	cellIdx = exGrid00.getBindCellIndex("body","신청및승인상태");
	
	exGrid00.setCellProperty( "Body"
							  , cellIdx+1
							  , "displaytype"
							  , "expr:"
							   +"신청및승인상태 == '04'"
							   +"&&"
							   +"comSys.transNullToEmpty(승인_담당사번) != ''"
							   +"&&"
							   +"comSys.transNullToEmpty(발행여부) == 'F'"
// 							   +"&&"
// 							   +"comSys.transNullToEmpty(증명서종류) != 'C104')"
// 							   +"&&"
// 							   +"((gv_orgAuthCode == '00') || (fv_CD_RESPONSIBILITIES == '00024'))"
							   +"? 'button' : 'normal'");
	
	exGrid00.setCellProperty( "Body"
							  , cellIdx+1
							  , "edittype"
							  , "expr:"
							   +"신청및승인상태 == '04'"
							   +"&&"
							   +"comSys.transNullToEmpty(승인_담당사번) != ''"
							   +"&&"
							   +"comSys.transNullToEmpty(발행여부) == 'F'"
// 							   +"&&"
// 							   +"comSys.transNullToEmpty(증명서종류) != 'C104')"
// 							   +"&&"
// 							   +"((gv_orgAuthCode == '00') || (fv_CD_RESPONSIBILITIES == '00024'))"
							   +"? 'button' : 'none'");
	
	exGrid00.setCellProperty( "Body"
							  , cellIdx+1
							  , "text"
							  , "expr:"
							   +"신청및승인상태 == '04'"
							   +"&&"
							   +"comSys.transNullToEmpty(승인_담당사번) != ''"
							   +"&&"
							   +"comSys.transNullToEmpty(발행여부) == 'F'"
// 							   +"&&"
// 							   +"comSys.transNullToEmpty(증명서종류) != 'C104')"
// 							   +"&&"
// 							   +"((gv_orgAuthCode == '00') || (fv_CD_RESPONSIBILITIES == '00024'))"
							   +"? '출력' : ''");
	/******출력 버튼 시작******/
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_info, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_info, "사원코드", "사원명");
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow			= ds_list.rowposition;
	var choiceRow 		= ds_list.getRowType(cRow);
	var tooltip 		= obj.getCellProperty("body",e.col,"tooltiptext");
	var sGetData 		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"신청및승인상태"));
	var ApprovalSawon	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"승인_담당사번"));
	var IssuingYN 		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발행여부"));
	
	var IssuedSawonCd		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상사번"));
	var IssuedSawonNm		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상성명"));
	var IssuedSawonBelong	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상자소속"));
	//var IssuedSawonRank		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"발급대상직책"));
	var IssuedSawoncertificateNm	= comSys.transNullToEmpty(ds_list.getColumn(cRow,"증명서명"));
	var certificateGbn		= comSys.transNullToEmpty(ds_list.getColumn(cRow,"증명서종류"));
	
	
	if((tooltip == "사원찾기" && choiceRow == Dataset.ROWTYPE_INSERT && sGetData != "04" && programID != "MN0101025") || 
	   (tooltip == "사원찾기" &&choiceRow == Dataset.ROWTYPE_INSERT && sGetData == "04" )) { //My메가 > 마이페이지 > 증명서신청발급
		fn_schSawon("G", ds_list, "", "");
	}
	
	if (tooltip == "출력"  && ApprovalSawon != "" && IssuingYN == "F" ) {//&& certificateGbn != "C104"
		if(comSys.showMsg(	"■ 발급대상자코드    : [ "   + IssuedSawonCd			+" ]\r\n\r\n"
						   +"■ 발급대상자명       : [ "  + IssuedSawonNm			+" ]\r\n\r\n"
						   //+"■ 발급대상자직책    : [ "   + IssuedSawonRank			+" ]\r\n\r\n"
						   +"■ 발급대상자소속    : [ "   + IssuedSawonBelong		+" ]\r\n\r\n"
						   +"■ 증명서명             : [ "+ IssuedSawoncertificateNm+" ]\r\n\r\n"
						   +"출력을 하시겠습니까?"									+"\r\n\r\n"
						   +"※ 출력 후 자동저장 됩니다.", "Q")){ 
			fn_ReportOutput(); //리포트출력
		} else {
			ds_list.setColumn(cRow,"발행여부","F");
		}
	}
	
	//승인건 중 이미 발행 된것 재출력 할수 있도록 미발행 처리 (2020.07.10 손혜진 추가)
	if(tooltip == "재출력승인" && (gv_orgAuthCode == '00' || gv_orgAuthCode == '01') && sGetData == "04" && IssuingYN == "T"){
		ds_list.setColumn(cRow,"발행여부","F");
		fn_afterPrint();
	}
}

// 값변경 되면
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if (e.columnid == "발급대상사번") {
		obj.setColumn(obj.rowposition, "증명서종류","");
	}
	
	if (e.columnid == "증명서종류") {
	
		if(e.oldvalue == "C104"){
			ds_list.setColumn(e.row,"신청및승인상태","00");
		}
		
		if (e.oldvalue == "C102" || e.oldvalue == "C103" || e.oldvalue == "C101" ) { // C102 : 해촉증명서, C103 : 경력증명서(현재), C101 : 재직증명서
			
			comSys.showMsg("재직·해촉증명서/경력증명서(현재)에서 증명서 종류 변경시 사원정보가 초기화됩니다.","I");
			ds_list.setColumn(ds_list.rowposition, '발급대상입사일자',fv_SawonSDate);
			ds_list.setColumn(ds_list.rowposition, '발급대상퇴사일자',fv_SawonEDate);
			fv_SawonEDate = null;
			fv_SawonSDate = null;
// 			ds_list.deleteRow(ds_list.rowposition);
// 			var idx =ds_list.addRow();
// 			ds_list.setColumn(idx,"신청일자",fv_sDate);
 			return;
		}
		
		if (e.newvalue == "C102" || e.newvalue == "C103") { // C102 : 해촉증명서, C103 : 경력증명서(현재)
			exGrid00.setFocus();
			var cellIdx = exGrid00.getBindCellIndex("body","발급대상입사일자");
			exGrid00.setCellPos(cellIdx); //특정 cell을 
			//exGrid00.showEditor(true); //Edit Mode로 변경 
		}
		
		if (e.newvalue == "C108") {
			obj.setColumn(obj.rowposition, "발급용도","협회말소용");
			obj.setColumn(obj.rowposition, "발급수신처","보험협회제출");
		} else {
			obj.setColumn(obj.rowposition, "발급용도","");
			obj.setColumn(obj.rowposition, "발급수신처","");
		}
		
	}
}

//복사하기
function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}
}

//증명서 선택 안하고 발급용도 OR 제출처 OR 비고 입력시
function exGrid00_ontextchanged(obj:Grid, e:GridEditTextChangedEventInfo)
{
	var tooltip 		= obj.getCellProperty("body",e.col,"tooltiptext");
	var certificateNM = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "증명서종류"));
	
	if (certificateNM == "" && (tooltip == "발급용도" || tooltip == "제출처" || tooltip == "비고")) {
		
		comSys.showMsg("증명서를 선택해주세요.","I");
		ds_list.setColumn(ds_list.rowposition, "발급용도", "")
		ds_list.setColumn(ds_list.rowposition, "발급수신처", "")
		ds_list.setColumn(ds_list.rowposition, "비고", "")
		exGrid00.setFocus();
		var cellIdx = exGrid00.getBindCellIndex("body","증명서종류");
		exGrid00.setCellPos(cellIdx); //특정 cell을 
 		return;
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
					div_search.edt_FPcd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_FPnm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}



function exGrid00_ondropdown(obj:Grid, e:GridEditEventInfo)
{
	
}
