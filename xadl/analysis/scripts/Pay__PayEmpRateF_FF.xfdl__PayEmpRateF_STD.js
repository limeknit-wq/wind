/********************************************************************************
 * Name			: PayEmpRateF_STD.xfdl
 * Title		: 사원지급율등록(표준)-시점별
 * Desc			: 사원지급율등록(표준)-시점별
 * 작성자		: 박지영
 * 작성일		: 2021.02.22
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_OrgAuthCode 	= gv_orgAuthCode; //조직권한코드
var orgCode = comSys.getUserInfo("직상점포");

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);

	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전
	
	
	//2021.02.01 전체권한자외 수정 불가처리 
	//2021.02.04 S03010016 박유미R 에프 수수료 담당자 (사업단 권한임)
	if(gv_orgAuthCode == '00' || gv_userId == "S03010016" ){
		btn_ruleCopy00.visible = true; //전월복사
		btn_basicSet.visible = true; //기초설정
		btn_ruleCopy.visible = true; //복사
		btn_allDel.visible = true; //전체삭제
		exGrid00.formatid = "입력";
	}else{
		exGrid00.formatid = "조회";
	}
	
	
	fn_treeSearch("init");
}  


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */
function fn_treeSearch(gbn){
	var sCd_Dept='0000000000';	
	
	// 00:회사, 02:본부, 03:지사 , 04:지점, 05:팀, 99:FP
	switch(gv_orgAuthCode){
		case "00":
			sCd_Dept = '0000000000'; // 선택이 없으면 기본 회사전체코드 넣어주기.
			break;
		case "02":
			sCd_Dept = comSys.getUserInfo("사업단");
			break;
		case "03":
			sCd_Dept = comSys.getUserInfo("본부");
			break;
		case "04":
			sCd_Dept = comSys.getUserInfo("지점");
			break;
		case "05":
			sCd_Dept = comSys.getUserInfo("센터");
			break;
		default:
			sCd_Dept = orgCode; // 직상점포
	}
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn", chk_closeYn.value);
  
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,false
		,false
		,false
		,"tree"
	);
}


//조회
function fn_search(){
// 	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
// 	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지사"));
// 	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
// 	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"팀")); 

	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단")); // [신전산] 사업단 > 본부 > 지점 > 센터 > 팀
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터")); 
	
	// trace("ds_tree.rowposition ===> "+ds_tree.rowposition);

	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
	
	// trace("dept0 => "+dept0+", "+" dept1 => "+dept1+", "+" dept2 => "+dept2+", "+" dept3 => "+dept3+", "+" noEmp => "+noEmp);

	ds_input.setColumn(0,"사업단코드", dept0);
	ds_input.setColumn(0,"본부코드", dept1);
	ds_input.setColumn(0,"지점코드", dept2);
	ds_input.setColumn(0,"센터코드", dept3);
	ds_input.setColumn(0,"사원코드", noEmp);
	ds_input.setColumn(0,"구분","조회");
	
	fn_dataSearch();
}

function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	if(e.clickitem != "treebutton")
    {
// 		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
// 		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지사"));
// 		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점")); 
// 		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"팀")); 

		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단"));  // [신전산] 사업단 > 본부 > 지점 > 센터 > 팀
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점")); 
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터")); 
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드")); //사원코드

		// trace("dept0 => "+dept0+", "+" dept1 => "+dept1+", "+" dept2 => "+dept2+", "+" dept3 => "+dept3+", "+" noEmp => "+noEmp);


		// 조회조건도 변경 사업단 > 본부 > 지점 > 센터
		ds_input.setColumn(0,"사업단코드", dept0);
		ds_input.setColumn(0,"본부코드", dept1);
		ds_input.setColumn(0,"지점코드", dept2);
		ds_input.setColumn(0,"센터코드", dept3);
		ds_input.setColumn(0,"사원코드",noEmp);
		ds_input.setColumn(0,"사원명","");
		ds_input.setColumn(0,"구분","조회");
		
		fn_dataSearch();
	}
}

  
//데이터 조회
function fn_dataSearch(strSvcID)
{
	var fsp ="pay:PayEmpRateF_STD_s_MEGAF";  // gv_fspGroup+"pay:PayEmpRateF_STD_s"
	var yyyyMM = div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0,"직급명","");
	ds_input.setColumn(0, "업적년월", yyyyMM); // Base.date.getDate()는 오늘 날짜 20210820
	
	fsp_clear();
	fsp_addSearch(fsp, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		,false
		,false
		,false
		,strSvcID
	);
 }
 
