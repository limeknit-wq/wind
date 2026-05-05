/********************************************************************************
 * Name		: PayExistAmtExlUploadF_STD.xfdl
 * Title	: 결과수수료업로드(표준)
 * Desc		: 결과수수료업로드(표준)
 * 작성자	: 임준용
 * 작성일	: 2020.02.17
 * 변경사항	:  
 
 구전산 -> 신전산 컨버트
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
        // {code:"IS01", dsName:"ds_schInsure", selecttype:"A", targetObj:""} // 보험사코드 - 조회조건
        {code:"IS01", dsName:"ds_AgencyCD", targetObj:""}
    ]);
    
    div_search.rdo_chooice.value = "신규";
    sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(ds_list)"; // 건수표기 처리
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
	ds_input.setColumn(0,"업적년월",comSys.transNullToEmpty(div_search.cp_monthCal.getData()));
	ds_input.setColumn(0,"등록자",fv_NO_EMP);
	
	fsp_clear();
	fsp_addSearch("pay:PayExistAmtExlUploadF_STD_s", false);
	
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

	// 밸리데이션 체크
	// if(!comValid.isValid(exGrid00)) return;
	
	if(!fn_ChkVal(ds_list)){
        return;
    }
	
    if(!comSys.showMsg("[ 선택 : "+dtype.text+"]"+"데이터를 저장 하시 겠습니까?", "Q")) {
        return;
    }
    
    if(dtype.value == "신규"){
        fn_deleteData("DI");
    }else{
        fn_saveData(0);
    } // End of if-else
}

/**
* 삭제 데이터
**/
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	var yymm = div_search.cp_monthCal.getData();
	
	if(!comSys.showMsg("업적년월: "+yymm+" 데이터를 삭제 하시겠습니까?", "Q")) {
        return;
    }
    
    fn_deleteData("D");
    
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
}

/**
 * 삭제 콜백
*/
function fn_afterDelete(ErrorCode, ErrorMsg,TrId) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["삭제"]);
		return;
	} // End of if
    
    if(TrId == "DI"){ //삭제후 저장
		fn_saveData(0); // 삭제완료 시 저장 시작
    }
    
    if(TrId == "D"){ //삭제
		fn_search();
    }
}

