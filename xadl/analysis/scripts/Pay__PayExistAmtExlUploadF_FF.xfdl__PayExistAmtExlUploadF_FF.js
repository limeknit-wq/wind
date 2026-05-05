/********************************************************************************
 * Name		: PayExistAmtExlUploadF_FF.xfdl
 * Title	    : 수수료업로드(메가에프)
 * Desc		: 수수료업로드(메가에프)
 * 작성자	: 박지영
 * 작성일	: 2021.03.15
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs";

var fv_today, fv_sDate, fv_eDate;

// 로그인 사원정보 가져오기
var fv_NO_EMP = gv_userId; // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME = gv_userName; // comSys.getUserInfo("NM_KORNAME");

var fv_uploadInfo = null; // 엑셀 분할 업로드용 객체
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 가져오기
	gfn_comCode([
        {code:"IS01", dsName:"ds_IS01", targetObj:""}
    ]);
    
    div_search.rdo_chooice.value = "신규";
    sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(ds_list)"; // 건수표기 처리
    
    // 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
/**
 * 조회
*/
function fn_search() {	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"마감년월",comSys.transNullToEmpty(div_search.cp_monthCal00.getData()));
	/*ds_input.setColumn(0,"본부코드","0000000001");*/
	

	fsp_clear(); // gv_fspGroup
	fsp_addSearch("pay:PayExistAmtExlUploadF_s3_MEGAF", false); //P_수수료기유지금액Upload_조회_에프프랜드
	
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
 * 저장 호출
*/
function fn_save() {
    var dtype = div_search.rdo_chooice;

	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        return;
    }
	
	if(!fn_ChkVal(ds_list)){
        return;
    }
	
    if(!comSys.showMsg("[ 선택 : "+dtype.text+"]"+"데이터를 저장 하시 겠습니까?", "Q")) {
        return;
    }
    
    if(dtype.value == "신규"){
        fn_deleteData();
    }else{
        fn_saveData(0);
    } // End of if-else
}

/**
 * 삭제 호출
*/
function fn_delete()
{
	var yymm = div_search.cp_monthCal00.getData();
	if(!comSys.showMsg("업적년월: "+yymm+" 데이터를 삭제 하시겠습니까?", "Q")) {
        return;
    }
    
	fn_deleteData();
}

/**
 * 출력
*/
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
*/
function fn_excel() {
	if(!comSys.showMsg("Data 를 다운로드 하시겠습니까?","Q","")){
        return;
	}
	
	fn_ExcelDownLoad("D");
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
*/
function fn_afterSearch(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("E0002","E","");
		return;
	} // End of if
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 삭제 콜백
*/
function fn_afterDelete(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["저장"]);
		return;
	} // End of if
    
    fn_saveData(0); // 삭제완료 시 저장 시작
}

/**
 * 저장 콜백
*/
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["저장"]);
		return;
	} // End of if

    fn_search();
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/**
 * 데이터 초기화
*/
function fn_deleteData(){
    var sdate = div_search.cp_monthCal00.getData();
    
    fsp_clear();
    fsp_addSingle(
        "pay:PayExistAmtExlUploadF_d3_MEGAF" // P_수수료기유지금액Upload_에프프랜드
        ,""                                 // sqlName에 주어진 SQLMAP 처리 시에 Primary Key를 별도로 조회해서 사용해야 할 경우 조회용 SQLMAP ID
        ,0                                 // Key 조회용 SQL을 조회한 후 다음 건 처리에 필요한 key 증가 값 ( 이 함수에서는 사용하지 않음. )
        ,""                                 // sqlName에 주어진 SQLMAP 처리 후 결과로 조회할 SQLMAP ID
        ,"N"                                // SQL의 실행 타입 ( 배치로 실행: B / 한 건씩 실행 : N )
    );

    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , "" // outDs
        , "마감년월="+sdate
			+" 본부코드=0000004683"  // args // 0000004683
        , "fn_afterDelete" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "" // trId
    );
}

/**
 * 수수료업로드데이터 저장
*/
function fn_saveData(index){
	var sdate = div_search.cp_monthCal00.getData();
	
    // 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
    // 저장 확인 메세지
    if(comSys.showMsg("저장하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayExistAmtExlUploadF_i3_MEGAF" // insert
			, "" // update
			, "" // delete
			, "" // flag column 명
			, "" // key sql id
			, 0	// key 증가 값
			, ""
			, 0
			, "N" // 실행타입
		);
		
		// 서버 호출 
		fsp_callService(
			"" // actionName
			, "" // cmdName
			, "ds_input=ds_list:A" // inDs
			, "" // outDs
			, "마감년월="+sdate // args
				+" 본부코드=0000000001"// args
			, "fn_afterSave" // callback
			, false // isErrorNotCall 
			, false // isNotShow 
			, false // isSync 
			, "saves" // trId
		);
    }
}

