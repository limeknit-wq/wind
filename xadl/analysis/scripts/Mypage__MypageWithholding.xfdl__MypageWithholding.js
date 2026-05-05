/********************************************************************************
 * Name			: MypageWithholding.xfdl
 * Title		: FC소득신고리스트
 * Desc			: FC소득신고리스트
 * 작성자		: 박지영
 * 작성일		: 2020.03.09
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var FV_EMP_CODE = application.gds_userInfo.getColumn(0,"사원코드");
var FV_EMP_NAME = application.gds_userInfo.getColumn(0,"사원명");
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");

var fv_NO_EMP      			= gv_userId;	 // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  			= gv_userName;	 // comSys.getUserInfo("NM_KORNAME");

var FV_PUBLISHYN = ""; // 발행여부
var today = Base.date.getDate();
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	var FV_mmuid = parent.pv_menuId;
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var Jan = today.substr(0,4)+"0101";
	// 기본일자설정, 해당년도의 01월 ~ 당월까지
	div_search.cp_periodMonthCal.setData([Jan,today]);
	/*
	// 로그인사원 기본설정
	if (FV_mmuid =='MN0101024'){  // mypage > 원천징수영수증출력 
		div_search.edt_SawonCd.value = FV_EMP_CODE;
		div_search.edt_SawonNm.value = FV_EMP_NAME;
		div_search.cp_periodMonthCal.setData([Jan,today]);
		
		div_search.edt_SawonCd.enable=false;
		div_search.edt_SawonNm.enable=false;
		div_search.btn_FPsc.visible = false;
		div_search.btn_reset.visible = false;
		
// 		div_search.sta_dept00.visible = true;
// 		div_search.cp_yearCal.visible = true;
		div_search.btn_resPrint.visible = true;
		exGrid00.setCellProperty( "Body", 6, "edittype", "none");
		exGrid00.setCellProperty( "Body", 7, "edittype", "none");
		exGrid00.setCellProperty( "Body", 8, "edittype", "none");
		exGrid00.setCellProperty( "Body", 9, "edittype", "none");
		exGrid00.setCellProperty( "Body", 10, "edittype", "none");
    } else {
		div_search.edt_SawonCd.value = '';
		div_search.edt_SawonNm.value = '';
		//div_search.cp_periodMonthCal.setData([gv_LastMonth,FV_TO_DAY]);
		div_search.cp_periodMonthCal.setData([Jan,today]);
// 		div_search.sta_dept00.visible = false;
// 		div_search.cp_yearCal.visible = false;
		div_search.btn_resPrint.visible = false;
		exGrid00.setCellProperty( "Body", 6, "edittype", "date");
		exGrid00.setCellProperty( "Body", 7, "edittype", "text");
		exGrid00.setCellProperty( "Body", 8, "edittype", "text");
		exGrid00.setCellProperty( "Body", 9, "edittype", "text");
		exGrid00.setCellProperty( "Body", 10, "edittype", "text");
    }*/
   
	
// 	// 상위권한자만 사원검색 허용
 	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
  		div_search.btn_FPsc.enable = true;
  		div_search.btn_reset.enable = true;
  	} else {
  		div_search.btn_FPsc.enable = false;
 		div_search.btn_reset.enable = false;
 		div_search.edt_SawonNm.enable = false; // 2025.06.02 추가 : FC 권한 제어
 		div_search.edt_SawonCd.value = FV_EMP_CODE;
		div_search.edt_SawonNm.value = FV_EMP_NAME;
  	}
  	
  	if (parent.pv_menuId =='MN0101024'){ // mypage에서 호출시
		ds_input.setColumn(0,"구분","LIST_ALL");
		ds_input.setColumn(0,"사원명",FV_EMP_NAME);
		ds_input.setColumn(0,"사원코드",FV_EMP_CODE);
		div_search.edt_SawonNm.enable = false;
		div_search.btn_FPsc.enable = false;
		div_search.btn_reset.enable = false;
    }

 // 		div_search.btn_FPsc.visible = false;
