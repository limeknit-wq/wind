/********************************************************************************
 * Name			: CarContractF.xfdl
 * Title		: 자동차 계약등록
 * Desc			: 자동차 - 계약등록
 * 작성자		: 임준용
 * 작성일		: 2017.09.07
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var gPATH_CAR = "FSPService::Car/"+gv_DB+"/";

var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var saveInfo = null; // 자동차계약 저장 시 저장한 계약의 계약번호를 설정  - 구분이 신계약만 해당

var today = Base.date.getDate(); // 오늘
var firstDate = Base.date.getFirstDate(today); // 오늘날짜의 첫째날
var preDay = Base.date.addMonth(today, -1); // 1개월 전
var nextYear = Base.date.addMonth(today, 12); // 1년후

// var gv_sawon_level = gds_userInfo.getColumn(0,'권한코드');
var gv_sawon_level = gds_userInfo.getColumn(0,'권한명');
var gv_bonbu_code  = gds_userInfo.getColumn(0,'사업단');
var gv_bonbu_name  = gds_userInfo.getColumn(0,'사업단명');
var gv_jisa_code   = gds_userInfo.getColumn(0,'본부');
var gv_jisa_name   = gds_userInfo.getColumn(0,'본부명');
var gv_jijum_code  = gds_userInfo.getColumn(0,'지점');
var gv_jijum_name  = gds_userInfo.getColumn(0,'지점명');
var gv_EmpCode     = gds_userInfo.getColumn(0,'사원코드');
var gv_EmpName     = gds_userInfo.getColumn(0,'사원명');
var gv_orgLevelCode = gds_userInfo.getColumn(0,'조직권한코드');

//사원팝업 리턴
var rtnVal0 = null;
var rtnVal1 = null;
var rtnVal2 = null;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function form_load(obj:Form, e:LoadEventInfo)
{
    gfn_loadForm(obj);
    
    /*
    //동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	*/
	
	//공통코드 설정
	// {code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cmb_company} // 보험사
	var param = [
		{code:"SY24", dsName:"ds_bank", selecttype:"S"} // 은행코드
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
    var strConvertLevel = gv_sawon_level.toUpperCase();
    
    if(strConvertLevel == "FP" || strConvertLevel == "개인"){
        strConvertLevel = "FC";
    }
     
    div_search.cp_sDate.setData([firstDate, today]);
    // FC 인 경우 본인것만 조회
    if(strConvertLevel == "FC" || gv_orgLevelCode >= "99"){
        div_search.edt_empCode.value = gv_EmpCode;
        div_search.edt_empName.value = gv_EmpName;
        div_search.btn_fndsawon.enable = false;
        div_search.btn_clearEmp.enable = false;
    }
    
    // 기본사항
    fn_getComCode("ds_bohum"); // 보험사코드
    fn_getComCode("ds_insuType"); // 보험종목
    
    // 계약사항
    fn_getComCode("ds_contractState"); // 계약상태
    fn_getComCode("ds_itemType"); // 물건구분
    fn_getComCode("ds_naType"); // 납입방법
    
    // 차량관련 사항
    fn_getComCode("ds_carKind"); // 차종
    fn_getComCode("ds_opAndEtc"); // 특별요율
    
    // 상담관련사항
    fn_getComCode("ds_planState"); // 설계상태
    
    // 담보관련 사항
    fn_getComCode("ds_ageType"); // 연령한정
    fn_getComCode("ds_drType"); // 운전자한정
    fn_getComCode("ds_din"); // 대인
    fn_getComCode("ds_damul"); // 대물배상
    fn_getComCode("ds_sinsang"); // 자손자상
    fn_getComCode("ds_mubohum"); // 무보함차
    fn_getComCode("ds_jcar"); // 자차손해
    fn_getComCode("ds_mulsa"); // 물적사고
    fn_getComCode("ds_gcd"); // 긴급출동
    fn_getComCode("ds_mai"); // 마일리지할인
    fn_getComCode("ds_ykm"); // 연간주행거리
    
    // 계약자사항
    fn_getComCode("ds_bank"); // 은행코드
    
    // 배서구분
    fn_getComCode("ds_bsType");
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

function fn_search(){
    fn_select("searchList", "ds_list");
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

// transaction callback
function fn_callback(strSvcID, nErrorCode, strErrorMag){
    // 공용코드 조회
    var idArray = strSvcID.split("_");
    if(idArray[0] == "searchComCode"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
    }
    
    // 공용코드 조회 - 보험사조회
    if(strSvcID == "searchInsu"){
        var ds = null;
        var nRow = -1;
        var bohumSelecter = null; // 검색조건 - 보험사
        
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        bohumSelecter = div_search.cmb_company;
        ds = bohumSelecter.innerdataset;
        ds.copyData(ds_bohum);
        
        nRow = ds.insertRow(0);
        ds.setColumn(nRow, "구분1", "");
        ds.setColumn(nRow, "구분2", "전체");
        
        bohumSelecter.codecolumn = "구분1";
        bohumSelecter.datacolumn = "구분2";
        
        bohumSelecter.index = 0;
    }
    
    // 공용코드 조회 - 자손자상
    if(strSvcID == "searchJason"){
        var ds = null;
        var nRowCount = 0;
        
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        ds = ds_sinsang;
        nRowCount = ds.rowcount;
        
        for(var i = 1; i < nRowCount; i++){
            var strDeName = ds.getColumn(i, "상세명칭");
            var strGbn = ds.getColumn(i, "구분1");
            
            ds.setColumn(i, "상세명칭", "("+strGbn+") "+strDeName);
        }
    }

    // 계약 리스트 조회
    if(strSvcID == "searchList"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        ds_list.clearSelect(); // 리스트 그리드 선택된 행 해제
        div_input.tab_input.tpg_tpg1.enable = true;
        fn_clearData();
        
        // 자동차계약 저장 후 callbak엑서 클릭이벤트 발생 시
        // 저장한 행 자동선택 PK 로 검색 - 구분 = 신계약인 경우만
        if(saveInfo != null){
            var nRow = ds_list.findRowExpr("구분 == '신계약' && 계약코드 == '"+saveInfo+"'");
            
            ds_list.selectRow(nRow);
            div_input.tab_input.tpg_tpg1.btn_carInfoInit.click();
            fn_select("searchDList", "ds_send");
        }
        
        saveInfo = null;
        
        div_list.grd_list.binddataset = ds_list; // 그리드 속도계선을 위해 바인딩 해제
    }
    
    // 계약 상세 조회
    if(strSvcID == "searchDList"){
        var strDataType = null; // 데이터 구분
        
        // 컴퍼넌트 설정
        div_input.div_deInput.enable = false;
        div_input.tab_input.enable = false;
        div_input.div_deInput.edt_calNO.value = "";
        div_input.div_cud.btn_renew.enable = true;
        div_input.div_cud.btn_renewEstimate.enable = false;
        div_input.div_cud.btn_save.text = " 저장";
        
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        strDataType = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "구분")); 

        // 각 데이터에 따른 처리
        if(strDataType == "(구)계약"){ // 기존 계약화면에서 등록된 자동차계약 데이터
            var strColInfo = ""; // 복사할 칼럼정보
            
            ds_send.clearData();
            
            if(ds_oldContract.rowcount == 0){
                return;
            }
            
            // 보험종목 코드로 변환
            ds_oldContract.setColumn(
                ds_oldContract.rowposition
                ,"보종2"
                ,comSys.transNullToEmpty(ds_insuType.lookup("상세명칭", ds_list.getColumn(ds_list.rowposition, "보험종목"), "상세코드"))
            );
            
			strColInfo = strColInfo + "차량번호=차량번호";
            strColInfo = strColInfo + ",보험종목=보종2";
            strColInfo = strColInfo + ",계약일자=계약일자";
            strColInfo = strColInfo + ",피보험자명=피보험자";
            strColInfo = strColInfo + ",보험시작일자=개시일자";
            strColInfo = strColInfo + ",보험종료일자=만기일자";
            strColInfo = strColInfo + ",보험사코드=제휴사";
            strColInfo = strColInfo + ",수금사원코드=수금사원코드";
            strColInfo = strColInfo + ",계약일자=계약일자";
            strColInfo = strColInfo + ",초회보험료=초회보험료";
            //strColInfo = strColInfo + ",납입방법=납입방법";
            strColInfo = strColInfo + ",최종보험료=납입보험료";
            strColInfo = strColInfo + ",증권번호=증권번호";
            //strColInfo = strColInfo + ",피보험자번호=피보험자주민번호";
            
            // 복사 데이터 적용
            ds_send.copyRow(
                ds_send.addRow()
                ,ds_oldContract
                ,ds_oldContract.rowposition
                , strColInfo
            );
            
            ds_send.setColumn(
                ds_send.rowposition
                ,"피보험자번호"
                ,ds_list.getColumn(ds_list.rowposition, "피보험자번호")
            );
        }else if(strDataType == "아이코원"){ // 아이코원데이터
            var strColInfo = ""; // 복사할 칼럼정보
            
            ds_send.clearData();
            
            if(ds_icoone.rowcount == 0){
                return;
            }
            
            strColInfo = strColInfo + "보험종목=보험종목";
            strColInfo = strColInfo + ",피보험자번호=피보험자번호";
            strColInfo = strColInfo + ",차량번호=차량번호";
            strColInfo = strColInfo + ",피보험자명=피보험자명";
            strColInfo = strColInfo + ",계약일자=계약일자";
            strColInfo = strColInfo + ",보험시작일자=계약일자";
            strColInfo = strColInfo + ",보험종료일자=보험종료일자";
            strColInfo = strColInfo + ",보험사코드=보험사코드";
            strColInfo = strColInfo + ",수금사원코드=수금사원코드";
            strColInfo = strColInfo + ",최종보험료=최종보험료";
            
            // 복사 데이터 적용
            ds_send.copyRow(
                ds_send.addRow()
                ,ds_icoone
                ,ds_icoone.rowposition
                , strColInfo
            );
        }else{ // 신계약
            //fn_select("searchComCode", "ds_carInfo"); // 차량정보 조회
            fn_select("searchCarOption", "ds_caroption"); // 특별요율
            fn_select("searchEtcbupum", "ds_etcbupum"); // 추가부속품
            fn_select("searchSN", "ds_list2"); // 수납
            fn_select("searchBS", "ds_list3"); // 배서
        }
        
        div_input.div_deInput.enable = true;
        div_input.tab_input.enable = true;
        div_input.div_deInput.edt_calNO.value
            = ds_bohum.getColumn(div_input.div_deInput.cbo_precompany.index, "구분3"); // 콜번호 설정
        
        fn_bohumKind_onitemchanged();
    }
    
    // 특별요율 조회
    if(strSvcID == "searchCarOption"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        if(comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"차량코드")) == ""){
            return;
        }
        
        fn_getComCode("ds_carInfo"); // 차량정보 조회
    }
    
    // 추가부속품 조회
    if(strSvcID == "searchEtcbupum"){
        var ds = null;
        var nRowCount = 0;
        var nSumAmt = 0;
        var strValue = "";
        
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        ds = ds_etcbupum;
        nRowCount = ds.rowcount;
        
        // 추가부속품 에디트 박스에 명칭 설정
        for(var i = 0; i < nRowCount; i++){
            var nAmt = parseInt(ds.getColumn(i, "AMT"));
            
            if(i == 0){
                strValue = ds.getColumn(i, "상세명칭");
                strValue = strValue + "("+nAmt+")";
            }else{
                strValue = strValue+", "+ ds.getColumn(i, "상세명칭");
                strValue = strValue + "("+nAmt+")";
            }
            
            nSumAmt = nSumAmt + nAmt;
        }
        
        div_input.tab_input.tpg_tpg1.edt_carbupum.value = strValue;
    }
    
    // 차량정보 조회
    if(strSvcID == "searchCarInfo"){
        var ds = null;
        var dsSend = null;
        var nRow = 0;
        
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        ds = ds_carInfo;
        dsSend = ds_send;
        
        if(ds.rowcount == 0){
            alert(strMsgSpace+"설정된 보험기간에 맞는 차량정보가 없습니다.");
            return;
        }
        
        dsSend.setColumn(nRow, "차량구분", ds.getColumn(nRow, "차량구분"));
        dsSend.setColumn(nRow, "년도", ds.getColumn(nRow, "년도"));
        dsSend.setColumn(nRow, "차량분기", ds.getColumn(nRow, "차량분기"));
        dsSend.setColumn(nRow, "등급", ds.getColumn(nRow, "차량등급"));
        dsSend.setColumn(nRow, "CC", ds.getColumn(nRow, "CC"));
        dsSend.setColumn(nRow, "톤탑승자수", ds.getColumn(nRow, "톤_탑승자수"));
        dsSend.setColumn(nRow, "차종코드", ds.getColumn(nRow, "차종코드"));
        dsSend.setColumn(nRow, "차량명", ds.getColumn(nRow, "차량명"));
        dsSend.setColumn(nRow, "차량기본특별요율", ds.getColumn(nRow, "차량옵션"));
        dsSend.setColumn(nRow, "차량가액", ds.getColumn(nRow, "차량가액"));
        
        fn_concatCarOption(); // 특별요율 설정
        fn_sumAmt();
    }
    
    // 수납조회
    if(strSvcID == "searchSN"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
    }
    
    // 배서조회
    if(strSvcID == "searchBS"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        if(ds_list3.rowcount == 0){
            div_input.tab_input.tpg_tpg1.rdo_bsCheck.value = "N";
        }else{
            div_input.tab_input.tpg_tpg1.rdo_bsCheck.value = "Y";
        }
    }
    
    // 갱신조회
    if(strSvcID == "searchRenew"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"조회실패:"+strErrorMag);
            return;
        }
        
        ds_list2.clearData();
        ds_list3.clearData();
        
        div_input.div_cud.btn_renewEstimate.enable = true;
        div_input.div_cud.btn_save.text = " 갱신저장";
        
        // addColumn() 으로 칼럼 추가 시 한글을 사용할 수 없기때문에 영문으로 생성 후 한글로 변경
        ds_send.addColumn("adderCode","STRING");
        ds_send.addColumn("adderName","STRING");
        ds_send.updateColID("adderCode","등록자");
        ds_send.updateColID("adderName","등록자명");
        
        // 설계사원정보 설정
        ds_send.setColumn(ds_send.rowposition,"등록자", gv_EmpCode);
        ds_send.setColumn(ds_send.rowposition,"등록자명", gv_EmpName);
    }
    
    // 계약 저장
    if(strSvcID == "save"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"저장실패:"+strErrorMag);
            return;
        }
        
        alert(strMsgSpace+"계약이 저장되었습니다.");
        
        // saveInfo 설정
        saveInfo = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "계약번호"));
        if(saveInfo == ""){
            saveInfo = null;
        } // End of if
        
        fn_clearData(); // 초기화
        div_input.tab_input.enable = false;
        
        fn_search();
    }
    
    // 수납 저장
    if(strSvcID == "saveSN"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"저장실패:"+strErrorMag);
            return;
        }
        
        alert(strMsgSpace+"수납이 저장되었습니다.");
        fn_select("searchDList", "ds_send");
    }
    
    // 배서 저장
    if(strSvcID == "saveBS"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"저장실패:"+strErrorMag);
            return;
        }
        
        alert(strMsgSpace+"배서가 저장되었습니다.");
        fn_select("searchDList", "ds_send");
    }
    
    // 계약 삭제
    if(strSvcID == "deleteData"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"저장실패:"+strErrorMag);
            return;
        }
        
        alert(strMsgSpace+"계약이 삭제되었습니다.");
        
        fn_clearData(); // 초기화
        div_input.tab_input.enable = false;
        
        fn_search();
    }
    
    // 수납 삭제
    if(strSvcID == "deleteDataSN"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"저장실패:"+strErrorMag);
            return;
        }
        
        alert(strMsgSpace+"수납이 삭제되었습니다.");
        fn_select("searchDList", "ds_send");
    }
    
    // 배서 삭제
    if(strSvcID == "deleteDataBS"){
        if(nErrorCode < 0){
            alert(strMsgSpace+"저장실패:"+strErrorMag);
            return;
        }
        
        alert(strMsgSpace+"배서가 삭제되었습니다.");
        fn_select("searchDList", "ds_send");
    }
}

