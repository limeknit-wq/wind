/********************************************************************************
 * Name			: EmployeeSalaryPgm.xfdl
 * Title		: 내근직급여
 * Desc			: 내근직급여
 * 작성자		: 김정기
 * 작성일		: 2019.06.19
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드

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
			{code:"SY24", dsName:"ds_SY24", targetObj:exGrid02,bindcolumn:"은행코드",edit:false} //증명서종류
			,{code:"SY24", dsName:"ds_SY24", targetObj:exGrid00,bindcolumn:"은행코드",edit:false} //증명서종류
		];
	
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.cp_monthCal00.setData(gv_LastMonth);
	
	// 비밀번호 입력 팝업...
	fn_popPwd();
	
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
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
	var nSDate	= comSys.transNullToEmpty(div_search.cp_monthCal00.getData());
	var Turn	= comSys.transNullToEmpty(div_search.Radio00.value);
	var sawonCd	= comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	
	ds_input.setColumn(0, "조회구분" , "S");
	ds_input.setColumn(0, "점포코드" , sCd_Dept);
	ds_input.setColumn(0, "지급년월" , nSDate);
	ds_input.setColumn(0, "회차"	 , Turn);
	ds_input.setColumn(0, "사원코드" , sawonCd);
	
	
	fsp_clear();
	fsp_addSearch("account:EmployeeSalaryPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list_copy=ds_output"			// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list_copy)) {
		comSys.showMsg("I0010","I");
		return;
	}

    // 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"account:EmployeeSalaryPgm_i"	// insert
			, "account:EmployeeSalaryPgm_u"	// update
			, "account:EmployeeSalaryPgm_d"	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list_copy:U"	// inDs
			, ""						// outDs
			, ""						// args
			, "fn_afterSave"
			, false
		);
	}
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName = "Sheet1";			// 시트명
	var sFileName = "내근 급여 내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
	}   
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_copy);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
	    comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/**
 * 삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
		fn_search();
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 *  비밀번호 팝업
 */
function fn_popPwd() {
	var oArgs ="";// "title,modeless";
	var sOption = "title"; // 타이틀바 안보이게...
	var rtn = comSys.openPopup("Account::EmployeeSalary_p01.xfdl", "EmpPwd", oArgs, sOption);
    
    if (rtn == 'close'){     
       parent.close(); 
    }   
     
}

/**
 * 엑셀자료 업로드
 */
function fn_uploadExcel() {
	var sPath = comSys.fileDialog("LOAD", "", "");
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
    ds_excel.clearData();
    ds_list_copy.clearData();
	exGrid03.redraw(false);
	ds_excel.enableevent = false;
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, ds_excel.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_excel);
	
	for(var i = 0; i < ds_excel.rowcount; i++) {
		var a0	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column0"));
		var a1	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column1"));
		var a2	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column2"));
		var a3	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column3"));
		var a4	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column4"));
		var a5	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column5"));
		var a6	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column6"));
		var a7	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column7"));
		var a8	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column8"));
		var a9	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column9"));
		var a10	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column10"));
		var a11	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column11"));
		var a12	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column12"));
		var a13	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column13"));
		var a14	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column14"));
			
			a0	= a0.replace(/\s/gi,"");
			a1	= a1.replace(/\s/gi,""); 
			a2	= a2.replace(/\s/gi,"");
			a3	= a3.replace(/\s/gi,"");
			a4	= a4.replace(/\s/gi,"");
			a5	= a5.replace(/\s/gi,"");
			a6	= a6.replace(/\s/gi,"");
			a7	= a7.replace(/\s/gi,"");
			a8	= a8.replace(/\s/gi,"");
			a9	= a9.replace(/\s/gi,"");
			a10	= a10.replace(/\s/gi,"");
			a11	= a11.replace(/\s/gi,"");
			a12	= a12.replace(/\s/gi,"");
			a13	= a13.replace(/\s/gi,"");
			a14	= a14.replace(/\s/gi,"");
			
			a0	= a0.replace("-",""); ;//입사일자,퇴사일자 -빼기
			a1	= a1.replace("-",""); ; 
			
			ds_excel.setColumn(i, "Column0",	a0);
			ds_excel.setColumn(i, "Column1",	a1);
			ds_excel.setColumn(i, "Column2",	a2);
			ds_excel.setColumn(i, "Column3",	a3);
			ds_excel.setColumn(i, "Column4",	a4);
			ds_excel.setColumn(i, "Column5",	a5);
			ds_excel.setColumn(i, "Column6",	a6);
			ds_excel.setColumn(i, "Column7",	a7);
			ds_excel.setColumn(i, "Column8",	a8);
			ds_excel.setColumn(i, "Column9",	a9);
			ds_excel.setColumn(i, "Column10",	a10);
			ds_excel.setColumn(i, "Column11",	a11);
			ds_excel.setColumn(i, "Column12",	a12);
			ds_excel.setColumn(i, "Column13",	a13);
			ds_excel.setColumn(i, "Column14",	a14);
	}
	
	exGrid03.redraw(true);	 
	ds_excel.enableevent = true;
	
	fn_setting();//업로드파일 데이터 1row로 변경작업
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

