/********************************************************************************
 * Name			: SawonDeskDutyListF.xfdl
 * Title		: 내근자현황조회
 * Desc			: 내근자현황조회 - 엑셀출력용
 * 작성자		: 오종민
 * 작성일		: 2018.02.12
 * 변경사항		: 2019.01.17 김정기 - METLIFE업무에 맞게 변경
 
	2020.05.08 손혜진 - 휴가구분 복리 -> 정기 명칭 변경 및 기본급관리탭 삭제 / 전체적으로 소스 정리
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

 var fv_sCdDept = "";
 var fv_deptLevel = 5;
 var fv_deptCode  = '0000000000'; // 회사전체..코드

// 로그인 사원정보 가져오기
var fv_NO_EMP		= comSys.getUserInfo("NO_EMP");

var fv_sCdDept		= "";
var fv_reTire		= "";
 
// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

var today = Base.date.getDate(); //현재일자

var scSave;
var ROW = 0;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//특정사용자만 화면 사용 가능함
	//if ((gv_userId != '000365' && gv_userId != 'ADMIN')){
	//	comSys.showMsg("이 화면은 특정사용자만 사용가능합니다.","I");
	//	parent.close();
	//	return;
	//}
	
	// 	// 조회 조건 날짜 셋팅
	// 	var today = Base.date.getDate();
	// 	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData(["20000101", today]);

	// 공통코드 설정
	var param = [
		{code:"IS10", dsName:"ds_IS10"	 , selecttype:"A", targetObj:div_search.cbo_cdJobres, edit:false} // 직책
		,{code:"HU202", dsName:"HU202", selecttype:"A", notCd:["001","002","003","004"], targetObj:div_search.Combo01, edit:false} //재직구분
		,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드", edit:false} // 직급
		,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid01,bindcolumn:"직책코드", edit:false} // 직급
		,{code:"SY05", dsName:"SY05", selecttype:"A", targetObj:div_search.Combo00, edit:false} //형태
		,{code:"SY04", dsName:"ds_SY04_3", selecttype:"A", targetObj:div_search.Combo02, edit:false}//직군
		,{code:"SY05", dsName:"ds_SY05_2", targetObj:exGrid00,bindcolumn:"형태", edit:false}
		,{code:"SY04", dsName:"ds_SY04_2", targetObj:exGrid00,bindcolumn:"직군코드", edit:false}
		,{code:"SY05", dsName:"ds_SY05_2", targetObj:exGrid01,bindcolumn:"형태", edit:false}
		,{code:"SY04", dsName:"ds_SY04_2", targetObj:exGrid01,bindcolumn:"직군코드", edit:false}
		,{code:"IS10", dsName:"ds_IS10_3", selecttype:"", inCd:["A12","A14","A15","A17","A18"], targetObj:Tab00.tpg_innerDT.cbo_promotion}
		,{code:"SY04", dsName:"ds_SY04"	 , selecttype:"", targetObj:Tab00.tpg_innerDT.cbo_job} 			
		,{code:"SY05", dsName:"ds_SY05"	 , selecttype:"", targetObj:Tab00.tpg_innerDT.cbo_servedStatus} 	

// 		,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드",edit:false} // 직급..
// 		,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid01,bindcolumn:"직책코드",edit:false} // 직급..

 		,{code:"HU130", dsName:"ds_HU130",  targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"승인상태", edit:false}
 		,{code:"HU58" , dsName:"ds_HU58_2" ,  targetObj:exGrid00,bindcolumn:"장애인구분", edit:false}
 		,{code:"HU283", dsName:"ds_HU283",  targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"휴가구분", edit:false}
		
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	//권한가져오기
    fnc_getComboData();
	
	div_search.Combo01.index = 1;//재직구분 "재직으로설정"
	
	ds_input.setColumn(0, "내근여부", "T");
	ds_input.setColumn(0, "사대보험가입여부", "F");
	ds_input.setColumn(0, "장애인여부", "F");
	ds_input.setColumn(0, "고용촉진대상자여부", "F");
	
	 
// // // // // 	if (today <= "20191231") { //2019 연차계산 못하게 막음 
// // // // // 		div_search.cp_monthCal.enable = false;
// // // // // 		div_search.btn_calcHoliday.enable = false;
// // // // // 		div_search.btn_createHoliday.enable = false;
// // // // // 	}
// // // // // 	// 밸리데이션 설정
// // // // // 	Tab00.tabpage1.exGrid00.valid = "연차사용일자|required^연차구분|required";
	
	// 연차 --------------------------------------------------
	// 밸리데이션 설정
	
	// onrowposchanged 이벤트 등록, 건수표현
	ds_holidayHis.onrowposchanged.addHandler(function(obj){
        Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	});
	// --------------------------------------------------------------
	
	// 인사이동 --------------------------------------------------
	// 밸리데이션 설정
	Tab00.tpg_changeOrg.exGrid00.valid = [
        "인사발령일자|required"
        ,"내용|required"
        ,"발령전_지점명|required"
        ,"발령후_지점명|required"
	].join("^");
	
	// onrowposchanged 이벤트 등록, 건수표현
	ds_changeOrg.onrowposchanged.addHandler(function(obj){
        Tab00.tpg_changeOrg.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	});
	// --------------------------------------------------------------

	// 급여관리 --------------------------------------------------
	// 밸리데이션 설정
	Tab00.tpg_pay.exGrid00.valid = [
        "근로계약시작일자|required"
        ,"근로계약종료일자|required"
        ,"급여|required"
        ,"갱신일자|required"
	].join("^");
	
	// onrowposchanged 이벤트 등록, 건수표현
	ds_pay.onrowposchanged.addHandler(function(obj){
        Tab00.tpg_pay.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	});

	// 기본급관리 --------------------------------------------------
	// 밸리데이션 설정
	Tab00.tpg_hyujig.exGrid00.valid = [
        "사원코드|required"
        ,"휴직시작일자|required"
        ,"휴직종료일자|required"
	].join("^");
	
	// onrowposchanged 이벤트 등록, 건수표현
	ds_hyujig.onrowposchanged.addHandler(function(obj){
        Tab00.tpg_hyujig.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	});
	// --------------------------------------------------------------
	
	 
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
	
	exGrid00.clear();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sawonCD		= div_search.edt_nmKorname02.value; //사원코드
	var sawonNM		= div_search.edt_nmKorname01.value; //사원명
	var servedGbn	= div_search.cbo_cdJobres.value;	//직급
	var rankGbn		= div_search.Combo01.value;			//재직구분,위해촉구분
	var innerYN		= div_search.chk_deskDutyYN.value;	//내근여부
	var insuranceYN	= div_search.chk_insureYN.value;	//사대보험가입여부
	var employYN	= div_search.chk_hireYN.value;		//고용촉진대상자여부
	var nDayOffYear	= div_search.cp_yearCal.getData();	//연차기준년
	var nSDate		= div_search.cp_periodCal.getData()[0]; //시작일자
	var nEDate		= div_search.cp_periodCal.getData()[1]; //종료일자
	var shape		= div_search.Combo00.value; //형태
	var job			= div_search.Combo02.value; //직군
	
	ds_input.setColumn(0, "점포코드"			, sCd_Dept);
	ds_input.setColumn(0, "사원코드"			, sawonCD);
	ds_input.setColumn(0, "사원명"				, sawonNM);
	ds_input.setColumn(0, "직책코드"			, servedGbn);
	ds_input.setColumn(0, "위해촉구분"			, rankGbn);
	ds_input.setColumn(0, "내근여부"			, innerYN);
	ds_input.setColumn(0, "사대보험가입여부"	, insuranceYN);
	ds_input.setColumn(0, "고용촉진대상자여부"	, employYN);
	ds_input.setColumn(0, "연차기준년도"		, nDayOffYear);
	ds_input.setColumn(0, "조회구분"			, "");
	ds_input.setColumn(0, "시작일자"			, nSDate);
	ds_input.setColumn(0, "종료일자"			, nEDate);
	ds_input.setColumn(0, "형태"				, shape);
	ds_input.setColumn(0, "직군"				, job);
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_s", false);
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
 * 저장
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
			""									// insert
			, "insaorg:SawonDeskDutyListF_u"	// update
			, ""								// delete
			, ""								// flag column 명
			, ""								// key sql id
			, 0									// key 증가 값
			, ""
			, 0 
			, "N"								// 실행타입
		);

		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"				// inDs
			, ""								// outDs
			, "등록사원코드=" + gv_userId		// args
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
 * 엑셀
 */
