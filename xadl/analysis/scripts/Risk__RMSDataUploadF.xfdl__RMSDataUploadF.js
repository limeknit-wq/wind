/********************************************************************************
 * Name			: RMSDataUploadF.xfdl
 * Title		: 데이터업로드
 * Desc			: 데이터업로드
 * 작성자		: 오원준
 * 작성일		: 2020.07.14
 * 변경사항		:  
 *******************************************************************************/
  
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
//var today = gfn_Today(); 
var GridCnt1 = 0;
var GridCnt2 = 0;

var fv_uploadInfo = null; // 엑셀 분할 업로드용 객체
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/

/* 기초데이터 DB 저장 콜백 */
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["저장"]);
		return;
	} // End of if

    var sucCnt = fn_splitData("get_send_cnt",null,{splitInfo:fv_uploadInfo});
    
    fn_setUpStateView("C",fv_uploadInfo[sucCnt-1].sendRowCnt); // 업러드상태 설정
    
    if(sucCnt == fv_uploadInfo.length){
        fn_setUpStateView("E",0); // 업러드상태 설정
        ds_basic.clearData();
        comSys.showMsg("업로드가 완료되었습니다.","I","");
		fnc_basicResult();
    }else{
        fn_saveData(sucCnt);
    } // End of if-else
}

/* 기초데이터 DB 삭제 콜백 */
function fn_afterDelete(ErrorCode, ErrorMsg,TrId) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["삭제"]);
		return;
	} // End of if
    
    if(TrId == "DI") { //삭제후 저장
		fn_saveData(0); // 삭제완료 시 저장 시작
    }
}

/* 보증데이터 DB 저장 콜백 */
function fn_callback_revision(ErrorCode, strErrorMsg,trId ){
	if( ErrorCode < 0 ) {
		comSys.showMsg("     저장 실패 : " + strErrorMsg,"I");	
    }else {		
		comSys.showMsg("저장을 완료했습니다","I" );
    }
}

/* 산출 콜백 */
function fn_callback_com(nErrorCode, strErrorMsg )
{
	if( nErrorCode < 0 ) {
		//comSys.showMsg("    산출  실패 : " + strErrorMsg."I");	
    }else{
		comSys.showMsg("산출이 완료되었습니다.","I");
    }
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



/* DB 적용 */
function fn_DBsave(obj:Button,  e:ClickEventInfo)
{
	var tabIdx = Tab00.tabindex;
	
	if(tabIdx == 0){			
		if(ds_basic.rowcount ==0) {
			comSys.showMsg("I0010","I");
			return;
		}
	}else if(tabIdx == 1){
		if(ds_revision.rowcount ==0) {
			comSys.showMsg("I0010","I");
			return;
		}
	}
	
	if(confirm("저장 하시겠습니까?", "Question", "question") ) {
	 
		if(tabIdx == 0) {		
			fnc_basicDelProc("DI"); // 기초데이터
		}else if(tabIdx == 1){
			fnc_revisionDelProc(); // 보증데이터
			fnc_revisionInsert();
		}

    }
}

/* 기초데이터 DB 저장 */
function fn_saveData(index){
    var applyMonth = div_search.cp_monthCal_btn00.getData();

    if(index == 0){ // 첫번째 데이터
        fv_uploadInfo = fn_splitData("create",{targetDsName:"ds_basic"},null); // 분할정보 생성
		fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
		
        fn_setUpStateView("S",0); // 업러드상태 설정
    }else{ // 나머지 데이터
        fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
    } // End of if-else
    
    fsp_clear();
    fsp_addSave(
        "risk:RMSDataUpload_i" // insert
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
        , "적용월="+applyMonth					// args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "" // trId
    );
}

/* 보증데이터 DB 저장 */
function fnc_revisionInsert()
{   
	var applyMonth = div_search.cp_monthCal_btn00.getData();  

	fsp_addMulti("risk:RMSDataUpload_revision_i", "", 0, "", "B");	
	
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_revision:A"					// inDs
		, ""											// outDs
		, "적용월="+applyMonth					// args
		, "fn_callback_revision"
		, false
		, false
		, ""
	);
}

/* 산출데이터 DB 저장 */ 
function fnc_compute()
{   
	var applyMonth = div_search.cp_monthCal_btn00.getData(); 
	fnc_computeDelProc();

	fsp_clear();
	fsp_addSingle("risk:RMSDataUpload_Compute_i", "", 0, "", "B");	
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, ""											// outDs
		, "적용일자="+applyMonth					// args
		, "fn_callback_com"
		, false
		, false
		, ""
	);
}


