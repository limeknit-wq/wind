/********************************************************************************
 * Name			: PayEtcDeductIncome_MegaNet.xfdl
 * Title		: 예외처리[수입_지급]
 * Desc			: 예외처리[수입_지급]
 * 작성자		: O.J.M
 * 작성일		: 2017.07.14
 * 변경사항		: 
 
 * 엑셀업로드로 데이터가 들어가는 데이터셋의 칼럼순서는 순서에 맞는 엑셀양식을 앞으로,
    프로그램내에서 보여지거나 가공하는 칼럼은 뒷쪽으로 생성한다.
    이유 : 엑셀업로드 데이터는 칼럼index로 처리됨
 
 * 신전산 메가넷 프로그램 이관/수정 작업, 2020-02-05
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_fspGroup = "2.mega/";

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_excelUploadYn = "N";
var fv_NO_EMP = gv_userId; // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME = gv_userName; // comSys.getUserInfo("NM_KORNAME");
var fv_ORG_LEVEL_CODE = comSys.getUserInfo("조직권한코드");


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
	
	//공통코드 설정
	var param = [
		{code:"IS01",	dsName:"ds_insure",		selecttype:"A", targetObj:div_search.cbo_insure}			// 보험사(검색영역)
		,{code:"IS320",	dsName:"ds_deduct",		selecttype:"A", targetObj:div_search.Combo00}			// 공제항목(검색영역)
		,{code:"IS01",	dsName:"ds_insure2",	selecttype:"S", targetObj:null}	// 보험사
		,{code:"IS01",	dsName:"ds_IS01",		selecttype:"", targetObj:null}	// 보험사
		,{code:"IS320",	dsName:"ds_deduct2",	selecttype:"", targetObj:null}	// 공제항목
		,{code:"IS310",	dsName:"ds_IS310",	selecttype:"", targetObj:null}	// 지급-항목코드
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -3);									// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; // 콤보갯수변경
	div_search.cp_monthCal00.setData(today);
	
    div_search.cp_monthCal00.setData(gv_LastMonth);
    cp_monthCal00.setData(gv_LastMonth);
    
    div_search.cp_search_date.setData([bToday,today]);
    // 건수표기
    sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(ds_list)";
    
    fn_searchCode_IS310(); // 지급-수당항목
    
    // 전체권한 하위는 예외구분 기초값 "지급"으로 설정
    if(fv_ORG_LEVEL_CODE != "00"){
        div_search.Radio00.value = "지급";
    }
    
    // 집계버튼 색
    if(div_search.btn_05.enable){
        div_search.btn_05.style.background = "#35455cff";
    }else{
        div_search.btn_05.style.background = "#ccccccff";
    }
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */ 
function fn_search() {
	
	//엑셀 업로드 여부 체크 2020.04.10 손혜진 추가 - 담당자가 [저장]이 아닌 [수수료집계]를 누르는 일이 발생..ㅋ
    fv_excelUploadYn = "N";
	
	var sDate = div_search.cp_monthCal00.getData();
	// var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	var sCdDept = div_search.exOrg_dept.getData();
	
	var insureCd = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var actTypeNm = comSys.transNullToEmpty(div_search.Combo00.value);
	var collectEmpCd = comSys.transNullToEmpty(div_search.edt_collectSw_cd.value);
	var procEmpCd = comSys.transNullToEmpty(div_search.edt_procSw_cd.value);
	var actTypeNm_1 = comSys.transNullToEmpty(div_search.Combo01.value);
	
	fn_searchCode_IS310();
	
	ds_list.clearData();
	ds_input.clearData();
	ds_input.addRow();
	
	ds_input.setColumn(0, "업적년월",sDate);
	ds_input.setColumn(0, "본부코드",sCdDept[0].code);
	ds_input.setColumn(0, "지사코드",sCdDept[1].code);
	ds_input.setColumn(0, "지점코드",sCdDept[2].code);
	ds_input.setColumn(0, "팀코드",sCdDept[3].code);
	ds_input.setColumn(0, "수금사원코드",collectEmpCd);
	ds_input.setColumn(0, "수금사원코드",collectEmpCd);
    ds_input.setColumn(0, "처리사원코드",procEmpCd);
    ds_input.setColumn(0, "보험사코드",insureCd);
    ds_input.setColumn(0, "예외처리구분",div_search.Radio00.value);
    ds_input.setColumn(0, "지급_공제항목",actTypeNm);
    ds_input.setColumn(0, "등록사원코드",fv_NO_EMP);
    
    fsp_clear();
    
    fsp_addSearch(fv_fspGroup+"pay:PayEtcDeductIncome_MegaNet_s", false);
    // connect the server 
    fsp_callService(
        ""
        , ""
        , "ds_input=ds_input"		// inDs
        , "ds_list=ds_output"		// outDs
        , "" // args
        , "fn_afterSearch"
        , true
    );
}