/**
 * 저장 콜백
*/
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["저장"]);
		return;
	} // End of if

    var sucCnt = fn_splitData("get_send_cnt",null,{splitInfo:fv_uploadInfo});
    
    fn_setUpStateView("C",fv_uploadInfo[sucCnt-1].sendRowCnt); // 업러드상태 설정
    
    if(sucCnt == fv_uploadInfo.length){
        fn_setUpStateView("E",0); // 업러드상태 설정
        ds_ExcelUpload.clearData();
        ds_list.clearData();
        comSys.showMsg("업로드가 완료되었습니다.","I","");
        // fn_DataSelect();
    }else{
        fn_saveData(sucCnt);
    } // End of if-else
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/**
 * 분할 트렌젝션을 위한 데이터셋 분할처리
 * @param {String} gbn 구분 [create:분할정보생성, set_send:분할데이터(전송데이터)생성, get_send_cnt:분할전송완료건수]
 * @param {Object} p 분할정보생성기초값
 *   p.sendDsName 서버전송용데이터셋명 분할전송용으로 생성할 데이터셋명[기본값:ds_tmp_split]
 *   p.targetDsName 분할대상데이터셋명
 *   p.splitCnt 분할건수 [기본값:5000]
 * @param {Object} p2 분할전송데이터생성용정보
 *   p2.splitInfo create로 생성된 분할정보
 *   p2.splitIndex 분할정보를 가져올 splitInfo배열의 index
 * @return 가변리턴 create=분할정보배열,set_send=null, get_send_cnt=분할데이터사용건수
*/
function fn_splitData(gbn,p,p2){
    // 분할정보 생성
    if(gbn == "create"){
        var sendDsName = (comSys.transNullToEmpty(p.sendDsName) == "" ? "ds_tmp_split" : p.sendDsName); // 기본값 ds_tmp_split
        var splitCnt = (isNumeric(p.splitCnt) ? p.splitCnt : 5000); // 기본값 5000건
    
        var ds = this[p.targetDsName]; // 분할대상 데이터셋
        var upCnt = ds.getRowCount();
        var splitInfo = new Array(); // 분할정보를 기지고 있는 객체배열
        var startCurrow = 0;

        // 분할정보 생성
        for(var i = 0, j = 0; i < upCnt; i++, j++){
            var obj = new Object(); // 분할정보
            
            obj.sendDsName = sendDsName; // 서버로 전송될 분할된 데이터셋
            obj.sendRowCnt = 0; // 전송한 데이터 건수
            obj.targetDsName = ds.name; // 분할할 대상 데이터셋
            obj.splitIndex = splitInfo.length; // 분할번호
            obj.isApply = false; // 분할데이터 사용여부, true:사용후,false:사용전
            
            if(i == (upCnt-1) && j < splitCnt){
                obj.option = "currow >= "+startCurrow+" && currow <= "+i; // 분할조건
                splitInfo.push(obj); // 분할정보추가
                
                j = 0;
            } // End of if
        
            if(j == splitCnt){
                obj.option = "currow >= "+startCurrow+" && currow <= "+i; // 분할조건
                splitInfo.push(obj); // 분할정보추가
                
                j = 0;
                startCurrow = i+1;
            } // End of if
            
            obj = null;
        } // End of for
        
        // 서버전송용 데이터셋 객체생성, 기존 데이터셋이 있으면 객체 삭제 후 다시 생성
        this.removeChild(sendDsName); // 기존객체삭제
        ds = null;
        ds = new Dataset();
        ds.name = sendDsName;
        this.addChild(ds.name,ds);

        return splitInfo;
    } // End of if

    // 분할데이터 생성(전송데이터)
    if(gbn == "set_send"){
        var sinfo = p2.splitInfo[p2.splitIndex]; // 분할정보
        var ds = this[sinfo.sendDsName]; // 전송될 데이터
        var fds = new FilteredDataset(); // 필터조건에 따라 분할된 데이터
        
        // 분할 데이터 생성
        fds.name = "fds_tmp_"+sinfo.targetDsName;
        fds.binddataset = this[sinfo.targetDsName];
        this.addChild(fds.name,fds);
        fds.filter(sinfo.option); // 분할조건 설정
        
        // trace(sinfo.option);
        
        ds.clearData(); // 데이터 초기화
        ds.copyData(fds); // 분할데이터 설정
        sinfo.sendRowCnt = ds.rowcount; // 전송데이터 건수
        
        ds.enableevent = false;
        ds.updatecontrol = false;
        for(var i = 0; i < sinfo.sendRowCnt; i++){
            ds.setRowType(i,Dataset.ROWTYPE_INSERT);
        } // End of for
        ds.enableevent = true;
        ds.updatecontrol = true;
        
        this.removeChild(fds.name); // fds 객체삭제
        fds = null;
        
        sinfo.isApply = true; // 분할데이터 사용유무설정, 사용
        
        return null;
    } // End of if
    
    // set_send를 이용해 분할데이터를 전송데이터셋에 정상생성한 분할정보의 건수
    if(gbn == "get_send_cnt"){
        var cnt = 0;
        
        for(var i = 0; i < p2.splitInfo.length; i++){
            if(p2.splitInfo[i].isApply){
                cnt = cnt + 1;
            } // End of if
        } // End of for
        
        return cnt;
    } // End of if
}

/**
 * 업로드현황 그리드 설정
*/
function fn_setUpStateView(gbn,cnt){
    var ds = ds_upstate;
    var row = -1;
    
    // 업러드상태 생성
    switch(gbn){
        case "S" : // 시작
            ds.clearData();
            
            grd_update.visible = true;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds.setColumn(row,"메세지","업로드 시작");
            break;
        case "E" : // 종료
            grd_update.visible = false;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds_upstate.setColumn(row,"메세지","업로드 종료");
            break;
        default : // 진행중
            grd_update.visible = true;
            row = ds.addRow();
            ds_upstate.setColumn(row,"건수",cnt);
            ds_upstate.setColumn(row,"메세지","총 "+ds.getSum("toNumber(건수)")+"건 업로드 완료");
            break;
    } // End of switch
}