// 		div_search.btn_reset.visible = false;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
*/
function fn_search(){
    var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
    var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	
	if (sDateS.substr(0,4) != sDateE.substr(0,4)) {
		comSys.showMsg("귀속년도가 다르면 조회할수 없습니다.","I")
		return;
	}
	
// 	trace(toNumber(sDateS.substr(4,2)));
// 	trace(toNumber(sDateE.substr(4,2)));
// 	trace(toNumber(sDateS.substr(4,2)) - toNumber(sDateE.substr(4,2)));
	
	if (toNumber(sDateS.substr(4,2)) > toNumber(sDateE.substr(4,2))) {
		comSys.showMsg("from date 보다 to date가 작을수 없습니다","I");
		return;
	}
	
	if (toNumber(sDateE.substr(4,2)) - toNumber(sDateS.substr(4,2)) < -13) {
		comSys.showMsg("귀속년월은 1년 이내만 조회 가능합니다.","I");
		return;
	}
	

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "시작년월", sDateS);
	ds_input.setColumn(0, "종료년월", sDateE);
	ds_input.setColumn(0, "사원코드", sawonCD);
	
       
	if (parent.pv_menuId =='MN0101024'){ // mypage에서 호출시
       ds_input.setColumn(0,"구분","LIST_ALL");
       
    }  
    else {
       ds_input.setColumn(0,"구분","LIST");
    }
    
    fsp_clear();
	fsp_addSearch("pay:PremiumSaupList_list_s", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"" // args
		,"fn_afterSearch"
		,true
	);
}

 /**
 * 원청징수용(정보) 리포트조회
 */