function fn_excel() {
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '내근자현황'; // 파일명
	
	if(ds_list.rowcount < 5000) {
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
			comSys.exportExcel2(exGrid01, sFileName, sSheetName, false);
		}	
	} else {
		if(comSys.showMsg("[CSV]파일로 내문서 폴더에 내보내기를 진행하시겠습니까?\n\n[취소버튼] 선택시 [엑셀파일] 로 내보냅니다.","Q")) { 
			excel_down_csv("사원리스트_전체", exGrid01);		  
		} else {
			comSys.exportExcel2(exGrid01, "", "사원리스트_전체", false);
		}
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
					,"fn_afterGetComboData" //---- 콜백
					,true);
					
}


/**
 * 휴가TAB 조회
**/
function fn_holidayHis() {

	ds_holidayHis.clearData();

	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();

	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_detail_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "" // inDs
		, "ds_holidayHis=ds_holidayHis"
		, "사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA"// args 
		, "fn_afterDetailSearch"
		, true
		, false							//로딩표시
 		, false							//비동기화
 		, "holidayHis"
	);
}

/**
 * 인사이동TAB 조회
**/
function fn_changeOrg() {

	ds_changeOrg.clearData();

	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();

	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_detail_changeOrg_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "" // inDs
		, "ds_changeOrg=ds_changeOrg"
		, "사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA"// args 
		, "fn_afterDetailSearch"
		, true
		, false							//로딩표시
 		, false							//비동기화
 		, "changeOrg"
	);
}

/**
 * 급여관리TAB 조회
**/
function fn_pay() {

	ds_pay.clearData();

	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();

	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_detail_pay_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "" // inDs
		, "ds_pay=ds_pay"
		, "사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA"// args 
		, "fn_afterDetailSearch"
		, true
		, false							//로딩표시
 		, false							//비동기화
 		, "pay"
	);
}

/**
 * 내근상세정보TAB 조회
**/
function fn_innerDT() {

	ds_innerDT.clearData();

	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();

	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_InnerDT_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "" // inDs
		, "ds_innerDT=ds_innerDT"
		, "사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA"// args 
		, "fn_afterDetailSearch"
		, true
		, false							//로딩표시
 		, false							//비동기화
 		, "innerDT"
	);
}



/**
 * 휴직관리TAB 조회
**/
function fn_hyujig() {

	ds_hyujig.clearData();

	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();

	fsp_clear();
	fsp_addSearch("insaorg:SawonDeskDutyListF_detail_ds_hyujig_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "" // inDs
		, "ds_hyujig=ds_hyujig"
		, "사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA"// args 
		, "fn_afterDetailSearch"
		, true
		, false							//로딩표시
 		, false							//비동기화
 		, "hyujig"
	);
}

