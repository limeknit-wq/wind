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
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
    
 var gv_IsGridCheckAll = 0; // 그리드 전체 체크
 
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
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
		{code:"HU207",		dsName:"ds_schResult",	selecttype:"A",	targetObj:div_search.cbo_gubun}				// 최종결과구분 - 검색조건
// 		, {code:"IS01",		dsName:"ds_insure",		selecttype:"S",	targetObj:exGrid00, bindcolumn:"보험사코드"}	// 보험사
// 		, {code:"HU208",	dsName:"ds_notify",		selecttype:"S",	targetObj:exGrid00, bindcolumn:"사전통보"}	// 사전통보구분
// 		, {code:"HU207",	dsName:"ds_result",		selecttype:"S",	targetObj:exGrid00, bindcolumn:"최종결과"}	// 최종결과구분
		, {code:"IS01",		dsName:"ds_insure",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"보험사코드"}	// 보험사
		, {code:"HU208",	dsName:"ds_notify",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"사전통보"}	// 사전통보구분
		, {code:"HU207",	dsName:"ds_result",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"최종결과"}	// 최종결과구분
	    , {code:"HU212",	dsName:"ds_HU212",		targetObj:Tab00.tabpage1.exGrid00,	bindcolumn:"재직상세", edit:false} // 재직상세
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "사원명|required^보험사코드|required^사전통보|required";
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	
	var boheomsaGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "보험사코드")); //리스트보험사코드
	var fRow1		= ds_insure.findRow("CD_CODE",boheomsaGbn);
	var boheomsa 	= comSys.transNullToEmpty(ds_insure.getColumn(fRow1, "STR_RELATION2"));// 보험사 생보손보구분

	if (boheomsa == "L") {
		
		ds_result.filter("STR_RELATION1 == 'L' || STR_RELATION1 == '0'");
	} else {
		
		ds_result.filter("STR_RELATION1 == 'N' || STR_RELATION1 == '0'");
	}
	
	//Tab00.tabpage1.exGrid00.setCellProperty( "Body", 13, "edittype", "expr:(comSys.transNullToEmpty(보험사코드) != '') ? 'combo' : 'none'");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회
function fn_search() {
	
	exGrid00.clear();
	
	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드
	var nSDate	= div_search.cp_periodCal.getData()[0];
	var nEDate	= div_search.cp_periodCal.getData()[1];

	fsp_clear();
	fsp_addSearch("10.metlife/risk:FPAttentionListPgm_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, "점포코드="		+ nDeptCD
		  + " 작업시작일자="	+ nSDate
		  + " 작업종료일자="	+ nEDate	// args
		, "fn_afterSearch"
		, true
	);
}

// 저장 호출
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	
	ds_listTmp.clearData();
	comSys.dsFilter(ds_list,ds_listTmp,"일련번호 == null");
	if(ds_listTmp.rowcount > 0 ){}
	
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
			"10.metlife/risk:FPAttentionListPgm_i"		// insert
			, "10.metlife/risk:FPAttentionListPgm_i"	// update
			, "10.metlife/risk:FPAttentionListPgm_d"	// delete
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
			, "등록사원코드=" + gv_userId	// args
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
	for(var i=0; i<ds_list.rowcount; i++){
		if(ds_list.getColumn(i, "인사유의등록일자") == null){
			var objDate = new Date();
			fv_sDate = objDate.toFormatString("%Y%m%d");
			ds_list.setColumn(i, "인사유의등록일자", fv_sDate);
		}
	}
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
			
// 			for(var i=0; i<ds_list.getRowCount(); i++) //동일한사원 체크
// 			{
// 				if(ds_list.getColumn(i,"사원코드") == rtn[0]){
// 					comSys.showMsg("동일한 사원이 존재합니다.", "E");
// 					return;
// 				}
// 			}
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			/*nDataset.setColumn(nRow, "지사명",		rtn[8]);*/
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "팀명",		rtn[12]);			
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "주민번호",	rtn[18]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
// 			nDataset.setColumn(nRow, "위촉일자",	rtn[26]);
// 			nDataset.setColumn(nRow, "해촉일자",	rtn[36]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/**
* 위촉신청서 여는 팝업
**/
function openNewMemberPop(vSNum) {  // 일련번호...를 넘겨서, 신규여부 판단.
    // 
	var oArgs = {pv_vSNum:vSNum};
	
	var rtn = comSys.openPopup("Insaorg::FpNewSawon_p01.xfdl", "FpNewMember_p01", oArgs);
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
	ds_list.setColumn(nRow, "인사유의등록일자", fv_sDate);
}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}


// 그리드 사번찾기 버튼 클릭 시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	
	var cGetRowType = ds_list.getRowType(ds_list.rowposition);
	var boheomsaGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "보험사코드")); //리스트보험사코드
	
	if(e.col == 7 && cGetRowType == Dataset.ROWTYPE_INSERT) {
		fn_schSawon("G", ds_list, "", "");
	}
	
	if (e.col == 13 && Base.isEmpty(boheomsaGbn)) {
		comSys.showMsg("보험사부터 선택해주세요.", "I");
		return;
 	}
}
/**
* 입사신청서 오픈
**/
function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
// // // // // 	var vSNum = ds_list.getColumn(ds_list.rowposition,"입사자_일련번호");
// // // // //     
// // // // //     if (comSys.transNullToEmpty(vSNum) != "" ) { 
// // // // // 	    openNewMemberPop(vSNum);
// // // // // 	} else {   
// // // // // 	   alert(" 등록된 입사신청서가 없습니다. ");
// // // // // 	}
}

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	var boheomsaGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "보험사코드")); //리스트보험사코드
	var fRow1		= ds_insure.findRow("CD_CODE",boheomsaGbn);
	var boheomsa 	= comSys.transNullToEmpty(ds_insure.getColumn(fRow1, "STR_RELATION2"));// 보험사 생보손보구분

 	if (e.columnid == "보험사코드") {
 		if (boheomsa == "L") {
 			ds_result.filter("STR_RELATION1 == 'L' || STR_RELATION1 == '0'");
 		} else {
 			ds_result.filter("STR_RELATION1 == 'N' || STR_RELATION1 == '0'");
 		}
 	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sData = div_search.cp_monthCal_btn00.getData();
	var sYear = sData.substring(0,4);
	var sMonth = sData.substring(4,6);
	if(comSys.showMsg(sYear+"년 "+sMonth+"월 기준으로 관심계약 데이터를 생성하시겠습니까?", "Q")){
		alert("dd");
	};
}