// 저장
function fn_save(obj:Button,  e:ClickEventInfo) {
	var fsp = "pay:PayEmpRateF_STD_i_MEGAF";  
// 	var rowchk = 0; // 저장할 데이터가 있는지 확인
// 	
// 	for(var i = 0 ; i<ds_list.rowcount ; i++){ 
//         var rowType = ds_list.getRowType(i);
//         
//         if(rowType == Dataset.ROWTYPE_INSERT || rowType == Dataset.ROWTYPE_UPDATE){
//             ds_list.setColumn(i,"업적년월",yyyyMM);
//             
//             rowchk = rowchk + 1;
//         } // End of if 
//     } // End of for


    // 저장할(변경또는 추가) 데이터가 없으면 취소
    if(ds_list.getRowCount() <= 0){
        comSys.showMsg("I0010","I");
		return;
    }
    
    
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
    
//     if(ds_list.getColumn(ds_list.rowposition,"사업단코드") == '0000000001'){ //가이브
// 		fsp = "pay:PayEmpRateF_STD_i2_MEGAF"; // gv_fspGroup   
// 	}
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			fsp		// insert
			, fsp	// update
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
			, ""
			, "ds_input=ds_list:U"	// inDs
			, ""			// outDs
			, ""		// args
			, "fn_afterSave"
			, false
		);
	}
}
 
function fn_excel(){
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
		comSys.exportExcel2(exGrid01, "사원지급율(표준)_시점별","Sheet1",false); 
	}

}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(TrId == "tree"){
		Div00.grd_tree.treeinitstatus = "collapse,null"; 
		Div00.grd_tree.setTreeStatus(0,true);
		sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
		
		
	} else if(TrId == "searchPayRule_pre") {
		// 전월복사인 경우 조회결과를 모두 저장하기 위해 ROW_TYPE 변경
        ds_list.enableevent = false;
        ds_list.updatecontrol = false;
        for(var i = 0; i < ds_list.rowcount; i++){
            ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
        }
        ds_list.enableevent = true;
        ds_list.updatecontrol = true;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		ds_input.setColumn(0,"구분","조회");
		fn_dataSearch();
	}
}

/**
 * 규정복사 콜백
 */
function fn_afterCopy(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정복사에 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정복사에 성공했습니다.", "I");
		div_ruleCopy.visible = false;
		ds_input.setColumn(0,"구분","조회");
		fn_dataSearch();
	}
}

/**
 * 규정전체삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
		ds_input.setColumn(0,"구분","조회");
		fn_dataSearch();
	}
}

/**
 * 규정삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정삭제를 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정삭제를 성공했습니다.", "I");
		ds_input.setColumn(0,"구분","조회");
		fn_dataSearch();
	}
}


/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, inputDs:Dataset, inputCD, inputNM) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_empNo.value = rtn[0];
			div_search.edt_empNm.value = rtn[1];
		}
    } else {
		div_search.edt_empNo.value = "";
		div_search.edt_empNm.value = "";
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
//전월복사
function btn_ruleCopy00_onclick(obj:Button,  e:ClickEventInfo)
{
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터")); 
	var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사원코드")); //사원코드
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"사업단코드",dept0);
	ds_input.setColumn(0,"본부코드",dept1);
	ds_input.setColumn(0,"지점코드",dept2);
	ds_input.setColumn(0,"센터코드",	 dept3);
	ds_input.setColumn(0,"사원코드",noEmp);
	ds_input.setColumn(0,"구분","전월자료");
	
	fn_dataSearch("searchPayRule_pre");
}

/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D");
}


// 기초설정 - 창 열기
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_tree.rowposition;
	var oArgs = {
		 popSeq	   : ""
		,paBonbuCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "사업단"))
		,paJisaCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "본부"))
		,paJijumCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "지점"))
		,paTeamCode  : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "센터"))
		,searchBtn  : ""
		,paYyyyMM : div_search.cp_monthCal00.getData()
	};
	             
	/*var rtn = comSys.openPopup("Pay::PayEmpRateF_STD_p01.xfdl", "PayEmpRateF_STD_p01", oArgs);*/
	var rtn = comSys.openPopup("Pay::PayEmpRateF_FF_p01.xfdl", "PayEmpRateF_STD_p01_FF", oArgs);
    
	if(rtn=="저장") {
		fn_dataSearch();
	}
}


// 규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_tree.rowposition;
	
	var oArgs = {
		paBonbuCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "사업단"))
	};
	
	/*var rtn = comSys.openPopup("Pay::PayEmpRateF_STD_p02.xfdl", "PayEmpRateF_STD_p02", oArgs);*/
	var rtn = comSys.openPopup("Pay::PayEmpRateF_FF_p02.xfdl", "PayEmpRateF_STD_p02_FF", oArgs);
	
	if(rtn=="저장") {
		fn_dataSearch();
	}
}

// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	var fsp = "pay:PayEmpRateF_STD_ad_MEGAF";
	
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터"));
	
	
	var strBonbuName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("사업단",dept0), "점포명"));
	var strJisaName = "";
	var strJijumName = "";
	var strTeamName = "";
	
	// 본부가 선택 되었으면
	if(dept1 != ""){strJisaName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("본부",dept1), "점포명"));}
	// 지점이 선택 되었으면
	if(dept2 != ""){strJijumName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("지점",dept2), "점포명"));}
	// 센터가 선택 되었으면
	if(dept3 != ""){strTeamName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("센터",dept3), "점포명"));}
	
	strJisaName = (strJisaName == "" || strJisaName == "전체") ? "" : " - " + strJisaName;
	strJijumName = (strJijumName == "" || strJijumName == "전체") ? "" : " - " + strJijumName;
	strTeamName = (strTeamName == "" || strTeamName == "전체") ? "" : " - " + strTeamName;
	


	if(ds_list.rowcount == 0) {
		comSys.showMsg("삭제할 데이터가 존재하지 않습니다.", "W");
        return;
    }
    
	// var yyyyMMdd = Base.date.getDate(); // Base.date.getDate()는 오늘 날짜를 문자열로 리턴 ex) "20210823"
	var yyyyMM = div_search.cp_monthCal00.getData();
	
	ds_inputDel.clearData();
	ds_inputDel.addRow();
	
	ds_inputDel.setColumn(0,"업적년월",yyyyMM); 
	ds_inputDel.setColumn(0, "사업단코드",dept0);
	ds_inputDel.setColumn(0, "본부코드",dept1);
	ds_inputDel.setColumn(0, "지점코드",dept2);
	ds_inputDel.setColumn(0, "센터코드",dept3);
	
	// trace("dept0 => "+dept0+", "+" dept1 => "+dept1+", "+" dept2 => "+dept2+", "+" dept3 => "+dept3);
	// trace(ds_inputDel.saveXML()); // OK
	
	
	if(comSys.showMsg("선택하신 조직[" + strBonbuName + strJisaName + strJijumName + strTeamName + "]의 전체 규정을 삭제하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addMulti(fsp, "", 0, "N");  // "fsp = pay:PayEmpRateF_STD_ad_MEGAF"; addMulti로 바꿈
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_inputDel:A"	// inDs
			, ""			// outDs
			, ""
			, "fn_afterAllDelete"
			, false
		);
	}
}


// 규정삭제 - 그리드
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(obj.formatid <> "입력") return;
	
	var fsp = "pay:PayEmpRateF_STD_d_MEGAF";  // gv_fspGroup 삭제
	var toolText = obj.getCellProperty("body",e.cell,"tooltiptext"); // 그리드의 입력 포맷에서 규정삭제, 찾기, 삭제
	
	if(toolText == "규정삭제"){
        var seq			 = ds_list.getColumn(ds_list.rowposition, "SEQ");
        var strStartDate = ds_list.getColumn(ds_list.rowposition, "시작일자");
        var strEmpCode	 = ds_list.getColumn(ds_list.rowposition, "사원코드");
        
        if(seq == '0'){
			comSys.showMsg("없는 규정입니다.","I");
			return;
        }
        
		strStartDate = strStartDate.substring(0, 4) + "-" + strStartDate.substring(4, 6) + "-" + strStartDate.substring(6, 8);

        var strMsg = "선택하신 규정[사원코드 : " + strEmpCode;
        strMsg += ", 계약기간 : " + strStartDate + "]을 삭제하시겠습니까?";
        
//         if(ds_list.getColumn(ds_list.rowposition,"사업단코드") == '0000000001'){ //가이브
// 			fsp = gv_fspGroup+"pay:PayEmpRateF_STD_d2"; 
// 		}
        
        if(comSys.showMsg(strMsg, "Q")) {
			fsp_clear();
			fsp_addSingle(fsp, "", 0, "N");
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input="	// inDs
				, ""			// outDs
				, "SEQ="+seq
					+" 업적년월"+strStartDate
				, "fn_afterDelete"
				, false
			);
        }
	}
	
	if(toolText == "찾기") {
		var	rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01");
		
		if(!Base.isEmpty(rtn)) {
			ds_list.setColumn(ds_list.rowposition, "해촉시지급관리자코드", rtn[0]);
			ds_list.setColumn(ds_list.rowposition, "해촉시지급관리자명", rtn[1]);
		}
    }
    
	if(toolText == "삭제") {
		ds_list.setColumn(ds_list.rowposition, "해촉시지급관리자코드", "");
        ds_list.setColumn(ds_list.rowposition, "해촉시지급관리자명", "");
    }
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}
// 폐쇄 해촉자 포함 -> P_조직사원트리  '0000000855','T' T=퇴직자여부 포함
function Div00_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch("init");
}