/**
 * 첨부파일목록TAB 조회
**/
function fn_file() {

	ds_file.clearData();
	
	Tab00.tpg_upload.cp_multiFileUpDown_newFP_file00.fn_init();

	var nRow		= ds_list.rowposition;
	var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
	var nDayOffYear	= div_search.cp_yearCal.getData();

	fsp_clear();
	fsp_addSearch("insaorg:FpNewDocumentPop_p01_getFiles", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "" // inDs
		, "ds_file=ds_output"
		, "사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA"// args 
		, "fn_afterDetailSearch"
		, true
		, false							//로딩표시
 		, false							//비동기화
 		, "file"
	);
}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	Display_Message("", false);
	ds_list.rowposition = ROW;

	ds_list.updatecontrol = true;
}

/**
 * 연차 조회 콜백
 */
function fn_afterDetailSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(ErrorCode > 0) {
		if(TrId == "--") {
			comSys.showMsg("회원코드 조회 중 에러발생.", "W", [""]);
		} else {
			comSys.showMsg("E0001", "W", [""]);    // 자료 조회 시 오류가 발생했습니다.
		}
	} else {
		switch(TrId) {
			case "innerDT" :
				var sawonCD 			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원코드"));
				var sawonNM 			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원명"));
				var sawonIdNum 			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "주민번호"));
				var nowPostalCD 		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "현주소우편번호"));
				var nowAddrs1 			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "현주소1"));
				var nowAddrs2 			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "현주소2"));
				var sawonPhone			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "휴대폰"));
				var sawonEmploymentDate = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "입사일자"));
				var sawonRetirementDate = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "퇴직일자"));
				var joinGbn				= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "입사구분"));
				var email				= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "이메일"));
				
				if (ds_innerDT.rowcount == 0) {
					
					var nRow = ds_innerDT.addRow();	
					
					ds_innerDT.setColumn(nRow, "사원코드"			,sawonCD);
					ds_innerDT.setColumn(nRow, "사원명"				,sawonNM);
					ds_innerDT.setColumn(nRow, "주민번호"			,sawonIdNum);
					ds_innerDT.setColumn(nRow, "현주소우편번호"		,nowPostalCD);
					ds_innerDT.setColumn(nRow, "현주소1"			,nowAddrs1);
					ds_innerDT.setColumn(nRow, "현주소2"			,nowAddrs2);
					ds_innerDT.setColumn(nRow, "휴대폰"				,sawonPhone);
					ds_innerDT.setColumn(nRow, "입사일자"			,sawonEmploymentDate);
					ds_innerDT.setColumn(nRow, "퇴직일자"			,sawonRetirementDate);
					ds_innerDT.setColumn(nRow, "입사구분"			,joinGbn);
					ds_innerDT.setColumn(nRow, "이메일"				,email);
				}
				break;
			case "holidayHis" :
				break;
			case "changeOrg" :
				break;
			case "pay" :
				break;
			case "hyujig" :
				break;
			case "file" :
				break;
		}
	}		
}

/**
 * 연차자동계산 콜백
 */
function fn_afterCreateSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	Display_Message("", false);
	
	ds_list.updatecontrol = false;
	
	comSys.showMsg("연차자동계산 후 [ 자동계산저장 ]은 필수입니다.", "I");
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setRowType(i, 4);
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// // // // // /**
// // // // //  * 연차 저장 콜백
// // // // //  */
// // // // // function fn_afterDetailSave(ErrorCode, ErrorMsg) {
// // // // // 	if(ErrorCode > 0) {
// // // // // 		comSys.showMsg("E0002", "W", ["저장"]);
// // // // // 	} else {
// // // // // 		comSys.showMsg("I0004", "I");
// // // // // 		fn_search();
// // // // // 	}
// // // // // }

/**
 * Tab 저장 시 콜백
*/
function fn_saveTabCallback(ErrorCode, ErrorMsg, trId) {
	
	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		if (trId == "tr_innerDT") {
			fn_search();
			fn_innerDT();
		} else if (trId == "tr_changeOrg") {
			ROW = ds_list.rowposition;
			//fn_search();
			fn_changeOrg();
		} else if (trId == "tr_pay") {
			ROW = ds_list.rowposition;
			fn_search();
			fn_pay();
		} else if (trId == "tr_hyujig") {
			ROW = ds_list.rowposition;
			fn_hyujig();
		}
	}
}

function fn_afterGetComboData(ErrorCode, ErrorMsg, trId) {

	ds_syAuth.filter("권한코드 == '00001' || 권한코드 == '00005' || 권한코드 == '00008'");
	
	//fn_search();

}

/**
* 파일저장 콜백
**/
function fn_afterSaveFile2(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("File ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
        fn_checkChange('Done');
    }
}

// // // // // function fn_afterSaveFile(ErrorCode, ErrorMsg)
// // // // // {
// // // // // 	if(ErrorCode <> 0 )
// // // // //     {
// // // // //         comSys.showMsg("E0002","E",["저장"]); 
// // // // //         reloadAfterSave = false;
// // // // //         trace("File ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
// // // // //     }
// // // // // }
// // // // // 
// // // // // function fn_afterSaveFile2(ErrorCode, ErrorMsg)
// // // // // {
// // // // // 	if(ErrorCode <> 0 )
// // // // //     {
// // // // //         comSys.showMsg("E0002","E",["저장"]); 
// // // // //         reloadAfterSave = false;
// // // // //         trace("File ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
// // // // //     } else {
// // // // // 		comSys.showMsg("I0004", "I");
// // // // //     }
// // // // // }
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