// 팝업콜백
function fn_popupCallback(strID, variant){
    // 자돋차코드 선택 - 승용차 and 승합 / 화물차
    if(strID == "carSelecter" || strID == "carSelecter2" || strID == "carForeign"){
        var div = div_input;
        var ds = ds_send;
        var nRow = ds.rowposition;
        
        if(comSys.transNullToEmpty(variant) == ""){
            return;
        }
        
        // 초기화
        ds.setColumn(nRow, "차량코드", "");
        ds.setColumn(nRow, "연식", "");
        
        ds.setColumn(nRow, "차량코드", variant.carcode);
        ds.setColumn(nRow, "연식", variant.carYear);
        
        fn_getComCode("ds_carInfo"); // 차량정보 조회
    }
    
    // 임시코드 선택
    if(strID == "carStmpCodeSelecter"){
        var ds = ds_send;
        var nRow = ds.rowposition;
        var div = div_input;
        
        if(comSys.transNullToEmpty(variant) == ""){
            return;
        }
        
        // 초기화
        ds.setColumn(nRow, "년도", "");
        ds.setColumn(nRow, "차량분기", "");
        ds.setColumn(nRow, "차량코드", "");
        ds.setColumn(nRow, "등급", "");
        ds.setColumn(nRow, "CC", ""); // cc (톤)
        ds.setColumn(nRow, "연식", "");
        ds.setColumn(nRow, "차량명", "");
        ds.setColumn(nRow, "차종코드", "");
        ds.setColumn(nRow, "톤_탑승자수", ""); // 탑승자수
        ds.setColumn(nRow, "차량가액", "");
    
        // 값설정
        ds.setColumn(nRow, "차량구분", variant.carType);
        ds.setColumn(nRow, "차량코드", variant.carcode);
        ds.setColumn(nRow, "등급", variant.grade);
        ds.setColumn(nRow, "차량명", variant.model);
        
        fn_sumAmt(); // 차량합계
    }
    
    //특별요율 선택
    if(strID == "caroption"){
        if(comSys.transNullToEmpty(variant) == ""){
            div_input.tab_input.tpg_tpg1.edt_caroption.value = "";
            ds_caroption.clearData();
            
            fn_concatCarOption(); // 특별요율 텍스트 설정
            return;
        }
        
        ds_caroption.clear();
        ds_caroption.copyData(variant);
        fn_concatCarOption(); // 특별요율 텍스트 설정
    }
    
    // 추가부속품 선택
    if(strID == "carbupum"){
        var tpg = div_input.tab_input.tpg_tpg1;
        var ds = ds_etcbupum; // 추가부속품
        var strValue = "";
        
        if(comSys.transNullToEmpty(variant) == ""){
            div.edt_carbupum.value = "";
            ds_etcbupum.clearData();
            return;
        }
        
        ds.clear();
        ds.copyData(variant.ds);
        
        // 데이터 텍스트에 출력
        for(var i = 0; i < ds.rowcount; i++){
            var strItem = ds.getColumn(i, "상세명칭");
            
            if(i == 0){
                strValue = strItem+"("+ds.getColumn(i, "AMT")+")";
            }else{
                strValue = strValue+", "+strItem+"("+ds.getColumn(i, "AMT")+")";
            }
        }
        
        if(ds.rowcount == 0){
            tpg.edt_carbupum.value = "";
            ds_etcbupum.clearData();
        }else{
            tpg.edt_carbupum.value = strValue;
        }
        
        fn_concatCarOption(); // 특별요율과 동일한 부속품이 있는 경우 특별요율에 포함
        
        ds_send.setColumn(ds_send.rowposition, "부속품가액", variant.nSumAmt);
        
        fn_sumAmt(); // 차량합계
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// 공용코드 조회
function fn_getComCode(strDsName){
    var strUrl = gPATH_CAR+"select_carComCode.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    var strSvcId = "searchComCode";
    
    switch(strDsName){
        case "ds_bohum" : // 보험사
            strValueList = "gbn=comCode masterCode=00022";
            strSvcId = "searchInsu";
            break;
        case "ds_insuType" : // 보험종목
            strValueList = "gbn=comCode masterCode=00019";
            strSvcId = strSvcId+"_00019";
            break;
        
        // 계약사항
        case "ds_contractState" : // 계약상태
            strValueList = "gbn=comCode masterCode=00023";
            strSvcId = strSvcId+"_00023";
            break;
        case "ds_itemType" : // 물건구분
            strValueList = "gbn=comCode masterCode=00024";
            strSvcId = strSvcId+"_00024";
            break;
        case "ds_naType" : // 납입방법
            strValueList = "gbn=comCode masterCode=00025";
            strSvcId = strSvcId+"_00025";
            break;
        
        // 차량관련사항
        case "ds_carKind" : // 차종
            strValueList = "gbn=comCode masterCode=00001";
            strSvcId = strSvcId+"_00001";
            break;
        case "ds_opAndEtc" : // 특별요율+추가부속품 조회
            strValueList = "gbn=carOpAndEtc";
            strSvcId = strSvcId+"_cop";
            break;
        case "ds_carInfo" : // 차량정보 조회
            var strCarCode = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "차량코드"));
            var strCarYear = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "연식"));
            
            ds_carInfo.clear();
            
            switch(""){
                case strCarCode : alert(strMsgSpace+"차량코드를 입력해주세요."); return;
                case strCarYear : alert(strMsgSpace+"연식을 입력해주세요."); return;
                default : break;
            }
            
            strValueList = "gbn=carInfo carCode="+strCarCode+" carYear="+strCarYear;
            strSvcId = "searchCarInfo";
            break;
        
        // 상담관련사항
        case "ds_planState" : // 설계상태
            strValueList = "gbn=comCode masterCode=00026";
            strSvcId = strSvcId+"_00026";
            break;
            
        // 담보관련사항
        case "ds_ageType" : // 연령한정
            strValueList = "gbn=comCode masterCode=00017";
            strSvcId = strSvcId+"_00017";
            break;
        case "ds_drType" : // 운전자한정
            strValueList = "gbn=comCode masterCode=00018";
            strSvcId = strSvcId+"_00018";
            break;
        case "ds_din" : // 대인
            strValueList = "gbn=comCode masterCode=00011";
            strSvcId = strSvcId+"_00011";
            break;
        case "ds_damul" : // 대물배상
            strValueList = "gbn=comCode masterCode=00012";
            strSvcId = strSvcId+"_00012";
            break;
        case "ds_gip" : // 가입경력
            strValueList = "gbn=comCode masterCode=00020";
            strSvcId = strSvcId+"_00020";
            break;
        case "ds_bw" : // 법규위반
            strValueList = "gbn=comCode masterCode=00006 codeYN=Y";
            strSvcId = strSvcId+"_00006";
            break;
        case "ds_hin" : // 할인할증
            strValueList = "gbn=comCode masterCode=00002";
            strSvcId = strSvcId+"_00002";
            break;
        case "ds_thal" : // 특별할증
            strValueList = "gbn=comCode masterCode=00003";
            strSvcId = strSvcId+"_00003";
            break;
        case "ds_thsago" : // 3년간사고
            strValueList = "gbn=comCode masterCode=00021 codeYN=Y";
            strSvcId = strSvcId+"_00021";
            break;
        case "ds_sinsang" : // 자손자상
            strValueList = "gbn=comCode masterCode=00013";
            strSvcId = "searchJason";
            break;
        case "ds_mubohum" : // 무보험차
            strValueList = "gbn=comCode masterCode=00014";
            strSvcId = strSvcId+"_00014";
            break;
        case "ds_jcar" : // 자차손해
            strValueList = "gbn=comCode masterCode=00015";
            strSvcId = strSvcId+"_00015";
            break;
        case "ds_mulsa" : // 물적사고
            strValueList = "gbn=comCode masterCode=00008";
            strSvcId = strSvcId+"_00008";
            break;
        case "ds_gcd" : // 긴급출동
            strValueList = "gbn=comCode masterCode=00016";
            strSvcId = strSvcId+"_00016";
            break;    
        case "ds_mai" : // 마일리지
            strValueList = "gbn=comCode masterCode=00009";
            strSvcId = strSvcId+"_00009";
            break;
        case "ds_ykm" : // 연간주행거리
            strValueList = "gbn=comCode masterCode=00010";
            strSvcId = strSvcId+"_00010";
            break;

        /*
        // 계약자사항
        case "ds_bank" : // 은행코드
            strValueList = "gbn=bankCode";
            strSvcId = strSvcId+"_bank";
            break;
        */
            
        // 배서
        case "ds_bsType" : 
            strValueList = "gbn=comCode masterCode=00028";
            strSvcId = strSvcId+"_00028";
            break;
        
        default : return;
    } // End of switch
    
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 조회
function fn_select(strSvcId, strDsName){
    var strUrl = gPATH_CAR + "select_carContract.jsp";
    
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var ds = ds_list;
    var nRow = ds.rowposition;
    
    var strConCode = comSys.transNullToEmpty(ds.getColumn(nRow, "계약코드"));
    
    switch(strSvcId){
        case "searchList": // 계약 리스트 조회
            var div = div_search;
            
            var strDateType = comSys.transNullToEmpty(div.cmb_dateType.value); // 기준일자
            var strStartDate = comSys.transNullToEmpty(div.cp_sDate.getData()[0]); // 시작일자
            var strEndDate = comSys.transNullToEmpty(div.cp_sDate.getData()[1]); // 종료일자
            var strInsuCode = comSys.transNullToEmpty(div.cmb_company.value); // 보험사코드
            var strEmpGbn = comSys.transNullToEmpty(div.cmb_empGbn.value); // 사원구분
            var strEmpCode = comSys.transNullToEmpty(div.edt_empCode.value); // 사원코드
            
            var strFilter1 = comSys.transNullToEmpty(div.cmb_filter.value); // 조회조건1
            var strFilter2 = comSys.transNullToEmpty(div.edt_filter.value); // 조회조건2
            
            var strjCode = fn_ogranLastVal(); // 점포코드
            
            var firstcount = 100;
            var nextcount = 1000;
            var totalcount = 1000000;
            
            strUrl = gPATH_CAR + "select_carContract_split.jsp";

            // FirstRow
            ds_list.firefirstcount = firstcount;
            ds_list.firenextcount = nextcount;
            
            strValueList = "First="+firstcount
                            +" Next="+nextcount
                            +" Count="+totalcount;
                            
            div_list.grd_list.binddataset = null; // 그리드 속도계선을 위해 바인딩 해제
            
            // 사원코드가 설정되어있지 않는 경우 조직으로 검색
            if(strEmpCode == ""){
                strEmpGbn = "조직";
            }
            
            // 검색조건 1이 없는 경우 검색조건 2 무시
            if(strFilter1 == ""){
                strFilter2 = "";
            }
            
            strUrlParam = "gbn=list"
                          +"&dateType="+strDateType
                          +"&startDate="+strStartDate
                          +"&endDate="+strEndDate
                          +"&insuCode="+strInsuCode
                          +"&filter1="+strFilter1
                          +"&filter2="+strFilter2
                          +"&jCode="+strjCode
                          +"&empGbn="+strEmpGbn
                          +"&empCode="+strEmpCode;
            break;
        case "searchDList": // 계약상세 조회
            var strDataType = comSys.transNullToEmpty(ds.getColumn(nRow, "구분")); // 데이터 구분
            
            // 계약구분에 따른 파라미터 설정
            if(strDataType == "(구)계약"){
                // 메뉴코드에 따라 본사 / 사업단별 데이터를 조회
                // 2016-08-23 기준 사업단 데이터만 조회 중
                // (사업단 계약등록화면 메뉴코드 : 03010201)
                var strMenuCode = "03010201";
            
                strUrl = gPATH_CNTR+"select_contract.jsp";
                strUrlParam = "Gbn1=01&MnuCD="+strMenuCode+"&conNum="+strConCode;
                strOutputDsList = "ds_oldContract=ds_insureCode";
            }else if(strDataType == "아이코원"){
                strUrlParam = "gbn=ico&seq="+strConCode;
                strOutputDsList = "ds_icoone=ds_out";
            }else{
                strUrlParam = "gbn=dti&conNo="+strConCode;
            } // End of if-else 
            break;
        case "searchCarOption" : // 특별요율
            strUrlParam = "gbn=caro&conNo="+strConCode;
            break;
        case "searchEtcbupum" : // 추가부속품
            strUrlParam = "gbn=extbp&conNo="+strConCode;
            break;
        case "searchSN": // 수납 조회
            strUrlParam = "gbn=sn&conNo="+strConCode;
            break;
        case "searchBS": // 배서 조회
			var strInsuCode = comSys.transNullToEmpty(ds.getColumn(nRow, "보험사코드"));
        
            strUrlParam = "gbn=bs&conNo="+strConCode+"&insuCode="+strInsuCode;
            break;
        case "searchRenew": // 갱신 조회
            var strCarNo = "";
            var strInsurantNo = "";
            
            ds = ds_send;
            nRow = ds.rowposition;
            strCarNo = comSys.transNullToEmpty(ds_send.getColumn(nRow,"차량번호"));
            strInsurantNo = comSys.transNullToEmpty(ds.getColumn(nRow,"피보험자번호"));
            strInsurantNo = strInsurantNo.replace(" ","");
            strInsurantNo = strInsurantNo.replace("-","");
            strInsurantNo = strInsurantNo.replace("*","");
            
            switch(""){
                case strCarNo :
                    alert("차량번호를 입력해주세요.");
                    return;
                case strInsurantNo :
                    alert("피보험자번호를 입력해주세요.");
                    return;
                default :
                    break;
            }
            
            strUrlParam = "gbn=renew&carNo="+strCarNo+"&insurantNo="+strInsurantNo;
            break;
        default : return;
    } // End of switch
    
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 저장
function fn_save(strSvcId, strDsName){
    var strUrl = strUrl = gPATH_CAR+"save_carContract.jsp";
    
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var strConCode = -1;
    
    if(comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "구분")) == "신계약"){
        strConCode = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "계약코드"));
    }
    
    switch(strSvcId){
        case "save" : // 계약저장
            strUrlParam = "gbn=carContractSave&empCode="+gv_EmpCode;
            strInputDsList = "ds_send=ds_send:a ds_caroption=ds_caroption:a ds_etcbupum=ds_etcbupum:a";
            break;
        case "saveSN" : // 수납저장
            if(!confirm(strMsgSpace+"수납을 저장하시겠습니까?")){
                return;
            }
            
            strUrlParam = "gbn=saveSN&conNo="+strConCode+"&empCode="+gv_EmpCode;;
            strInputDsList = "ds_list2=ds_list2:u";
            break;
        case "saveBS" : // 배서저장
            if(!confirm(strMsgSpace+"배서를 저장하시겠습니까?")){
                return;
            }
            
            strUrlParam = "gbn=saveBS&conNo="+strConCode+"&empCode="+gv_EmpCode;;
            strInputDsList = "ds_list3=ds_list3:u";
            break;
        case "deleteData" : // 계약삭제
            if(!confirm(strMsgSpace+"선택하신 계약의 모든 내용(수납,배서 포함)이 삭제됩니다, 삭제하시겠습니까?")){
                return;
            }
            
            strUrlParam = "gbn=deleteData&conNo="+strConCode;
            break;
        case "deleteDataSN" : // 수납삭제
            var nSeq = comSys.transNullToEmpty(ds_list2.getColumn(ds_list2.rowposition, "회차"));
            
            if(!confirm(strMsgSpace+"선택하신 수납을 삭제하시겠습니까?")){
                return;
            }
            
            strUrlParam = "gbn=deleteDataSN&conNo="+strConCode+"&seq="+nSeq;
            break;
        case "deleteDataBS" : // 배서삭제
			var nInsuCode		= comSys.transNullToEmpty(ds_list3.getColumn(ds_list3.rowposition, "보험사코드"));
			var nReceiptDate	= comSys.transNullToEmpty(ds_list3.getColumn(ds_list3.rowposition, "영수일자"));
            var nSeq			= comSys.transNullToEmpty(ds_list3.getColumn(ds_list3.rowposition, "SEQ"));
            
            if(!confirm(strMsgSpace+"선택하신 배서를 삭제하시겠습니까?")){
                return;
            }
            
            strUrlParam	=	"gbn="			+ "deleteDataBS";
            strUrlParam	+=	"&conNo="		+ strConCode;
            strUrlParam +=	"&insuCode="	+ nInsuCode;
            strUrlParam +=	"&receiptDate="	+ nReceiptDate;
			strUrlParam +=	"&seq="			+ nSeq;
            break;
    } // End of switch
    
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 데이터셋의 현재 행의 상태 체크
function fn_checkingData(){
    var state = false;
    var ds = ds_send;
    var rowType = ds.getRowType(ds.rowposition);
    
    switch(rowType){
        case Dataset.ROWTYPE_INSERT :
            alert(strMsgSpace+"계약저장 후 사용가능합니다.");
            break;
        default :
            state = true;
            break;
    }// End of siwtch
    
    return state;
}