/* 업로드하려는 산출월에 기초데이터가 이미 insert 되어 있다면 삭제처리*/ 
function fnc_basicDelProc(workGbn){  
	var applyMonth = div_search.cp_monthCal_btn00.getData();
	 
	fsp_clear();
	fsp_addSingle("risk:RMSDataUpload_d", "", 0, "", "N");			
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, ""											// outDs
		, "적용월="+applyMonth					// args
		, "fn_afterDelete"
		, false
        , false // isNotShow 
        , false // isSync 
        , workGbn // trId
	);
}

/* 업로드하려는 산출월에 보증데이터가 이미 insert 되어 있다면 삭제처리 */ 
function fnc_revisionDelProc(){ 
 	var applyMonth = div_search.cp_monthCal_btn00.getData(); 
 	
 	fsp_clear();

	fsp_addSingle("risk:RMSDataUpload_revision_d", "", 0, "", "B");	
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""							// inDs
		, ""											// outDs
		, "적용월="+applyMonth					// args
		, ""
		, false
	);
}

/* 산출하려는 산출월에 산출데이터가 이미 insert 되어 있다면 삭제처리 */ 
function fnc_computeDelProc(){  
	var applyMonth = div_search.cp_monthCal_btn00.getData(); 

	fsp_clear();
	fsp_addSingle("risk:RMSDataUpload_Compute_d", "", 0, "", "B");		
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, ""											// outDs
		, "적용일자="+applyMonth					// args
		, ""
		, false
		, false
		, ""
	);
}

/* ds_basic DB insert 후 결과 표출
 * 상품종류,사원코드,보험료,납입방법이 undefined 인 값은 db에 insert 되지 않기 때문에 업로드 오류건으로 화면에 표출*/ 
function fnc_basicResult()
{   
	ds_basic.filter("사원코드==undefined || 납입방법==undefined || 월보험료==undefined || 월보험료 = 0 || 상품종류 == undefined ");
	ds_basic_result.copyData(ds_basic,true);
	ds_basic.filter("");
	ds_basic.copyData(ds_basic_result);			 
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

/* 기초데이터양식 다운로드 */
function btn_dwnExcel00_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(grd_excelTemp1, "","Sheet1",false);
}

/* 보증데이터양식 다운로드 */
function btn_dwnExcel01_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("보종데이터_양식", "grd_excelTemp2::Sheet1::TITLE1,grd_excelTemp3::참고::TITLE2"); //Sheet1 여러개일 때
}

/*  탭에 따른 엑셀 업로드
 *	tabindex = 1 : 기초데이터 업로드, tabindex = 2 : 보증데이터 업로드
 */
function btn_ExlUP_onclick(obj:Button,  e:ClickEventInfo)
{
	var tabIdx = Tab00.tabindex;
	
	if(tabIdx == 0){
		fnc_basicUploadExcel();
	}else if(tabIdx == 1){
		fnc_revisionUploadExcel();
	}
}

/* 기초데이터 엑셀자료 업로드 */
function fnc_basicUploadExcel()  
{ 
	ds_basic.clearData();
	ds_basic.deleteAll();
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    if(Base.isEmpty(sPath)){
		return;
    }
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, "ds_basic", 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
	
    
    if(ds_basic.rowcount > 0) {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_basic);
	}
    
    this.setWaitCursor(false, true);
	
}

/* 보증데이터 엑셀자료 업로드 */
function fnc_revisionUploadExcel()
{	
	ds_revision.clearData();
	ds_revision.deleteAll();
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    if(Base.isEmpty(sPath))
    {
		return;
    }
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, "ds_revision", 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
	
    
    if(ds_revision.rowcount > 0) {
		
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_revision);

	}
    
    this.setWaitCursor(false, true);	
}

/* 업로드현황 그리드 설정 */
function fn_setUpStateView(gbn,cnt){
    var ds = ds_upstate;
    var row = -1;
    
    // 업러드상태 생성
    switch(gbn){
        case "S" : // 시작
            ds.clearData();
            
            Tab00.tabpage1.grd_update.visible = true;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds.setColumn(row,"메세지","업로드 시작");
            break;
        case "E" : // 종료
            Tab00.tabpage1.grd_update.visible = false;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds_upstate.setColumn(row,"메세지","업로드 종료");
            break;
        default : // 진행중
            Tab00.tabpage1.grd_update.visible = true;
            row = ds.addRow();
            ds_upstate.setColumn(row,"건수",cnt);
            ds_upstate.setColumn(row,"메세지","총 "+ds.getSum("toNumber(건수)")+"건 업로드 완료");
            break;
    } // End of switch
}

/* 산출 버튼 */
function div_search_btn_matching_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(confirm("     데이터산출을  진행  하시겠습니까?", "Question", "question") ) {
		fnc_compute();		
     }
}