// 작업진행시 진행상태 Display
function Display_Message(MSG, GBN) {
	Div90000.text = MSG;
	Div90000.visible = GBN;
}

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName, dsNam) {
	// ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName + ".csv";
    
    var csvdata = "";
	
	// Head추가
	var nCount = dsNam.getCellCount("Head");
	
	for(var i = 0; i < nCount; i++) {
		csvdata = csvdata + "\"" + dsNam.getCellText(-1, i) + "\"";
		
		if(i != nCount - 1) {
			csvdata = csvdata + ",";
		}
	}
	
	// body추가
	csvdata = csvdata + "\n" + dsNam.getCsvData();
	
	// Summary추가
	nCount = dsNam.getCellCount("Summary");
	
	if(nCount > 0) {
		csvdata = csvdata + "\n";
	}
	
 	for(var i = 0; i < nCount; i++) {
 		csvdata = csvdata + "\"" + dsNam.getCellText(-2, i) + "\"";
 		
 		if(i != nCount - 1) {
			csvdata = csvdata + ",";
 		}
 	}

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------
 	var fdlg = new FileDialog;    
    var virtualFile = fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;   
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(csvdata);
	vfile.close();
}


/**
 * 해당 탭의 벼야지고 있는 탭패이지 객체 반환
 * @param obj {Tab} 탭패이지를 찾을 Tab객체
 * @return 현재 선택된 탭패이지 객체
*/
function fn_getActiveTabPage(obj:Tab){
    return obj.components[obj.tabindex];
}

// ds_list의 사원선택여부 체크
function fn_isMaster(){
    return (comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"사원코드")) == "") ? false : true;
}

//================ 파일 업로드 시작 =====================
/**
 * 신규로 파일업로드가 발생하는지 여부 체크
**/
function fn_chkFileUpload()
{
    var nCnt = 0;
    var bRtn = false;
    for(var i=0; i<ds_file.rowcount; i++)
    {
        if(ds_file.getRowType(i) == Dataset.ROWTYPE_INSERT)
        {
            nCnt++;
        }
    }
    
    bRtn = (nCnt > 0) ? true : false;
    
    return bRtn;
}

function fnc_Upload(saCode,gbnCode,regSaCode){

	var arrVFile = null; //초기화
	arrVFile = new Array();
	var objVirtualFile;  
	var strFileNm;	
	var cnt = 0;
	
	if (ds_file.rowcount ==0 ){ 	        
		alert(" 저장할 파일이 없습니다."); 	
		
		return; 
	}

	if(ds_file.rowcount > 0 && ds_file.getCaseCount("CHK==true")<1){
		alert("파일 선택이 되지 않았습니다.");
		return; 
	}

	var objHttpObject = new HttpObject();
	objHttpObject.onload.setHandler(gfn_httpObject_onload);
	
	for(var i=0; i<ds_file.rowcount; i++)
	{
		if( ds_file.getColumn(i,"CHK") == true)
		{ 
		var nRowType = ds_file.getRowType(i);
		//trace("RowType==>"+nRowType);
	      if (nRowType > 1){  // 추가되거나 수정된건만...
			objVirtualFile = new VirtualFile(); 
			strFileNm = ds_file.getColumn(i,"FILE_URL")
			
			//파일의 경로가 "내문서" 폴더인지를 체크하여 분기 처리함. 
			if( strFileNm.indexOf(system.convertRealPath("%DOCUMENT%")))
			{
				fn_MoveFile(strFileNm); //내문서 경로가 아닌 경우 파일을 내문서내의 temp로 폴더로 복사함.
				strFileNm = system.convertRealPath("%DOCUMENT%")+"temp\\"+ fn_getFileName(strFileNm);
			}			

			objVirtualFile.open(strFileNm, VirtualFile.openRead| VirtualFile.openBinary);
			arrVFile[cnt] = objVirtualFile; //VirtualFile을 배열에 저장함. 
			cnt++;
		  }	
		}	
	}

	if(cnt > 50 ) {
     alert("      최대 업로드 갯수는 50개 입니다.!");
     return false;
    }

// 	Tab00.tpg_upload.ProgressBar00.visible=true;
// 	Tab00.tpg_upload.ProgressBar00.pos = 0;
	
	objHttpObject.onstatus.setHandler(gfn_objHttpObject_onstatus);
	
	if(arrVFile.length > 0 ) {
// 		trace("cmpNam =="+gv_DB);
// 		trace("saCode =="+saCode);
// 		trace("gbnCode =="+gbnCode);
// 		trace("regSaCode =="+regSaCode);
		
		var strPath = gbnCode;
		//var strUrl = "FSPService::FileService/Bo_FileUpload.jsp?upNum="+rtnID+"&cmpNam="+gv_DB+"&PATH="+strPath+"&boardID="+boardID;  
		//var strUrl = "FSPService::FileService/board_fileupload.jsp?upNum="+rtnID+"&cmpNam="+gv_DB+"&PATH="+strPath+"&boardID="+boardID;  
		var strUrl = "FSPService::FILE/multi_fileupload.jsp?cmpNam="+gv_DB+"&saCode="+saCode+"&gbnCode="+gbnCode+"&regSaCode="+regSaCode;
		
		var rtn = objHttpObject.upload(strUrl,FileDialog.LOAD, arrVFile,true);
	    
	    trace("rtn:"+rtn);
	}
	else {
	//  if(mode=='read'){
	//     fnc_saveData(upNum1,'e'); // 게시판 글만 저장시...	
	     return;
	//  }   
	}
	for(var j=0; j<arrVFile.length; j++){	
		arrVFile[j].close(); //VirtualFile을 close처리
	}	
	
}