// 특별요율 코드로 변환
function fn_caroptionTextConvert(){
    var strCarOptionText = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "차량기본특별요율"));
    var carOptionArray = null;
    var ds = ds_opAndEtc;
    var nRowCount = ds.rowcount;
    var returnObj = {strCode:"", strValue:""};
    
    // 차량기본 옵션 변환
    if(comSys.transNullToEmpty(strCarOptionText) != ""){
        strCarOptionText = strCarOptionText.replace(/\s/gi, ""); // 정확한 비교를 위해 공백제거
    
        carOptionArray = strCarOptionText.split(",");
    
        for(var i = 0; i < carOptionArray.length; i++){
            for(var j = 0; j < nRowCount; j++){
                var strEqText = ds.getColumn(j, "상세명칭");
                var strNoSpaceEqText = "";
                
                // 명칭연결
                switch(strEqText.toUpperCase()){
                    case "에어백싱글" :
                        strEqText = "AIR-S";
                        break;
                    case "에어백듀얼" :
                        strEqText = "AIR-D";
                        break;
                    case "이모빌라이져" :
                        strEqText = "IM";
                        break;
                    default : strEqText; break;
                }
                
                // 탑차의 경우 냉동탑차,내장탑차등 탑차를 포함하는 text가 있기때문에 탑차를 찾은 후 "탑차" 로 통일설정
                if(String(carOptionArray[i]).indexOf("탑차") >= 0){
                    carOptionArray[i] = "탑차";
                }
                
                strNoSpaceEqText = strEqText.replace(/\s/gi, ""); // 정확한 비교를 위해 공백제거
                
                //trace(carOptionArray[i].toUpperCase()+"   :   "+strEqText);
                
                if(carOptionArray[i].toUpperCase() == strEqText){
                    if(returnObj.strCode == ""){
                        returnObj.strCode = ds.getColumn(j, "상세코드");
                        returnObj.strValue = strEqText;
                    }else{
                        returnObj.strCode = returnObj.strCode +"-"+ ds.getColumn(j, "상세코드");
                        returnObj.strValue = returnObj.strValue +", "+ strEqText;
                    } // End of if
                    
                    break;
                } // End of if
            } // End of for
        } // End of for
    } // End of if else

    // 특별요율과 동일한 추부속품 변환
    for(var i = 0; i < ds_etcbupum.rowcount; i++){
        for(var j = 0; j < nRowCount; j++){
            var strEqText = ds.getColumn(j, "상세명칭");
            var strNoSpaceEqText = "";
            
            strNoSpaceEqText = strEqText.replace(/\s/gi, ""); // 정확한 비교를 위해 공백제거
            
            if(ds_etcbupum.getColumn(i, "상세명칭").toUpperCase() == strEqText){
                if(returnObj.strCode == ""){
                    returnObj.strCode = ds.getColumn(j, "상세코드");
                    returnObj.strValue = strEqText;
                }else{
                    returnObj.strCode = returnObj.strCode +"-"+ ds.getColumn(j, "상세코드");
                    returnObj.strValue = returnObj.strValue +", "+ strEqText;
                } // End of if
                
                break;
            } // End of if
        } // End of for
    } // End of for
    
    return returnObj;
}