/**
 * 엑셀업로드
*/
function fn_uploadExcel(obj:Dataset){
    var fd = new FileDialog();
    var vf = fd.open("FileOpen", FileDialog.LOAD, "%MYDOCUMENT%"); 	
    
    var objImport = null;
    var arr = null;
    var GridCnt = 0;
    var nColCnt = 0;
    var nRowCnt = 0;
    var nGColCnt = 0;
    var nGRowCnt = 0;
    var startRow = 0;

    if(vf == null){
        return;
    }
    
    objImport = new ExtCommon();
    arr = objImport.excelGetSheetList(vf.fullpath); // sheet 갯수 array 로	  
    startRow = 2;  // row 시작위치.. 컬럼제목부터..  

    // 컬럼갯수..
    nColCnt = obj.getColCount();
    nRowCnt = obj.getRowCount();
    
    this.setWaitCursor(true);
    
    objImport.excelImportByIndex(
            vf.fullpath,
            0,               // sheet index Num
            obj.name, // 데이타셋 명..					
            1,               // 데이터셋의 컬럼정보 사용여부..( 사용1, 무시0 )
            1,               // 1:일반숫자형식, 0:지수형식추출
            1,               // 소숫점자리수 지점
            startRow,        // row 불러올 위치...: 1번 제목 라인..
            1,               // numcheck
            0,               // skipcol : 첫번째 열이 비었어도..전체행(row) 생략하지 않기.. 첫번째 컬럼에 데이타가 있어야함.. 
            1               // intColStart : Column 시작 위치 지정
	);

    if (GridCnt>0){
        FOpenChk = true; //Excell File Open check	
    }

    objImport=null;
    vf.close();
    vf = null;
    fd = null;

    this.setWaitCursor(false);

    return true;
}