// 파일업로드후 처리...
function gfn_httpObject_onload(obj:HttpObject, e:HttpObjLoadEventInfo) 
{
	trace("onload >> " + e.errorcode + "/"+ e.errormsg ); 	
		
	if(e.errorcode == 200 || e.errorcode == 0) {		
		//Tab00.tpg_upload.ProgressBar00.pos = 100;
		//ProgressBar00.visible=false;
	} 
		
	if( e.errorcode == 0 ) //업로드 완료
	{
		alert(" 저장 되었습니다."); // 게시판 글만 저장시...	
		//Tab00.tpg_upload.ProgressBar00.visible=false;
		this.parent.Div00.visible = true;
		this.parent.Div01.visible = false;
		this.parent.fn_search();
		var DivID = parent.removeChild(this.name);
		DivID.destroy();
		return false; 
		
	}
	if( e.errorcode == 500 ) //업로드 실패...
	{
		alert("   파일 업로드를 완료하지 못했습니다.! ");
		return false;
	}

	if( e.errormsg == "Success_dwn" ) //다운로드 완료
	{
		alert("download success ");
	}
}


//파일 옮기기 (내문서가 아닐 경우 temp 폴더로 옮김)
function fn_MoveFile(filenm)
{
	fn_ChkFolder();
	
	var DownObj;
	var objExt = new ExtCommon;
	DownObj = objExt.readFile(system.convertRealPath(filenm), "OBJ");
	objExt.writeFile(system.convertRealPath("%DOCUMENT%")+"\\temp\\"+ fn_getFileName(filenm), DownObj);			
}

//내문서경로에 temp폴더 존재여부 체크하여 생성함
function fn_ChkFolder()
{
	var bChk = VirtualFile.isExist(system.convertRealPath("%DOCUMENT%")+"temp\\");	
	if( !bChk )	
		VirtualFile.createDirectory(system.convertRealPath("%DOCUMENT%")+"temp\\",true);
}

//파일명 구하기
function fn_getFileName(strPath){
	var i_idx = strPath.lastIndexOf('\\') + 1;
	var strFileName = "";
	
	if (i_idx > 0) 
		strFileName = strPath.substr(i_idx);

	return strFileName;
}


function gfn_objHttpObject_onstatus(obj:HttpObject, e:HttpObjStatusEventInfo)
{ 
	 
    trace("HttpObject00_onstatus::" + e.status);
	//Tab00.tpg_upload.ProgressBar00.pos = e.status;
	updateWindow();

}

///////  파일 업로드 END ///////////////////////////////////////////////////////////////////////////

/**
* 파일삭제
**/
function fileDelete(sType) {

    //var rtnID = ds_detail.getColumn(0,"IDX");

	if(sType == "A") { 
		//var FileNo = ds_file.getColumn()
		//transaction("Del_All" , "FSPService::MetLife/filedelete.jsp?sNo="+일련번호, "input=ds_file", "", "", "fn_callback2");
 	
	} else {
		var nCnt = ds_file.getCaseCount("CHK == '1'");
		var sChk;
		
		if(nCnt == 0) {
			comSys.showMsg("I0010","I");
			return;
        }
                
//  		for(var i=ds_file.rowcount-1; i > -1; i--) {		
//  			var sChk = ds_file.getColumn(i,"CHK");
//  			var FileNo = ds_file.getColumn(i,"일련번호");
//  			var FileNm = ds_file.getColumn(i,"FILE_NAME");
//  			var FileUrl = ds_file.getColumn(i,"FILE_URL");
//  			if(sChk == "1") {
//  				alert(i + FileNm + " " + sChk + " " + FileNo );
//  				ds_file.enableevent = false;	 
//  				ds_file.deleteRow(i);		
//  				ds_file.enableevent = true;
//  				
//  				//transaction("Del" , "FSPService::MetLife/multi_filedelete.jsp?cmpNam="+gv_DB+"&sNo="+FileNo+"&FILE_NAME="+FileNm+"&PATH="+"ENT"+"&CHK="+sChk, "input=ds_file", "", "", "fn_callback2");
//  			
//  			}			
//  		}
		
		transaction("Del" , "FSPService::FILE/multi_filedelete.jsp?cmpNam="+gv_DB+"&PATH="+"BONSA", "input=ds_file", "", "", "fn_callback2");
	}
	
	// 디비삭제 처리
	
	
}

function fn_callback2( svcID, nCD , sMSG)
{
 	if (nCD < 0 ) {
		alert("실패");
		return;
	}
	
	if (svcID == "Del") {
		
		//ds_file.load(true,false);
		for(var i=ds_file.rowcount-1; i > -1; i--) {		
			sChk = ds_file.getColumn(i,"CHK");
			
			if(sChk == "1") {		
				ds_file.enableevent = false;	 
				ds_file.deleteRow(i);		
			    ds_file.enableevent = true;
			}			
		}
		alert(sMSG);  
		
	}
	
	if (svcID == "Del_All")  // 글전체삭제시....
	{
		// alert(sMSG);
		alert("  삭제 되었습니다."); // 게시판 글만 저장시...	
		
		
	}	
}