// 특별요율 텍스트 설정
function fn_concatCarOption(){
    var ds = ds_caroption;
    var strValue = comSys.transNullToEmpty(fn_caroptionTextConvert().strValue);
    
    // 데이터 텍스트에 출력
    for(var i = 0; i < ds.rowcount; i++){
        if(strValue == ""){
            strValue = ds.getColumn(i, "상세명칭");
        }else{
            strValue = strValue+", "+ds.getColumn(i, "상세명칭");
        }
    }
    
    div_input.tab_input.tpg_tpg1.edt_caroption.value = strValue;
}

// 차량합계 계산
function fn_sumAmt(){
    var ds = ds_send;
    var nRow = ds.rowposition;

	var strAmt1 = comSys.transNullToEmpty(ds.getColumn(nRow, "차량가액"));
	var strAmt2 = comSys.transNullToEmpty(ds.getColumn(nRow, "부속품가액"));
	var nSum = 0;
	
	strAmt1 = (strAmt1 == "") ? 0 : parseInt(strAmt1);
	strAmt2 = (strAmt2 == "") ? 0 : parseInt(strAmt2);
	
	nSum = strAmt1+strAmt2;
	
	ds.setColumn(nRow, "차량합계", (nSum == 0) ? "" : nSum);
}

// 데이터 초기화
function fn_clearData(){
    ds_send.clearData();
	ds_caroption.clearData();
	ds_etcbupum.clearData();
	ds_list2.clearData();
	ds_list3.clearData();
	
	div_input.tab_input.tpg_tpg1.edt_caroption.value = "";
    div_input.tab_input.tpg_tpg1.edt_carbupum.value = "";
    
    div_input.div_deInput.enable = false;
	div_input.tab_input.enable = false;
}

