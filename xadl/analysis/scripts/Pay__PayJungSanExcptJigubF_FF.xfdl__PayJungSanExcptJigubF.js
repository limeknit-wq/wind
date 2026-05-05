/********************************************************************************
 * Name			: PayJungSanExcptJigubF.xfdl
 * Title		: 사원별오버라이드등록(에프용)
 * Desc			: 사원별오버라이드등록(에프용)
 * 작성자		: 박지영
 * 작성일		: 2021.02.25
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
	
	// 공통코드 설정
	var param = [
			{code:"HU202", dsName:"ds_HU202", selecttype:"B", targetObj:exGrid00,bindcolumn:"재직구분",edit:false}	
		];

	//공통코드 가져오기
	gfn_comCode(param);


	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전
	

	//2021.02.01 전체권한자외 수정 불가처리
	if(gv_orgAuthCode == '00'){
		btn_ruleCopy00.visible = true; //전월복사
		btn_ruleCopy.visible = true; //복사
		btn_AllDel.visible = true; //전체삭제
		
		btn_Add.visible = true; //행추가
		btn_Del.visible = true; //행삭제
		cmb_appAll.visible = true; //관리자종류
		mea_appAll.visible = true; //관리자지급율
		btn_appAll.visible = true; //일괄처리
		
		exGrid00.formatid = "입력";
	}else{
		exGrid00.formatid = "조회";
	}
	
	
	fn_treeSearch("init");
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	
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
	ds_in_tree.setColumn(0, "CD_DEPT", '0000000000'); //에프프랜드 (0000000000 = 메가)
	ds_in_tree.setColumn(0, "sGbn", chk_closeYn.value);
  
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false); // P_조직사원트리(#CD_DEPT#, #sGbn#) 은 신전산으로 되어있음)
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs (0000000335, 'T')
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
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터")); 
	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
	
	// trace("dept0 = "+dept0+"\n"+"dept1 = "+dept1+"\n"+"dept2 = "+dept2+"\n"+"dept3 = "+dept3+"\n"+"noEmp = "+noEmp+"\n");

	ds_input.setColumn(0, "업적년월", div_search.cp_monthCal00.getData());
	ds_input.setColumn(0, "사업단코드", dept0);
	ds_input.setColumn(0, "본부코드", dept1);
	ds_input.setColumn(0, "지점코드", dept2);
	ds_input.setColumn(0, "센터코드", dept3);
	ds_input.setColumn(0, "사원코드", noEmp);
	ds_input.setColumn(0, "구분", "조회");
	
	
	fn_dataSearch();
}

function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단"));
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점")); 
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터")); 
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드")); //사원코드
		
		// trace("dept0 = "+dept0+"\n"+"dept1 = "+dept1+"\n"+"dept2 = "+dept2+"\n"+"dept3 = "+dept3+"\n"+"noEmp = "+noEmp+"\n");
		
		ds_input.setColumn(0, "업적년월", div_search.cp_monthCal00.getData());
		ds_input.setColumn(0, "사업단코드", dept0);
		ds_input.setColumn(0, "본부코드", dept1);
		ds_input.setColumn(0, "지점코드", dept2);
		ds_input.setColumn(0, "센터코드",	 dept3);
		ds_input.setColumn(0, "사원코드", noEmp);
		ds_input.setColumn(0, "사원명", "");
		ds_input.setColumn(0, "구분", "조회");
		
		fn_dataSearch();
	}
}

  
//데이터 조회
function fn_dataSearch(strSvcID)
{
	var fsp = "pay:PayJungSanExcptJigubF_s3_MEGAF";  
	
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
	var fsp_i = "pay:PayJungSanExcptJigubF_i3_MEGAF";
	var fsp_d = "pay:PayJungSanExcptJigubF_d3_MEGAF";
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        return;
    }
    
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
	
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			fsp_i		// insert
			, fsp_i	// update
			, fsp_d	// delete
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
		comSys.exportExcel2(exGrid01, "사원별오버라이드등록","Sheet1",false); 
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
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) { // nDataset: [ds_input | ds_list ]
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") { // fn_schSawon("I", ds_input, "사원코드", "사원명");
		// trace("옵션 'l'");
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
// 			nDataset.setColumn(0, nSawonCD, rtn[0]); // nSawonCD = '사원코드'
// 			nDataset.setColumn(0, nSawonNM, rtn[1]); // nSawonNM = '사원명'

			nDataset.setColumn(nDataset.rowposition, nSawonCD, rtn[0]);
			nDataset.setColumn(nDataset.rowposition, nSawonNM, rtn[1]);
		}
    } else if(nActType == "appAllEmp"){
    
		// trace("옵션 'appAllEmp'");
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var col = null; // [0] : 사원코드, [1] : 사원명
        
        switch(cmb_appAllEmp.value){
            case "관리자1" : col = ["장기관리자코드1","장기관리자명1"]; break;
            case "관리자2" : col = ["장기관리자코드2","장기관리자명2"]; break;
            case "관리자3" : col = ["장기관리자코드3","장기관리자명3"]; break;
            case "관리자4" : col = ["장기관리자코드4","장기관리자명4"]; break;
            case "관리자5" : col = ["장기관리자코드5","장기관리자명5"]; break;
            case "관리자_일반" : col = ["일반관리자코드1","일반관리자명1"]; break;
            case "관리자_자동차" : col = ["자동차관리자코드1","자동차관리자명1"]; break;
            case "관리자_자동차추가1" : col = ["자동차추가관리자코드1","자동차추가관리자명1"]; break;
            case "관리자_자동차추가2" : col = ["자동차추가관리자코드2","자동차추가관리자명2"]; break;
            default: return;
        } // End of if
        
        for(var i = 0; i < ds_list.rowcount; i++){
            ds_list.setColumn(i,col[0],rtn[0]);
            ds_list.setColumn(i,col[1],rtn[1]);
        } // End of for
        
        alert(cmb_appAllEmp.text+" 일괄입력 완료");
		
    
    } else { // ex) 'D' fn_schSawon("D", ds_list, "장기관리자코드1", "장기관리자명1");

// 		nDataset.setColumn(0, nSawonCD, ""); // 0이 아니라 현재 클릭된 cell의 행 번호가 와야함
// 		nDataset.setColumn(0, nSawonNM, "");
		return; // >>> 'D' 옵션은 필요없는 코드임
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
	ds_input.setColumn(0, "사업단코드", dept0);
	ds_input.setColumn(0, "본부코드", dept1);
	ds_input.setColumn(0, "지점코드", dept2);
	ds_input.setColumn(0, "센터코드", dept3);
	ds_input.setColumn(0, "사원코드", noEmp);
	ds_input.setColumn(0, "구분", "전월자료");
	ds_input.setColumn(0, "업적년월", div_search.cp_monthCal00.getData());
	
	fn_dataSearch("searchPayRule_pre");
}

/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = {
		paYyyyMM: div_search.cp_monthCal00.getData()
	};
	
	var rtn = comSys.openPopup("Pay::PayJungSanExcptJigubF_p01_FF.xfdl", "PayJungSanExcptJigubF_p01_FF", oArgs);
	
	if(rtn=="저장") {
		fn_dataSearch();
	}
}

// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	var fsp = "pay:PayJungSanExcptJigubF_ad3_MEGAF";
	
	var yyyyMM = div_search.cp_monthCal00.getData();
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터"));
	
	var strBonbuName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("사업단",dept0), "점포명"));
	var strJisaName = "";
	var strJijumName = "";
	var strTeamName = "";
	
	if(dept1 != ""){strJisaName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("본부",dept1), "점포명"));}
	if(dept2 != ""){strJijumName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("지점",dept2), "점포명"));}
	if(dept3 != ""){strTeamName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRow("센터",dept3), "점포명"));}
	
	strJisaName = (strJisaName == "" || strJisaName == "전체") ? "" : " - " + strJisaName; // 본부(신전산)
	strJijumName = (strJijumName == "" || strJijumName == "전체") ? "" : " - " + strJijumName; // 지점(신전산)
	strTeamName = (strTeamName == "" || strTeamName == "전체") ? "" : " - " + strTeamName; // 센터(신전산)

	if(ds_list.rowcount == 0) {
		comSys.showMsg("삭제할 데이터가 존재하지 않습니다.", "W");
        return;
    }
	
	ds_inputDel.clearData();
	ds_inputDel.addRow();
	ds_inputDel.setColumn(0, "업적년월", yyyyMM);
	ds_inputDel.setColumn(0, "사업단코드", dept0);
	ds_inputDel.setColumn(0, "본부코드", dept1);
	ds_inputDel.setColumn(0, "지점코드", dept2);
	ds_inputDel.setColumn(0, "센터코드", dept3);
	
	
	if(comSys.showMsg("선택하신 조직[" + strBonbuName + strJisaName + strJijumName + strTeamName + "]의 전체 규정을 삭제하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addSingle(fsp, "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_inputDel"	// inDs
			, ""			// outDs
			, ""
			, "fn_afterAllDelete"
			, false
		);
	}
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}




//일괄처리
function btn_appAll_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var cmb = null; // 적용칼럼
	var mea = null; // 적용값
	var ds = ds_list;
	var rowcnt = ds.rowcount;
	
	if(ds.rowcount <= 0){
        comSys.showMsg("적용할 데이터가 없습니다.","I");
        return;
	}
	
	// 여기에 문제있음
	cmb = cmb_appAll.value; // 적용칼럼 (지급율 Combo)
	mea = mea_appAll.value; // 적용값 (지급율 MaskEdit)
	
	
	for(var i = 0; i < rowcnt; i++){
       ds.setColumn(i,cmb,mea);
	}
}


//일괄입력
function btn_appAllEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount <= 0){
        alert("처리할 데이터가 없습니다.");
        return;
	}
	
	if(!comSys.showMsg(cmb_appAllEmp.text+" 일괄입력을 진행하시겠습니까?","Q")){
        return;
	}
	
	fn_schSawon("appAllEmp");
}

//일괄삭제
function btn_appAllEmpDel_onclick(obj:Button,  e:ClickEventInfo)
{
	var col = null; // [0] : 사원코드, [1] : 사원명
    
    if(ds_list.rowcount <= 0){
        alert("처리할 데이터가 없습니다.");
        return;
	}
	
	if(!comSys.showMsg(cmb_appAllEmp.text+" 일괄초기화를 진행하시겠습니까?","Q")){
        return;
	}
	
    switch(cmb_appAllEmp.value){
        case "관리자1" : col = ["장기관리자코드1","장기관리자명1"]; break;
        case "관리자2" : col = ["장기관리자코드2","장기관리자명2"]; break;
        case "관리자3" : col = ["장기관리자코드3","장기관리자명3"]; break;
        case "관리자4" : col = ["장기관리자코드4","장기관리자명4"]; break;
        case "관리자5" : col = ["장기관리자코드5","장기관리자명5"]; break;
        case "관리자_일반" : col = ["일반관리자코드1","일반관리자명1"]; break;
        case "관리자_자동차" : col = ["자동차관리자코드1","자동차관리자명1"]; break;
        case "관리자_자동차추가1" : col = ["자동차추가관리자코드1","자동차추가관리자명1"]; break;
        case "관리자_자동차추가2" : col = ["자동차추가관리자코드2","자동차추가관리자명2"]; break;
        default: return;
    } // End of if
    
    for(var i = 0; i < ds_list.rowcount; i++){
        ds_list.setColumn(i,col[0],"");
        ds_list.setColumn(i,col[1],"");
    } // End of for
    
    comSys.showMsg(cmb_appAllEmp.text+" 일괄초기화 완료","I");
}


//행추가 (기존코드)
// function btn_Add_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var val = comSys.transNullToEmpty(Div00.cp_monthCal00.getData());
// 	
// 	if(val == ""){
//         comSys.showMsg("업적년월을 선택해주세요.","I");
//         return false;
// 	}
// 	var nRow = ds_list.addRow();
// 	ds_list.setColumn(nRow,"계약시작년월", val);
// 	ds_list.setColumn(nRow,"계약종료년월", val);
// }

//행추가 (기존코드)
function btn_Add_onclick(obj:Button,  e:ClickEventInfo)
{
	var yyyyMM = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow, "업적년월", yyyyMM);
	ds_list.setColumn(nRow, "계약시작년월", yyyyMM);
	ds_list.setColumn(nRow, "계약종료년월", yyyyMM);
	
}



//행삭제
function btn_Del_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.deleteRow(ds_list.rowposition); 
}

// 그리드
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(obj.formatid <> "입력") return;
	
	var tooltipText = obj.getCellProperty("body",e.cell,"tooltiptext");


	// 사원찾기
    if(tooltipText == "사원찾기"){		
		fn_schSawon("I", ds_list, "사원코드", "사원명");
    }
    
    // 관리자1
    if(tooltipText == "관리자1"){
		fn_schSawon("I", ds_list, "장기관리자코드1", "장기관리자명1");
    }
    
    // 관리자2
    if(tooltipText == "관리자2"){
		fn_schSawon("I", ds_list, "장기관리자코드2", "장기관리자명2");
    }
    
    // 관리자3
    if(tooltipText == "관리자3"){
		fn_schSawon("I", ds_list, "장기관리자코드3", "장기관리자명3");
    }
    
    // 관리자4
    if(tooltipText == "관리자4"){
		fn_schSawon("I", ds_list, "장기관리자코드4", "장기관리자명4");
    }    
    
    // 관리자5
    if(tooltipText == "관리자5"){
		fn_schSawon("I", ds_list, "장기관리자코드5", "장기관리자명5");
    }  
    
     // (일반)
    if(tooltipText == "일반"){
		fn_schSawon("I", ds_list, "일반관리자코드1", "일반관리자명1");
    }  
     // (자동차)
    if(tooltipText == "자동차"){
		fn_schSawon("I", ds_list, "자동차관리자코드1", "자동차관리자명1");
    }  
    
     // (자동차추가1)
    if(tooltipText == "자동차추가1"){
		fn_schSawon("I", ds_list, "자동차추가관리자코드1", "자동차추가관리자명1");
    }
    
    // (자동차추가2)
    if(tooltipText == "자동차추가2"){
		fn_schSawon("I", ds_list, "자동차추가관리자코드2", "자동차추가관리자명2");
    }   
    
    /********************************** 초기화 **********************************/
    
    // 관리자1
    if(tooltipText == "관리자1초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "장기관리자코드1", "장기관리자명1");
		ds_list.setColumn(e.row, "장기관리자코드1", "");
		ds_list.setColumn(e.row, "장기관리자명1", "");
		ds_list.setColumn(e.row, "장기관리자율1", 0); 
		// trace("관리자1초기화 버튼 누름"+"  "+"e.row ===> "+e.row); // e.row(행 인덱스) 잘 출력됨
    }
    
    // 관리자2
    if(tooltipText == "관리자2초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "장기관리자코드2", "장기관리자명2");
		ds_list.setColumn(e.row, "장기관리자코드2", "");
		ds_list.setColumn(e.row, "장기관리자명3", "");
		ds_list.setColumn(e.row, "장기관리자율2", 0);
    }
    
    // 관리자3
    if(tooltipText == "관리자3초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "장기관리자코드3", "장기관리자명3");
		ds_list.setColumn(e.row, "장기관리자코드3", "");
		ds_list.setColumn(e.row, "장기관리자명3", "");
		ds_list.setColumn(e.row, "장기관리자율3", 0);
	}
    
    // 관리자4
    if(tooltipText == "관리자4초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "장기관리자코드4", "장기관리자명4");
		ds_list.setColumn(e.row, "장기관리자코드4", "");
		ds_list.setColumn(e.row, "장기관리자명4", "");
		ds_list.setColumn(e.row, "장기관리자율4", 0);
    }    
    
    // 관리자5
    if(tooltipText == "관리자5초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "장기관리자코드5", "장기관리자명5");
		ds_list.setColumn(e.row, "장기관리자코드5", "");
		ds_list.setColumn(e.row, "장기관리자명5", "");
		ds_list.setColumn(e.row, "장기관리자율5", 0);
    }  
    
     // (일반)
    if(tooltipText == "일반초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "일반관리자코드1", "일반관리자명1");
		ds_list.setColumn(e.row, "일반관리자코드1", "");
		ds_list.setColumn(e.row, "일반관리자명1", "");
		ds_list.setColumn(e.row, "일반관리자율1", 0);
    }  
     // (자동차)
    if(tooltipText == "자동차초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "자동차관리자코드1", "자동차관리자명1");
		ds_list.setColumn(e.row, "자동차관리자코드1", "");
		ds_list.setColumn(e.row, "자동차관리자명1", "");
		ds_list.setColumn(e.row, "자동차관리자율1", 0);
    }  
    
     // (자동차추가1)
    if(tooltipText == "자동차추가1초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "자동추가차리자코드1", "자동차추가관리자명1");
		ds_list.setColumn(e.row, "자동차추가관리자코드1", "");
		ds_list.setColumn(e.row, "자동차추가관리자명1", "");
		ds_list.setColumn(e.row, "자동차추가관리자율1", 0);
    }  
    
     // (자동차추가2)
    if(tooltipText == "자동차추가2초기화"){
		if(!comSys.showMsg(tooltipText+" 하시겠습니까?", "Q")) return;
		// fn_schSawon("D", ds_list, "자동추가차리자코드2", "자동차추가관리자명2");
		ds_list.setColumn(e.row, "자동차추가관리자코드2", "");
		ds_list.setColumn(e.row, "자동차추가관리자명2", "");
		ds_list.setColumn(e.row, "자동차추가관리자율2", 0);
    }
}
// 폐쇄 해촉자 포함 -> P_조직사원트리  '0000000855','T' T=퇴직자여부 포함
function Div00_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch("init");
}