/**
* 각 그리드별 변경체크
**/
function fn_checkChange(scSaves){
	
	if(scSaves == 'Done'){ //저장완료 상태
		scSave = 'Done';
	} else if(scSaves == 'Changed'){ //변경된 상태
		scSave = 'Changed';
	}
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 연차자동계산 조회
function div_search_btn_calcHoliday_onclick(obj:Button,  e:ClickEventInfo) {

	if (ds_list.rowcount == 0) {
		comSys.showMsg("조회 후 가능합니다.", "I");
		return;
	}
	
	var nDayOffYear	= div_search.cp_yearCal.getData();
	// 연차생성 질의
	
	if(comSys.showMsg("조회된 사원들의 연차를 [ "+nDayOffYear.substring(0,4)+" ]년을 기준으로 생성하시겠습니까?","Q")) {
		
		var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
			if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
		ds_input.setColumn(0, "점포코드",	sCd_Dept);
		ds_input.setColumn(0, "연차기준년도",	nDayOffYear);
		ds_input.setColumn(0, "조회구분",	"C");
		
		fsp_clear();
		fsp_addSearch("insaorg:SawonDeskDutyListF_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"	// inDs
			, "ds_list=ds_output"	// outDs
			, ""//"점포코드="+nDeptCd+" 연차기준년="+nDayOffYear+" 조회구분=C"			// args
			, "fn_afterCreateSearch"
			, true
		);
	}
}

// 연차생성
function div_search_btn_createHoliday_onclick(obj:Button,  e:ClickEventInfo) {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}

	if(ds_list.rowcount == 0) {
		comSys.showMsg("연차를 생성할 데이터가 없습니다. \"연차자동계산\"을 먼저 진행해주세요.", "I");
		return;
	}

	var nDayOffYear	= div_search.cp_yearCal.getData();

	// 연차생성 질의
	if(comSys.showMsg("조회된 사원들의 연차를 "+nDayOffYear.substring(0,4)+"년 "+nDayOffYear.substring(4,6)+"월 기준으로 생성하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addSave(
			""									// insert
			, "insaorg:SawonDeskDutyListF_c"	// update
			, ""								// delete
			, ""								// flag column 명
			, ""								// key sql id
			, 0									// key 증가 값
			, ""
			, 0 
			, "N"								// 실행타입
		);

		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"				// inDs
			, ""								// outDs
			, "연차기준년도="+nDayOffYear+" 등록사원코드=" + gv_userId		// args
			, "fn_afterSave"
			, false
		);
	}
}

// 리스트 포지션 이동
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	
	var TabText = Tab00.tabpages[Tab00.tabindex].text;
	
	if(ds_list.rowposition < 0) {
		
		comSys.showMsg("조회된 데이터가 없습니다.","I")
		return;
	}

	switch(TabText) {
		case "직원관리" :				// 직원관리 TAB 조회
			fn_innerDT();
			break;
			
		case "휴가" :					// 휴가 TAB 조회
			fn_holidayHis();
			break;
			
		case "인사이동" :				// 인사이동 TAB 조회
			fn_changeOrg();
			break;
			
		case "급여관리" :				// 급여관리 TAB 조회
			fn_pay();
			break;
		
		case "휴직관리" :				// 휴직관리 TAB 조회
			fn_hyujig();
			break;
			
		case "구비서류업로드" :			// 구비서류업로드 TAB 수정이력
			fn_file();
			break;
	}
}

// // // // // // 연차내역 저장
// // // // // function Tab00_tabpage1_btn_save_onclick(obj:Button,  e:ClickEventInfo) {
// // // // // 	// 저장할(변경또는 추가) 데이터가 없으면 취소
// // // // //     if(!comSys.isDsUpdateChk(ds_holidayHis)) {
// // // // // 		comSys.showMsg("I0010","I");
// // // // // 		return;
// // // // // 	}
// // // // // 	
// // // // // 	// 밸리데이션 체크
// // // // // 	if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
// // // // // 
// // // // // 	var nDayOffYear	= div_search.cp_monthCal.getData();
// // // // // 	
// // // // // 	if(comSys.showMsg("C0001","Q")) {
// // // // // 		fsp_clear();
// // // // // 		fsp_addSave(
// // // // // 			"insaorg:SawonDeskDutyListF_detail_i"	// insert
// // // // // 			, "insaorg:SawonDeskDutyListF_detail_i"	// update
// // // // // 			, "insaorg:SawonDeskDutyListF_detail_d"	// delete
// // // // // 			, ""									// flag column 명
// // // // // 			, ""									// key sql id
// // // // // 			, 0										// key 증가 값
// // // // // 			, ""
// // // // // 			, 0 
// // // // // 			, "N"									// 실행타입
// // // // // 		);
// // // // // 
// // // // // 		// 서버 호출 
// // // // // 		fsp_callService(
// // // // // 			""
// // // // // 			, ""
// // // // // 			, "ds_input=ds_holidayHis:U"			// inDs
// // // // // 			, ""									// outDs
// // // // // 			, "등록사원코드=" + gv_userId			// args
// // // // // 			, "fn_afterDetailSave"
// // // // // 			, false
// // // // // 		);
// // // // // 	}
// // // // // }

// // // // // // 행추가
// // // // // function Tab00_tabpage1_btn_addRow_onclick(obj:Button,  e:ClickEventInfo) {
// // // // // 	var nRow	= ds_holidayHis.addRow();
// // // // // 	var nRow2	= ds_list.rowposition;
// // // // // 	 
// // // // // 	ds_holidayHis.setColumn(nRow, "사원코드", ds_list.getColumn(nRow2, "사원코드"));
// // // // // 	ds_holidayHis.setColumn(nRow, "연차년도", div_search.cp_monthCal.getData());
// // // // // }
// // // // // 
// // // // // // 행삭제
// // // // // function Tab00_tabpage1_btn_delRow_onclick(obj:Button,  e:ClickEventInfo) {
// // // // // 	ds_holidayHis.deleteRow(ds_holidayHis.rowposition);
// // // // // }


// // // // // // 연차내역 리스트 변동 시
// // // // // function ds_holidayHis_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
// // // // // 	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_holidayHis);
// // // // // }