// 엑셀다운로드
function fn_excelDown(jeName, gridNam) {
	//ExportItem 삭제 방법1
	var nCnt = ExportObject.clear();

    //trace("gridNam ==>"+gridNam.getCurFormatString());
	ExportObject.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName + ".xlsx";
	
	ExportObject.activepagename = sheetName;	
	ExportObject.exportfilename = fileName;
	ExportObject.exportopenmode = "overwrite";
	
	var ret = ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName+"!A1", "allband");
	//ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName + "!A1", "allband", "allrecord", "suppress", "none", "background", "font", "both");
	
	ExportObject.exporteventtype = "itemrecord";
	ExportObject.exportuitype = "exportprogress";
	ExportObject.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	ExportObject.export();
}

// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal(){
    var aData = div_search.exOrg_dept.getData();
    var sDeptCd = "";

    for(var i=0; i<aData.length; i++){
        if(!Base.isEmpty(aData[i].code)){
            sDeptCd = aData[i].code;
        } // End of if
    } // End of for
    
    if(Base.isEmpty(sDeptCd)){
        sDeptCd = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    }
    
    return sDeptCd;
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

// 자동차코드선택
function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo){
    var strService = "Car"; // 호출할 폼의 상대경로
    var strFormName = ""; // 팝업화면
    var objPopupParam = {strPopupId:"",strCallback:"fn_popupCallback"}; // 팝업 파라미터
    
    switch(obj.name){
        case "btn_fndsawon" : // 사원 찾가 - 검색조건
            objPopupParam.strPopupId = "fndsawon";
            strService = "Insaorg";
            strFormName = "SawonList_p01";
            break;
        case "btn_fndsawon2" : // 수금사원 찾가 - 입력
            objPopupParam.strPopupId = "fndsawon2";
            strService = "Insaorg";
            strFormName = "SawonList_p01";
            break;
    
        case "btn_carSel" : // 승용차선택
            objPopupParam.strPopupId = "carSelecter";
			objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarSelecterF";
            break;
        case "btn_carSel2" : // 자동차코드 선택 - 승합 / 화물차
            objPopupParam.strPopupId = "carSelecter2";
			objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarSelecter2F";
            break;
        case "btn_tmpCodeSel" : // 임시코드 선택
            objPopupParam.strPopupId = "carStmpCodeSelecter";
			objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarTempCodeF";
            break;
        case "btn_exCarSel" : // 외제차 선택
            objPopupParam.strPopupId = "carForeign";
			objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarForeignF";
            break;
        case "btn_extBupum" : // 특별요율 선택
            objPopupParam.strPopupId = "caroption";
            strFormName = "popCarUnicF";
            objPopupParam.popDs = ds_caroption;
            break;
        case "btn_addBupum" : // 추가부속품
            objPopupParam.strPopupId = "carbupum";
            strFormName = "popCarEtcPartF";
            objPopupParam.popDs = ds_etcbupum;
            break;
        /*
        case "btn_fndsawon3" : // 설계사원 찾가 - 검색
            nWdth = 700;
            nHight = 480;
            strService = "Common";
            strFormName = "popSawonListF";
            objPopupParam = {a:"findSawon3", b:""};
            break;
            */
        default : return;
    }
    var rtn = comSys.openPopup(
                    strService+"::"+strFormName+".xfdl"
                    ,objPopupParam.strPopupId
                    ,objPopupParam
              );
              
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    switch(objPopupParam.strPopupId){
        case "fndsawon" : // 수금사원 찾가 - 검색조건
            div_search.edt_empCode.value = rtn[0]; 
			div_search.edt_empName.value = rtn[1]; 
            break;
        case "fndsawon2" : // 수금사원 찾가 - 입력
            ds_send.setColumn(ds_send.rowposition, "수금사원코드", rtn[0]);
            ds_send.setColumn(ds_send.rowposition, "수금사원명", rtn[1]);
            break;
    } // End of switch
}