/**
 * 데이터 초기화
*/
function fn_deleteData(workGbn){
    var sdate = div_search.cp_monthCal.getData();
    
    fsp_clear();
    fsp_addSingle(
        "pay:PayExistAmtExlUploadF_STD_d" // 처리할 SQLMAP ID ( 그룹명:SQLMAP명 )
        ,"" // sqlName에 주어진 SQLMAP 처리 시에 Primary Key를 별도로 조회해서 사용해야 할 경우 조회용 SQLMAP ID
        ,0 // Key 조회용 SQL을 조회한 후 다음 건 처리에 필요한 key 증가 값 ( 이 함수에서는 사용하지 않음. )
        ,"" // sqlName에 주어진 SQLMAP 처리 후 결과로 조회할 SQLMAP ID
        ,"N" // SQL의 실행 타입 ( 배치로 실행: B / 한 건씩 실행 : N )
    );

    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , "" // outDs
        , [
            "sdate="+sdate
            ,"empCode="+fv_NO_EMP
        ].join(" ") // args
        , "fn_afterDelete" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , workGbn // trId
    );
}

/**
 * 수수료업로드데이터 저장
*/
function fn_saveData(index){
    var sdate = div_search.cp_monthCal.getData();

    if(index == 0){ // 첫번째 데이터
        fv_uploadInfo = fn_splitData("create",{targetDsName:"ds_list"},null); // 분할정보 생성
		fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
		
        fn_setUpStateView("S",0); // 업러드상태 설정
    }else{ // 나머지 데이터
        fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
    } // End of if-else
    
    fsp_clear();
    fsp_addSave(
        "pay:PayExistAmtExlUploadF_STD_i" // insert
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
        , "ds_input="+fv_uploadInfo[index].sendDsName+":u" // inDs
        , "" // outDs
        , "sdate="+sdate // args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "saves" // trId
    );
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
            1);              // intColStart : Column 시작 위치 지정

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
    grd_ExlData.enableevent = false;
    ds_list.enableevent = false;
    grd_ExlData.enableredraw = false;

    for(var i=0 ; i < ds_ExcelUpload.rowcount ; i++ ) {
        var nRCnt = ds_list.addRow(); //Target DS Row 증가
        var changeBohum= ds_AgencyCD.findRow("NM_CODE", ds_ExcelUpload.getColumn(i,"보험사코드"));
        ds_list.setColumn(nRCnt, "사원코드",		ds_ExcelUpload.getColumn(i, "사원코드"));
        ds_list.setColumn(nRCnt, "사원명",			ds_ExcelUpload.getColumn(i, "사원명"));
        //ds_PayData.setColumn(nRCnt, "보험사코드",		ds_ExcelUpload.getColumn(i, "보험사"));
        ds_list.setColumn(nRCnt, "보험사코드",		ds_AgencyCD.getColumn(changeBohum,"CD_CODE"));
        ds_list.setColumn(nRCnt, "증권번호",		ds_ExcelUpload.getColumn(i, "증권번호"));
        ds_list.setColumn(nRCnt, "계약일자",		ds_ExcelUpload.getColumn(i, "계약일자"));
        ds_list.setColumn(nRCnt, "상품명",			ds_ExcelUpload.getColumn(i, "상품명"));		
        ds_list.setColumn(nRCnt, "보험료",			ds_ExcelUpload.getColumn(i, "보험료"));
        ds_list.setColumn(nRCnt, "환산보험료",		ds_ExcelUpload.getColumn(i, "환산보험료"));			
        ds_list.setColumn(nRCnt, "지급회차",		ds_ExcelUpload.getColumn(i, "지급회차"));
        ds_list.setColumn(nRCnt, "지급수수료",		ds_ExcelUpload.getColumn(i, "지급수수료"));
        ds_list.setColumn(nRCnt, "사업단장코드",	ds_ExcelUpload.getColumn(i, "사업단장코드"));
        ds_list.setColumn(nRCnt, "사업단장명",		ds_ExcelUpload.getColumn(i, "사업단장명"));
        ds_list.setColumn(nRCnt, "지사장코드",		ds_ExcelUpload.getColumn(i, "본부장코드"));
        ds_list.setColumn(nRCnt, "지사장명",		ds_ExcelUpload.getColumn(i, "본부장명"));
        ds_list.setColumn(nRCnt, "지점장코드",		ds_ExcelUpload.getColumn(i, "지점장코드"));
        ds_list.setColumn(nRCnt, "지점장명",		ds_ExcelUpload.getColumn(i, "지점장명"));
        ds_list.setColumn(nRCnt, "센터장코드",		ds_ExcelUpload.getColumn(i, "센터장코드"));
        ds_list.setColumn(nRCnt, "센터장명",		ds_ExcelUpload.getColumn(i, "센터장명"));
        ds_list.setColumn(nRCnt, "팀장코드",		ds_ExcelUpload.getColumn(i, "팀장코드"));
        ds_list.setColumn(nRCnt, "팀장명",			ds_ExcelUpload.getColumn(i, "팀장명"));
        ds_list.setColumn(nRCnt, "유치자코드",		ds_ExcelUpload.getColumn(i, "유치자코드"));
        ds_list.setColumn(nRCnt, "유치자명",		ds_ExcelUpload.getColumn(i, "유치자명"));
        ds_list.setColumn(nRCnt, "사업단장수수료",	ds_ExcelUpload.getColumn(i, "사업단장수수료"));
        ds_list.setColumn(nRCnt, "지사장수수료",	ds_ExcelUpload.getColumn(i, "본부장수수료"));
        ds_list.setColumn(nRCnt, "지점장수수료",	ds_ExcelUpload.getColumn(i, "지점장수수료"));
        ds_list.setColumn(nRCnt, "센터장수수료",	ds_ExcelUpload.getColumn(i, "센터장수수료"));	
        ds_list.setColumn(nRCnt, "팀장수수료",		ds_ExcelUpload.getColumn(i, "팀장수수료"));	
        ds_list.setColumn(nRCnt, "유치자수수료",	ds_ExcelUpload.getColumn(i, "유치자수수료"));		
        ds_list.setColumn(nRCnt, "SEQ",				i+1);			
        ds_list.setColumn(nRCnt, "계약자명",		ds_ExcelUpload.getColumn(i, "계약자명"));
        ds_list.setColumn(nRCnt, "상품종류",		ds_ExcelUpload.getColumn(i, "상품종류"));
    } //end of for

    this.setWaitCursor(false);
    
    ds_ExcelUpload.enableevent = true;
    grd_ExlData.enableevent = true;
    ds_list.enableevent = true;
    grd_ExlData.enableredraw = true;
}