// 탭 행추가 클릭 시 - [인사이동,승급및상훈,급여관리]
function fn_btn_addTabRow_onclick(obj:Button,  e:ClickEventInfo) {
    var master = ds_list;
    var masterRow = master.rowposition;
    
    var dti = null; // 상세 데이터셋
    var dtiRow = null; // 상세 데이터셋 row position
    
    if(!fn_isMaster()){
        alert("사원을 선택해주세요.");
        return;
    }
    
    // 활성화된 탭에 따른 설정
    switch(fn_getActiveTabPage(Tab00).name){
        case "tpg_changeOrg" : // 인사이동
            dti = ds_changeOrg;
            break;
        case "tpg_pay" : // 급여관리
            dti = ds_pay;
            break;
        case "tpg_hyujig" : // 휴직관리
            dti = ds_hyujig;
            break;
        default :
            return false;
    } // End of switch
		
		switch(fn_getActiveTabPage(Tab00).name){
			case "tpg_changeOrg" : // 인사이동
				dtiRow = dti.addRow();
				dti.setColumn(dtiRow,"본부명",master.getColumn(masterRow,"본부명"));
				dti.setColumn(dtiRow,"지점명",master.getColumn(masterRow,"지점명"));
				dti.setColumn(dtiRow,"사원코드",master.getColumn(masterRow,"사원코드"));
				dti.setColumn(dtiRow,"사원명",master.getColumn(masterRow,"사원명"));
				dti.setColumn(dtiRow,"직책코드",master.getColumn(masterRow,"직책코드"));
				dti.setColumn(dtiRow,"직책명",master.getColumn(masterRow,"직책명"));
				dti.setColumn(dtiRow,"팀명",master.getColumn(masterRow,"팀"));
				dti.setColumn(dtiRow,"입사일자",master.getColumn(masterRow,"입사일자"));
				break;
			case "tpg_pay" : // 급여관리
				dtiRow = dti.addRow();
				dti.setColumn(dtiRow,"본부명",master.getColumn(masterRow,"본부명"));
				dti.setColumn(dtiRow,"지점명",master.getColumn(masterRow,"지점명"));
				dti.setColumn(dtiRow,"사원코드",master.getColumn(masterRow,"사원코드"));
				dti.setColumn(dtiRow,"사원명",master.getColumn(masterRow,"사원명"));
				dti.setColumn(dtiRow,"직책코드",master.getColumn(masterRow,"직책코드"));
				dti.setColumn(dtiRow,"직책명",master.getColumn(masterRow,"직책명"));
				dti.setColumn(dtiRow,"팀명",master.getColumn(masterRow,"팀"));
				dti.setColumn(dtiRow,"근속년수",master.getColumn(masterRow,"입사년차"));
				dti.setColumn(dtiRow,"입사일자",master.getColumn(masterRow,"입사일자"));
				break;
			case "tpg_hyujig" : // 휴직관리
				dtiRow = dti.addRow();
				dti.setColumn(dtiRow,"사원코드",master.getColumn(masterRow,"사원코드"));
				dti.setColumn(dtiRow,"사원명",master.getColumn(masterRow,"사원명"));
				break;
			default :
				return false;
		} // End of switch
}

// 탭 행삭제 클릭 시 - [인사이동,승급및상훈,급여관리]
function fn_btn_deleteTabRow_onclick(obj:Button,  e:ClickEventInfo) {
    var dti = null; // 상세 데이터셋
    var dtiRow = null; // 상세 데이터셋 row position
    
    if(!fn_isMaster()){
        alert("사원을 선택해주세요.");
        return;
    }
    
    // 활성화된 탭에 따른 설정
    switch(fn_getActiveTabPage(Tab00).name){
        case "tpg_changeOrg" : // 인사이동
            dti = ds_changeOrg;
            break;
        case "tpg_pay" : // 급여관리
            dti = ds_pay;
            break;
        case "tpg_innerDT" : // 내근상세정보
            dti = ds_innerDT;
            break;
   		case "tpg_hyujig" : // 기본급관리
            dti = ds_hyujig;
            break; 
        default :
            return false;
    } // End of switch
    
    dti.deleteRow(dti.rowposition);
}

// 탭 저장 클릭 시 - [인사이동,승급및상훈,급여관리]
function fn_btn_saveTabData_onclick(obj:Button,  e:ClickEventInfo) {
	
    var dti = null; // 상세 데이터셋
    var dtiRow = null; // 상세 데이터셋 row position
    var args = null;
    var callback = null;
    var inputs = null; // fsp로 전송할 데이터셋 정보
    var trId = null; // 트렌젝션 id
    
    var tpg = fn_getActiveTabPage(Tab00); // 활성화된 탭 객체
    var grd = null; // 활성화된 탭의 그리드 객체
    
    var tempCount		= 0;
	
	sNoEmp = ds_list.getColumn(ds_list.rowposition, "사원코드");
	/* TRACE */
	//trace("신규 사원코드 = "+sNoEmp);
	
	if (tpg.name == "tpg_innerDT") {
		dti = "ds_innerDT";
		inputs = "ds_input="+dti+":u";
		callback = "fn_saveTabCallback"
	} else {
		grd = tpg.exGrid00;
		dti = this[grd.binddataset];
		inputs = "ds_input="+dti.name+":u";
		callback = "fn_saveTabCallback"
	}
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(dti)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
	
    // 밸리데이션 체크
	if(!comValid.isValid(grd)) return;

    if(!comSys.showMsg("C0001","Q")) {
        return;
	}
	
	trace("tpg.name == "+tpg.name);
    fsp_clear();
    // 활성화된 탭에 따른 설정
    switch(tpg.name){
        case "tpg_changeOrg" : // 인사이동
            trId = "tr_changeOrg";
            
            fsp_addSave(
                "insaorg:SawonDeskDutyListF_detail_changeOrg_i"	// insert
                , "insaorg:SawonDeskDutyListF_detail_changeOrg_u"	// update
                , "insaorg:SawonDeskDutyListF_detail_changeOrg_d"	// delete
                , ""									// flag column 명
                , ""									// key sql id
                , 0										// key 증가 값
                , ""
                , 0 
                , "N"									// 실행타입
            );
            break;
        case "tpg_pay" : // 급여관리
            trId = "tr_pay";
            
            fsp_addSave(
                "insaorg:SawonDeskDutyListF_detail_pay_i"	// insert
                , "insaorg:SawonDeskDutyListF_detail_pay_u"	// update
                , "insaorg:SawonDeskDutyListF_detail_pay_d"	// delete
                , ""													// flag column 명
                , ""													// key sql id
                , 0														// key 증가 값
                , ""
                , 0 
                , "N"													// 실행타입
            );
            break;
            
		case "tpg_innerDT" : // 내근상세정보
            trId = "tr_innerDT";
            
            fsp_addSave(
                "insaorg:SawonDeskDutyListF_InnerDT_i"	// insert
                , "insaorg:SawonDeskDutyListF_InnerDT_i"	// update
                , "insaorg:SawonDeskDutyListF_InnerDT_d"	// delete
                , ""												// flag column 명
                , ""												// key sql id
                , 0													// key 증가 값
                , ""
                , 0 
                , "N"												// 실행타입
            );
            break;
        case "tpg_hyujig" : // 휴직관리
            trId = "tr_hyujig";
            
            fsp_addSave(
                "insaorg:SawonDeskDutyListF_detail_ds_hyujig_i"		// insert
                , "insaorg:SawonDeskDutyListF_detail_ds_hyujig_i"	// update
                , "insaorg:SawonDeskDutyListF_detail_ds_hyujig_d"	// delete
                , ""																// flag column 명
                , ""																// key sql id
                , 0																	// key 증가 값
                , ""
                , 0 
                , "N"																// 실행타입
            );
            break;            
        default :
            return false;
    } // End of switch
        
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , inputs // inDs
        , "" // outDs
        , args // args
        , callback//"fn_saveTabCallback" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , trId // trId
    );
}