// 수금사원 초기화
function fn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(obj.name){
        case "btn_clearEmp" : // 수금사원 초기화 - 검색조건
            div_search.edt_empCode.value = "";
            div_search.edt_empName.value = "";
            break;
        case "btn_clearEmp2" : // 수금사원 최고화 - 입력
            ds_send.setColumn(ds_send.rowposition, "수금사원코드", gv_EmpCode);
            ds_send.setColumn(ds_send.rowposition, "수금사원명", gv_EmpName);
            break;
	}
}

// 항목별 도움말
function btn_comment_onclick(obj:Button,  e:ClickEventInfo){
    var strTitle = ""; // 도움말 제목
    var strMsg = ""; // 메세지
    
    pdv_comment.closePopup();
    pdv_comment.div_search.stc_title.text = "";
    pdv_comment.tea_comment.value = "";
    
    switch(obj.name){
        case "btn_comment" : // 구입형태
            strTitle = "[ 차량 구입 형태 ]";

            strMsg = strMsg + "※ 적용 원수사 및 보험종목 : 롯데 개인용";
            strMsg = strMsg + "\n※ 적용 대상 : 피보험자 가입경력 1년이상이며 차량연식 7년이하 인 경우";
            strMsg = strMsg + "\n※ 선택 방법 : 해당 차량의 구입 형태를 선택한다.";
            break;
        case "btn_comment2" : // 1년간사고점수
            strTitle = "[ 1년간 사고점수 ]";

            strMsg = strMsg + "현대해상의 경우 \"직전 1년간 사고점수\"로 요율을 산정함.";
            strMsg = strMsg + "\n(2건이상 사고인 경우 최고 점수를 기준으로 함.)";
            strMsg = strMsg + "\n\n※ 개발원에서 제공되는 1년간 사고점수는 사고점수의 합이므로 주의요망 !!";
            break;
        case "btn_comment3" : // 3년간사고점수
            strTitle = "[ 3년간 사고점수 ]";

            strMsg = strMsg + "아래의 원수사는 3년간 사고점수의 합을 기준으로 요율 산정 함.(개발원 미제공)";
            strMsg = strMsg + "\n\n※ 적용 대상 원수사 : 동부, 롯데, KB, 한화, 삼성, 흥국";
            break;
        case "btn_comment4" : // 차량가입경력
            strTitle = "[ 차량 가입경력 ]";
            
            strMsg = strMsg + "적용대상 차량의 가입기간 으로 산정함.";
            strMsg = strMsg + "\n\n※ 적용대상 : 개인용, 업무용 개인 (단, 현대,흥국은 법인도 적용대상)";
            strMsg = strMsg + "\n※ 범례 : 신차 또는 중고차 구매후 보험 최초 가입시 해당 차량가입 경력은 1년미만임";
            strMsg = strMsg + "\n※ 단, 신규가입이 아닌 차량대체를 통한 배서가 발생한 경우, 기존 차량의 가입경력을 승계함";
            break;
        case "btn_comment5" : // 그 외 보유차량
            strTitle = "[ 그 외 보유차량 이란? ]";

            strMsg = strMsg + "※ 피보험 대상 차량 외에 보유하고 있는 차량 여부와 종류를 선택한다.";
            strMsg = strMsg + "\n※ 만약, 피보험 대상 차량 외에 보유하고 있는 차량 대수가 2대 이상이고";
            strMsg = strMsg + "\n    \"승용, 업무용소형\" 과 \"1,2,3종 승합/화물\" 에 속하는 차량을";
            strMsg = strMsg + "\n    모두 보유한 경우 \"승용, 업무용소형\"을 선택해야 한다.";
            strMsg = strMsg + "\n\n* 업무용소형은 경화물, 경승합, 4종화물을 의미한다.";
            break;
        case "btn_comment6" : // 자녀할인특약
            strTitle = "[ 자녀 할인 특약 ]";

            strMsg = strMsg + "※ 적용 대상 : 보험개시일 기준 만 6세 이하 부양자녀가 있는 고객";
            strMsg = strMsg + "\n※ 적용 보험 종목 : 개인용";
            break;
        case "btn_comment7" : // 지정1인번호
            strTitle = "[ 지정1인번호 ]";

            strMsg = strMsg + "※ 입력형식 : 주민등록번호 앞자리(6 자리)+주민등록번호 뒷자리 첫번째 숫자(1 자리)";
            break;
        case "btn_comment8" : // 최저운전자번호
            strTitle = "[ 최저운전자번호 ]";

            strMsg = strMsg + "※ 입력형식 : 주민등록번호 앞자리(6 자리)+주민등록번호 뒷자리 첫번째 숫자(1 자리)";
            break;
        case "btn_comment9" : // 배우자번호
            strTitle = "[ 배우자번호 ]";

            strMsg = strMsg + "※ 입력형식 : 주민등록번호 앞자리(6 자리)+주민등록번호 뒷자리 첫번째 숫자(1 자리)";
            break;
        case "btn_comment10" : // 배우자번호
            strTitle = "[ 차량정보 입력 ]";
            
            strMsg = strMsg + "※ 차량년식의 A, B 구분은 최근 6개월 이내에 출고된 차량은 A, 이후에 출고된 차량은 B로 구분 합니다.";
            strMsg = strMsg + "\n\n";
            strMsg = strMsg + "※ 차량가액은 (4)분기 별로 변경 됩니다.";
            strMsg = strMsg + "\n\n";
            strMsg = strMsg + "※ 차량코드 직접입력시";
            strMsg = strMsg + "\n    - 차량코드와 연식을 입력하고 엔터키를 누르면 해당하는 차량관련 사항이 적용됩니다.";
            
            strMsg = strMsg + "\n\n";
            strMsg = strMsg + "※ 갱신시 갱신시점의 차량가액 조회를 위해";
            strMsg = strMsg + "\n 차량관련사항에 차명코드와 연식이 기입력되어있는경우";
            strMsg = strMsg + "\n 다시 한번 조회해주셔야 정상적용됩니다.";
            pdv_comment.position2.height = "210px";
            break;
        default : break;
    }
    
    pdv_comment.div_search.stc_title.text = strTitle;
    pdv_comment.tea_comment.value = strMsg;
    pdv_comment.trackPopupByComponent(obj, 0, 20);
}