/**
 * 엑셀다운로드
*/
function fn_ExcelDownLoad(AGbn){
    if (AGbn == "S"){ // 양식
        comSys.ExportMultSheet("결과수수료업로드_표준_양식","grd_ExcelStyle::결과수수료업로드_표준_양식,grd_AgencyCD::보험사",0);
    }else {
        comSys.ExportMultSheet("결과수수료업로드_표준","grd_ExlData::결과수수료업로드_표준,grd_AgencyCD::보험사",0);
    } //end of if~else
}

// 확인사항 
function fn_ChkVal(obj:Dataset)
{
    var nChk=0;
    //업로드 데이터가 없으면 저장 안됨
    if (comSys.transNullToEmpty(obj.getColumn(0,"사원코드")) == "") {
        alert(gMsg+"업로드 된 Excel 데이터가 존재 하지 않습니다.! ");
        return false;
     }

/*
    //검증된 데이터 중에서 오류 데이터 있으면 입력 안됨
    for (var i=0;  i < obj.rowcount ; i++) {
        if ( obj.getColumn(i,"CHK") == "E") { nChk++; }			
    } //end of for
*/
    
    if ( nChk > 0 ) { 
        alert(gMsg+"업로드 된 Excel 데이터에 오류가 있습니다. 확인 하시기 바랍니다.!");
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


