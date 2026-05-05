/********************************************************************************
 * Name		: OrgRequestPgm.xfdl
 * Title	: 지점계설관리
 * Desc		: 지점 신청 및 관리
 * 작성자	: 임준용
 * 작성일	: 2018.06.21
 * 변경사항	:
   2019.12.16 구 -> 신전산 컨버트 작업
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs";

// 로그인한 사용자 관련 정보 가져오기
ds_gds_UserInfo.copyData(gds_userInfo);

var gv_level_code	= ds_gds_UserInfo.getColumn(0, "권한코드");
// var gv_sawon_level	= ds_gds_UserInfo.getColumn(0, "권한명");
var gv_sawon_level	= ds_gds_UserInfo.getColumn(0, "조직권한명");
var gv_bonbu_code	= ds_gds_UserInfo.getColumn(0, "사업단");
var gv_bonbu_name	= ds_gds_UserInfo.getColumn(0, "사업단명");
var gv_jisa_code	= ds_gds_UserInfo.getColumn(0, "본부");
var gv_jisa_name	= ds_gds_UserInfo.getColumn(0, "본부명");
var gv_jijum_code	= ds_gds_UserInfo.getColumn(0, "지점");
var gv_jijum_name	= ds_gds_UserInfo.getColumn(0, "지점명");
var gv_team_code	= ds_gds_UserInfo.getColumn(0, "팀");
var gv_team_name	= ds_gds_UserInfo.getColumn(0, "팀명");

var gv_EmpCode		= ds_gds_UserInfo.getColumn(0, "사원코드");
var gv_EmpName		= ds_gds_UserInfo.getColumn(0, "사원명");
 
var fv_today = Base.date.getDate();
var fv_sDate = Base.date.addMonth(fv_today, -1);
var fv_eDate = fv_today;

var FV_JSP_ROOT = application.services["FSPService"].url+"FILE/"; // 파일 root 경로
var FV_FILE_ROOT = "/Insa/OrgRequestPgm"; // root 하위, 파일저장폴더

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

	// 날짜설정
	div_search.cp_periodMonthCal.setData([fv_sDate, fv_eDate]);
	div_search.cal_year.value = fv_eDate.substr(0,4)+"0101";
	
	// 신청차수 - 데이터생성 시작 -----------------------------------------
	for(var i = 0, next = ""; i < 12; i++){
        if(next == ""){
            next = fv_today;
        }else{
            next = Base.date.addMonth(next, 1);
        }
        ds_mm.setColumn(ds_mm.addRow(),"코드",next.substr(4,2));
	} // End of for
	div_search.cmb_month.value = Base.date.addMonth(fv_today,1).substr(4,2);
	// 신청차수 - 데이터생성 종료 -----------------------------------------
	
	// 조직(지점) 불러오고, 대상조직셋팅
	// gf_fnc_getDivOrg(div_search);
	
	// 공용코드
	fn_getCommonSet("06421","ds_06421=ds_output"); // 지점개설(처리구분)...
    fn_getCommonSet("06422","ds_06422=ds_output"); // 지점개설(처리상세)....
    fn_getCommonSet("06423","ds_06423=ds_output"); // 지점개설(폐점사유)....
    fn_getCommonSet("06424","ds_06424=ds_output"); // 지점개설(지점장협회상태)....
    fn_getCommonSet("06411","ds_06411=ds_output"); // 지점개설(본사진행상태)...
    fn_getCommonSet("06412","ds_06412=ds_output"); // 지점개설(등기진행상태)....
    fn_getCommonSet("06413","ds_06413=ds_output"); // 지점개설(협회진행상태)... 
    fn_getCommonSet("00040","ds_00040=ds_output"); // 지역
    
    // 그리드 추가설정 --------------------------------
    // 개설
    fn_initFormGrid("open",tab_main.tpg_open.grd_list); // 그리드추가설정
	ds_open.onrowposchanged.addHandler(function(obj,e){
        tab_main.tpg_open.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}); // 건수표기 이벤트 등록
	
	// 변경
    fn_initFormGrid("change",tab_main.tpg_change.grd_list); // 그리드추가설정
	ds_change.onrowposchanged.addHandler(function(obj,e){
        tab_main.tpg_change.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}); // 건수표기 이벤트 등록
	
	// 폐점
    fn_initFormGrid("close",tab_main.tpg_close.grd_list); // 그리드추가설정
	ds_close.onrowposchanged.addHandler(function(obj,e){
        tab_main.tpg_close.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}); // 건수표기 이벤트 등록
	// -------------------------------------------------------------------
	
	// 일괄처리 버튼 권한
	// if(gv_sawon_level == "전체" || gv_sawon_level == "사업단" || gv_sawon_level == "사업단스텝"){
	if(gv_sawon_level == "전체"){
        tab_main.tpg_open.cmb_gbnA.enable = true;
        tab_main.tpg_open.cmb_gbn2A.enable = true;
        tab_main.tpg_open.btn_setAll.enable = true;
        
        tab_main.tpg_change.cmb_gbnA.enable = true;
        tab_main.tpg_change.cmb_gbn2A.enable = true;
        tab_main.tpg_change.btn_setAll.enable = true;
        
        tab_main.tpg_close.cmb_gbnA.enable = true;
        tab_main.tpg_close.cmb_gbn2A.enable = true;
        tab_main.tpg_close.btn_setAll.enable = true;
	}else{
        tab_main.tpg_open.cmb_gbnA.enable = false;
        tab_main.tpg_open.cmb_gbn2A.enable = false;
        tab_main.tpg_open.btn_setAll.enable = false;
        
        tab_main.tpg_change.cmb_gbnA.enable = false;
        tab_main.tpg_change.cmb_gbn2A.enable = false;
        tab_main.tpg_change.btn_setAll.enable = false;
        
        tab_main.tpg_close.cmb_gbnA.enable = false;
        tab_main.tpg_close.cmb_gbn2A.enable = false;
        tab_main.tpg_close.btn_setAll.enable = false;
	} // End of if
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 

/**
 * 조회
*/
function fn_search(){
	var trId = null;
	var output = null;
	
	fsp_clear();
    fsp_addSearch("insaorg:OrgRequestPgm_s", false);
    
    ds_input.clearData();
    ds_input.addRow();
    
    // ds_input.setColumn(0,"본부코드",ds_gds_UserInfo.getColumn(ds_gds_UserInfo.rowposition,"본부"));
    // ds_input.setColumn(0,"지사코드",ds_gds_UserInfo.getColumn(ds_gds_UserInfo.rowposition,"지사"));
    ds_input.setColumn(0,"본부코드",div_search.exOrgan00.exOrgan00_exCombo_0.value);
    ds_input.setColumn(0,"지사코드",div_search.exOrgan00.exOrgan00_exCombo_1.value);
    
    ds_input.setColumn(0,"지점명",comSys.transNullToEmpty(div_search.edt_jijumName.value));
    ds_input.setColumn(0,"기간구분",div_search.cmb_dateGbn.value);
    ds_input.setColumn(0,"신청년도",(div_search.cal_year.value+"").substr(0,4));
    ds_input.setColumn(0,"신청월도",div_search.cmb_month.value);
    ds_input.setColumn(0,"신청회차",comSys.transNullToEmpty(div_search.cmb_cnt.value));
    ds_input.setColumn(0,"시작일자",div_search.cp_periodMonthCal.getData()[0]);
    ds_input.setColumn(0,"종료일자",div_search.cp_periodMonthCal.getData()[1]);
    ds_input.setColumn(0,"지점장코드",comSys.transNullToEmpty(div_search.edt_empCode.value));
    ds_input.setColumn(0,"개설처리상세",comSys.transNullToEmpty(div_search.cmb_gbnD.value));
    ds_input.setColumn(0,"본사진행상태",comSys.transNullToEmpty(div_search.cmb_stateB.value));
    ds_input.setColumn(0,"등기진행상태",comSys.transNullToEmpty(div_search.cmb_stateD.value));
    ds_input.setColumn(0,"협회진행상태",comSys.transNullToEmpty(div_search.cmb_stateH.value));
    
    // 활성화된 탭별 설정
    switch(fn_getTabPage().name){
        case "tpg_open" : // 개설
            trId = "open";
            output = "ds_open=ds_output";
            ds_input.setColumn(0,"구분","개설");
            break;
        case "tpg_change" : // 변경
            trId = "chnage";
            output = "ds_change=ds_output";
            ds_input.setColumn(0,"구분","변경");
            break;
        case "tpg_close" : // 폐점
            trId = "close";
            output = "ds_close=ds_output";
            ds_input.setColumn(0,"구분","폐점");
            break;
        default :
            // trace("실패");
            return;
    } // End of switch
    
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input=ds_input:A" // inDs
        , output // outDs
        , "" // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , trId // trId
    );
}

/**
 * 저장
*/
function fn_save() {
    var grd = fn_getTabPage().grd_list; // 현재 활성화된 탭의 그리드
    var ds = this[grd.binddataset]; // 저장할데이터
    var input = "ds_input="+ds.name+":U";
    var trId = "saves";
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
	// 밸리데이션 체크
	if(!comValid.isValid(grd)) return;
	
    if(!comSys.showMsg("C0001", "Q")) {
		return;
	}
	
	fsp_clear();
    fsp_addSave(
        "insaorg:OrgRequestPgm_i"		// insert
        , "insaorg:OrgRequestPgm_u"		// update
        , "insaorg:OrgRequestPgm_d"		// delete
        , ""								// flag column 명
        , ""								// key sql id
        , 0									// key 증가 값
        , ""
        , 0
        , "N"								// 실행타입
    );
        
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , input // inDs
        , "" // outDs
        , "" // args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , trId // trId
    );
}