// 보험종목 클릭 시
function fn_bohumKind_onitemchanged(){
    var ds = ds_send;
    var nRow = ds.rowposition;
    
    switch(ds.getColumn(nRow, "보험종목")){
        case "3" : // 업무용법인
            div_input.div_deInput.mae_pjumin.mask = "";
            div_input.div_deInput.mae_pjumin.mask = "999-99-99999";
            break;
        default : // 개인용/업무용개인
            div_input.div_deInput.mae_pjumin.mask = "";
            div_input.div_deInput.mae_pjumin.mask = "999999-9999999";
            break;
    }
}

// 엑셀다운로드
function btn_excel_down_onclick(obj:Button,  e:ClickEventInfo)
{
    var title = null; // 엑셀 파일 / 시트명
    var list = null; // 다운로드할 내용
    
    switch(obj.name){
        case "btn_exDownS" : // 수납
            title = "자동차 수납";
            list = div_input.tab_input.tabpage2.div_grdTop.grd_topList;
            break;
        case "btn_exDownB" : // 배서
            title = "자동차 배서";
            list = div_input.tab_input.tabpage2.div_buttomList.grd_buttomList;
            break;
        default :
            return;
    }

	fn_excelDown(title, list);
}

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사용자정의함수 ----------------------------------------------------------------------------


// 사원팝업 콜백
function fn_return(){
    // 수금사원 찾기 - 검색조건
    if(rtnVal0 == "findSawon1"){
        var div = div_search;
        
        div.edt_empCode.value = rtnVal1; // 사원코드
        div.edt_empName.value = rtnVal2; // 사원명
    }
    
    // 수금사원 찾기 - 입력
    if(rtnVal0 == "findSawon2"){
        var ds = ds_send;
        var nRow = ds.rowposition;
        
        ds.setColumn(nRow, "수금사원코드", rtnVal1);
        ds.setColumn(nRow, "수금사원명", rtnVal2);
    }
    
    // 설계사원찾기 찾기 - 검색조건
    if(rtnVal0 == "findSawon3"){
        div_search.edt_filter.value = rtnVal1; // 사원코드
    }
}

// 사용자정의이벤트 ---------------------------------------------------------------------------




// 이벤트 ------------------------------------------------------------------------------------

// 계약 리스트 조회 - 검색조건 엔터
function div_search_edt_filter_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        fn_search();
	}
}

// 계약 상세조회
function div_list_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	fn_select("searchDList", "ds_send");
}

// 신규
function div_input_div_cud_btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = -1;
	var ds = ds_send;
	var cmbArray = null; // 담보관련사항 콤보
	var div = div_input;
	
	ds_list.clearSelect(); // 리스트 그리드 선택된 행 해제
	
	fn_clearData(); // 초괴화
	
	div_input.div_cud.btn_renewEstimate.enable = false;
    div_input.div_cud.btn_save.text = "  저장";
	
	nRow = ds.addRow();
	
	ds.setColumn(nRow, "보험시작일자", today);
	ds.setColumn(nRow, "보험종료일자", nextYear);
	
	ds.setColumn(nRow, "수금사원코드", gv_EmpCode);
	ds.setColumn(nRow, "수금사원명", gv_EmpName);
	ds.setColumn(nRow, "등록자", gv_EmpCode);
	ds.setColumn(nRow, "등록자명", gv_EmpName);
	ds.setColumn(nRow, "물건구분", "1");
	ds.setColumn(nRow, "납입방법", "0");
	
	div_input.div_deInput.edt_calNO.value = ""; // 콜번호 설정
	div_input.div_deInput.enable = true;
	div_input.tab_input.enable = true;
}

// 저장
function div_input_div_cud_btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	var ds = ds_send;
	var nRow = ds.rowposition;
	
	var strBohumKind = comSys.transNullToEmpty(ds.getColumn(nRow, "보험종목"));
	var strPJumin = comSys.transNullToEmpty(ds.getColumn(nRow, "피보험자번호"));
	var strCarNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "차량번호"));
	var strPName = comSys.transNullToEmpty(ds.getColumn(nRow, "피보험자명"));
	var strStartDate = comSys.transNullToEmpty(ds.getColumn(nRow, "보험시작일자"));
	var strEndDate = comSys.transNullToEmpty(ds.getColumn(nRow, "보험종료일자"));
	var strPrecompany = comSys.transNullToEmpty(ds.getColumn(nRow, "보험사코드"));
	var strContNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "계약일자"));
	var strPay1 = comSys.transNullToEmpty(ds.getColumn(nRow, "초회보험료"));
	var strPay2 = comSys.transNullToEmpty(ds.getColumn(nRow, "최종보험료"));
	
	var strCrtNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "증권번호"));
	//var strContName = gfn_nullToEmpty(ds.getColumn(nRow, "계약자명"));
	
	switch(""){
        case strBohumKind : alert(strMsgSpace+"보험종목을 선택해주세요."); return;
        case strPJumin : alert(strMsgSpace+"피보험자번호를 입력해주세요."); return;
        case strCarNumber : alert(strMsgSpace+"차량번호를 입력해주세요."); return;
        case strPName : alert(strMsgSpace+"피보험자명을 입력해주세요."); return;
        case strStartDate : alert(strMsgSpace+"보험기간을 입력해주세요."); return;
        case strEndDate : alert(strMsgSpace+"보험기간을 입력해주세요."); return;
        case strPrecompany : alert(strMsgSpace+"보험사를 선태해주세요."); return;
        case strContNumber : alert(strMsgSpace+"계약일자를 입력해주세요."); return;
        case strPay1 : alert(strMsgSpace+"초회보험료를 입력해주세요."); return;
        case strPay2 : alert(strMsgSpace+"최종보험료를 입력해주세요."); return;
        
        case strCrtNumber : alert(strMsgSpace+"증권번호를 입력해주세요."); return;
        //case strContName : alert(strMsgSpace+"계약자명을 입력해주세요."); return;
        default : break;
	}
	
	if(!confirm(strMsgSpace+"계약을 저장하시겠습니까?")){
        return;
	}
	
	fn_save("save", "ds_send");
}

// 추가저장
function div_input_div_cud_btn_append_onclick(obj:Button,  e:ClickEventInfo)
{
	// 계약번호 및 수납,배서 초기화
	ds_send.setColumn(ds_send.rowposition,"계약번호","");
	// ds_list.clearData();
	ds_list2.clearData();
	
    div_input.div_cud.btn_save.click();
}

// 보험시작일자의 1년을 더한 값을 보험종료일자로 설정
function div_input_div_deInput_cal_startDate_onkillfocus(obj:Calendar, e:KillFocusEventInfo)
{
	var strDate = obj.text.replace("-", "");
    ds_send.setColumn(ds_send.rowposition, "보험종료일자", Base.date.addMonth(strDate, 12));
}

// 차량정보 초기화
function div_input_tab_input_tpg_tpg1_btn_carInfoInit_onclick(obj:Button,  e:ClickEventInfo)
{
	var tpg = div_input.tab_input.tpg_tpg1;
	
	tpg.edt_carCode.value = "";
    tpg.edt_carGrade.value = "";
    tpg.cmb_carKind.value = "";
    tpg.edt_caryear.value = "";
    tpg.edt_smodel.value = "";
    tpg.edt_carprice.value = "";
    tpg.edt_caroption.value = "";
    tpg.edt_carbupum.value = "";
    tpg.mae_carbupumprice.value = "";
    tpg.edt_totalprice.value = "";
    
    ds_caroption.clear(); // 특별요율
    ds_etcbupum.clear(); // 추가부속품
}