/**
 * 인쇄
 */
function fn_ReportOutput()
{
	var cRow 		= ds_list_copy.rowposition;
	var SDate		= ds_list_copy.getColumn(cRow, "지급년월");
	var sawonCd		= ds_list_copy.getColumn(cRow, "사원코드");
	
	var args = { popJrfName:"인사_급여명세서"
				 ,popArgs:"#SDate#"+SDate+"#sawonCd#"+sawonCd//+"#"
				 ,popTitle:"급여명세서 출력"
				 ,popDataList:null
				 ,popCnt:0//다중출력아니면 0
			   };  

	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
}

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
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "직책명",		rtn[35]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[26]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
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

// 그리드 클릭
function exGrid02_oncellclick(obj:Grid, e:GridClickEventInfo) {

	// 상세보기
	if(e.col == 45) {
		fn_ReportOutput(); //리포트출력			  
	}
}


// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo) {

	comSys.showMsg("개발중입니다. 업로드 불가능합니다.", "I");
	return;
		
	var nSDate	= comSys.transNullToEmpty(div_search.cp_monthCal00.getData());
	var Turn	= comSys.transNullToEmpty(div_search.Radio00.value);
	var YYYY	= nSDate.substring(0,4);
	var MM 		= nSDate.substring(4,6);
	
	if (Turn == "") {
		comSys.showMsg("회차가 '전체' 일때 업로드 불가능.", "E");
		return;
	}
	
	if(comSys.showMsg( "지급년월 : "+YYYY+"."+MM+"\n\n"
					 + "회차 : "+Turn+"\n\n"
					 + "으로 내근급여 Excel자료를 Upload를 하시겠습니까?"+"\n\n"
					 + "※업로드 후 '저장' 필수!!","Q")) {
		ds_list_copy.clearData();
		fn_uploadExcel();
	}
}

// 엑셀양식 다운로드
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.exportExcel2(grd_list00, "내근 급여 양식", "Sheet1", false);
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