function fn_excel(){
	var tpg = fn_getTabPage();
    var grd = fn_getTabPage().grd_list; // 엑셀다운로드 그리드
    var ds = this[grd.binddataset];
    var title = null; // 엑셀시트명
	var chk_chk = ds.findRowExpr("CHK == '1'")
	if(chk_chk<0)
	{
		comSys.showMsg("선택된 데이터가 없습니다.","W");
		return;
	}
	
	if(!comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		return;
    }
    
    switch(tpg.name){
        case "tpg_open" : // 개설
            title = "지점_개설리스트";
            break;
        case "tpg_change" : // 변경
            // 변경의 경우 엑셀다운로드 시 변경전 정보가 포함되어야함, 엑셀용포맷 -> 다운로드 -> 기본포맷
            title = "지점_변경리스트";
            grd.setFormat("ex_down");
            fn_initFormGrid("change",grd);
            ds.filter("CHK == '1'");
            comSys.exportExcel2(grd, "",title,false);
            ds.filter("");
            grd.setFormat("default");
            fn_initFormGrid("change",grd);
            return;
        case "tpg_close" : // 폐점
            title = "지점_폐점리스트";
            break;
        default :
            return;
    } // End of switch
    
    ds.filter("CHK == '1'");
    comSys.exportExcel2(grd, "",title,false);
    ds.filter("");
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
function fn_commonSetCallback(ErrorCode, ErrorMsg, trId) {
    if(ErrorCode < 0) {
		// alert(ErrorMsg);
		return;
	}
	
	// 조회용 데이터셋 생성
	switch(trId){
        case "06422" : // 지점개설(처리상세)
            ds_06422S.copyData(ds_06422);
            ds_06422S.insertRow(0);
            ds_06422S.setColumn(0,"상세코드","");
            ds_06422S.setColumn(0,"상세명칭","전체");
            div_search.cmb_gbnD.value = "";
            
            // 탭에 따른 코드값 설정
            fds_06422_open.filter("구분1 == '01'"); // 개설
            fds_06422_change.filter("구분1 == '02'"); // 변경
            fds_06422_close.filter("구분1 == '03'"); // 폐점
            break;
        case "06411" : // 지점개설(본사진행상태)
            ds_06411S.copyData(ds_06411);
            ds_06411S.insertRow(0);
            ds_06411S.setColumn(0,"상세코드","");
            ds_06411S.setColumn(0,"상세명칭","전체");
            div_search.cmb_stateB.value = "";
            break;
        case "06412" : // 지점개설(등기진행상태)
            ds_06412S.copyData(ds_06412);
            ds_06412S.insertRow(0);
            ds_06412S.setColumn(0,"상세코드","");
            ds_06412S.setColumn(0,"상세명칭","전체");
            div_search.cmb_stateD.value = "";
            break;
        case "06413" : // 지점개설(협회진행상태)
            ds_06413S.copyData(ds_06413);
            ds_06413S.insertRow(0);
            ds_06413S.setColumn(0,"상세코드","");
            ds_06413S.setColumn(0,"상세명칭","전체");
            div_search.cmb_stateH.value = "";
            
            // 탭에 따른 코드값 설정
            fds_06413_close.filter("상세코드 != '01'"); // 완료는 빼고
            break;
	} // End of switch
}

// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg, trId) {
    if(ErrorCode < 0) {
		// alert(ErrorMsg);
		return;
	}
}

// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0) {
		// alert(ErrorMsg);
		return;
	}
	
	fn_search();
	comSys.showMsg("I0004","I",["저장"]);
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/**
 * 공용코드 조회
*/
function fn_getCommonSet(sDcode, ds_set){ // // 계정과목, 증빙(선택) 
  
    fsp_clear();
	fsp_addSearch("account:AccSijaeMag_s1",	false);
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , ds_set // outDs
        , "대표코드="+sDcode // args
        , "fn_commonSetCallback" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , sDcode // trId
    );
}

/**
 * 상태값 일괄저장
 * @param colName {String} 적용될 상태항목
 * @param val {String} 적용될 상태값
 * @param ds {Dataset} 저장할 데이터셋
*/
function fn_saveState(colName,val,ds:Dataset){
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
    if(!comSys.showMsg("C0001", "Q")) {
		return;
	}
	
	fsp_clear();
    fsp_addSave(
        "" // insert
        , "insaorg:OrgRequestPgm_stateAll" // update
        , "" // delete
        , "" // flag column 명
        , "" // key sql id
        , 0 // key 증가 값
        , ""
        , 0
        , "N" // 실행타입
    );
        
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input="+ds.name+":U" // inDs
        , "" // outDs
        , [
            "colName="+colName
            ,"val="+val
          ].join(" ") // args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "save_state_all" // trId
    );
}

/**
 * 저장 - 변경탭 협회 승인버튼 클릭 시 승인처리
*/
function fn_changeApply() {
    var grd = fn_getTabPage().grd_list; // 현재 활성화된 탭의 그리드
    var ds = this[grd.binddataset]; // 저장할데이터
    var input = null;
    var trId = "saves_changeApply";
    
	// 밸리데이션 체크
	if(!comValid.isValid(grd)) return;
	
	// 선택한 행만 진행상태를 변경하기 위한 로직, 선택건만 협회상태 완료처리
	ds_changeApply.clearData();
	ds_changeApply.copyRow(ds_changeApply.addRow(),ds,ds.rowposition);
	ds_changeApply.setColumn(0,"협회진행상태","01"); // 협회진행상태 = 완료로 변경
	ds_changeApply.updatecontrol = false;
	ds_changeApply.setRowType(0,Dataset.ROWTYPE_UPDATE);
	ds_changeApply.updatecontrol = true;
	input = "ds_input=ds_changeApply:U";
	
	fsp_clear();
    fsp_addSave(
        ""		// insert
        , "insaorg:OrgRequestPgm_u"		// update
        , ""		// delete
        , ""								// flag column 명
        , ""								// key sql id
        , 0									// key 증가 값
        , ""
        , 0
        , "N"								// 실행타입
    );
        
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , input // inDs
        , "" // outDs
        , "" // args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , trId // trId
    );
}

/**
 * 사원검색팝업
*/
function fn_openEmpPop(popId){
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", null);
    
    if(Base.isEmpty(rtn)) return rtn;
    
    return [
        rtn[0] // 사원코드
        ,rtn[1] // 사원명
        ,rtn[18]  // 주민번호
        ,rtn[17] // 휴대전화
        ,rtn[22] // 재직구분
    ];
}

 /**
 * 주소찾기
 */
function fn_addressPop(args){
    return comSys.openPopup("com::comAddrPopup.xfdl", "popup1",args);
}

/**
 * 파일 업로드 용량체크
 * @param vf{Object - VirtualFile} 사이즈를 확인할 대상파일
 * @param unit{String} 제한할 단위 - B,KB,MB,GB
 * @param limit{int} 제한할 크기
 * ex ) fn_isChkFileSize(vFile,"B",600)
 * ex2) fn_isChkFileSize(vFile,"KB",500)
 * ex3) fn_isChkFileSize(vFile,"MB",800)
 * ex4) fn_isChkFileSize(vFile,"GB",800)
*/
function fn_isChkFileSize(vf:VirtualFile, unit, limit){
	var fSize = -1;
	var limitSize = parseInt(limit);
	var unitType = comSys.transNullToEmpty(unit);
	
	unitType = unitType.toUpperCase();
	
	// 파일크기 구하기
	vf.open(VirtualFile.openBinary);
	fSize = vf.getFileSize();
	vf.close();
	
	// 단위별 설정
	switch(unitType){
		case "KB" : // 키로바이트
			limitSize = limitSize * 1024;
			break;
		case "MB" : // 메가바이트
			limitSize = limitSize * 1024 * 1024;
			break;
		case "GB" : // 기가바이트
			limitSize = limitSize * 1024 * 1024 * 1024;
			break;
		defailt : // 바이트
			break;
	} // End of if
	
	if(fSize <= limitSize){
		return true;
	}else{
		return false;
	}
}

/**
 * 파일업로드 - 단일
 * @param callback {Function} 파일 업로드 후 실핼될 콜백함수 객체
 
 * ex ) fn_uploadSingleFile(function(errorCode,errorMsg,rtn){ trace(rtn) });
*/
function fn_uploadSingleFile(callback){
    var fd = new FileDialog();
    var target = fd.open("파일업로드", FileDialog.LOAD, "%MYDOCUMENT%");
    var fileName = ""; // 파일명
    var httpObject = null; // 파일업로드 객체
    var fn = callback;
    
    // 파일 첨부를 취소한 경우
    if(Base.isEmpty(target)) {
        return;
    }
    
    if(!fn_isChkFileSize(target,"MB",30)){
        comSys.showMsg("업로드가능한 용량을 초과했습니다. (10MB이하)","I");
        return;
    }
    
    httpObject = new HttpObject();
    
    // 온로드 이벤트 등록
    httpObject.onload.addHandler(function(obj,e){
        this.setWaitCursor(false);
        
        // trace(e.errorcode);
        
        if(e.errorcode == 200){
            fn(
                e.errorcode
                ,e.errormsg
                ,{
                    filePath : FV_JSP_ROOT + FV_FILE_ROOT
                    ,fileName : e.errormsg
                }
            );
        }else{
            fn(
                e.errorcode
                ,e.errormsg
                ,null
            );
        } // End of if
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    });
    
    this.setWaitCursor(true);
    
    try{
        httpObject.upload(
            // FV_JSP_ROOT+"/fileUpload.jsp?PATH=/"+FV_FILE_ROOT+"&FILE=" + fileName
            FV_JSP_ROOT+"/fileUpload.jsp?PATH=/FILE/"+FV_FILE_ROOT+"&FILE=" + fileName
            ,FileDialog.LOAD
            ,target
            ,true
        );
    }catch(error){
        // trace("실패");
        this.setWaitCursor(false);
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    }
}