/**
 * 저장 호출
 */
function fn_save() {
    // 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
        comSys.showMsg("I0010","I");
        return;
    }
    
    // 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
    // 저장 확인 메세지
    if(!comSys.showMsg("C0001","Q")) {
        return
    }
    
    fsp_clear();
    fsp_addSave(
        fv_fspGroup+"pay:PayEtcDeductIncome_MegaNet_i"		// insert
        ,fv_fspGroup+"pay:PayEtcDeductIncome_MegaNet_i"	// update
        ,fv_fspGroup+"pay:PayEtcDeductIncome_MegaNet_d"	// delete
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
        , "ds_input=ds_list:U" // inDs
        , "" // outDs
        , "" // args
        , "fn_afterSave"
        , false
    );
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
	if(!comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
        return;
	} // End of if
	
	comSys.exportExcel2(exGrid00, "예외처리내역", "Sheet1");   
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg,TrId) {
	switch (TrId) {
		case "IS310_1":
			ds_jigubPayType01.insertRow(0);
			ds_jigubPayType01.setColumn(0,"항목코드","");
			ds_jigubPayType01.setColumn(0,"수당항목명","- 전체 -");
			div_search.Combo01.index = 0;
			break;
		default : break;
		
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {		
		comSys.showMsg("E0002", "W", ["저장"]);
		return;
    }
    
    comSys.showMsg("I0004","I");
    fn_search();
}

/**
 * 삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
		return;
	}
	
	comSys.showMsg("일괄 삭제되었습니다.", "I");
    fn_search();
}

/**
 * 집계 콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "W", ["집계"]);
		return;
	}
	
	comSys.showMsg("집계가 완료되었습니다.", "I");
	
	//엑셀 업로드 여부 체크 2020.04.10 손혜진 추가 - 담당자가 [저장]이 아닌 [수수료집계]를 누르는 일이 발생..ㅋ
    fv_excelUploadYn = "N";
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 예외처리-지급, 등록된 항목조회, 2019-12-10기준 수수료 > 예외처리 > 예외처리[지급]항목관리 프로그램 확인
*/
function fn_searchCode_IS310(){ 
    /*
    var sDate = div_search.cp_monthCal00.getData();  // 업적년월

    fsp_clear();
    fsp_addSearch("account:PayEtcDeductMaster_s", false);

    // connect the server 
    fsp_callService(
        ""
        ,""
        ,""	// inDs
        ,"ds_jigubPayType=ds_output"	// outDs
        ,"업적년월="+sDate	// args 
        ,"fn_afterSearch"
        ,true
        ,false
        ,false
    );
    */
}
//지급공제항목
function fn_searchCode_IS310_1(){ 
    /*
    var sDate = div_search.cp_monthCal00.getData();  // 업적년월
	ds_jigubPayType01.clearData();
    fsp_clear();
    fsp_addSearch("account:PayEtcDeductMaster_s", false);

    // connect the server 
    fsp_callService(
        ""
        ,""
        ,""	// inDs
        ,"ds_jigubPayType01=ds_output"	// outDs
        ,"업적년월="+sDate	// args 
        ,"fn_afterSearch"
        ,true
        ,false
        ,false
        ,"IS310_1"
    );
    */
}

/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = gv_DeptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 사원 조회 팝업 (그리드에서 호출)
 */
function fn_openSawonPop() {
	var oArgs = "";
	
	return comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
}

/**
 * 사원 조회 팝업
 */
function fn_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = fn_openSawonPop();
    
    if(!Base.isEmpty(rtn)) {
		switch (inputCD) {
			case "수금사원코드":
				div_search.edt_collectSw_cd.value = rtn[0];
				div_search.edt_collectSw_nm.value = rtn[1];
				break;
			case "처리사원코드":
				div_search.edt_procSw_cd.value = rtn[0];
				div_search.edt_procSw_nm.value = rtn[1];
				break;
			default: break;
		}
	}
}