// 수납추가
function div_input_tab_input_tabpage2_div_grdTop_btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list2.addRow();
}

// 수납저장
function div_input_tab_input_tabpage2_div_grdTop_btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save("saveSN", "ds_list2");
}

// 배서추가
function div_input_tab_input_tabpage2_div_buttomList_btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow	= ds_list3.addRow();
	var nRow2	= ds_list.rowposition;
	
	ds_list3.setColumn(nRow, "보험사코드",	ds_list.getColumn(nRow2, "보험사코드"));
	ds_list3.setColumn(nRow, "증권번호",	ds_list.getColumn(nRow2, "증권번호"));
}

// 배서저장
function div_input_tab_input_tabpage2_div_buttomList_btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save("saveBS", "ds_list3");
}

// 보험사 선택에 따른 콜센터번호 설정
function div_input_div_deInput_cbo_precompany_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	div_input.div_deInput.edt_calNO.value = ds_bohum.getColumn(obj.index, "구분3");
}

// 계약삭제
function div_input_div_cud_btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save("deleteData", "");
}

// 수납삭제
function div_input_tab_input_tabpage2_div_grdTop_btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save("deleteDataSN", "");
}

// 배서삭제
function div_input_tab_input_tabpage2_div_buttomList_btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save("deleteDataBS", "");
}

function div_input_tab_input_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	if(obj.tabindex == 0){
        return;
	}
	
	// 신규일때만 수납 자동생성
	if(ds_list2.getRowType(0) != Dataset.ROWTYPE_INSERT && ds_list2.rowcount > 0){
        return;
	}
	
	var strNapType = div_input.tab_input.tpg_tpg1.cbo_payKind.value; // 납입방법
	var strStartDate = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "보험시작일자"));
	var nRow = -1;
	
	ds_list2.clearData(); // 초기화
	
	// 납일방법에 따른 수납 기초 데이터 생성
	switch(strNapType){
        case "0" : //  일시납 - 분납일자/최고일자 = 보험시작일자
            nRow = ds_list2.addRow();
            ds_list2.setColumn(nRow, "수납구분", strNapType);
            ds_list2.setColumn(nRow, "회차", (nRow+1));
            ds_list2.setColumn(nRow, "분납일자", strStartDate);
            ds_list2.setColumn(nRow, "최고일자", strStartDate);
            break;
        case "1" : //  2회분납
            // 1회차 - 분납일자/최고일자 = 보험시작일자
            nRow = ds_list2.addRow();
            ds_list2.setColumn(nRow, "수납구분", strNapType);
            ds_list2.setColumn(nRow, "회차", (nRow+1));
            ds_list2.setColumn(nRow, "분납일자", strStartDate);
            ds_list2.setColumn(nRow, "최고일자", strStartDate);
            
            // 2회차 - 분납일자 : 보험시작일자 +5 개월/최고일자 : 분납일자의 익월 -1일
            nRow = ds_list2.addRow();
            ds_list2.setColumn(nRow, "수납구분", strNapType);
            ds_list2.setColumn(nRow, "회차", (nRow+1));
            ds_list2.setColumn(nRow, "분납일자", gfn_addMonth(strStartDate, 5));
            ds_list2.setColumn(nRow, "최고일자", gfn_LastDate(gfn_addMonth(strStartDate, 6)));
            break;
        default : // 연속2회납 ~ 연속10회납
            var nIndex = 0;
            
            switch(strNapType){
                case "2" : nIndex = 2; break; // 연속2회납
                case "3" : nIndex = 3; break; // 연속3회납
                case "4" : nIndex = 4; break; // 연속4회납
                case "5" : nIndex = 5; break; // 연속5회납
                case "6" : nIndex = 6; break; // 연속6회납
                case "9" : nIndex = 10; break; // 연속10회납
                default : return;
            }
            
            for(var i = 0; i < nIndex; i++){
                nRow = ds_list2.addRow();
                
                // 분납일자 : 보험시작일자가 1일인 경우 익월의 1일로 설정, 1일이 아닌 경우 보험시작일자의 익월 -1일
                // 최고일자 : 분납일자 +1개월
                if(i == 0){
                    if(strStartDate.substring(4, 6) == "01"){
                        strStartDate = strStartDate;
                    }else{
                        strStartDate = gfn_addDate(gfn_addMonth(strStartDate, 1), -1);
                    }
                    
                    ds_list2.setColumn(nRow, "수납구분", strNapType);
                    ds_list2.setColumn(nRow, "회차", i+1);
                    ds_list2.setColumn(nRow, "분납일자", strStartDate);
                    ds_list2.setColumn(nRow, "최고일자", gfn_addMonth(strStartDate, 1));
                }else{
                    ds_list2.setColumn(nRow, "수납구분", strNapType);
                    ds_list2.setColumn(nRow, "회차", i+1);
                    ds_list2.setColumn(nRow, "분납일자", gfn_addMonth(ds_list2.getColumn(nRow-1, "분납일자"), 1));
                    ds_list2.setColumn(nRow, "최고일자", gfn_addMonth(ds_list2.getColumn(nRow-1, "최고일자"), 1));
                } // End of if else
            } // End of for
            break;
	} // End of switch
}

// 차량코드 조회
function div_input_tab_input_tpg_tpg1_btn_searchCarInfo_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_getComCode("ds_carInfo");
}

function div_input_tab_input_tpg_tpg1_edt_caryear_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        obj.updateToDataset();
        fn_getComCode("ds_carInfo");
	}
}

// 갱신
function div_input_div_cud_btn_renew_onclick(obj:Button,  e:ClickEventInfo)
{
	/*
	if(!fn_checkingData()){
        return;
	}
	*/
	
	fn_select("searchRenew","ds_send");
}

// 갱신견적
function div_input_div_cud_btn_renewEstimate_onclick(obj:Button,  e:ClickEventInfo)
{
	// 팝업 파라미터
	var objPopupParam = {
                            strPopupId:"popCarEstimateUpdateF"
                            ,strCallback:"fn_popupCallback"
                            ,popType:"CTR"
                            ,popCtrData:[ds_send, ds_caroption, ds_etcbupum]
                        };
    var rtn = comSys.openPopup("Car::popCarEstimateUpdateF.xfdl",objPopupParam.strPopupId,objPopupParam);
}

// 검색조건 1 변경 시
function div_search_cmb_filter_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	var strVal = e.postvalue;
	
	if(strVal == ""){
        div_search.edt_filter.enable = false;
        return;
	}else{
        div_search.edt_filter.enable = true;
	} // End of if-else
	
	switch(strVal){
        case "설계사원코드" : // 설계사원코드 선택 시 사원검색 팝업 호출
            div_search.btn_fndsawon3.click();
            break;
        default :
            break;
	} // End of switch
}
function div_input_tab_input_tpg_tpg1_mae_gctel_oneditclick(obj:exTelNoMask,  e:EditClickEventInfo)
{
	
}
/**
 * 피보험자 정보동일
**/
function fn_psame(obj:CheckBox,  e:ClickEventInfo)
{
	if(obj.value == true){
		var pname = comSys.transNullToEmpty(div_input.div_deInput.edt_pname.value);
		var pjumin = comSys.transNullToEmpty(div_input.div_deInput.mae_pjumin.value);
		div_input.tab_input.tpg_tpg1.edt_gname.value = pname;   // 계약자명
		div_input.tab_input.tpg_tpg1.mae_pjumin.value = pjumin; // 계약자 주민번호
		
	}else{
		div_input.tab_input.tpg_tpg1.edt_gname.value = "";
		div_input.tab_input.tpg_tpg1.mae_pjumin.value = "";
	}
}