/**
 * 파일다운로드 - 단일
 * @param filepath {String} 파일경로
 * @param filename {String} 파일명
 * @param callback {Function} 파일 업로드 후 실핼될 콜백함수 객체
 
 * ex ) fn_downSingleFile("파일경로","파일명",function(errorCode,errorMsg,rtn){ trace(rtn) });
*/
function fn_downSingleFile(filepath,filename,callback){
    var fd = new FileDialog();
    var target = fd.open("파일다운로드", FileDialog.SAVE, "%MYDOCUMENT%", filename);
    var httpObject = null; // 파일 다운로드 객체
    var fn = callback;
    
    // 파일 첨부를 취소한 경우
    if(Base.isEmpty(target)) {
        return;
    }
    
    httpObject = new HttpObject();
    
    // 온로드 이벤트 등록
    httpObject.onload.addHandler(function(obj,e){
        this.setWaitCursor(false);
        
        // trace(e.errorcode);

        try{
            if(e.errorcode == 0){
                fn(
                    e.errorcode
                    ,e.errormsg
                    ,{
                        filePath : filepath
                        ,fileName : filename
                    }
                );
            }else{
                fn(e.errorcode,e.errormsg,null);
            } // End of if
        }catch(error){
            fn(e.errorcode,e.errormsg,null);
        }
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    });
    
    this.setWaitCursor(true);
    
    try{
        httpObject.download(
            filepath+filename
            ,target
            ,true
        );
    }catch(error){
        // trace("실패");
        this.setWaitCursor(false);
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    }
}