/**
 * 사원 검색 초기화
 */
function fn_initSawon(inputCD, inputNM) {

	switch (inputCD) {
		case "수금사원코드":
			div_search.edt_collectSw_cd.value = rtn[0];
			div_search.edt_collectSw_nm.value = rtn[1];
			break;
		case "처리사원코드":
			div_search.edt_procSw_cd.value = rtn[0];
			div_search.edt_procSw_nm.value = rtn[1];
			break;
		default: break;	
	}
}

/**
 * 엑셀자료 업로드
 */
function fn_uploadExcel() {
	var sPath = "";
	
	if(!comSys.showMsg("["+div_search.Radio00.text+"]의 엑셀업로드를 진행하시겠습니까?","Q","")){
        return;
	}
	
	sPath = comSys.fileDialog("LOAD", "", "");
	
	if(sPath == ""){
        return;
	}
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
	exGrid00.redraw(false);
	ds_list.enableevent = false;
    
    try{
        var bSucc = comSys.oExtComp.excelMultiImportByIndex(
            sPath
            ,[0, ds_list.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
        );
        
        if(bSucc == -1) {
            this.setWaitCursor(false, true);
            return false;
        }
        
        for(var i = 0; i < ds_list.rowcount; i++) {
            var insuCode = comSys.transNullToEmpty(ds_IS01.lookup("NM_CODE",ds_list.getColumn(i,"보험사명"),"CD_CODE")); // 보험사명으로 보험사코드 찾기
        
            ds_list.setColumn(i, "업적년월",div_search.cp_monthCal00.getData());
            //ds_list.setColumn(i, "예외처리구분",	"수입");
            ds_list.setColumn(i,"예외처리구분",div_search.Radio00.value);
            ds_list.setColumn(i, "일련번호",0);
            ds_list.setColumn(i, "엑셀등록여부","Y");
            ds_list.setColumn(i, "예외처리구분",div_search.Radio00.value);
            ds_list.setColumn(i, "보험사코드",insuCode);
        }
        
        //엑셀 업로드 여부 체크 2020.04.10 손혜진 추가 - 담당자가 [저장]이 아닌 [수수료집계]를 누르는 일이 발생..ㅋ
        fv_excelUploadYn = "Y";
	}catch(error){
        trace("excel error");
	} // End of try-catch
	
	exGrid00.redraw(true);	 
	ds_list.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

/**
 * 집계
*/
function fn_doCalculation(){
	//타임아웃 설정 30분
	// application.httptimeout = 1800;

	var dept = div_search.exOrg_dept.getData();
	var bonbuCode = dept[0].code; // 본부코드
	var sDate = div_search.cp_monthCal00.getData();
	var msg = "< "+dept[0].data+" > 사업단의 "+sDate+" 수수료를 집계 하시겠습니까?"; // 메세지
	
    if (bonbuCode == '' || bonbuCode =='00000'){
        comSys.showMsg("사업단을 선택하세요.","E",null);
        return;
    }
	
	if(!comSys.showMsg(msg,"Q","")){
        return;
	}

    ds_calculation.clearData();
    ds_calculation.addRow();
	ds_calculation.setColumn(0, "업적년월",sDate);
	ds_calculation.setColumn(0, "점포코드",bonbuCode);
	ds_calculation.setColumn(0, "등록사원코드",fv_NO_EMP);
	
	fsp_clear();
	
    //P_지급수수료계산_통합
    fsp_addMulti("pay:FPInComeCalcPgm_iu", "", 0, "", "N");
    // 서버 호출 
    fsp_callService(
        ""
        ,""
        ,"ds_input=ds_calculation" // inDs
        ,"" // outDs
        ,""
        ,"fn_afterBatch"
        ,true
    );
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 수금사원 찾기
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("수금사원코드", "수금사원명");
}

// 수금사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("수금사원코드", "수금사원명");
}

// 처리사원 찾기
function div_search_btn_schProcSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("처리사원코드", "처리사원명");
}