function fn_certificateSearch()
{
	var fromTo = div_search.cp_periodMonthCal.getData(); // 조회기간
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
	var empCode = comSys.transNullToEmpty(div_search.edt_SawonCd.value); // 사원코드
	var empName = comSys.transNullToEmpty(div_search.edt_SawonNm.value); // 사원명
	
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

 /**
 * 원청징수용(내역) 리포트조회
 */
function fn_certificateSearch2()
{
	var fromTo = div_search.cp_periodMonthCal.getData(); // 조회기간
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
	var empCode = comSys.transNullToEmpty(div_search.edt_SawonCd.value); // 사원코드
	var empName = comSys.transNullToEmpty(div_search.edt_SawonNm.value); // 사원명
	
	fsp_clear();
	fsp_addSearch("pay:PremiumSaupList_list_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_report3=ds_output"	// outDs
		,"구분=REPORT_LIST 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode// args 
		,"fn_afterSearch_report"
		,true
		);
}

function fn_afterSearch_report(ErrorCode, ErrorMsg)
{
	var args = { popJrfName:"인사_원천징수증명서"
				 ,popArgs:""
				 ,popTitle:"사업소득원청징수영수증 출력"
				 ,popDataList: [ds_report2, ds_report3]
				 ,popCnt:0 //여러건 출력아니면 : 0
				 ,popJrfGbn:"C104"
				 ,gwisogStartDate:""
				 ,gwisogEndDate:""
				 ,issuedSawonCD:""
				 ,issuedSawonNM:""
				 ,screenGbn:"FC소득신고출력"
				};

	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
// 	
// 	ds_report2.clearData(); // 리포트 팝업 후 데이터셋 클리어
// 	ds_report3.clearData(); // 리포트 팝업 후 데이터셋 클리어
// 	
	if(rtn == 0) { //성공		
		FV_PUBLISHYN = "T";
		fn_afterPrint();//발행여부 저장
	} else {
		FV_PUBLISHYN = "F";
	}
}


/**
* 출력시 저장
*/
function fn_afterPrint(){
	
	var nRow = ds_record.addRow();
	var fromTo = div_search.cp_periodMonthCal.getData(); // 조회기간
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
	var empCode = comSys.transNullToEmpty(div_search.edt_SawonCd.value); // 사원코드
	
	ds_record.setColumn(nRow, "증명서종류"		, "C104");
	ds_record.setColumn(nRow, "신청일자"		, today);
	ds_record.setColumn(nRow, "신청자사번"		, fv_NO_EMP);
	ds_record.setColumn(nRow, "발급대상사번"	, empCode);
	ds_record.setColumn(nRow, "발급대상성명"	, "");
	ds_record.setColumn(nRow, "발급대상주민번호", "");
	ds_record.setColumn(nRow, "발급대상직책"	, "");
	ds_record.setColumn(nRow, "발급대상입사일자", "");
	ds_record.setColumn(nRow, "발급대상주소"	, "");
	ds_record.setColumn(nRow, "발급대상퇴사일자", "");
	ds_record.setColumn(nRow, "발급용도"		, "");
	ds_record.setColumn(nRow, "발급수신처"		, "");
	ds_record.setColumn(nRow, "신청및승인상태"	, "04");
	ds_record.setColumn(nRow, "승인_담당사번"	, fv_NO_EMP);
	ds_record.setColumn(nRow, "승인일자"		, today);
	ds_record.setColumn(nRow, "발행여부"		, FV_PUBLISHYN);
	ds_record.setColumn(nRow, "발행일자"		, today);
	ds_record.setColumn(nRow, "비고"			, "MY메가 본인 직접출력");
	ds_record.setColumn(nRow, "삭제여부"		, "F");
	ds_record.setColumn(nRow, "삭제자사번"		, "");
	ds_record.setColumn(nRow, "귀속시작년월"	, sDateS);	
	ds_record.setColumn(nRow, "귀속종료년월"	, sDateE);	
	
	fsp_clear();
	fsp_addSave(
		"10.metlife/insaorg:CertificateIssuePgm_NEW_i"	// insert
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
		,"ds_input=ds_record:U"	// inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave"
		,false
	)
}

function fn_save(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
    
	//밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "pay:PremiumSaupList_list_u"	// update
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
			,""	// args 
			,"fn_afterSave_1"
			,false
		);
	}
}



 /**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) 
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
		comSys.showMsg("출력을 실패하였습니다.","E"); 
	} else {
		comSys.showMsg("출력을 성공하였습니다.", "I");
		fn_search();
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave_1(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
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


/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 영수증출력
*/
function div_search_btn_resPrint_onclick(obj:Button,  e:ClickEventInfo)
{
	var fromTo = div_search.cp_periodMonthCal.getData(); // 조회기간
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
	var empCode = comSys.transNullToEmpty(div_search.edt_SawonCd.value); // 사원코드
	var empName = comSys.transNullToEmpty(div_search.edt_SawonNm.value); // 사원명
	
	if (ds_list.rowcount == 0) {
		comSys.showMsg("조회된 데이터가 없습니다.","I");
		return false;	
	}

	if (empCode == "") {
	   comSys.showMsg("사원을 선택하세요.","I");
	   div_search.edt_SawonCd.setFocus();
	   return false;
	}
	
	if (sDateS.substr(0,4) != sDateE.substr(0,4)) {
		comSys.showMsg("귀속년 FROM ~TO 다르면 출력할수 없습니다..","Q")
		return false;
	}
	
// 	trace("@@@@"+empCode);
// 	trace("@@@@"+fromTo[0]);
// 	trace("@@@@"+fromTo[1]);
	
	if(comSys.showMsg(  "■ 발급대상자명  : [ "  + empName			+" ]\r\n\r\n"
					   +"■ 증명서명        : [ 원천징수영수증 ]\r\n\r\n"
					   +"출력을 하시겠습니까?"									+"\r\n\r\n"
					   +"※ 프린터출력 후 이력이 자동저장 됩니다.", "Q")){ 
							
							fn_certificateSearch();
// 						if(rtn == 0) { //성공		
// 							fn_afterPrint(empCode, fromTo[0], fromTo[0], selectYear);
// 						}	
	}	
}

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) 
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
	  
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
					div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}