/**
 * 그리드 추가설정
 * @param gbn {String} 구분 [open:개설, change:변경, close:폐점]
 * @param obj {Grid} 입력방식을 적용할 그리드
*/
function fn_initFormGrid(gbn,obj:Grid){
    var grd = obj;
    var bindDS = this[grd.binddataset];
    var format = new Array(); // 바인딩칼럼정보
    
    // 벨리데이션체크정보 - Object{colName:"체크할칼럼명",vtype:"required",label:"에러메세지에 출력될 항목명"}를 가지는 배열객체
    var validInfoArray = null;
    
    // 바인딩칼럼 그리드 - colIndex 추출
    for(var i = 0; i < bindDS.getColCount(); i++){
        var colName = bindDS.getColID(i); // 칼럼명
        var propIndex = grd.getBindCellIndex("body",colName); // 칼럼명이 바인딩된 그리드 cell index
        
        //  바인딩된 칼럼이 아닌 경우 하단로직 실행안함
        if(propIndex == -1){
            continue;
        }
        
        format.push({colName:colName,propIndex:propIndex}); // 정보추가
    } // End of for
    
    // 그리드 벨리데이션 설정 시작 --------------------------------
    validInfoArray = new Array();
    
    // 구분별 벨리데이션체크항목 설정
    switch(gbn){
        case "open" : // 개설
            validInfoArray.push({colName:"신청년도",vtype:"required",label:"신청차수-년도"});
            validInfoArray.push({colName:"신청월도",vtype:"required",label:"신청차수-월"});
            validInfoArray.push({colName:"신청회차",vtype:"required",label:"신청차수-회차"});
            validInfoArray.push({colName:"개설처리구분",vtype:"required",label:"처리구분"});
            validInfoArray.push({colName:"개설처리상세",vtype:"required",label:"처리상세"});
            validInfoArray.push({colName:"본부명",vtype:"required",label:"소속"});
            validInfoArray.push({colName:"지사명",vtype:"required",label:"소속"});
            validInfoArray.push({colName:"신청지점명",vtype:"required",label:"신청지점명"});
            validInfoArray.push({colName:"지점장코드",vtype:"required",label:"지점장"});
            validInfoArray.push({colName:"지점장명",vtype:"required",label:"지점장"});
            validInfoArray.push({colName:"주민번호",vtype:"required",label:"지점장주민번호"});
            validInfoArray.push({colName:"지점장휴대전화",vtype:"required",label:"지점장휴대전화"});
            validInfoArray.push({colName:"전화번호",vtype:"required",label:"전화번호"});
            validInfoArray.push({colName:"지역",vtype:"required",label:"지역"});
            validInfoArray.push({colName:"평수",vtype:"required",label:"면적"});
            validInfoArray.push({colName:"우편번호",vtype:"required",label:"우편번호"});
            validInfoArray.push({colName:"주소",vtype:"required",label:"주소"});
            validInfoArray.push({colName:"상세주소",vtype:"required",label:"상세주소"});
            validInfoArray.push({colName:"파일명",vtype:"required",label:"첨부파일"});
            break;
        case "change" : // 변경
            validInfoArray.push({colName:"신청년도",vtype:"required",label:"신청차수-년도"});
            validInfoArray.push({colName:"신청월도",vtype:"required",label:"신청차수-월"});
            validInfoArray.push({colName:"신청회차",vtype:"required",label:"신청차수-회차"});
            validInfoArray.push({colName:"개설처리구분",vtype:"required",label:"처리구분"});
            validInfoArray.push({colName:"개설처리상세",vtype:"required",label:"처리상세"});
            validInfoArray.push({colName:"본부명",vtype:"required",label:"소속"});
            validInfoArray.push({colName:"지사명",vtype:"required",label:"소속"});
            validInfoArray.push({colName:"신청지점명",vtype:"required",label:"신청지점명"});
            break;
        case "close" : // 폐점
            validInfoArray.push({colName:"신청년도",vtype:"required",label:"신청차수-년도"});
            validInfoArray.push({colName:"신청월도",vtype:"required",label:"신청차수-월"});
            validInfoArray.push({colName:"신청회차",vtype:"required",label:"신청차수-회차"});
            validInfoArray.push({colName:"개설처리구분",vtype:"required",label:"처리구분"});
            validInfoArray.push({colName:"개설처리상세",vtype:"required",label:"처리상세"});
            validInfoArray.push({colName:"본부명",vtype:"required",label:"소속"});
            validInfoArray.push({colName:"지사명",vtype:"required",label:"소속"});
            validInfoArray.push({colName:"신청지점명",vtype:"required",label:"신청지점명"});
            validInfoArray.push({colName:"지점장코드",vtype:"required",label:"지점장"});
            validInfoArray.push({colName:"지점장명",vtype:"required",label:"지점장"});
            validInfoArray.push({colName:"지점장협회상태",vtype:"required",label:"지점장협회상태"});
            validInfoArray.push({colName:"폐점사유",vtype:"required",label:"신청사유"});
            break;
        default :
            break;
    } // End of switch
    
    // 벨리데이션체크항목 그리드적용
    for(var i = 0; i < validInfoArray.length; i++){
        var validInfo = validInfoArray[i];
        
        if(i == 0){ // 첫 벨리데이션 추가 시
            grd.valid = ""; // 벨리데이션초기화
            grd.valid = grd.valid + validInfo.colName+"|"+validInfo.vtype;
        }else{
            grd.valid = grd.valid + "^"+validInfo.colName+"|"+validInfo.vtype;
        } // End of if-else
    } // End of for
    
    // 벨리데이션체크항목-에러메세지, 그리드적용
    for(var i = 0; i < validInfoArray.length; i++){
        for(var j = 0; j < format.length; j++){
            // 벨리데이션 항목이 존재하는 경우 그리드의 해당 칼럼에 옵션 설정
            if(validInfoArray[i].colName == format[j].colName){
                grd.setCellProperty("body",format[j].propIndex,"accessibility","");
                grd.setCellProperty("body",format[j].propIndex,"accessibility","enable all '"+validInfoArray[i].label+"' ''");
                break;
            } // End of if
        } // End of for
    } // End for
	// 그리드 벨리데이션 설정 종료 --------------------------------
    
    // 입력항목 EXPR 적용 시작 ----------------------------------------------
    
    // 그리드 형식 초기화
    for(var i = 0; i < obj.getFormatColCount("body"); i++){
        var etype = comSys.transNullToEmpty(grd.getCellProperty("body",i,"edittype"));
        
        if(etype == "" || etype == "none"){
            grd.setCellProperty("body",i,"displaytype","text");
            grd.setCellProperty("body",i,"edittype","none");
            grd.setCellProperty("body",i,"calendardisplay","edit");
            grd.setCellProperty("body",i,"combodisplay","edit");
            grd.setCellProperty("body",i,"editdisplay","edit");
        } // End of if
    } // End of if : 그리드 초기화
    
    // 그리드 공통설정 지삭 -----------------------------------------------------------
    for(var i = 0; i < format.length; i++){
        var colName = format[i].colName; // 칼럼명
        var propIndex = format[i].propIndex; // 칼럼명이 바인딩된 그리드 cell index
        
        // 텍스트입력인 경우 ---------------------------------
        if(colName == "비고"){
            grd.setCellProperty("body",propIndex,"displaytype","text");
            grd.setCellProperty("body",propIndex,"edittype","expr:(comSys.transNullToEmpty(신청지점코드) == '' || comSys.transNullToEmpty(협회진행상태변경일) == '') ? 'text' : 'none'");
            grd.setCellProperty("body",propIndex,"editdisplay","expr:(comSys.transNullToEmpty(신청지점코드) == '' || comSys.transNullToEmpty(협회진행상태변경일) == '') ? 'display' : 'edit'");
            grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
        }
        
        if(colName == "전화번호" || colName == "평수" || colName == "상세주소" || colName == "FAX"){
            grd.setCellProperty("body",propIndex,"displaytype","text");
            grd.setCellProperty("body",propIndex,"edittype","expr:(본사진행상태 == '01') ? 'none' : 'text'");
            grd.setCellProperty("body",propIndex,"editdisplay","expr:(본사진행상태 == '01') ? 'edit' : 'display'");
            grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
        } // End of if
        // ---------------------------------------------------------
        
        // combo 입력인 경우 ----------------------------------
        if(colName == "개설처리구분"){
            var comboDS = "ds_06421"; // combo 바인딩 데이터셋
            var code = "상세코드"; // 코드값
            var text = "상세명칭"; // 명칭값
            
            grd.setCellProperty("body",propIndex,"combodataset",comboDS);
            grd.setCellProperty("body",propIndex,"combocodecol",code);
            grd.setCellProperty("body",propIndex,"combodatacol",text);
            grd.setCellProperty("body",propIndex,"displaytype","combo");
            grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
        } // End of if
        
        if(colName == "지역"){
            grd.setCellProperty("body",propIndex,"combodataset","ds_00040");
            grd.setCellProperty("body",propIndex,"combocodecol","상세코드");
            grd.setCellProperty("body",propIndex,"combodatacol","상세명칭");
            grd.setCellProperty("body",propIndex,"displaytype","combo");
            grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
            grd.setCellProperty("body",propIndex,"edittype","expr:(본사진행상태 == '01') ? 'none' : 'combo'");
            grd.setCellProperty("body",propIndex,"combodisplay","expr:(본사진행상태 == '01') ? 'edit' : 'display'");
        }
        
        if(colName == "신청월도"
            || colName == "신청회차"
            || colName == "본사진행상태"
            || colName == "등기진행상태"
            || colName == "협회진행상태"
        ){
            var comboDS = null; // combo 바인딩 데이터셋
            var code = null; // 코드값
            var text = null; // 명칭값
            
            // 콤보 설정
            switch(colName){
                case "신청월도" :
                    comboDS = "ds_mm";
                    code = "코드";
                    text = "코드";
                    break;
                case "신청회차" :
                    comboDS = "ds_chasu";
                    code = "코드";
                    text = "값";
                    break;
                case "본사진행상태" :
                    comboDS = "ds_06411";
                    code = "상세코드";
                    text = "상세명칭";
                    break;
                case "등기진행상태" :
                    comboDS = "ds_06412";
                    code = "상세코드";
                    text = "상세명칭";
                    break;
                case "협회진행상태" :
                    comboDS = "ds_06413";
                    code = "상세코드";
                    text = "상세명칭";
                    break;
            } // End of switch
        
            grd.setCellProperty("body",propIndex,"combodataset",comboDS);
            grd.setCellProperty("body",propIndex,"combocodecol",code);
            grd.setCellProperty("body",propIndex,"combodatacol",text);
            grd.setCellProperty("body",propIndex,"displaytype","combo");
            grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
            
            if(gv_sawon_level == "전체"){
                if(colName == "본사진행상태" || colName == "등기진행상태"){
                    grd.setCellProperty("body",propIndex,"edittype","expr:(협회진행상태 != '01') ? 'combo' : 'none'");
                    grd.setCellProperty("body",propIndex,"combodisplay","expr:(협회진행상태 != '01') ? 'display' : 'edit'");
                }else if(colName == "협회진행상태"){
                    grd.setCellProperty("body",propIndex,"edittype","expr:(comSys.transNullToEmpty(신청지점코드) == '' || comSys.transNullToEmpty(협회진행상태변경일) == '') ? 'combo' : 'none'");
                    grd.setCellProperty("body",propIndex,"combodisplay","expr:(comSys.transNullToEmpty(신청지점코드) == '' || comSys.transNullToEmpty(협회진행상태변경일) == '') ? 'display' : 'edit'");
                }else{
                    grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
                    grd.setCellProperty("body",propIndex,"combodisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
                } // End of if-else
            }else{
                if(!(colName == "본사진행상태" || colName == "등기진행상태" || colName == "협회진행상태")){
                    grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
                    grd.setCellProperty("body",propIndex,"combodisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
                } // End of if
            } // End of if-else
        } // End of if
        // ---------------------------------------------------
    } // End of for
    // 그리드 공통설정 종료 -----------------------------------------------------------
    
    // 그리드별 상세설정 시작 ---------------------------------------------------------
    // 개설 그리드
    if(gbn == "open"){
        // 각 항목별 입력방법 설정
        for(var i = 0; i < format.length; i++){
            var colName = format[i].colName; // 칼럼명
            var propIndex = format[i].propIndex; // 칼럼명이 바인딩된 그리드 cell index
            
            // 텍스트입력인 경우 ---------------------------------
            if(colName == "협회등록코드"){
                grd.setCellProperty("body",propIndex,"displaytype","text");
                grd.setCellProperty("body",propIndex,"edittype","text");
                grd.setCellProperty("body",propIndex,"editdisplay","display");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
            } // End of if
            // ---------------------------------------------------------
            
            // date 입력인 경우 ----------------------------------------
            if(colName == "협회등록일"){
                grd.setCellProperty("body",propIndex,"displaytype","date");
                grd.setCellProperty("body",propIndex,"edittype","date");
                grd.setCellProperty("body",propIndex,"calendardisplay","display");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
            } // End of if
            // ---------------------------------------------------------
            
            // combo 입력인 경우 ----------------------------------
            if(colName == "개설처리상세"){
                grd.setCellProperty("body",propIndex,"combodataset","fds_06422_open");
                grd.setCellProperty("body",propIndex,"combocodecol","상세코드");
                grd.setCellProperty("body",propIndex,"combodatacol","상세명칭");
                grd.setCellProperty("body",propIndex,"displaytype","combo");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
                grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
                grd.setCellProperty("body",propIndex,"combodisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
            } // End of if
            // ---------------------------------------------------------
        } // End of for
    } // End of if
    
    // 변경 그리드
    if(gbn == "change"){
        // 각 항목별 입력방법 설정
        for(var i = 0; i < format.length; i++){
            var colName = format[i].colName; // 칼럼명
            var propIndex = format[i].propIndex; // 칼럼명이 바인딩된 그리드 cell index
            
            // combo 입력인 경우 ----------------------------------
            if(colName == "개설처리상세"){
                grd.setCellProperty("body",propIndex,"combodataset","fds_06422_change");
                grd.setCellProperty("body",propIndex,"combocodecol","상세코드");
                grd.setCellProperty("body",propIndex,"combodatacol","상세명칭");
                grd.setCellProperty("body",propIndex,"displaytype","combo");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
                grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
                grd.setCellProperty("body",propIndex,"combodisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
            } // End of if
            
            if(colName == "협회진행상태"){ // 공통에서 설정되어있기때문에 데이터셋만 변경
                grd.setCellProperty("body",propIndex,"combodataset","");
                grd.setCellProperty("body",propIndex,"combodataset","fds_06413_close");
            } // End of if
            
            if(colName == "신청지점명"){ // 처리상세에 따른 변경
                for(var col = 0; col < grd.getCellCount("body"); col++){
                    if(comSys.transNullToEmpty(grd.getCellProperty("body",col,"tooltiptext")) == "변경지점"){
                        grd.setCellProperty("body",col,"displaytype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT && 개설처리상세 == '02001') ? 'button' : 'normal'");
                        grd.setCellProperty("body",col,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT && 개설처리상세 == '02001') ? 'button' : 'none'");
                        break;
                    } // End of if
                } // End of for
            } // End of if
            
            
            /*
            if(colName == "지역"){ // 처리상세에 따른 변경
                grd.setCellProperty("body",propIndex,"edittype","expr:(본사진행상태 == '01') ? 'none' : (comSys.transNullToEmpty(개설처리상세) == '02002') ? 'combo' : 'none'");
                grd.setCellProperty("body",propIndex,"combodisplay","expr:(본사진행상태 == '01') ? 'edit' : (comSys.transNullToEmpty(개설처리상세) == '02002') ? 'display' : 'edit'");
            } // End of if
            
            if(colName == "평수" || colName == "상세주소"){ // 처리상세에 따른 변경
            trace(colName);
                grd.setCellProperty("body",propIndex,"edittype","expr:(본사진행상태 == '01') ? 'none' : (개설처리상세 == '02002') ? 'text' : 'none'");
                grd.setCellProperty("body",propIndex,"editdisplay","expr:(본사진행상태 == '01') ? 'edit' : (개설처리상세 == '02002') ? 'display' : 'edit'");
            } // End of if
            
            if(colName == "우편번호"){ // 처리상세에 따른 변경
                for(var col = 0; col < grd.getCellCount("body"); col++){
                    if(comSys.transNullToEmpty(grd.getCellProperty("body",col,"tooltiptext")) == "주소"){
                        grd.setCellProperty("body",col,"displaytype","expr:(본사진행상태 == '01') ? 'normal' : (개설처리상세 == '02002') ? 'button' : 'normal'");
                        grd.setCellProperty("body",col,"edittype","expr:(본사진행상태 == '01') ? 'normal' : (개설처리상세 == '02002') ? 'button' : 'none'");
                        break;
                    } // End of if
                } // End of for
            } // End of if
            
            if(colName == "전화번호"){ // 처리상세에 따른 변경
                // grd.setCellProperty("body",propIndex,"edittype","expr:((본사진행상태 == '01') ? 'none' : ((개설처리상세 == '02004') ? 'text' : 'none'))");
                // grd.setCellProperty("body",propIndex,"edittype","expr:((개설처리상세 == '02004') ? 'text' : 'none')");
                // grd.setCellProperty("body",propIndex,"editdisplay","expr:(본사진행상태 == '01') ? 'edit' : (개설처리상세 == '02004') ? 'display' : 'edit'");
            } // End of if
            */
            // ---------------------------------------------------------
        } // End of for
        // ---------------------------------------------------
    } // End of if
    
    // 폐점 그리드
    if(gbn == "close"){
        // 각 항목별 입력방법 설정
        for(var i = 0; i < format.length; i++){
            var colName = format[i].colName; // 칼럼명
            var propIndex = format[i].propIndex; // 칼럼명이 바인딩된 그리드 cell index
            
            // date 입력인 경우 ----------------------------------------
            if(colName == "폐점일자"){
                grd.setCellProperty("body",propIndex,"displaytype","date");
                grd.setCellProperty("body",propIndex,"edittype","expr:(협회진행상태 == '01') ? 'none' : 'date'");
                grd.setCellProperty("body",propIndex,"calendardisplay","expr:(협회진행상태 == '01') ? 'edit' : 'display'");
                grd.setCellProperty("body",propIndex,"calendardisplaynulltype","none");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
            }
            // ---------------------------------------------------------
            
            // combo 입력인 경우 ----------------------------------
            if(colName == "개설처리상세"){
                grd.setCellProperty("body",propIndex,"combodataset","fds_06422_close");
                grd.setCellProperty("body",propIndex,"combocodecol","상세코드");
                grd.setCellProperty("body",propIndex,"combodatacol","상세명칭");
                grd.setCellProperty("body",propIndex,"displaytype","combo");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
                grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
                grd.setCellProperty("body",propIndex,"combodisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
            } // End of if
            
            if(colName == "폐점사유"){
                grd.setCellProperty("body",propIndex,"combodataset","ds_06423");
                grd.setCellProperty("body",propIndex,"combocodecol","상세코드");
                grd.setCellProperty("body",propIndex,"combodatacol","상세명칭");
                grd.setCellProperty("body",propIndex,"displaytype","combo");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
                grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'combo' : 'none'");
                grd.setCellProperty("body",propIndex,"combodisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
            } // End of if
            
            if(colName == "지점장협회상태"){
                grd.setCellProperty("body",propIndex,"combodataset","ds_06424");
                grd.setCellProperty("body",propIndex,"combocodecol","상세코드");
                grd.setCellProperty("body",propIndex,"combodatacol","상세명칭");
                grd.setCellProperty("body",propIndex,"displaytype","combo");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
                grd.setCellProperty("body",propIndex,"edittype","expr:(협회진행상태 == '01') ? 'none' : 'combo'");
                grd.setCellProperty("body",propIndex,"combodisplay","expr:(협회진행상태 == '01') ? 'edit' : 'display'");
            } // End of if
            // ---------------------------------------------------------
            
            // 텍스트입력인 경우 ---------------------------------
            if(colName == "폐점사유상세"){
                grd.setCellProperty("body",propIndex,"displaytype","text");
                grd.setCellProperty("body",propIndex,"edittype","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'text' : 'none'");
                grd.setCellProperty("body",propIndex,"editdisplay","expr:(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'display' : 'edit'");
                grd.setCellProperty("body",propIndex,"padding","2 2 2 2");
            } // End of if
            // ---------------------------------------------------------

            if(!(
                    colName == "CHK"
                    || colName == "신청월도"
                    || colName == "신청회차"
                    || colName == "개설처리상세"
                    || colName == "본사진행상태"
                    || colName == "등기진행상태"
                    || colName == "협회진행상태"
                    || colName == "비고"
                    || colName == "폐점일자"
                    || colName == "폐점사유"
                    || colName == "폐점사유상세"
                    || colName == "지점장협회상태"
            )){
                grd.setCellProperty("body",propIndex,"edittype","none");
                grd.setCellProperty("body",propIndex,"calendardisplay","edit");
                grd.setCellProperty("body",propIndex,"combodisplay","edit");
                grd.setCellProperty("body",propIndex,"editdisplay","edit");
            } // End of if
        } // End of for
        // ---------------------------------------------------
    } // End of if
    // 그리드별 상세설정 종료 ---------------------------------------------------------
    // 입력항목 EXPR 적용 종료 ----------------------------------------------
}

/**
 * 해당 탭의 보여지고 있는 탭패이지 객체 반환
 * @param obj {Tab} 탭패이지를 찾을 Tab객체
 * @return 현재 선택된 탭패이지 객체
*/
function fn_getActiveTabPage(obj:Tab){
    return obj.components[obj.tabindex];
}

// 활성화된 탭 페이지 객체 리턴 - 화면전용
function fn_getTabPage(){
    return fn_getActiveTabPage(tab_main);
}

/**
 * 선택지점정보 반환
 * @param orgArray {Array} 본부,지사,지점 코드를 가지는 배열객체
 * @return 조회결과 데이터셋
*/
function fn_getJijumInfo(orgArray){
	var ds = ds_jijumInfo;
	
	ds.clearData(); // 데이터셋 초기화
	
	fsp_clear();
    fsp_addSearch("insaorg:OrgRequestPgm_jijumInfo_s", false);
    
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , ds.name+"=ds_output" // outDs
        , [
            "bonbuCode="+orgArray[0]
            ,"jisaCode="+orgArray[1]
            ,"jijumCode="+orgArray[2]
        ].join(" ") // args
        , "" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , true // isSync 
        , "" // trId
    );
    
    return ds;
}

/**
 * 지점개설 - 지점명 입력팝업
 * @param x {int} 팝업이 보여질 위치
 * @param y {int} 팝업이 보여질 위치
*/
function fn_openPdvJijumNew(x,y){
    var pdv = pdv_orgSearch;
    /*
    var orgDs = [
        this[pdv.cb_Bonbu.innerdataset] // 본부
        ,this[pdv.cb_Jisa.innerdataset] // 지사
    ]; // 조직콤보 데이터셋
    */
    var rtn = null; // 팝업리턴값
    
    pdv.closePopup(); // 팝업닫기
    
    // 컴포넌트 초기화
    pdv.st_STitle.text = "";
    pdv.st_STitle.color = "red";
    pdv.st_STitle.visible = false;
    pdv.edt_jijumName.value = "";
    this[pdv.grd_jijumNames.binddataset].clearData(); // 지점리스트 데이터셋 초기화

    // 팝업 조직콤보 설정 ----------------------------------------------------
    /*
    gf_fnc_getDivOrg(pdv);
    
    // 데이터셋설정
    orgDs[0].filter("명칭 != '전체'"); // 본부
    orgDs[1].filter("명칭 != '전체'"); // 지사
    orgDs[1].clearData(); // 지사 - 초기화
    
    // 조직콤보 기본 설정
    pdv.cb_Bonbu.value = "";
    pdv.cb_Bonbu.enable = false;
    pdv.cb_Jisa.value = "";
    pdv.cb_Jisa.enable = false;
    
    switch(gv_sawon_level){
        case "전체" :
            pdv.cb_Bonbu.enable = true;
            pdv.cb_Jisa.enable = true;
            break;
        case "사업단" :
            pdv.cb_Jisa.enable = true;
            pdv.cb_Bonbu.value = (comSys.transNullToEmpty(pdv.cb_Bonbu.value) == "") ? gv_bonbu_code : pdv.cb_Bonbu.value;
            // gf_div_cb_Bonbu_onitemchanged(pdv.cb_Bonbu); // 선택된 본부 하위지사 조회
            break;
        case "사업단스텝" :
            pdv.cb_Jisa.enable = true;
            pdv.cb_Bonbu.value = (comSys.transNullToEmpty(pdv.cb_Bonbu.value) == "") ? gv_bonbu_code : pdv.cb_Bonbu.value;
            // gf_div_cb_Bonbu_onitemchanged(pdv.cb_Bonbu); // 선택된 본부 하위지사 조회
            break;
        default :
            pdv.cb_Bonbu.value = (comSys.transNullToEmpty(pdv.cb_Bonbu.value) == "") ? gv_bonbu_code : pdv.cb_Bonbu.value;
            pdv.cb_Jisa.value = (comSys.transNullToEmpty(pdv.cb_Jisa.value) == "") ? gv_jisa_code : pdv.cb_jisa.value;
            // gf_div_cb_Bonbu_onitemchanged(pdv.cb_Bonbu); // 선택된 본부 하위지사 조회
            break;
    } // End of switch
    */
    pdv.exOrg_dept.exFn_compoClear();
    // ---------------------------------------------------------------------------------
    
    // 팝업결과반영 --------------------------------------------------------------------
    rtn = pdv.trackPopup(x,y); // 팝업열기
    
    if(Base.isEmpty(rtn)){
        return null;
    }
    
    return rtn;
    // ---------------------------------------------------------------------------------
}

/**
 * 지점 변경,폐점 - 지점 선택팝업
 * @param x {int} 팝업이 보여질 위치
 * @param y {int} 팝업이 보여질 위치
*/
function fn_openPdvJijumSelect(x,y){
    var pdv = pdv_orgSearch2;
    /*
    var orgDs = [
        this[pdv.cb_Bonbu.innerdataset] // 본부
        ,this[pdv.cb_Jisa.innerdataset] // 지사
        ,this[pdv.cb_Jijum.innerdataset] // 지점
    ]; // 조직콤보 데이터셋
    */
    var rtn = null; // 팝업리턴값
    
    pdv.closePopup(); // 팝업닫기

    // 팝업 조직콤보 설정 ----------------------------------------------------
    /*
    gf_fnc_getDivOrg(pdv);
    
    // 데이터셋설정
    orgDs[0].filter("명칭 != '전체'"); // 본부
    orgDs[1].filter("명칭 != '전체'"); // 지사
    orgDs[1].clearData(); // 지사 - 초기화
    orgDs[2].filter("명칭 != '전체'"); // 지점
    orgDs[2].clearData(); // 지점 - 초기화
    
    // 조직콤보 기본 설정
    pdv.cb_Bonbu.value = "";
    pdv.cb_Bonbu.enable = false;
    pdv.cb_Jisa.value = "";
    pdv.cb_Jisa.enable = false;
    pdv.cb_Jijum.value = "";
    pdv.cb_Jijum.enable = false;
    
    switch(gv_sawon_level){
        case "전체" :
            pdv.cb_Bonbu.enable = true;
            pdv.cb_Jisa.enable = true;
            pdv.cb_Jijum.enable = true;
            break;
        case "사업단" :
            pdv.cb_Jisa.enable = true;
            pdv.cb_Jijum.enable = true;
            pdv.cb_Bonbu.value = (comSys.transNullToEmpty(pdv.cb_Bonbu.value) == "") ? gv_bonbu_code : pdv.cb_Bonbu.value;
            gf_div_cb_Bonbu_onitemchanged(pdv.cb_Bonbu); // 선택된 본부 하위지사 조회
            break;
        case "사업단스텝" :
            pdv.cb_Jisa.enable = true;
            pdv.cb_Jijum.enable = true;
            pdv.cb_Bonbu.value = (comSys.transNullToEmpty(pdv.cb_Bonbu.value) == "") ? gv_bonbu_code : pdv.cb_Bonbu.value;
            gf_div_cb_Bonbu_onitemchanged(pdv.cb_Bonbu); // 선택된 본부 하위지사 조회
            break;
        default :
            pdv.cb_Bonbu.value = (comSys.transNullToEmpty(pdv.cb_Bonbu.value) == "") ? gv_bonbu_code : pdv.cb_Bonbu.value;
            pdv.cb_Jisa.value = (comSys.transNullToEmpty(pdv.cb_Jisa.value) == "") ? gv_jisa_code : pdv.cb_jisa.value;
            gf_div_cb_Bonbu_onitemchanged(pdv.cb_Bonbu); // 선택된 본부 하위지사 조회
            gf_div_cb_Jisa_onitemchanged(pdv.cb_Jisa); // 선택된 지사 하위지사 조회
            break;
    } // End of switch
    */
    pdv.exOrg_dept.SetComboCnt = 3;
    pdv.exOrg_dept.exFn_compoClear();
    // ---------------------------------------------------------------------------------
    
    // 팝업결과반영 --------------------------------------------------------------------
    rtn = pdv.trackPopup(x,y); // 팝업열기
    
    if(Base.isEmpty(rtn)){
        return null;
    }
    
    return rtn;
    // ---------------------------------------------------------------------------------
}

/**
 * 지점변경 - 지점명 입력팝업
 * @param x {int} 팝업이 보여질 위치
 * @param y {int} 팝업이 보여질 위치
*/
function fn_openPdvJijumNameChange(x,y){
    var pdv = pdv_orgSearch3;
    var rtn = null; // 팝업리턴값
    
    pdv.closePopup(); // 팝업닫기
    
    // 컴포넌트 초기화
    pdv.st_STitle.text = "";
    pdv.st_STitle.color = "red";
    pdv.st_STitle.visible = false;
    pdv.edt_jijumName.value = "";
    this[pdv.grd_jijumNames.binddataset].clearData(); // 지점리스트 데이터셋 초기화

    // 팝업결과반영 --------------------------------------------------------------------
    rtn = pdv.trackPopup(x,y); // 팝업열기
    
    if(Base.isEmpty(rtn)){
        return null;
    }
    
    return rtn;
    // ---------------------------------------------------------------------------------
}

/**
 * 처리상세 선택값에 따른 메세지 출력, ds_06422
 * @param val {String} 선택한 처리상세값
*/
function fn_showStateAlert(val){
    var msg = null;
    
    switch(val){
        // 개설
        case "01001" : // 개설(등기신청)
            msg = [
                "1. 등기신청건 - 비용발생(월별 공제)"
                ,"2. 지점개설신청 양식 필수 첨부"
            ].join("\r\n");
            break;
        case "01002" : // 개설(재신청)
            msg = [
                "1. 등기완료건으로 협회등록만 재신청인 경우"
                ,"2. 지점개설신청 양식 필수 첨부"
            ].join("\r\n");
            break;
        
        // 변경
        case "02001" : // 지점명(등기)
            msg = [
                "1. 등기신청건 - 비용발생(월별 공제)"
                ,"2. 변경지점정보 (신청지점명) 입력해주세요 "
            ].join("\r\n");
            break;
        case "02002" : // 주소(등기)
            msg = [
                "1. 등기신청건 - 비용발생(월별 공제)"
                ,"2. 변경지점정보 (지역,면적,우편번호,주소,상세주소) 입력해 주세요."
                ,"3. 임대차계약서 필수 첨부"
            ].join("\r\n");
            break;
        case "02003" : // 지점장
            msg = [
                "1. 변경지점정보 (지점장,주민번호,휴대전화) 입력해주세요."
                ,"2. 지점장변경신청서류 필수 첨부"
            ].join("\r\n");
            break;
        case "02004" : // 전화번호
            msg = "1. 변경지점정보 (전화번호) 입력해주세요.";
            break;

        // 폐점
        case "03001" : // 폐점(등기신청)
            msg = [
                "1. 등기신청건 - 비용발생(월별공제)"
                ,"2. 협회폐점신청됨"
            ].join("\r\n");
            break;
        default :
            trace("message not found");
            return;
    } // End of switch
    
    alert(msg);
}

/*===============================================================================
 * 6.사용자 EVENT 영역
 *=============================================================================*/

// 행추가
function btn_new_onclick(obj:Button,  e:ClickEventInfo)
{
	var ds = this[fn_getTabPage().grd_list.binddataset]; // 대상데이터셋
	var row = ds.addRow();
	
	ds.setColumn(row,"신청년도",fv_today.substr(0,4));
	// ds.setColumn(row,"신청월도",fv_today.substr(4,2));
	ds.setColumn(row,"신청월도",Base.date.addMonth(fv_today,1).substr(4,2));
	ds.setColumn(row,"신청회차","");
	ds.setColumn(row,"신청일자",fv_today);
	ds.setColumn(row,"본사진행상태","00"); // 신청
	ds.setColumn(row,"등기진행상태","00"); // 신청
	ds.setColumn(row,"협회진행상태","00"); // 신청
	
	switch(ds.name){
        case "ds_open" : ds.setColumn(row,"개설처리구분","01"); break; // 개설
        case "ds_change" : ds.setColumn(row,"개설처리구분","02"); break; // 변경
        case "ds_close" : ds.setColumn(row,"개설처리구분","03"); break; // 폐점
        default : break;
	} // End of switch
}

// 행삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
    var ds = this[fn_getTabPage().grd_list.binddataset]; // 대상데이터셋
    var row = ds.rowposition;
    
    if(row == -1){
        comSys.showMsg("I0010","E",null);
        return;
    }
	
	if(ds.getColumn(row,"본사진행상태") == "01"){
        comSys.showMsg("본사상태가 완료된 데이터입니다.","E",null);
        return;
	}
	
	if(ds.getColumn(row,"협회진행상태") == "01"){
        comSys.showMsg("협회등록이 완료된 데이터입니다.","E",null);
        return;
	}
	
	if(!comSys.showMsg("C0005","Q",["행을"])){
        return;
	}
	
	ds.deleteRow(row);
}

// 리스트 클릭
function fn_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
    var ds = null; // 대상데이터셋
    var row = null; // rowposition
    var btnTooltip = null; // 그리드 툴팁속성값
    
    // 클릭한 셀의 편집형식이 버튼이 아닌경우
	if(obj.getCurEditType().toUpperCase() != "BUTTON"){
        return;
    }
    
    ds = this[obj.binddataset];
    row = ds.rowposition;
    btnTooltip = obj.getCellProperty("body",e.col,"tooltiptext");
    
    // 버튼체크 시작 ---------------------------------------------
    if(btnTooltip == "다음년도"
        || btnTooltip == "이전년도"
        || btnTooltip == "소속"
        || btnTooltip == "변경지점"
    ){
        if(ds.getRowType(row) != Dataset.ROWTYPE_INSERT){
            comSys.showMsg("변경불가능\r\n다시 신청해주세요.","E",null);
            return;
        } // End of if
    } // End of if
    
    if(ds.getColumn(row,"협회진행상태") == "01"){
        if(btnTooltip == "파일선택" || btnTooltip == "변경승인"){
            comSys.showMsg("협회등록이 완료된 데이터입니다.","E",null);
            return;
        } // End of if
    } // End of if
    
    if(btnTooltip == "지점장" || btnTooltip == "주소"){
        if(ds.getColumn(row,"본사진행상태") == "01"){
            comSys.showMsg("본사확인이 완료된 데이터입니다.","E",null);
            return;
        }
    } // End of if
    // 버튼체크 종료 ---------------------------------------------
    
    // 첨부파일 업로드
    if(btnTooltip == "파일선택") {
        if(!confirm("파일을 업로드하시겠습니까?")){
            return;
        }
    
        fn_uploadSingleFile(function(errorCode,errorMsg,rtn){
            if(rtn == null){
                comSys.showMsg("업로드실패["+errorCode+"] : "+errorMsg,"E",null);
                return;
            }
            
            ds.setColumn(row,"파일경로",rtn.filePath);
            ds.setColumn(row,"파일명",rtn.fileName);
        }); // 파일업로드
    } // End of if : 첨부파일 업로드
        
    // 첨부파일 다운로드
    if(btnTooltip == "다운로드"){
        var filepath = comSys.transNullToEmpty(ds.getColumn(row,"파일경로"));
        var filename = comSys.transNullToEmpty(ds.getColumn(row,"파일명"));
    
        if(filename == ""){
            comSys.showMsg("등록된 파일이 없습니다.","I",null);
            return;
        }
        
        if(!confirm("파일을 다운로드하시겠습니까?")){
            return;
        }

        fn_downSingleFile(
            filepath+"/"
            ,filename
            ,function(errorCode,errorMsg,rtn){ // 콜백
                if(rtn == null){
                    comSys.showMsg("다운로드실패실패["+errorCode+"] : "+errorMsg,"E",null);
                    return;
                }
                
                comSys.showMsg("다운로드완료","I",null);
            }
        ); // 파일다운로드
    } // End of if : 첨부파일 다운로드

    if(btnTooltip == "다음년도"){
        var next = Base.date.addMonth(ds.getColumn(row,"신청년도")+"0101", 12);
        ds.setColumn(row,"신청년도",next.substr(0,4));
    } // End of if : 다음년도
        
    if(btnTooltip == "이전년도"){
        var pre = Base.date.addMonth(ds.getColumn(row,"신청년도")+"0101", -12).substr(0,4);
        var standard = fv_today.substr(0,4); // 현재년도
        
        if(standard > pre){
            comSys.showMsg("현재년도보다 이전년도로 설정할 수 없습니다.","E",null);
            return;
        }
        
        ds.setColumn(row,"신청년도",pre.substr(0,4));
    } // End of if : 이전년도
        
    if(btnTooltip == "소속"){
        if(ds.name == "ds_open"){
            var rtn = fn_openPdvJijumNew(e.screenX,e.screenY); // 선택결과
            
            if(Base.isEmpty(rtn)){
                return;
            }
            
            ds.setColumn(row,"본부코드",rtn.bonbuCode);
            ds.setColumn(row,"본부명",rtn.bonbuName);
            ds.setColumn(row,"지사코드",rtn.jisaCode);
            ds.setColumn(row,"지사명",rtn.jisaName);
            ds.setColumn(row,"신청지점명",rtn.jijumName);
        } // End of if : ds_open
            
        if(ds.name == "ds_change"){
            var rtn = fn_openPdvJijumSelect(e.screenX,e.screenY);
                
            if(Base.isEmpty(rtn)){
                return;
            }
                
            ds.setColumn(row,"본부코드",rtn.getColumn(0,"본부코드"));
            ds.setColumn(row,"본부명",rtn.getColumn(0,"본부명"));
            ds.setColumn(row,"지사코드",rtn.getColumn(0,"지사코드"));
            ds.setColumn(row,"지사명",rtn.getColumn(0,"지사명"));
            ds.setColumn(row,"신청지점코드",rtn.getColumn(0,"지점코드"));
            ds.setColumn(row,"신청지점명",rtn.getColumn(0,"지점명"));
            ds.setColumn(row,"변경전지점명",rtn.getColumn(0,"지점명"));
            ds.setColumn(row,"변경전지점장코드",rtn.getColumn(0,"지점장코드"));
            ds.setColumn(row,"변경전지점장명",rtn.getColumn(0,"지점장명"));
            ds.setColumn(row,"변경전주민번호",rtn.getColumn(0,"주민번호"));
            ds.setColumn(row,"변경전지점장휴대전화",rtn.getColumn(0,"지점장휴대전화"));
            ds.setColumn(row,"변경전전화번호",rtn.getColumn(0,"전화번호"));
            ds.setColumn(row,"변경전지역",rtn.getColumn(0,"지역"));
            ds.setColumn(row,"변경전평수",rtn.getColumn(0,"평수"));
            ds.setColumn(row,"변경전FAX",rtn.getColumn(0,"FAX"));
            ds.setColumn(row,"변경전우편번호",rtn.getColumn(0,"우편번호"));
            ds.setColumn(row,"변경전주소",rtn.getColumn(0,"주소"));
            ds.setColumn(row,"변경전상세주소",rtn.getColumn(0,"상세주소"));
            ds.setColumn(row,"협회등록코드",rtn.getColumn(0,"협회등록코드"));
            ds.setColumn(row,"협회등록일",rtn.getColumn(0,"협회등록일"));
        } // End of if : ds_change
        
        if(ds.name == "ds_close"){
            var rtn = fn_openPdvJijumSelect(e.screenX,e.screenY);
            
            if(Base.isEmpty(rtn)){
                return;
            }
            
            ds.setColumn(row,"본부코드",rtn.getColumn(0,"본부코드"));
            ds.setColumn(row,"본부명",rtn.getColumn(0,"본부명"));
            ds.setColumn(row,"지사코드",rtn.getColumn(0,"지사코드"));
            ds.setColumn(row,"지사명",rtn.getColumn(0,"지사명"));
            ds.setColumn(row,"신청지점코드",rtn.getColumn(0,"지점코드"));
            ds.setColumn(row,"신청지점명",rtn.getColumn(0,"지점명"));
            ds.setColumn(row,"지점장코드",rtn.getColumn(0,"지점장코드"));
            ds.setColumn(row,"지점장명",rtn.getColumn(0,"지점장명"));
            ds.setColumn(row,"주민번호",rtn.getColumn(0,"주민번호"));
            ds.setColumn(row,"지점장휴대전화",rtn.getColumn(0,"지점장휴대전화"));
            ds.setColumn(row,"전화번호",rtn.getColumn(0,"전화번호"));
            ds.setColumn(row,"지역",rtn.getColumn(0,"지역"));
            ds.setColumn(row,"평수",rtn.getColumn(0,"평수"));
            ds.setColumn(row,"FAX",rtn.getColumn(0,"FAX"));
            ds.setColumn(row,"우편번호",rtn.getColumn(0,"우편번호"));
            ds.setColumn(row,"주소",rtn.getColumn(0,"주소"));
            ds.setColumn(row,"상세주소",rtn.getColumn(0,"상세주소"));
            ds.setColumn(row,"협회등록코드",rtn.getColumn(0,"협회등록코드"));
            ds.setColumn(row,"협회등록일",rtn.getColumn(0,"협회등록일"));
        } // End of if : ds_close
    } // End of if : 소속
        
    if(btnTooltip == "변경지점"){
        var rtn = rtn = fn_openPdvJijumNameChange(e.screenX,e.screenY); // 팝업리턴값
        
        if(Base.isEmpty(rtn)){
            return;
        }
        
        ds.setColumn(row,"신청지점명",rtn.jijumName);
    } // End of if : 변경지점
    
    if(btnTooltip == "지점장"){
        var rtn = fn_openEmpPop("i_jijum_emp");
        
        if(Base.isEmpty(rtn)){
            return;
        }
        
        if(rtn[4] == "후보자"){ // 2020-12-16 추가, 후보자는 선택불가
            comSys.showMsg("후보자는 선택할 수 없습니다.","E","");
            return;
        }
        
        ds.setColumn(row,"지점장코드",rtn[0]);
		ds.setColumn(row,"지점장명",rtn[1]);
		ds.setColumn(row,"주민번호",rtn[2]);
		ds.setColumn(row,"지점장휴대전화",rtn[3]);
    } // End of if : 지점장
    
    if(btnTooltip == "주소"){
        var rtn = fn_addressPop(null);
        
        if(Base.isEmpty(rtn)){
            return;
        }
        
        ds.setColumn(row,"우편번호",rtn.zipNo);
        ds.setColumn(row,"주소",rtn.roadAddrPart1);
        ds.setColumn(row,"상세주소",rtn.addrDetail + " " + rtn.roadAddrPart2);		
    } // End of if : 지점장
    
    if(btnTooltip == "변경승인"){
        if(ds.getRowType(row) == Dataset.ROWTYPE_INSERT){
            comSys.showMsg("저장 후 이용가능합니다.","",null);
            return;
        }
        
        if(!comSys.showMsg("협회승인 완료 시 해당내용이 조직정보에 반영되며,\r\n더이상 수정이 불가능합니다.\r\n승인처리하시겠습니까?", "Q")) {
            return;
        }
        
        fn_changeApply();
    } // End of if : 변경승인
}

// 리스트 더블클릭
function fn_grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var ds = this[obj.binddataset]; // 대상데이터셋
    var row = ds.rowposition; // rowposition
    var btnTooltip = obj.getCellProperty("body",e.col,"tooltiptext"); // 그리드 툴팁속성값
    
    if(btnTooltip == "미리보기"){
        var fileName = comSys.transNullToEmpty(ds.getColumn(row,"파일명"));
        var downFile = FV_JSP_ROOT+FV_FILE_ROOT;
        
        if(fileName == ""){
            comSys.showMsg("등록된  파일이 없습니다.","E",null);
            return;
        }
        
        system.execBrowser(downFile+"/"+encodeURI(fileName));
    }
    
    // 클릭한 셀의 편집형식이 버튼이 아닌경우
	if(obj.getCurEditType().toUpperCase() != "BUTTON"){
        return;
    }
}

// 지점개설 - 지점입력 중복확인,지점리스트
function fn_btn_chkJijum(obj:Button,  e:ClickEventInfo){
    var isSync  = false;
    var output = null;
    var args = new Array(); // 파라미터, 파라미터 추가시 push함수로 배열에 추가
    var ds = null; // 결과 데이터셋
    var val = comSys.transNullToEmpty(obj.parent.edt_jijumName.value); // 지점명
    var stateText = obj.parent.st_STitle; // 상태확인 메세지상자
    
    if(obj.name == "btn_chk" && val == ""){
        stateText.text = "지점을 입력해주새요.";
        stateText.color = "red";
        stateText.visible = true;
        return;
    } // End of if
    
    fsp_clear();
    fsp_addSearch("insaorg:OrgRequestPgm_jijumChk_s", false);
    
    // 활성화된 탭별 설정
    switch(obj.name){
        case "btn_chk" : // 중복확인
            ds = ds_jijumChk;
            args.push("gbn=중복확인"); // 구분
            isSync = true;
            break;
        case "btn_list" : // 지점리스트
            ds = ds_jijumNames;
            args.push("gbn=지점리스트"); // 구분
            break;
        default :
            // trace("실패");
            return;
    } // End of switch
    
    args.push("name="+val); // 지점명
    output = ds.name+"=ds_output";
    ds.clearData();
    
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        ,output // outDs
        , args.join(" ") // args
        , "" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , isSync // isSync 
        , "" // trId
    );
    
    if(obj.name == "btn_chk"){
        if(ds.rowcount > 0){
            stateText.text = "이미 등록된 지점입니다.";
            stateText.color = "red";
            stateText.visible = true;
        }else{
            stateText.text = "사용가능한 지점입니다.";
            stateText.color = "blue";
            stateText.visible = true;
        }
    } // End of if
}

// 소속팝업 버튼 클릭 시
function fn_btn_pdv_ok_onclick(obj:Button,  e:ClickEventInfo)
{
	var pdv = obj.parent;
	
	// 개설, 변경 - 지점입력팝업
	if(pdv.name == "pdv_orgSearch"){
        var rtn = {
            bonbuCode: comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_0.value) // 본부코드
            ,bonbuName: comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_0.text) // 본부명
            ,jisaCode: comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_1.value) // 지사코드
            ,jisaName: comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_1.text) // 지사명
            ,jijumName: comSys.transNullToEmpty(pdv.edt_jijumName.value) // 신청 지점명
        };
        
        if(rtn.bonbuCode == "" || rtn.jisaCode == ""){
            pdv.st_STitle.text = "조직을 선택해주세요.";
            pdv.st_STitle.color = "red";
            pdv.st_STitle.visible = true;
            pdv.edt_jijumName.setFocus();
            return;
        } // End of if
    
        // 지점이 정상적이지 않는 경우
        pdv.btn_chk.click(); // 체크로직실행
        if(pdv.st_STitle.color != "blue"){
            pdv.st_STitle.text = "지점을 확인해주세요.";
            pdv.st_STitle.color = "red";
            pdv.st_STitle.visible = true;
            pdv.edt_jijumName.setFocus();
            return;
        } // End of if

        pdv.closePopup(rtn);
	}
	
	// 변경, 폐점 - 지점선택화면
	if(pdv.name == "pdv_orgSearch2"){
        var org = [
            comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_0.value) // 본부코드
            ,comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_1.value) // 지사코드
            ,comSys.transNullToEmpty(pdv.exOrg_dept.exOrg_dept_exCombo_2.value) // 지점코드
        ];
        var rtn = fn_getJijumInfo(org);

        pdv.closePopup(rtn); // 결과
	} // End of if-else
	
	// 변경- 지점입력팝업
	if(pdv.name == "pdv_orgSearch3"){
        // 지점이 정상적이지 않는 경우
        pdv.btn_chk.click(); // 체크로직실행
        if(pdv.st_STitle.color != "blue"){
            pdv.st_STitle.text = "지점을 확인해주세요.";
            pdv.st_STitle.color = "red";
            pdv.st_STitle.visible = true;
            pdv.edt_jijumName.setFocus();
            return;
        } // End of if
	
        pdv.closePopup({
            jijumName: comSys.transNullToEmpty(pdv.edt_jijumName.value) // 신청 지점명
        });
	}
}