// 처리사원 초기화
function div_search_btn_initProcSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("처리사원코드", "처리사원명");
}


// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_list.addRow();
    ds_list.setColumn(nRow,"업적년월",div_search.cp_monthCal00.getData());
    ds_list.setColumn(nRow,"예외처리구분",div_search.Radio00.value);
    ds_list.setColumn(nRow,"일련번호",0);
    ds_list.setColumn(nRow,"엑셀등록여부","N");
    ds_list.setColumn(nRow,"지급액",0);
    ds_list.setColumn(nRow,"공제액",0);
}

// 행삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	var ds = ds_list;
	
	// 선택값 체크 시작 -----------------------------
	var fds = new FilteredDataset();
	fds.binddataset = ds;
	fds.filter("선택여부 == '1'");
	
	if(fds.rowcount <= 0){
        comSys.showMsg("I0010","E","");
        return;
	} // End of if
	
	fds = null;
	// 선택값 체크 종료 -----------------------------
	
	ds.enableevent = false;
	for(var i = (ds_list.rowcount-1); i >= 0; i--){
        var day = ds.getColumn(i,"업적년월");
        
        if(comSys.transNullToEmpty(ds.getColumn(i,"선택여부")) != "1"){
            continue;
        } // End of if
        
        // 선택한 데이터의 마감월이 1개월 전까지만 삭제할 수 있게 처리
        if(day > b2Today.substring(0, 6)) {
            ds.deleteRow(i);
        } else {
            comSys.showMsg("해당월은 마감되어 삭제가 불가능합니다.", "W");
            ds.rowposition = i;
            break;
        } // End of if-else
	} // End of if
	ds.enableevent = true;
}

// 일괄삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	var delMonth = cp_monthCal00.getData();
	var delMonthF = delMonth.substr(0,4)+"-"+delMonth.substr(4,2);
	var pGbn = div_search.Radio00.value; // 예외처리구분
	var msg = "[업젹년월: "+delMonthF+", 예외처리구분: "+pGbn+"]의 모든 데이터를 삭제하시겠습니까?\r\n(로그인한 사원이 등록한 데이터만 삭제됩니다.)";
	
	if(delMonth < b2Today.substring(0, 6)) {
        comSys.showMsg("해당월은 마감되어 삭제가 불가능합니다.", "E");
        return;
	}
	
	if(!comSys.showMsg(msg,"Q",""))
	
	ds_inputAD.clearData();
	ds_inputAD.addRow();
	ds_inputAD.setColumn(0,"업적년월",delMonth);
	ds_inputAD.setColumn(0,"예외처리구분",pGbn);
	
	fsp_clear();
    fsp_addSingle(fv_fspGroup+"pay:PayEtcDeductIncome_MegaNet_ad", "", 0, "N")
    fsp_callService(
        ""
        , ""
        , "ds_input=ds_inputAD" // inDs
        , "" // outDs
        , "" // args
        , "fn_afterAllDelete"
        ,false
    );
}


