/********************************************************************************
 * Name			: AnnualPayMag.xfdl
 * Title		: 연차수당관리
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019-04-23
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 4;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 
 // 날짜 변수 설정
 var today, firstDate;
 var bToday, bFirstDate, bLastDate;
 var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
// 	//특정사용자만 화면 사용 가능함
// 	if ((gv_userId != '000365' && gv_userId != 'admin')){
// 		comSys.showMsg("이 화면은 특정사용자만 사용가능합니다.","I");
// 		parent.close();
// 		return;
// 	}

	//공통코드 설정
	var param = [
	        {code:"SY04", 	dsName:"ds_SY04",  selecttype:"A",targetObj:div_search.Combo00} // 직군
	        ,{code:"HU202", dsName:"HU202", selecttype:"A", notCd:["001","002","003","004"], targetObj:div_search.Combo01, edit:false} //재직구분
	        ,{code:"SY05", 	dsName:"ds_SY05",  selecttype:"A",targetObj:div_search.Combo04} // 형태
	        ,{code:"SY04", 	dsName:"ds_SY04_2",  targetObj:exGrid00,bindcolumn:"직군코드",edit:false} // 직군
	        ,{code:"SY05", 	dsName:"ds_SY05_2",  targetObj:exGrid00,bindcolumn:"형태",edit:false} // 내근재직상태
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드",edit:false} // 직급..
		];
		 
	//공통코드 가져오기
 	gfn_comCode(param);
 	
 	var dateYYMM = div_search.cp_yearCal.getData(); //대상연차연도
// 	var one_year = dateYYMM - 2;
// 	var two_year = dateYYMM - 1;
// 	var three_year = dateYYMM;
	
	var one_year = dateYYMM;
	var two_year = dateYYMM - 1;
	var three_year = dateYYMM- 2;
	
 	exGrid00.setCellProperty("Head", 15, "text", one_year);
 	exGrid00.setCellProperty("Head", 16, "text", two_year);
 	exGrid00.setCellProperty("Head", 17, "text", three_year);
 	
//  	// 조회 조건 날짜 셋팅
// 	var objDate = new Date();
// 	var NowYear = objDate.getYear(); //올해
// 	var lastYear = NowYear-1//작년
// 	var nextYear = NowYear+1//후년	
// 	var today = Base.date.getDate(); // 오늘
// 	var typeChange1 = String(lastYear+"0101");
// 	var typeChange2 = String(lastYear);
// 	
// 	div_search.cp_periodMonthCal.setData(["20160601", today]);

	div_search.Combo01.index = 1;//재직구분 "재직으로설정"
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	//fn_search();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 *  연차수당생성
 */ 
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var dateYY = cp_yearCal.getData(); //대상년월
	var today = Base.date.getDate(); // 오늘
	var YYYY = today.substring(0,4);
	var changeNUM = Number(dateYY);

	if (dateYY < "2019") {
		comSys.showMsg("2019년도 이전은 지급액 계산이 불가합니다. 직접 입력 바랍니다.", "I")
		return;
	}
	
	if (YYYY < dateYY) {
		comSys.showMsg("현재년월 보다 입력한 년도가 큽니다.", "I")
		return;
	}
	
	if (YYYY == dateYY) {
		comSys.showMsg("미사용일수 생성은 입력한 '"+dateYY+"'년은 '"+(changeNUM+1)+"'년에 생성가능합니다.", "I")
		return;
	}
	
	if(comSys.showMsg("적용년월 : '"+dateYY+"'년으로 미사용일수를 생성하시겟습니까?"
					 +"\n\n※주의 : 확인 선택 시 '"+dateYY+"'년 기준으로 데이터 삭제 후 재생성 됩니다.", "Q")) {
					 
		ds_list.clearData();
		
// 		var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
// 		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
		ds_input2.setColumn(0, "대상연차년도", dateYY);
	  
		fsp_clear();
		fsp_addSearch("10.metlife/insaorg:AnnualPayMag_generating", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input2"	// inDs
			,"ds_list=ds_output"	// outDs
			,""
			,"fn_afterGenerating"
			,true
		);
	}
}

/**
 *  조회 
 */ 
function fn_search()
{ 
	exGrid00.clear();
	
	var dateYYMM = div_search.cp_yearCal.getData(); //대상연차연도
	var sawonCd	 = comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	var sawonNm	 = comSys.transNullToEmpty(div_search.edt_FPnm.value); //사원명
	var Gbn1	 = comSys.transNullToEmpty(div_search.Combo00.value); //직군
	var Gbn2 	 = comSys.transNullToEmpty(div_search.Combo01.value); //재직상태
	var	Gbn3	 = comSys.transNullToEmpty(div_search.Combo04.value); //형태
	
	if (dateYYMM < "2016") {
		comSys.showMsg("2016년도 이전은 데이터가 없습니다.", "I")
		return;
	}
	
	ds_input.setColumn(0, "대상연차연도", dateYYMM);
	ds_input.setColumn(0, "직군"		, Gbn1);
	ds_input.setColumn(0, "재직상태"	, Gbn2);
	ds_input.setColumn(0, "사원코드"	, sawonCd);
	ds_input.setColumn(0, "형태"		, Gbn3);

	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:AnnualPayMag_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 *  저장
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			""										// insert
			, "10.metlife/insaorg:AnnualPayMag_u"	// update
			, ""									// delete
			, ""									// flag column 명
			, ""									// key sql id
			, 0										// key 증가 값
			, "" 
			, 0 
			, "N"									// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"					// inDs
			, ""									// outDs
			, ""	// args
			, "fn_afterSave"
			, false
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
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	//그리드 셋팅
	var dateYYMM = div_search.cp_yearCal.getData(); //대상연차연도
// 	var one_year = dateYYMM - 2;
// 	var two_year = dateYYMM - 1;
// 	var three_year = dateYYMM;
	var one_year = dateYYMM;
	var two_year = dateYYMM - 1;
	var three_year = dateYYMM- 2;
	
 	exGrid00.setCellProperty("Head", 15, "text", one_year);
 	exGrid00.setCellProperty("Head", 16, "text", two_year);
 	exGrid00.setCellProperty("Head", 17, "text", three_year);
 	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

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
 * 대상자생서 콜백
 */
function fn_afterGenerating(ErrorCode, ErrorMsg) 
{	
	fn_search();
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
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_vacation.xfdl", "SawonList_p01_vacation", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_vacation.xfdl", "SawonList_p01_vacation", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "직책",		rtn[4]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[19]);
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

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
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