// 일괄적용 - 상태구분 변경
function fn_cmb_gbnA_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var ds = null;
	
	switch(obj.value){
        case "본사진행상태" : ds = ds_06411; break;
        case "등기진행상태" : ds = ds_06412; break;
        case "협회진행상태" : ds = ds_06413; break;
        default : ds = null; break;
	} // End of switch
	
	fn_getTabPage().cmb_gbn2A.value = "";
	fn_getTabPage().cmb_gbn2A.codecolumn = "상세코드";
	fn_getTabPage().cmb_gbn2A.datacolumn = "상세명칭";
	fn_getTabPage().cmb_gbn2A.innerdataset = ds;
}

// 일괄적용 - 상태일괄저장
function fn_btn_setAll_onclick(obj:Button,  e:ClickEventInfo)
{
	var tpg = fn_getTabPage();
	var ds = null; // 대상데이터셋
	var colName = comSys.transNullToEmpty(tpg.cmb_gbnA.value); // 칼럼명
	var val = comSys.transNullToEmpty(tpg.cmb_gbn2A.value); // 값
	var selectCnt = 0; // 선택된 행의 수
	
	if(colName == "" || val == ""){
        comSys.showMsg("일괄적용할 상태값을 선택해주세요.","E",null);
        return;
	}
	
	ds = this[tpg.grd_list.binddataset];
	
	for(var i = 0; i < ds.rowcount; i++){
        if(ds.getColumn(i,"CHK") == "1"){
            if(ds.getRowType(i) == Dataset.ROWTYPE_INSERT){
                comSys.showMsg("["+comSys.transNullToEmpty(ds.getColumn(i,"신청지점명"))+"]지점을 먼저 저장해주세요.","E",null);
                return;
            } // End of if
            
            selectCnt = selectCnt + 1;
        } // End of if
	} // End of for
	
	if(selectCnt == 0){
        comSys.showMsg("선택된 지점이 없습니다.","E",null);
        return;
	} // End of if
	
	fn_saveState(colName,val,ds); // 상태일괄저장
}