// 사원 찾기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
    var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");

	if(tooltip == "지사장선택") {
		var ds = ds_list;
		var nRow = ds.rowposition;
		var rtn = fn_openSawonPop();
		
		if(Base.isEmpty(rtn)){
            return;
		}
		
        ds.setColumn(nRow, "지사장코드",rtn[0]);
        ds.setColumn(nRow, "지사장명",rtn[1]);
	}
	
	if(tooltip == "수금사원선택") {
		var ds = ds_list;
		var nRow = ds.rowposition;
		var rtn = fn_openSawonPop();
		
		if(Base.isEmpty(rtn)){
            return;
		}
		
		ds.setColumn(nRow, "수금사원",rtn[0]);
        ds.setColumn(nRow, "수금사원명",rtn[1]);
        
        ds.setColumn(nRow, "본부코드",rtn[45]);
        ds.setColumn(nRow, "본부명",rtn[46]);
        ds.setColumn(nRow, "지사코드",rtn[5]);
        ds.setColumn(nRow, "지사명",rtn[6]);
        ds.setColumn(nRow, "지점코드",rtn[9]);
        ds.setColumn(nRow, "지점명",rtn[10]);
        ds.setColumn(nRow, "팀코드",rtn[11]);
        ds.setColumn(nRow, "팀명",rtn[12]);
	} // End of if
}


// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.clearData();
	fn_searchCode_IS310();
	fn_uploadExcel();
}

// 엑셀양식 다운로드
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.ExportMultSheet("예외처리양식_수입","grd_list00::예외처리양식_수입::양식",0);
}

// 집계
function div_search_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{

    /*
	var sDate = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y 년 %m 월");
	
	if(!confirm("[ " + sDate + " ] 지급수수료를 집계 하시겠습니까?", "Question", "question") ) {
		return false;
	} else {
		//Display_Message("[ 지급수수료 [정산] 작업 중 입니다.", true);
	}
	
	fnc_save02();
	
	*/
	//엑셀 업로드 여부 체크 2020.04.10 손혜진 추가 - 담당자가 [저장]이 아닌 [수수료집계]를 누르는 일이 발생..ㅋ
    
	if(fv_excelUploadYn == "Y"){
		comSys.showMsg("업로드 후 [저장] 진행을 하지않았습니다. 저장 또는 재조회 후 집계하세요.","W","")
		return;
	}
	
	fn_doCalculation();
}

function div_search_cp_monthCal00_onkillfocus(obj:cp_monthCal, e:KillFocusEventInfo)
{
	fn_searchCode_IS310_1();
}

function fn_section_S(obj:Button,  e:ClickEventInfo)
{
	var collect_Sw 	= comSys.transNullToEmpty(div_search.edt_collectSw_cd.value);    //수금사원코드
	var proc_Sw 	= comSys.transNullToEmpty(div_search.edt_procSw_cd.value); 		   //처리사원코드
	var search_date = div_search.cp_search_date.getData();  //구간조회년월
	var insureCd = comSys.transNullToEmpty(div_search.cbo_insure.value);  //보험사코드
	var actTypeNm = comSys.transNullToEmpty(div_search.Combo00.value);    //지급_공제항목
	var sCdDept = div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(collect_Sw) && Base.isEmpty(proc_Sw))
	{
		comSys.showMsg("수금사원 또는 처리사원을 입력해주시기 바랍니다.","E");
		return -1;
	}
	
	ds_list.clearData();
	ds_input_section.clearData();
	ds_input_section.addRow();
	
	ds_input_section.setColumn(0, "사업단코드",sCdDept[0].code);
	ds_input_section.setColumn(0, "본부코드",sCdDept[1].code);
	ds_input_section.setColumn(0, "지점코드",sCdDept[2].code);
	ds_input_section.setColumn(0, "센터코드",sCdDept[3].code);
	ds_input_section.setColumn(0, "팀코드","");
	ds_input_section.setColumn(0, "수금사원코드",collect_Sw);
    ds_input_section.setColumn(0, "처리사원코드",proc_Sw);
    ds_input_section.setColumn(0, "보험사코드",insureCd);
    ds_input_section.setColumn(0, "예외처리구분",div_search.Radio00.value);
    ds_input_section.setColumn(0, "지급_공제항목",actTypeNm);
	ds_input_section.setColumn(0, "시작월",search_date[0]);
	ds_input_section.setColumn(0, "종료월",search_date[1]);

	
	fsp_clear();
    fsp_addSearch("pay:PayEtcDeductIncome_Section_s", false);
    // connect the server 
    fsp_callService(
        ""
        , ""
        , "ds_input=ds_input_section"		// inDs
        , "ds_list=ds_output"		// outDs
        , "" // args
        , ""
        , true
    );
	
}