//업로드 데이터 셋팅
function fn_setting() {
	
	for(var i2 = 0; i2 <= ds_excel.rowcount/3; i2++) {
		
		for(var i = 3; i <= ds_excel.rowcount; i++) {	//첫번째 3줄은 컬럼 값이므로 버림
// 	for(var i2 = 0; i2 <= 3; i2++) {
// 		
// 		for(var i = 3; i <= 12; i++) {
			
			var nRow = ds_list_copy.addRow();
			var nSDate	= comSys.transNullToEmpty(div_search.cp_monthCal00.getData());
			var Turn	= comSys.transNullToEmpty(div_search.Radio00.value);
			
			var a0	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column0"));
			var a1	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column1"));
			var a2	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column2"));
			var a3	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column3"));
			var a4	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column4"));
			var a5	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column5"));
			var a6	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column6"));
			var a7	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column7"));
			var a8	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column8"));
			var a9	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column9"));
			var a10	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column10"));
			var a11	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column11"));
			var a12	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column12"));
			var a13	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column13"));
			var a14	= comSys.transNullToEmpty(ds_excel.getColumn(i,"Column14"));
			
			var b0	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column0"));
			var b1	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column1"));
			var b2	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column2"));
			var b3	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column3"));
			var b4	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column4"));
			var b5	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column5"));
			var b6	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column6"));
			var b7	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column7"));
			var b8	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column8"));
			var b9	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column9"));
			var b10	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column10"));
			var b11	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column11"));
			var b12	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column12"));
			var b13	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column13"));
			var b14	= comSys.transNullToEmpty(ds_excel.getColumn(i+1,"Column14"));
			
			var c0	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column0"));
			var c1	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column1"));
			var c2	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column2"));
			var c3	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column3"));
			var c4	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column4"));
			var c5	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column5"));
			var c6	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column6"));
			var c7	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column7"));
			var c8	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column8"));
			var c9	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column9"));
			var c10	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column10"));
			var c11	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column11"));
			var c12	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column12"));
			var c13	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column13"));
			var c14	= comSys.transNullToEmpty(ds_excel.getColumn(i+2,"Column14"));
			
			ds_list_copy.setColumn(i2,"지급년월"			, nSDate);
			ds_list_copy.setColumn(i2,"회차"				, Turn);
			ds_list_copy.setColumn(i2,"사원코드"			, a0);			// a0	==사원번호
			ds_list_copy.setColumn(i2,"사원명"				, a1);			// a1	==성명
			ds_list_copy.setColumn(i2,"직급"				, b1);			// a2	==기본급
			ds_list_copy.setColumn(i2,"입사일"				, b0);			// a3	==법정수당
			ds_list_copy.setColumn(i2,"퇴사일"				, c0);			// a4	==중식대
			ds_list_copy.setColumn(i2,"부서"				, c1);			// a5	==교통비
			ds_list_copy.setColumn(i2,"기본급"				, Number(a2));	// a6	==교통비(과)
			ds_list_copy.setColumn(i2,"법정수당"			, Number(a3));	// a7	==연차휴가미사용수당
			ds_list_copy.setColumn(i2,"중식대"				, Number(a4));	// a8	==성과급
			ds_list_copy.setColumn(i2,"교통비"				, Number(a5));	// a9	==국민연금
			ds_list_copy.setColumn(i2,"교통비_과"			, Number(a6));	// a10	==건강보험
			ds_list_copy.setColumn(i2,"연차휴가미사용수당"	, Number(a7));	// a11	==고용보험
			ds_list_copy.setColumn(i2,"성과급"				, Number(a8));	// a12	==장기요양보험료
			ds_list_copy.setColumn(i2,"유류대_비"			, Number(b2));	// a13	==소득세
			ds_list_copy.setColumn(i2,"통신비"				, Number(b3));	// a14	==지방소득세
			ds_list_copy.setColumn(i2,"소급액"				, Number(b4));	// b0	==입사일
			ds_list_copy.setColumn(i2,"기타지급1"			, Number(b5));	// b1	==직급
			ds_list_copy.setColumn(i2,"기타지급2"			, Number(b6));	// b2	==유류대(비)
			ds_list_copy.setColumn(i2,"기타지급3"			, Number(b7));	// b3	==통신비
			ds_list_copy.setColumn(i2,"기타지급4"			, Number(b8));	// b4	==소급액
			ds_list_copy.setColumn(i2,"기본지급합계"		, Number(c8));	// b5	==기타지급1
			ds_list_copy.setColumn(i2,"국민연금"			, Number(a9));	// b6	==기타지급2
			ds_list_copy.setColumn(i2,"건강보험"			, Number(a10));	// b7	==기타지급3
			ds_list_copy.setColumn(i2,"고용보험"			, Number(a11));	// b8	==기타지급4
			ds_list_copy.setColumn(i2,"장기요양보험료"		, Number(a12));	// b9	==건강보험료정산
			ds_list_copy.setColumn(i2,"소득세"				, Number(a13));	// b10	==연말정산소득세
			ds_list_copy.setColumn(i2,"지방소득세"			, Number(a14));	// b11	==연말정산주민세
			ds_list_copy.setColumn(i2,"건강보험료정산"		, Number(b9));	// b12	==연금보험료정산
			ds_list_copy.setColumn(i2,"연말정산소득세"		, Number(b10));	// b13	==장기요양보험정산
			ds_list_copy.setColumn(i2,"연말정산주민세"		, Number(b11));	// b14	==공제합계
			ds_list_copy.setColumn(i2,"연금보험료정산"		, Number(b12));	// c0	==퇴사일
			ds_list_copy.setColumn(i2,"장기요양보험정산"	, Number(b13));	// c1	==부서
			ds_list_copy.setColumn(i2,"공제합계"			, Number(b14));	// c8	==지급합계
			ds_list_copy.setColumn(i2,"건강환급금이자"		, Number(c9));	// c9	==건강환급금이자
			ds_list_copy.setColumn(i2,"기타공제1"			, Number(c10));	// c10	==기타공제
			ds_list_copy.setColumn(i2,"기타공제2"			, Number(c11));	// c11	==기타공제2
			ds_list_copy.setColumn(i2,"기타공제3"			, Number(c12));	// c12	==기타공제3
			ds_list_copy.setColumn(i2,"기타공제4"			, Number(c13));	// c13	==기타공제4
			ds_list_copy.setColumn(i2,"차인지급액"			, Number(c14));	// c14	==차인지급액
			
			i = i+2
			i2 = i2+1
		}
	}
	
	var a = ds_list_copy.rowcount;
 	ds_list_copy.deleteRow(a-1);
 	ds_list_copy.deleteRow(a-2);
}

//비고 일괄 적용
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var bigo = Edit00.value;
	
	if (ds_list_copy.rowcount == 0) {
		comSys.showMsg("조회된 데이터가 없습니다.", "I");
		return;
	}

	if(comSys.showMsg("비고를 일괄적용 하시겠습니까?", "Q")) { 
		for(var i = 0; i <= ds_list_copy.rowcount; i++) {
			ds_list_copy.setColumn(i, "비고", bigo);
		}
			exGrid02.setFocus(); 
			exGrid02.setCellPos(41);
	} else {
		comSys.showMsg("[일괄적용]이 취소되었습니다.", "I");
	}
}