// 그리드 - 콤보값 입력 시
function fn_grd_list_oncloseup(obj:Grid, e:GridEditEventInfo)
{
	// 콤보가 닫아지는 경우 입력된 값 데이터셋에 즉시 반영
	if(e.cell == obj.getBindCellIndex("body","개설처리상세")
        || e.cell == obj.getBindCellIndex("body","신청월도")
	){
        obj.updateToDataset();
	}
}

// 그리드 - 콤보값 입력 시
function fn_ds_inputChk_cancolumnchange(obj:Dataset, e:DSColChangeEventInfo)
{
    // 처리상세에 따른 메세지 출력
	if(e.columnid == "개설처리상세"){
        fn_showStateAlert(e.newvalue);
	}
	
	// 신청월도 선택 시 과거일자 선택불가
	if(e.columnid == "신청월도"){
        var targetDate = (obj.getColumn(e.row,"신청년도")+e.newvalue+"01");
        // var eqDate = (fv_today.substr(0,6)+"01");
        var eqDate = (fv_sDate.substr(0,6)+"01"); // 2020-07-01, 이민희과장, 당월도 신청가능하도록 변경
        
        if(targetDate == eqDate){
            comSys.showMsg("당월신청 불가합니다.","E",null);
            return false;
        }else if(targetDate < eqDate){
            comSys.showMsg("과거일자 사용불가","E",null);
            return false;
        } // End of if
	} // End of if
}

/*===============================================================================
 * 7.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

// 지점장조회 - 조회조건
function div_search_btn_fndsawon_onclick(obj:Button,  e:ClickEventInfo)
{	
	var rtn = fn_openEmpPop("s_jijum_emp");
    
    if(Base.isEmpty(rtn)){
        return;
    }
    
    div_search.edt_empCode.value = rtn[0];
	div_search.edt_empName.value = rtn[1];
}

// 지점장조회 - 조회조건 초기화
function div_search_btn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_empCode.value = "";
	div_search.edt_empName.value = "";
}

// 기간 - 콤보박스 변경 시
function div_search_cmb_dateGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{	
	switch(e.postvalue){
        case "신청차수" : // 신청차수
            div_search.cal_year.enable = true;
            div_search.cmb_month.enable = true;
            div_search.cmb_cnt.enable = true;
            div_search.cp_periodMonthCal.enable = false;
            break;
        default : // 신청일자
            div_search.cal_year.enable = false;
            div_search.cmb_month.enable = false;
            div_search.cmb_cnt.enable = false;
            div_search.cp_periodMonthCal.enable = true;
	} // switch
}