//팝업 주소 찾기
function btn_openPopup_onclick(obj:Button,  e:ClickEventInfo)
{
	//trace(obj.name);
	
    var oArgs = {};
    var sAddPost;
    var sAddress;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn))
    {
		if(obj.name == 'btn_addSearch')	//주번등록지주소
		{
			Tab00.tpg_innerDT.edt_regPost.value = rtn.zipNo;
			Tab00.tpg_innerDT.edt_btnRegAddress1.value = rtn.roadAddrPart1;
			Tab00.tpg_innerDT.edt_btnRegAddress2.value = rtn.addrDetail;
			
			sAddPost = rtn.zipNo;
			sAddress = rtn.roadAddrPart1;
			sAddressDetail = rtn.addrDetail;
			ds_innerDT.setColumn(0, "현주소우편번호", sAddPost);		//기존 주소는 주소1, 주소2
			ds_innerDT.setColumn(0, "현주소1", sAddress);			//To-Be 주소는 주소1 에 전체 주소
			ds_innerDT.setColumn(0, "현주소2", sAddressDetail);
		}
    }	
}

/**
* 파일 첨부/삭제 버튼
**/
function Tab00_tabpage11_btn_addFile_onclick(obj:Button,  e:ClickEventInfo)
{ 
	Tab00.tpg_upload.cp_multiFileUpDown_newFP_file00.fileInfoSet();
}

function Tab00_tabpage11_btn_delFile_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 체크된 첨부파일이 바로(완전히) 삭제됩니다. 삭제하시겠습니까?","Q")){ 
		fileDelete("D");
	}
}

/**
* 구비서류업로드 저장
**/
function Tab00_tpg_upload_btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	var sNoEmp = ds_list.getColumn(ds_list.rowposition, "사원코드");
	
	if (Base.isEmpty(ds_file.getColID(7))){
		
		ds_file.addColumn("NOEMP", "string");
		ds_file.setColumn(ds_file.rowposition, "NOEMP", sNoEmp)
		
	}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
 	if(!comSys.isDsUpdateChk(ds_file))
 	{
 		comSys.showMsg("I0010","I");
 		return;
 	}

	//저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q"))
	{	
		if(comSys.isDsUpdateChk(ds_file)){
			var sSaCode = sNoEmp;
			var sGbnCode = "BONSA";
			var sRegSaCode = gds_userInfo.getColumn(0,"NO_EMP");
			
			fnc_Upload(sSaCode, sGbnCode, sRegSaCode); 
		}
	}
}

function div_search_edt_nmKorname01_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == "13") {
		div_search.edt_nmKorname02.value = "";
		fn_search();
	}//end of if
}

function div_search_edt_nmKorname02_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == "13") {
		div_search.edt_nmKorname01.value = "";
		fn_search();
	}//end of if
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

//입사서류조회 하기
function tpg__tpg_innerDT_btn_document_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schDocu();
}

function fn_schDocu()
{
	// 입사서류찾기
	var oArgs = {	pv_sEmpCd:ds_list.getColumn(ds_list.rowposition, "사원코드")
					, pv_sScreenGbn:"직원관리"
				};
	var rtn;

	rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_executives_p01.xfdl", "FpNewDocumentPop_executives_p01", oArgs);

	if(!Base.isEmpty(rtn)) {
		//fn_search();
	}

}

// 계약상세정보 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	var TabText = Tab00.tabpages[Tab00.tabindex].text;
	
	if(ds_list.rowposition < 0) {
		
		comSys.showMsg("조회된 데이터가 없습니다.","I")
		return;
	}
	
	switch(TabText) {
		case "직원관리" :				// 직원관리 TAB 조회
			fn_innerDT();
			
			break;
			
		case "휴가" :					// 휴가 TAB 조회
			fn_holidayHis();
			
			break;
			
		case "인사이동" :				// 인사이동 TAB 조회
			fn_changeOrg();
			
			break;
			
		case "급여관리" :				// 급여관리 TAB 조회
			fn_pay();
			
			break;
			
		case "휴직관리" :				// 휴직관리 TAB 조회
			fn_hyujig();
			
			break;
			
		case "구비서류업로드" :			// 구비서류업로드 TAB 수정이력
			fn_file();
			
			break;
	}
}
