/********************************************************************************
 * Name			: FPAttentionListPgm.xfdl
 * Title		: 인사 유의자 관리
 * Desc			: 인사 유의자 관리
 * 작성자		: JM,Oh
 * 작성일		: 2017.11.29
 * 변경사항	:  
	
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	fn_insure();
	
	var today			= Base.date.getDate();				// 오늘 날짜
	var thisFirstDate	= Base.date.getFirstDate(today);	// 이달의 첫날짜
	var startDate		= "20000101";
	
	div_search.cp_periodCal.setData([startDate, today]); 
	div_search.cbo_gubun.index = 0;
	fn_search();
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
   
  // fn_search();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회
function fn_search() {
	var nSDate	= div_search.cp_periodCal.getData()[0];
	var nEDate	= div_search.cp_periodCal.getData()[1];
	
	ds_input.setColumn(0, "시작일자", nSDate); 
	ds_input.setColumn(0, "종료일자", nEDate);	
		
	fsp_clear();
	fsp_addSearch("company:IAAGood_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, "구분=s"
		, "fn_afterSearch"
		, true
	);
}

// 보험사 조회
function fn_insure() {
	fsp_clear();
	fsp_addSearch("company:IAAInsure_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""			// inDs
		, "ds_insure=ds_out_insure"			// outDs
		, ""
		, "fn_afterInusure"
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
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			""		// insert
			, "company::IAAGood_u"	// update
			, "company:::IAAGood_d"	// delete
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
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, ""	// args
			, "fn_afterSave"
			, false
		);
	}
}

// 출력
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition=-1;
}
function fn_afterInusure(ErrorCode, ErrorMsg) {
	div_search.cbo_insure.index = 0;
}

// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > -1) {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 선택된 조직 최종값
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

// 사원찾기 / 초기화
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
			nDataset.setColumn(nRow, "지사명",		rtn[8]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "사원코드",		rtn[0]);
			nDataset.setColumn(nRow, "주민번호",		rtn[18]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",		rtn[19]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 상품 비교 확인서 생성
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo) {
	//var rtn = comSys.openPopup("Company::IAAGoodAdd_p01.xfdl", "IAAGoodAdd_p01", "");
	
	div_search.Edit00.value="";
	div_search.Edit00.setFocus();
	
}

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 주민번호 뒷자리 보기 닫기
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	switch(obj.value) {
		case "A" :
			exGrid00.setCellProperty("body", 8, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break;
			
		case "B" :
			exGrid00.setCellProperty("body", 8, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break;
	}
}


// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	// 오늘날짜 가져오기
	var objDate = new Date();
	
	fv_sDate = objDate.toFormatString("%Y%m%d");

	// 기본값 셋팅
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow, "작업일자", fv_sDate);
}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}


// 비교안내표 보기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.col == 3) {
		var oArgs	= "";
		oArgs		= {pvSEQ : ds_list.getColumn(ds_list.rowposition, "SEQ")};
		
		var rtn		= comSys.openPopup("Company::IAAGoodAdd_p02.xfdl", "IAAGoodAdd_p02", oArgs);
	}
}

function div_search_Edit00_onkeydown(obj:Edit, e:KeyEventInfo)
{ 
	if(e.keycode=='13') {
	 
	  fn_search();
	  
	  }
}