function fn_XsDisplay()
{
	ds_ExcelUpload.enableevent = false;
    exGrid00.enableevent = false;
    ds_list.enableevent = false;
    exGrid00.enableredraw = false;
	
	var fRow = -1;
	var insCd = "";
    for(var i=0 ; i < ds_ExcelUpload.rowcount ; i++ ) {
        var nRCnt = ds_list.addRow(); //Target DS Row 증가
		insCd = ds_ExcelUpload.getColumn(i, "보험사명");
		fRow = ds_IS01.findRow("NM_CODE",insCd);
		
        ds_list.setColumn(nRCnt, "보험사코드",		comSys.transNullToEmpty(ds_IS01.getColumn(fRow, "CD_CODE")));
        ds_list.setColumn(nRCnt, "보험사명",		comSys.transNullToEmpty(ds_IS01.getColumn(fRow, "NM_CODE")));        
        ds_list.setColumn(nRCnt, "수금사원코드",	ds_ExcelUpload.getColumn(i, "수금사원코드"));
        ds_list.setColumn(nRCnt, "수금사원명",		ds_ExcelUpload.getColumn(i, "수금사원명"));
        ds_list.setColumn(nRCnt, "증권번호",		ds_ExcelUpload.getColumn(i, "증권번호"));
        ds_list.setColumn(nRCnt, "계약일자",		ds_ExcelUpload.getColumn(i, "계약일자"));
        ds_list.setColumn(nRCnt, "계약자명",		ds_ExcelUpload.getColumn(i, "계약자명"));
        ds_list.setColumn(nRCnt, "상품종류",		ds_ExcelUpload.getColumn(i, "상품종류"));
        ds_list.setColumn(nRCnt, "상품명",			ds_ExcelUpload.getColumn(i, "상품명"));
        ds_list.setColumn(nRCnt, "계약상태",		ds_ExcelUpload.getColumn(i, "계약상태"));
        ds_list.setColumn(nRCnt, "보험료",			ds_ExcelUpload.getColumn(i, "보험료"));
        ds_list.setColumn(nRCnt, "환산보험료",		ds_ExcelUpload.getColumn(i, "환산보험료"));
        ds_list.setColumn(nRCnt, "지급회차",		ds_ExcelUpload.getColumn(i, "지급회차"));
        ds_list.setColumn(nRCnt, "수수료명",		ds_ExcelUpload.getColumn(i, "수수료명"));
        ds_list.setColumn(nRCnt, "지급수수료",		ds_ExcelUpload.getColumn(i, "지급수수료"));
        ds_list.setColumn(nRCnt, "장기관리자코드1",	ds_ExcelUpload.getColumn(i, "장기관리자코드1"));
        ds_list.setColumn(nRCnt, "장기관리자코드2",	ds_ExcelUpload.getColumn(i, "장기관리자코드2"));
        ds_list.setColumn(nRCnt, "장기관리자코드3",	ds_ExcelUpload.getColumn(i, "장기관리자코드3"));
        ds_list.setColumn(nRCnt, "장기관리자코드4",	ds_ExcelUpload.getColumn(i, "장기관리자코드4"));
        ds_list.setColumn(nRCnt, "장기관리자코드5",	ds_ExcelUpload.getColumn(i, "장기관리자코드5"));
        ds_list.setColumn(nRCnt, "일반관리자코드1",	ds_ExcelUpload.getColumn(i, "일반관리자코드1"));
        ds_list.setColumn(nRCnt, "자동차관리자코드1",	ds_ExcelUpload.getColumn(i, "자동차관리자코드1"));
        /*ds_list.setColumn(nRCnt, "자동차수입관리자코드1",	ds_ExcelUpload.getColumn(i, "자동차수입관리자코드1"));*/
        ds_list.setColumn(nRCnt, "자동차추가관리자코드1",	ds_ExcelUpload.getColumn(i, "자동차추가관리자코드1"));
        ds_list.setColumn(nRCnt, "자동차추가관리자코드2",	ds_ExcelUpload.getColumn(i, "자동차추가관리자코드2"));
        ds_list.setColumn(nRCnt, "장기관리자수수료1",	ds_ExcelUpload.getColumn(i, "장기관리자수수료1"));
        ds_list.setColumn(nRCnt, "장기관리자수수료2",	ds_ExcelUpload.getColumn(i, "장기관리자수수료2"));
        ds_list.setColumn(nRCnt, "장기관리자수수료3",	ds_ExcelUpload.getColumn(i, "장기관리자수수료3"));
        ds_list.setColumn(nRCnt, "장기관리자수수료4",	ds_ExcelUpload.getColumn(i, "장기관리자수수료4"));
        ds_list.setColumn(nRCnt, "장기관리자수수료5",	ds_ExcelUpload.getColumn(i, "장기관리자수수료5"));
        ds_list.setColumn(nRCnt, "일반관리자수수료1",	ds_ExcelUpload.getColumn(i, "일반관리자수수료1"));
        ds_list.setColumn(nRCnt, "자동차관리자수수료1", ds_ExcelUpload.getColumn(i, "자동차관리자수수료1"));
        /*ds_list.setColumn(nRCnt, "자동차수입관리자수수료1", ds_ExcelUpload.getColumn(i, "자동차수입관리자수수료1"));*/
        ds_list.setColumn(nRCnt, "자동차추가관리자수수료1", ds_ExcelUpload.getColumn(i, "자동차추가관리자수수료1"));
        ds_list.setColumn(nRCnt, "자동차추가관리자수수료2", ds_ExcelUpload.getColumn(i, "자동차추가관리자수수료2"));
    } //end of for

    this.setWaitCursor(false);
    
    ds_ExcelUpload.enableevent = true;
    exGrid00.enableevent = true;
    ds_list.enableevent = true;
    exGrid00.enableredraw = true;
}

/**
 * 엑셀다운로드
*/
function fn_ExcelDownLoad(AGbn){ // exGrid00과 exGrid02 칼럼개수 일치 OK!
    if (AGbn == "S"){ // 양식
        comSys.ExportMultSheet("수수료업로드_메가에프_양식", "exGrid02::수수료업로드_메가에프_양식,exGrid01::보험사",0);
    }else {
        comSys.ExportMultSheet("수수료업로드_메가에프", "exGrid00::수수료업로드_메가에프,exGrid01::보험사",0);
    } //end of if~else
}

// 확인사항 
function fn_ChkVal(obj:Dataset)
{
		var nChk=0;
		//업로드 데이터가 없으면 저장 안됨
		if (comSys.transNullToEmpty(obj.getColumn(0,"수금사원코드")) == "") {
			alert("업로드 된 Excel 데이터가 존재 하지 않습니다.! ");
			return false;
		 }

		if ( nChk > 0 ) { 
			alert("업로드 된 Excel 데이터에 오류가 있습니다. 확인 하시기 바랍니다.!");
			return false;
		} //end of if
		
		return true;
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	var msg = "[ 선택 : "+div_search.rdo_chooice.text+"]"+"Excel 업로드를 진행 하시겠습니까?";
	
    if (!comSys.showMsg(msg,"Q","")){
        return;
    }

    //Excel file upload
    ds_list.clearData();
    ds_ExcelUpload.clearData();

    if (!fn_uploadExcel(ds_ExcelUpload)) {
        alert("Excel File의 데이터건이 존재 하지 않습니다.!");
        return;	
    }
    
    fn_XsDisplay();
}

function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg("Data 양식을 다운로드 하시겠습니까?","Q","")){
        return;
	}
	
	fn_ExcelDownLoad("S");
}
