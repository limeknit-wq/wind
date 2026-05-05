/*===============================================================================
 * 0. LIB
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
var rtnVal0;  // pop name
var rtnVal1;  // popup return value1
var rtnVal2;  // popup return value2 
var rtnVal3;
var rtnVal4;
var rtnVal5;
var rtnVal6;
var rtnVal7;
var rtnVal8;
var rtnVal9;
var rtnVal10;
var rtnVal11;
var rtnVal12; 
 // 피보험자
 var rtnVal712;  // 피보험자구분
 var rtnVal71;   // 피보험자명
 var rtnVal72;   // 피보험자주민번호
 var rtnVal73;   // 피보험자휴대폰
 var rtnVal75;   // 피보험자우편번호
 var rtnVal76;   // 피보험자집주소
 var rtnVal74;   // 피보험자전화번호 
 var rtnVal710;  // 피보험자이메일
 var rtnVal711;  // 피보험자우편물수령       

// var today = Base.date.getDate(); // 오늘
// var sday = today.substr(0,6)+"01"; // 당월 01
// var lstMonth = Base.date.addMonth(today, -1); // 1개월 전
// var lstMonthDay = lstMonth.substring(0, 6) + Base.date.getLastDayOfMonth(lstMonth);	// 1개월 전의 마지막날

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 조직콤보
//var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드

// 신규계약등록시, 기존 모집,수금사원코드 임시로 받아놓기
var saCode1='';
var saName1='';
var saCode2='';
var saName2='';
var lv_gbn ='';  // 계약사원,수금사원 위치.

// 글로벌 데이터셋을 로컬 데이터셋에 넣어준다...====================
ds_gds_UserInfo.copyData(gds_userInfo);

var gv_sawon_level = ds_gds_UserInfo.getColumn(0,'권한코드');
var gv_business_code = ds_gds_UserInfo.getColumn(0,'사업단');
var gv_business_name = ds_gds_UserInfo.getColumn(0,'사업단명');
var gv_bonbu_code	= ds_gds_UserInfo.getColumn(0,'본부');
var gv_bonbu_name	= ds_gds_UserInfo.getColumn(0,'본부명');
// var gv_jisa_code	= ds_gds_UserInfo.getColumn(0,'지사');
// var gv_jisa_name	= ds_gds_UserInfo.getColumn(0,'지사명');
var gv_jijum_code	= ds_gds_UserInfo.getColumn(0,'지점');
var gv_jijum_name	= ds_gds_UserInfo.getColumn(0,'지점명');
var gv_center_code	= ds_gds_UserInfo.getColumn(0,'센터');
var gv_center_name	= ds_gds_UserInfo.getColumn(0,'센터명');
var gv_team_code	= ds_gds_UserInfo.getColumn(0,'팀');
var gv_team_name	= ds_gds_UserInfo.getColumn(0,'팀명');

var gv_EmpCode     = ds_gds_UserInfo.getColumn(0,'사원코드');
var gv_EmpName     = ds_gds_UserInfo.getColumn(0,'사원명');

// 검색시 사용할 조직값.
var gv_business_code1= gv_business_code;
var gv_bonbu_code1= gv_bonbu_code;
/*var gv_jisa_code1 = gv_jisa_code;*/
var gv_jijum_code1= gv_jijum_code;
var gv_center_code1 = gv_center_code;
var gv_team_code1 = gv_team_code;
  
var gv_NewCon = 'N';  // 신규계약등록 여부..
var gv_NewCon1 = 'N';  // 신규계약등록 여부..
var gv_NewCon2 = 'N';  // 신규계약등록 여부..


var FV_FSP_ROOT = "12.yoursasset/"; // FSP 루트경로
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
//==================================================================

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function form_onload(obj:Form, e:LoadEventInfo)
{
    gfn_loadForm(obj); // 필수

    //공통코드 가져오기
	gfn_comCode([
        {code:"IS46"		,dsName:"ds_bank"			,selecttype:"",		targetObj:null} // 은행코드
        ,{code:"IS22"		,dsName:"ds_insureKind"		,selecttype:"",		targetObj:null} // 보험종목(보종코드)
		,{code:"IS106"		,dsName:"ds_goods_gbn"		,selecttype:"",		targetObj:null} // 보험종목(상세)
        ,{code:"IS139"		,dsName:"ds_ConStat"		,selecttype:"A",	targetObj:div_search.cb_status} // 계약상태
        ,{code:"IS139_C01"	,dsName:"ds_Constat_dtl_C01",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 정상
        ,{code:"IS139_C02"	,dsName:"ds_Constat_dtl_C02",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 청약철회
        ,{code:"IS139_C04"	,dsName:"ds_Constat_dtl_C04",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 반송
        ,{code:"IS139_C05"	,dsName:"ds_Constat_dtl_C05",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 해지
        ,{code:"IS139_C07"	,dsName:"ds_Constat_dtl_C07",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 실효
        ,{code:"IS139_C08"	,dsName:"ds_Constat_dtl_C08",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 해약
        ,{code:"IS139_C10"	,dsName:"ds_Constat_dtl_C10",selecttype:"",		targetObj:null} // 계약상태 - 상세 - 휴먼
        ,{code:"IS177"		,dsName:"ds_addMan_gbn"		,selecttype:"",		targetObj:null} // 공유사원구분
        ,{code:"IS177"		,dsName:"ds_addMan_gbn01"	,selecttype:"",		targetObj:null} // 공유사원구분
        ,{code:"IS177"		,dsName:"ds_addMan_gbn01"	,selecttype:"",		targetObj:null} // 공유사원구분
        ,{code:"IS39"		,dsName:"ds_IS39"			,selecttype:"",		targetObj:Tab00.tabpage1.Combo21} // 납입방법
	]);
    

	//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
		,{code:"IS01",dsName:"ds_insureCode00",targetObj:Tab00.tabpage1.Combo17}	// 원수사..생손보포함해서..
		,{code:"IS01",dsName:"ds_insureCode01",targetObj:Tab00.tabpage2.Combo17}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
    // // // // //Div01.visible = false; // 사원검색.
    
    ds_insureCode01.filter("STR_RELATION2 == 'N'");	//손보만 필터
	ds_insureCode01.deleteRow(ds_insureCode01.findRow("CD_CODE", "ISR200" ));
		
    // edtMnuCD.value = gv_mnucd;  // 메뉴코드
    edtMnuCD.value = "";  // 메뉴코드
    var MnuCD = edtMnuCD.value;
    
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	
	//div_search.cp_periodCal.setData(["20190115", "20190115"]);
	div_search.cp_periodCal.setData([today, today]);
	
	if(gds_userInfo.getColumn(0,'사업단') == '0000000003' || gv_EmpCode == 'admin') { // 리치만 보이게....
		//Tab00.tabpage1.Static45.visible =true;
		Tab00.tabpage1.Combo02.visible  =true;
		//Tab00.tabpage2.Static45.visible =true;
		Tab00.tabpage2.Combo02.visible  =true;
	} else {
		Tab00.tabpage1.stc_insureNum19.visible=false;
		Tab00.tabpage1.Combo02.visible =false;
		Tab00.tabpage2.stc_insureNum19.visible=false;
		Tab00.tabpage2.Combo02.visible =false;
	}
	 
	
	// 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.btn_dwnExcel00.visible = false; // CSV 버튼 숨김 처리
		div_search.Button03.visible = false; // CSV 버튼 숨김 처리
	} // End of if
	
   
    /*
    if (MnuCD =='03010101'  && gv_sawon_level != '전체'){
      // 생보.장기 -------------------------------------
       Tab00.tabpage1.btn_save.enable=false;
       Tab00.tabpage1.btn_new.enable=false;
       //Tab00.tabpage1.btn_carSave.enable=false;
       Tab00.tabpage1.btn_delete.enable=false;
       Tab00.tabpage1.btn_fndsawon.enable=false;
       Tab00.tabpage1.Button05.enable=false;
       
       Tab00.tabpage1.addMan_new.enable=false;
       Tab00.tabpage1.btn_save00.enable=false;
       Tab00.tabpage1.btn_delete00.enable=false;
       Tab00.tabpage1.btn_fndsawon01.enable=false;
       
      // 일반 -----------------------------------------
       Tab00.tabpage2.btn_save.enable=false;
       Tab00.tabpage2.btn_new.enable=false;
       //Tab00.tabpage1.btn_carSave.enable=false;
       Tab00.tabpage2.btn_delete.enable=false;
       Tab00.tabpage2.btn_fndsawon.enable=false;
       Tab00.tabpage2.Button05.enable=false;
       
       Tab00.tabpage2.addMan_new.enable=false;
       Tab00.tabpage2.btn_save00.enable=false;
       Tab00.tabpage2.btn_delete00.enable=false;
       Tab00.tabpage2.btn_fndsawon01.enable=false; 
    }
    */
	

    // regEmpCode.value = gv_EmpCode;
    
// // // // // 	fn_insureCode(0,'생보');
// // // // // 	fn_insureCode(1,'손보');
// // // // // 	fn_insureCode(2,'손보');
    
   //  timer 걸어서, 처리되게...  호출 : ContractRegF_sa_ontimer
    this.setTimer(1,1000);  // 10초 : 10000
	  
	//Tab00.removeTabpage(2); // 자동차 탭 삭제
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

/**
 * 조회
*/
function fn_search(){

	var Sdate = div_search.cp_periodCal.getData()[0];
	var Edate = div_search.cp_periodCal.getData()[1];

	fnc_getConmst(Sdate, Edate);
}


function ContractRegF_sa_ontimer(obj:Form, e:TimerEventInfo)
{ 
	if( e.timerid == 1 ){
	
		var Sdate = div_search.cp_periodCal.getData()[0];
		var Edate = div_search.cp_periodCal.getData()[1];

		fnc_getConmst(Sdate, Edate,"init");
		
		killTimer(1);
	}
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")){
		comSys.exportExcel2(Grid00, "", "계약리스트("+today+")", false);
		return;
	}	
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, trId) {
    if(ErrorCode < 0){
        alert(ErrorMsg);
        return;
    } // End of if
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg, trId) {
    gv_NewCon = 'N';  // 신규계약여부 
//     
//     trace(ErrorCode);
//     trace(ErrorMsg);
    
    if(ErrorCode < 0){
        alert(ErrorMsg);
        // comSys.showMsg("E0002", "W", null);
        return;
    } // End of if
    
	if( trId == "save00" ){
		alert("     계약내용이 성공적으로 저장되었습니다 !" );
        // 기본 계약리스트 가져오기..  
		fn_search();
	}
	
	if( trId == "del" ){
        alert("     삭제 완료!!!" );
        fn_search();
	}
	
	if( trId == "save01" ){
        alert("     저장 완료!!!" );
	}
	
	if( trId == "save0101" ){
        alert("     저장 완료!!!" );
	}
	
	// 계약상태변경.
	if( trId == "change_constat" ) {
        alert("     계약상태변경, 저장 완료!!!" );
        Tab00.tabpage1.chk_state.value=false;
        Tab00.tabpage2.chk_state.value=false;
	}
}

/*
 * Function Name : fn_return
 * Description   : showModeless 팝업에서 닫기전 호출하는 함수
 * Parameter     : 
 * Return        : 
 * Example       : fn_return();
 */
function fn_return()
{
    if (objRtnPopup){   
       if( rtnVal0=="cust001") {  //  고객검색..  
			 Tab00.tabpage1.conManGbn.value = rtnVal12;  // 계약자구분
			 Tab00.tabpage1.custNam.value   = rtnVal1;   // 고객명
			 Tab00.tabpage1.conJuminNo.value = rtnVal2;  // 주민번호
			 Tab00.tabpage1.MaskEdit05.value = rtnVal3;  // 휴대폰
			 Tab00.tabpage1.addrCode001.value = rtnVal5;   //계약자우편번호
			 Tab00.tabpage1.addr001.value     = rtnVal6;   //계약자집주소
			 Tab00.tabpage1.Edit02.value      = rtnVal4;   // 계약자전화번호
			 Tab00.tabpage1.addr03.value = rtnVal7;   // 계약자집주소상세 
             Tab00.tabpage1.conJuminNo.setFocus();
             
       }  
       
        if( rtnVal0=="cust0012") {  // 일반 : 고객검색..  
			 Tab00.tabpage2.conManGbn.value = rtnVal12;  // 계약자구분
			 Tab00.tabpage2.custNam.value   = rtnVal1;   // 고객명
			 Tab00.tabpage2.conJuminNo.value = rtnVal2;  // 주민번호
			 Tab00.tabpage2.MaskEdit05.value = rtnVal3;  // 휴대폰
			 Tab00.tabpage2.addrCode001.value = rtnVal5;   //계약자우편번호
			 Tab00.tabpage2.addr001.value     = rtnVal6;   //계약자집주소
			 Tab00.tabpage2.Edit04.value      = rtnVal4;   // 계약자전화번호
			 Tab00.tabpage2.addr03.value = rtnVal7;   // 계약자집주소상세 
             Tab00.tabpage2.conJuminNo.setFocus();
             
       }
       
       if( rtnVal0=="cust002") {  //  피보험자검색..  장기생보
			 Tab00.tabpage1.conManGbn00.value = rtnVal12;  // 계약자구분
			 Tab00.tabpage1.custNam00.value   = rtnVal1;   // 고객명
			 Tab00.tabpage1.conJuminNo00.value = rtnVal2;  // 주민번호
			 Tab00.tabpage1.MaskEdit08.value = rtnVal3;  // 휴대폰
			 Tab00.tabpage1.addrCode002.value = rtnVal5;   //계약자우편번호
			 Tab00.tabpage1.addr002.value     = rtnVal6;   //계약자집주소
			 Tab00.tabpage1.Edit06.value      = rtnVal4;   // 계약자전화번호 
             Tab00.tabpage1.conJuminNo00.setFocus();
       }  
       if( rtnVal0=="cust0022") {  //  피보험자검색.. 일반 
			 Tab00.tabpage2.conManGbn00.value = rtnVal12;  // 계약자구분
			 Tab00.tabpage2.custNam00.value   = rtnVal1;   // 고객명
			 Tab00.tabpage2.conJuminNo00.value = rtnVal2;  // 주민번호
			 Tab00.tabpage2.MaskEdit08.value = rtnVal3;  // 휴대폰
			 Tab00.tabpage2.addrCode002.value = rtnVal5;   //계약자우편번호
			 Tab00.tabpage2.addr002.value     = rtnVal6;   //계약자집주소
			 Tab00.tabpage2.Edit08.value      = rtnVal4;   // 계약자전화번호 
			 Tab00.tabpage2.conJuminNo00.setFocus();
       } 
        if( rtnVal0=="cust004") {  //  종피보험자. 
			 Div00.conManGbn00.value = rtnVal12;  // 계약자구분
			 Div00.custNam00.value   = rtnVal1;   // 고객명
			 Div00.conJuminNo00.value = rtnVal2;  // 주민번호
			 Div00.MaskEdit08.value = rtnVal3;  // 휴대폰
			 Div00.addrCode002.value = rtnVal5;   //계약자우편번호
			 Div00.addr002.value     = rtnVal6;   //계약자집주소
			 //Div00.Edit08.value      = rtnVal4;   // 계약자전화번호 
			 Div00.conJuminNo00.setFocus();
       }
    }
}

function fn_CallBack01 (strSvcID, nErrorCode, strErrorMag)
{
     var sConNum = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value);
     if(sConNum == TestVar){
        alert("     이미 등록되어 있는 증권번호 입니다 !");
        Tab00.tabpage1.strConNum.value='';
        Tab00.tabpage1.strConNum.setFocus(); 
        return false;
     }
}

function fn_CallBack02 (strSvcID, nErrorCode, strErrorMag)
{
     var sConNum = comSys.transNullToEmpty(Tab00.tabpage2.strConNum.value);
     if(sConNum == TestVar){
        alert("     이미 등록되어 있는 증권번호 입니다 !");
        Tab00.tabpage2.strConNum.value='';
        Tab00.tabpage2.strConNum.setFocus(); 
     }
	 	 
}

/**
 * gf_fnc_getMamgam() 함수의 콜백
	fnc_commonSave
 * RtnMagam 변수는 gf_fnc_getMamgam()의 전역변수로 선언됨
*/
function fnc_commonSave(strSvcID){
//     if(nErrorCode < 0){
//         alert(strErrorMag);
//         // comSys.showMsg("E0002", "W", null);
//         return;
//     } // End of if
    
//     if(RtnMagam == "N"){
//         alert("     해당월은 이미 계약마감이 되었습니다 !");
//         return;
//     }
	
    switch(strSvcID){
        case "save" : // 장기생보 계약저장,수정. 
            fnc_save('00');
            break;
        case "save11" : // 일반계약저장,수정. 
            fnc_save1('11');
            break;
        case "del_00" : // 계약삭제.. 장기
            var strConNum = Tab00.tabpage1.conNum.value;
            var crtNo	  = Tab00.tabpage1.strConNum.value;
            var insuCode  = Tab00.tabpage1.Combo17.value;	           
            fnc_delete(strConNum,crtNo,insuCode);
            break;
        case "del_01" : // 계약삭제..  일반
            var strConNum = Tab00.tabpage2.conNum.value;
            var crtNo	  = Tab00.tabpage2.strConNum.value;
            var insuCode  = Tab00.tabpage2.Combo17.value;	           
            fnc_delete(strConNum,crtNo,insuCode);
            break;
        default :
            break;
    } // End of switch
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// // // // // // 보험사코드
// // // // // function fn_insureCode(tabGbn,nw){ 
// // // // //     var fds = new FilteredDataset();
// // // // //     
// // // // //     fds.binddataset = ds_insureCode;
// // // // // 
// // // // //     if(tabGbn == 2 || tabGbn == 1){  // 일반, 자동차, 손보만.
// // // // //         fds.filter("STR_RELATION2 == 'N'");
// // // // //         
// // // // //         ds_insureCode01.clear();
// // // // //         ds_insureCode01.copyData(fds);
// // // // //         
// // // // //         ds_insureCode02.clear();
// // // // //         ds_insureCode02.copyData(fds);
// // // // //     }else{
// // // // //         // ds_insureCode00.url = "DataURL::Jsp/Organization/select_sawonRelData.jsp?Gbn1=91&Gbn2="+nw+"&cmpNam="+gv_DB; 
// // // // //         // ds_insureCode00.filter("결과3 =='"+nw+"'");
// // // // //         
// // // // //         fds.filter("STR_RELATION2 == 'L' || STR_RELATION2 == 'N'");
// // // // //         
// // // // //         ds_insureCode00.clear();
// // // // //         ds_insureCode00.copyData(fds);
// // // // //     } // End of if-else
// // // // //     
// // // // //     fds = null;
// // // // // }

// 계약조회
function fnc_getConmst(Sdate,Edate,workGbn){
	
	ds_conAll.clearData();
	ds_addMan.clearData();
	ds_payList.clearData();
	ds_conAll01.clearData();
	ds_addMan01.clearData();
	ds_payList01.clearData();
	
    var strCmbFnd = comSys.transNullToEmpty(div_search.cmbFnd.value);  // 검색조건
    var strEdtFnd = comSys.transNullToEmpty(div_search.edtFind.value)+"".replace(/\s/gi,""); // 검색값 ,공백제거..

    var insuGbn = comSys.transNullToEmpty(div_search.Radio02.value);//'';    // 손보 or 생보 or 자동차
    var cb_insure = comSys.transNullToEmpty(div_search.cbo_insure.value);  //보험사코드 
    var strchkNewCon = '';  // 수납등록
    var strchkMonth  = comSys.transNullToEmpty(div_search.chkMonth.value);  // 납입방법
    var strcb_status = comSys.transNullToEmpty(div_search.cb_status.value);;  // 계약상태
    
    var str_rdoInsuType = comSys.transNullToEmpty(div_search.rdoInsuType.value);
 
    // 로그인권한이 FC인 경우
    var sacode = '';
    if(gv_sawon_level == '99'){
       sacode = gv_EmpCode;
    }
    
    if(div_search.chkNewCon.value==true){
       strchkNewCon = '수납등록';
    }
    
    var orgCode = fn_ogranLastVal(); // 점포코드

    if (Base.isEmpty(orgCode) || orgCode == gv_DeptCode || workGbn == "init"){ 
		
		// 00:회사, 01:사업단, 02:본부, 03: , 04:지점, 05:센터, 06:팀, 99:FP
		switch(gv_orgAuthCode){
			case "00":
				orgCode = orgCode;
				break;
			case "01":
				orgCode = comSys.getUserInfo("사업단");
				break;
			case "02":
				orgCode = comSys.getUserInfo("본부");
				break;
			case "04":
				orgCode = comSys.getUserInfo("지점");
				break;
			case "05":
				orgCode = comSys.getUserInfo("센터");
				break;
			case "06":
				orgCode = comSys.getUserInfo("팀");
				break;
			default:
				orgCode = comSys.getUserInfo("직상점포코드"); // 직상점포
		}
	}
    

    ds_input.clearData();
    ds_input.addRow();
    ds_input.setColumn(0,"시작일자",Sdate);
    ds_input.setColumn(0,"종료일자",Edate);
    ds_input.setColumn(0,"점포코드",orgCode);
    ds_input.setColumn(0,"사원코드",sacode);
    ds_input.setColumn(0,"보험사구분",insuGbn);
    ds_input.setColumn(0,"보험사코드",cb_insure);
    ds_input.setColumn(0,"조회구분",strCmbFnd);
    ds_input.setColumn(0,"조회값",strEdtFnd);
    ds_input.setColumn(0,"계약상태",strcb_status);
    ds_input.setColumn(0,"납입방법",strchkMonth);
    ds_input.setColumn(0,"계약등록구분",strchkNewCon);
    ds_input.setColumn(0,"계약구분",str_rdoInsuType);
    
    fsp_clear();
	fsp_addSearch(FV_FSP_ROOT+"contract:ContractRegF_sa_conList_s",false);
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input=ds_input" // inDs
        , "ds_conList=ds_output" // outDs
        , "조직권한코드="+gv_orgAuthCode // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "s" // trId
    );
	
    /*
    ds_conList.url = "DataURL::Jsp/Contract/select_conList.jsp?"+
					 "Gbn1=91&MnuCd="+MnuCD+"&sdate="+sday+ 
					 "&edate="+today+
					 "&flag="+strCmbFnd+
					 "&edtfnd="+strEdtFnd+
					 "&orgCode="	  +orgCode+
					 "&sacode="	  +sacode+  
					 "&insuGbn="  +insuGbn+
					 "&rdoInsuType="   +str_rdoInsuType+
					 "&cb_insure=" +cb_insure+
					 "&strchkNewCon=" +strchkNewCon+
					 "&strcb_status=" +strcb_status+
					 "&strchkMonth=" +strchkMonth+     // 납입방법 추가.
					 "&cmpNam="    +gv_DB;
    ds_conList.load(true, false);
    */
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

/**
 * 계약저장 - 장기
*/
function fnc_save(nw){
     
    
     
    if(comSys.transNullToEmpty(Tab00.tabpage1.sawonCode.value) == ""){
        if(gv_NewCon == 'Y'){
            alert("     계약사원코드가 없습니다! 사원 조회후 등록하세요 ");
            Tab00.tabpage1.sawonCode.setFocus();
            return false;
        }
    }
    
    if (comSys.transNullToEmpty(Tab00.tabpage1.sawonCode2.value) == "") {
        if(gv_NewCon == 'Y'){
            alert("     수금사원코드가 없습니다! 사원 조회후 등록하세요 ");
            Tab00.tabpage1.sawonCode2.setFocus();
            return false;
        }
    }    
    
    if (comSys.transNullToEmpty(Tab00.tabpage1.custNam.value) == "") {
        alert("        계약자명을 넣으세요 ! ");
        Tab00.tabpage1.custNam.setFocus();
        return false;
    }


    if (comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value) == "") {
       alert("        증권번호를 넣으세요 ! ");
       Tab00.tabpage1.strConNum.setFocus();
       return false;
    } 
     
    var strSNO = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value);
    
    if(strSNO.substr(0,1) == "0") {
       alert("       증권번호 앞자리 '0'을 제거해 주세요 ! ");
       Tab00.tabpage1.strConNum.setFocus();
       return false;
    }
    
    if(comSys.transNullToEmpty(Tab00.tabpage1.itemNam.value) == ""){
       alert("        상품명을 선택하세요 ! ");
       Tab00.tabpage1.itemNam.setFocus();
       return false;
    }  
    
    //trace(Tab00.tabpage1.Combo17.value);
    if(Tab00.tabpage1.Combo17.index ==-1) {
       alert("        제휴보험사를 선택하세요 ! ");
       Tab00.tabpage1.Combo17.setFocus();
       return false;
    }
//     
//     if(comSys.transNullToEmpty(Tab00.tabpage1.Combo17.value) != ""){
//        if(ds_conAll.getColumn(0, '제휴사') == 'ISR111'){
// 			alert("   (구)신한생명 계약정보는 저장 불가합니다.  ");
// 			Tab00.tabpage1.Combo17.setFocus();
// 			return false;
//        }
//     }
    
    /* ------------
    if(Tab00.tabpage1.itemgbn.index == -1){
        alert("     상품종류를 선택하세요 ");
        Tab00.tabpage1.itemgbn.setFocus();
        return false;
    }
    */

    // 납입기간 조건 추가 => 년납일때만, 납입기간 필수항목임, 2017.06.14 백지수과장 요청.
    if (Tab00.tabpage1.Combo20.index == 0) { // 년납일때,
        if (Tab00.tabpage1.Edit10.text == '') {
            alert("     [년납]일때는 기간을 정확히 넣으세요 ! ");
            Tab00.tabpage1.Edit10.setFocus();
            return false;
        }
        
        if ((Tab00.tabpage1.Combo19.index != 2) && Tab00.tabpage1.edt_period.text == '' ) {
            alert("     [년납,종신(X)]일때는 기간을 정확히 넣으세요 ! ");  // 종신일땐, 안넣어도 됨..
            Tab00.tabpage1.edt_period.setFocus();
            return false;
        }  
    }

    if(confirm("     계약정보를 저장하시겠습니까?", "Question", "question") ) {
        saName1 = Tab00.tabpage1.sawonName.value;
        saCode1 = Tab00.tabpage1.sawonCode.value;
        saName2 = Tab00.tabpage1.sawonName2.value; 
        saCode2 = Tab00.tabpage1.sawonCode2.value;
     
        fnc_saveData(nw,'');
        Tab00.tabpage1.btn_save.text = "수정";
    }
}

// // 일반 ..저장 11
function fnc_save1(nw)  {
    if(Tab00.tabpage2.sawonCode.text =='') {
        if(gv_NewCon1 == 'Y'){
            alert("     계약사원코드가 없습니다! 사원 조회후 등록하세요 ");
            Tab00.tabpage2.sawonCode.setFocus();
            return false;
        }
    }    
    
    if (Tab00.tabpage2.sawonCode2.text =='') {
        if(gv_NewCon1 == 'Y'){
            alert("     수금사원코드가 없습니다! 사원 조회후 등록하세요 ");
            Tab00.tabpage2.sawonCode2.setFocus();
            return false;
        }
    }    
    
    if(Tab00.tabpage2.custNam.text =='') {
        alert("        계약자명을 넣으세요 ! ");
        Tab00.tabpage2.custNam.setFocus();
        return false;
    } 
    
    if(Tab00.tabpage2.strConNum.text =='') {
       alert("        증권번호를 넣으세요 ! ");
       Tab00.tabpage2.strConNum.setFocus();
       return false;
    } 
    
    if(Tab00.tabpage2.itemNam.text =='') {
       alert("        상품명을 선택하세요 ! ");
       Tab00.tabpage2.itemNam.setFocus();
       return false;
    }
    if(Tab00.tabpage2.Combo17.index ==-1) {
        alert("        제휴보험사를 선택하세요 ! ");
        Tab00.tabpage2.Combo17.setFocus();
        return false;
    }
    /* ------------
    if (Tab00.tabpage2.itemgbn.index == -1) {
        alert("     상품종류를 선택하세요 ");
        Tab00.tabpage2.itemgbn.setFocus();
        return false;
    }
    */
	if(confirm("     계약정보를 저장하시겠습니까?", "Question", "question") ) {
        saName1 = Tab00.tabpage2.sawonName.value;
        saCode1 = Tab00.tabpage2.sawonCode.value;
        saName2 = Tab00.tabpage2.sawonName2.value; 
        saCode2 = Tab00.tabpage2.sawonCode2.value;
     
        fnc_saveData(nw,'');  // 11
        Tab00.tabpage2.btn_save.text = "수정";
    }	
}

/**
 * 계약저장,삭제
 * @param gbn 구분
 * @param strConNum 계약코드
*/
function fnc_saveData(gbn,strConNum){
    switch(gbn){
        case "00" : //  계약저장..
            fsp_clear();
            fsp_addSave(
                FV_FSP_ROOT+"contract:ContractRegF_sa_de_u"	// insert
                , FV_FSP_ROOT+"contract:ContractRegF_sa_de_u"	// update
                , ""	// delete
                , ""										// flag column 명
                , ""										// key sql id
                , 0											// key 증가 값
                , "" 
                , 0 
                , "N"										// 실행타입
            );
            
            // 서버 호출
            fsp_callService(
                "" // actionName
                , "" // cmdName
                , "ds_input=ds_conAll:U" // inDs
                , "" // outDs
                , "saveGBN=N" // args
                , "fn_afterSave" // callback
                , false // isErrorNotCall 
                , false // isNotShow 
                , false // isSync 
                , "save00" // trId
            );
            break;
        case "11" : //  일반계약저장..
            fsp_clear();
            fsp_addSave(
                FV_FSP_ROOT+"contract:ContractRegF_sa_de_u"	// insert
                , FV_FSP_ROOT+"contract:ContractRegF_sa_de_u"	// update
                , ""	// delete
                , ""										// flag column 명
                , ""										// key sql id
                , 0											// key 증가 값
                , "" 
                , 0 
                , "N"										// 실행타입
            );
            
            // 서버 호출
            fsp_callService(
                "" // actionName
                , "" // cmdName
                , "ds_input=ds_conAll01:U" // inDs
                , "" // outDs
                , "saveGBN=N" // args
                , "fn_afterSave" // callback
                , false // isErrorNotCall 
                , false // isNotShow 
                , false // isSync 
                , "save00" // trId
            );
            break;
        case "01" : // 공유사원 저장 - 장기탭
            fsp_clear();
            fsp_addSave(
                FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_u"	// insert
                , FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_u"	// update
                , FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_d"	// delete
                , ""										// flag column 명
                , ""										// key sql id
                , 0											// key 증가 값
                , "" 
                , 0 
                , "N"										// 실행타입
            );
            
            // 서버 호출
            fsp_callService(
                "" // actionName
                , "" // cmdName
                , "ds_input=ds_addMan:U" // inDs
                , "" // outDs
                , "" // args
                , "fn_afterSave" // callback
                , false // isErrorNotCall 
                , false // isNotShow 
                , false // isSync 
                , "save01" // trId
            );
            break;
        case "0101" : // 공유사원 저장 -일반탭
            fsp_clear();
            fsp_addSave(
                FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_u"	// insert
                , FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_u"	// update
                , FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_d"	// delete
                , ""										// flag column 명
                , ""										// key sql id
                , 0											// key 증가 값
                , "" 
                , 0 
                , "N"										// 실행타입
            );
            
            // 서버 호출
            fsp_callService(
                "" // actionName
                , "" // cmdName
                , "ds_input=ds_addMan01:U" // inDs
                , "" // outDs
                , "" // args
                , "fn_afterSave" // callback
                , false // isErrorNotCall 
                , false // isNotShow 
                , false // isSync 
                , "save0101" // trId
            );
            break;
        default :
            break;
    } // End of switch
}

/**
 * 계약삭제
 * @param strConNum 계약코드
 * @param crtNo 증권번호
 * @param insuCode 보험사코드
*/
function fnc_delete(strConNum,crtNo,insuCode){   
    if (strConNum =='' || strConNum =='undefined') {
        alert("     계약을 먼저 선택하세요 ! ");
        return;
    }
    
    if(!confirm("      계약정보를 삭제하시겠습니까?", "Question", "question")){
        return;
    }
    
    ds_conDelInput.clearData();
    ds_conDelInput.addRow();
    ds_conDelInput.setColumn(0,"계약코드",strConNum);
    ds_conDelInput.setColumn(0,"증권번호",crtNo);
    ds_conDelInput.setColumn(0,"보험사코드",insuCode);
    
    fsp_clear();
    
    fsp_addMulti(FV_FSP_ROOT+"contract:ContractRegF_sa_de_d", "", 0, "", "N"); // 계약삭제
    // fsp_addMulti("11.jk/contract:ContractRegF_sa_de_shareList_all_d", "", 0, "", "N"); // 공유계약사원 삭제
    
    // 서버 호출
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , [
            "ds_input=ds_conDelInput"
            ,"ds_input=ds_conDelInput"
        ].join(" ") // inDs
        , "" // outDs
        , "" // args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "del" // trId
    );
}

// 우편번호 찾기
function fnc_openPopAddr(aVal, objDs:Dataset, columnNM1, columnNM2, popName) {
    var oArgs = "";
	var sOption = "resizable=true";
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(Base.isEmpty(rtn)){
        return;
    }
    
    objDs.setColumn(0, columnNM1, rtn.zipNo);			// 우편번호
    objDs.setColumn(0, columnNM2, rtn.roadFullAddr);	// 전체주소
}

function fnc_openPopCust(nw,aVal,popName){

    var MnuCD = edtMnuCD.value; // 메뉴코드
    var oArgs ={pv_nw : nw};
  
    var rtn = comSys.openPopup("com::popCustListF.xfdl", "popup1", oArgs,"width=800,height=480,autosize=false");

    if(!Base.isEmpty(rtn))
    {
		switch(aVal){
			case "cust001":
				Tab00.tabpage1.custNam.value = rtn[0];
				Tab00.tabpage1.conJuminNo.value = rtn[1];
				Tab00.tabpage1.MaskEdit05.value = rtn[2];
				Tab00.tabpage1.addr001.value = rtn[3];
				Tab00.tabpage1.addr03.value = rtn[4];
				Tab00.tabpage1.addrCode001.value = rtn[5];
			break;
			
			case "cust002":
				Tab00.tabpage1.custNam00.value = rtn[0];
				Tab00.tabpage1.conJuminNo00.value = rtn[1];
				Tab00.tabpage1.MaskEdit08.value = rtn[2];
				Tab00.tabpage1.addr002.value = rtn[3];
				Tab00.tabpage1.addr04.value = rtn[4];
				Tab00.tabpage1.addrCode002.value = rtn[5];
			break;
			
			case "cust0012":
				Tab00.tabpage2.custNam.value = rtn[0];
				Tab00.tabpage2.conJuminNo.value = rtn[1];
				Tab00.tabpage2.MaskEdit05.value = rtn[2];
				Tab00.tabpage2.addr001.value = rtn[3];
				Tab00.tabpage2.addr03.value = rtn[4];
				Tab00.tabpage2.addrCode001.value = rtn[5];
			break;
			
			case "cust0022":
				Tab00.tabpage2.custNam00.value = rtn[0];
				Tab00.tabpage2.conJuminNo00.value = rtn[1];
				Tab00.tabpage2.MaskEdit08.value = rtn[2];
				Tab00.tabpage2.addr002.value = rtn[3];
				Tab00.tabpage2.addr04.value = rtn[4];
				Tab00.tabpage2.addrCode002.value = rtn[5];
			break;
		}
    }
}

/**
 * 보험사별 상품검색 팝업
 * @param gbn 팝업구분
 * @param insuCode 보험사코드
 * @param insuName 보험사명
 * @param itemCode 상품코드
 * @param itemCol 상품칼럼
*/
function fnc_openPopItem(gbn,insuCode,insuName,itemCode,itemCol)
{
    var oArgs = {
        pv_sObjCD:insuCode
        ,pv_sObjNM:insuName
        ,pv_sInsureCD:itemCode
        ,pv_sInsureNM:itemCol
    };
    
    switch(gbn){
        case "itm0" : // tabpage0 : 장기. 상품검색..         
            oArgs.pv_itemGbn = "0";
            break;
        case "itm1" :  // tabpage0 : 일반. 상품검색..         
            oArgs.pv_itemGbn = "1";
            break;
        case "itm2" :  // tabpage0 : 자동차. 상품검색..         
            oArgs.pv_itemGbn = "2";
            break;
    } // End of switch
    
	// var rtn = comSys.openPopup("com::ProductList_p01.xfdl", "ProductList_p01", oArgs);
	var rtn = comSys.openPopup("com::ProductList_p02.xfdl", "ProductList_p01", oArgs);
	
	if(Base.isEmpty(rtn)){
        return;
	}
	
	if(gbn == "itm0"){  // tabpage0 : 장기. 상품검색..         
        Tab00.tabpage1.Combo17.value = insuCode;   // 보험사코드
        Tab00.tabpage1.itemCode.value = rtn[0]; // 상품코드
        Tab00.tabpage1.itemNam.value = rtn[1]; // 상품명
       
        ds_conAll.setColumn(ds_conAll.rowposition,"보종코드",rtn[2]);
        ds_conAll.setColumn(ds_conAll.rowposition,"보종상세",rtn[4]);
        ds_conAll.setColumn(ds_conAll.rowposition,"상품종류",rtn[5]);
        Tab00.tabpage1.itemCode00.value = rtn[1];  // 대표상품명
        
        Tab00.tabpage1.strConNum.setFocus();
    }

    if( gbn=="itm1") {  // tabpage0 : 일반. 상품검색..         
        Tab00.tabpage2.Combo17.value = insuCode;   // 보험사코드
        Tab00.tabpage2.itemCode.value = rtn[0]; // 상품코드
        Tab00.tabpage2.itemNam.value = rtn[1]; // 상품명
        ds_conAll01.setColumn(ds_conAll01.rowposition,"보종코드",rtn[2]);
        ds_conAll01.setColumn(ds_conAll01.rowposition,"보종상세",rtn[4]);
        ds_conAll01.setColumn(ds_conAll01.rowposition,"상품종류",rtn[5]);
        Tab00.tabpage2.itemCode00.value = rtn[1];  // 대표상품명
        Tab00.tabpage2.strConNum.setFocus();
    }
}

function getList(){
    
   
    var TabGbn = comSys.transNullToEmpty(ds_conList.getColumn(ds_conList.rowposition,'계약구분'));    
    var StrConNum = ds_conList.getColumn(ds_conList.rowposition,'계약코드'); 
    var StrCrtNum = ds_conList.getColumn(ds_conList.rowposition,'증권번호'); 
    
    var MnuCD = edtMnuCD.value;
    
    
    //장기탭
    ds_conAll.clearData(); //계약상세
    ds_addMan.clearData(); //공유사원
    ds_payList.clearData(); //수납이력
    
    //일반탭
    ds_conAll01.clearData(); //계약상세
    ds_addMan01.clearData(); //공유사원
    ds_payList01.clearData(); //수납이력
    
    Tab00.tabpage1.str_org.text = ""; 	//생보장기탭 모집사원 조직 클리어
    Tab00.tabpage1.str_org00.text = ""; //생보장기탭 수금사원 조직 클리어
    Tab00.tabpage2.str_org.text = ""; 	//일반탭 모집사원 조직 클리어
    Tab00.tabpage2.str_org00.text = ""; //일반탭 수금사원 조직 클리어
    
     
    if (TabGbn =='보장' || TabGbn =='장기' || TabGbn =='저축' || TabGbn ==''){
        //Tab00.tabpage1.enable=true;
        ds_insureCode00.filter("");
        Tab00.tabpage1.str_org.text = "";
		Tab00.tabpage1.str_org00.text = "";
        
        Tab00.tabindex=0;  
        fnc_TabPage0(StrConNum,StrCrtNum,MnuCD);
        fnc_person_contract('기존','장기'); // 개인이 계약등록시..
    }  
      
    if (TabGbn =='일반'){
        Tab00.tabindex=1;
        fnc_TabPage1(StrConNum,StrCrtNum,MnuCD);
        fnc_person_contract('기존','일반'); // 개인이 계약등록시..
        }
        
    if (TabGbn =='자동차'){
       Tab00.tabindex=2;
       fnc_TabPage2(StrConNum,StrCrtNum,MnuCD);
       fnc_person_contract('기존','자동차'); // 개인이 계약등록시..
       }
     
     if (MnuCD =='03010101'  && gv_sawon_level != '전체'){
        Tab00.tabpage1.btn_sunap.enable=false;  // 수납관리
        Tab00.tabpage1.Button07.enable=false;   // 종피보험자      
        Tab00.tabpage1.btn_baeseo.enable=false; // 배서
        
        Tab00.tabpage2.btn_sunap.enable=false;       
        Tab00.tabpage2.btn_baeseo.enable=false;
     }
}

/**
 * 장기탭
*/
function fnc_TabPage0(StrConNum,StrCrtNum,MnuCD){  // TabPage0 : 생보, 장기.   
    ds_conAll01.clearData();
    ds_conAll02.clearData(); 

    // 보험사 초기화후 전체로 가져오는게 않됨..
    /*
    ds_insureCode00.clear;     
    Tab00.tabpage1.Combo17.init;
	ds_insureCode00.url = "DataURL::Jsp/Organization/select_sawonRelData.jsp?Gbn1=01&MncCode&cmpNam="+gv_DB; 	  
	ds_insureCode00.load(true,false);	      
	*/
	    
    Tab00.tabpage1.btn_save.text = "수정";
    
    Tab00.tabpage1.conNum.value = StrConNum;
    Tab00.tabpage1.sawonCode.value = ds_conList.getColumn(ds_conList.rowposition,'수금사원코드');
    Tab00.tabpage1.sawonCode2.value = ds_conList.getColumn(ds_conList.rowposition,'모집사원코드');
    var insuCode = ds_conList.getColumn(ds_conList.rowposition,'보험사코드'); 
    var crtNo    = ds_conList.getColumn(ds_conList.rowposition,'증권번호'); 
    
    /*
    ds_deposit_his.clearData();
    ds_deposit_his00.clearData(); // 일반 수납이력 clear
    ds_deposit_his.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=01&gbn1="+insuCode+"&gbn2="+StrCrtNum+"&cmpNam="+gv_DB;
	ds_deposit_his.load(true, false);
	*/
	
    var conGbn = ds_conList.getColumn(ds_conList.rowposition,'계약자구분');     
    if(conGbn  == "사업자") {
        Tab00.tabpage1.conJuminNo.mask = "@@@-@@-@@@@@";
        Tab00.tabpage1.stc_insureNum20.text = "사업자번호";
	}else {
		Tab00.tabpage1.conJuminNo.mask = "@@@@-@@-@@";
		Tab00.tabpage1.stc_insureNum20.text = "생년월일";
	}
	
	var conGbn2 = ds_conList.getColumn(ds_conList.rowposition,'피보험자구분');     
	if (conGbn2 == "사업자") {
			Tab00.tabpage1.conJuminNo00.mask = "@@@-@@-@@@@@";
			Tab00.tabpage1.stc_insureNum32.text = "사업자번호";
	}else { 
			Tab00.tabpage1.conJuminNo00.mask = "@@@@-@@-@@";
			Tab00.tabpage1.stc_insureNum32.text = "생년월일";
	} 
       
     
    Tab00.tabpage1.Button07.enable=true;   // 종피보험자추가버튼.
    Tab00.tabpage1.btn_sunap.enable=true;  // 수납관리버튼
    Tab00.tabpage1.btn_baeseo.enable=true; // 보험료변경버튼.
    
    Tab00.tabpage1.chk_conNcus.value = false;
    //btn_fndsawon.enable = false;
    Tab00.tabpage1.cmbConStat.enable=false;
    Tab00.tabpage1.Combo09.enable=false;
     
    Tab00.tabpage1.org_strConNum.value = ds_conList.getColumn(ds_conList.rowposition,'증권번호');  // 자동차 갱신시 증권번호 변경여부 체크.
     
    saName1 = ds_conList.getColumn(ds_conList.rowposition,'모집사원명');     
    saCode1 = ds_conList.getColumn(ds_conList.rowposition,'모집사원코드');  
    saName2 = ds_conList.getColumn(ds_conList.rowposition,'수금사원명');     
    saCode2 = ds_conList.getColumn(ds_conList.rowposition,'수금사원코드');  
    Tab00.tabpage1.Edit11.value = ds_conList.getColumn(ds_conList.rowposition,'상태변경일자'); 
    
    Tab00.tabpage1.str_org.text = ds_conList.getColumn(ds_conList.rowposition,'GA_조직명'); 
    Tab00.tabpage1.str_org00.text = ds_conList.getColumn(ds_conList.rowposition,'조직명'); 
	
	ds_conAll.clearData();
	ds_addMan.clearData();
	
	fsp_clear();
	fsp_addSearch(FV_FSP_ROOT+"contract:ContractRegF_sa_de_s",false); // 계약상세내용
	fsp_addSearch(FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_s",false); // 공유사원리스트
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , "ds_conAll=ds_output" // 계약상세내용
           +" ds_addMan=ds_shareList" // 공유사원리스트 // outDs
        , "conNum="+StrConNum // 계약코드
            +" crtNo="+crtNo // 증권번호
            +" insuCode="+insuCode // 보험사코드 // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "con_de_t00" // trId
    );
}

/**
 * 일반탭
*/
function fnc_TabPage1(StrConNum,StrCrtNum,MnuCD){  // TabPage1 : 일반.
    /*
    ds_conAll.clearData();
    ds_conAll02.clearData();
    ds_conAll01.url = "DataURL::Jsp/Contract/select_contract.jsp?Gbn1=01&MnuCD="+MnuCD+"&conNum="+StrConNum+"&cmpNam="+gv_DB;
	ds_conAll01.load(true, false);
	*/
	 
	 
    Tab00.tabpage2.Combo17.init;
    
    Tab00.tabpage2.btn_save.text = "수정";
    
    Tab00.tabpage2.conNum.value = StrConNum;
    Tab00.tabpage2.sawonCode.value = ds_conList.getColumn(ds_conList.rowposition,'수금사원코드');
    Tab00.tabpage2.sawonCode2.value = ds_conList.getColumn(ds_conList.rowposition,'모집사원코드');
    
    var conGbn = ds_conList.getColumn(ds_conList.rowposition,'계약자구분');   
    var insuCode = ds_conList.getColumn(ds_conList.rowposition,'보험사코드'); 
    var crtNo    = ds_conList.getColumn(ds_conList.rowposition,'증권번호'); 
    
    if(conGbn  == "사업자") {
	  Tab00.tabpage2.conJuminNo.mask = "@@@-@@-@@@@@";
	  Tab00.tabpage2.stc_insureNum20.text = "사업자번호";
	  Tab00.tabpage2.conJuminNo00.mask = "@@@-@@-@@@@@";
	  Tab00.tabpage2.stc_insureNum32.text = "사업자번호";   
	}else { 
		Tab00.tabpage2.conJuminNo.mask = "@@@@-@@-@@";
		Tab00.tabpage2.stc_insureNum20.text = "생년월일";
		Tab00.tabpage2.conJuminNo00.mask = "@@@@-@@-@@";
		Tab00.tabpage2.stc_insureNum32.text = "생년월일";
	} 

    Tab00.tabpage2.btn_sunap.enable=true;  // 수납관리버튼
    Tab00.tabpage2.btn_baeseo.enable=true; // 보험료변경버튼.
    
    Tab00.tabpage2.chk_conNcus.value = false;
    //btn_fndsawon.enable = false;
    Tab00.tabpage2.cmbConStat.enable=false;
    Tab00.tabpage2.Combo09.enable=false;

    saName1 = ds_conList.getColumn(ds_conList.rowposition,'모집사원명');     
    saCode1 = ds_conList.getColumn(ds_conList.rowposition,'모집사원코드');  
    saName2 = ds_conList.getColumn(ds_conList.rowposition,'수금사원명');     
    saCode2 = ds_conList.getColumn(ds_conList.rowposition,'수금사원코드');  
    Tab00.tabpage2.Edit11.value = ds_conList.getColumn(ds_conList.rowposition,'상태변경일자'); 
    
    ds_deposit_his00.clearData();
    ds_deposit_his.clearData(); // 장기수납이력 clear
    
    /*
    ds_deposit_his00.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=01&gbn1="+insuCode+"&gbn2="+StrCrtNum+"&cmpNam="+gv_DB;
	ds_deposit_his00.load(true, false);
	*/
	 
    Tab00.tabpage2.str_org.text    = ds_conList.getColumn(ds_conList.rowposition,'GA_조직명');  
    Tab00.tabpage2.str_org00.text    = ds_conList.getColumn(ds_conList.rowposition,'조직명'); 
	 
    ds_conAll01.clearData();
	ds_addMan01.clearData();
    
    fsp_clear();
	fsp_addSearch(FV_FSP_ROOT+"contract:ContractRegF_sa_de_s",false); // 계약상세내용
	fsp_addSearch(FV_FSP_ROOT+"contract:ContractRegF_sa_de_shareList_s",false); // 공유사원리스트
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , [
            "ds_conAll01=ds_output" // 계약상세내용
            ,"ds_addMan01=ds_shareList" // 공유사원리스트
        ].join(" ") // outDs
        , [
            "conNum="+StrConNum // 계약코드
            ,"crtNo="+crtNo // 증권번호
            ,"insuCode="+insuCode // 보험사코드
        ].join(" ") // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "con_de_t01" // trId
    );
    
}

/**
 * 수납이력 조회
 * @param insuCode 보험사코드
 * @param conNum 증권번호
*/
function fn_getPayList(gbn,insuCode,conNum){
    var ds = (gbn == "일반") ? ds_payList01 : ds_payList;
    
    ds.clearData();
    
    fsp_clear();
	fsp_addSearch(FV_FSP_ROOT+"contract:ContractReg_sa_payListF_s",false);
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , ds.name+"=ds_output" // outDs
        , [
            "보험사코드="+comSys.transNullToEmpty(insuCode)
            ,"증권번호="+comSys.transNullToEmpty(conNum)
        ].join(" ") // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "payList" // trId
    );
}

/**
 * 공유사원저장 - 장기탭
*/
function fnc_addMan(){
    // 율 100 넘는지 안넘는지 체크.. 
    var numYul=0;
    
    for(var i=0;i<ds_addMan.rowcount;i++){
        if(comSys.transNullToEmpty(ds_addMan.getColumn(i,"공유율")) == ""){
            alert("공유율을 입력해주세요.");
            return;
        }

        numYul = numYul + toNumber(ds_addMan.getColumn(i,"공유율"));	     
    } 
    
    if (numYul > 100){
        alert("       공유율이 100 이 넘습니다. 다시 입력하세요. !");
        return false;
    }

	if(confirm("       추가 된 계약사원 정보를 저장하시겠습니까?", "Question", "question") ) {
        if(Tab00.tabpage1.conNum.value == '' || Tab00.tabpage1.conNum.value=='0'){
            alert("       계약내용을 먼저 저장하신후, 계약사원을 추가하세요. !");
            return false;
        }
        
        fnc_saveData('01','');
    }	  
}

/**
 * 공유사원저장 - 일반탭
*/
function fnc_addMan2(){
    // 율 100 넘는지 안넘는지 체크.. 
    var numYul=0;

    for(var i=0;i<ds_addMan01.rowcount;i++){
        if(comSys.transNullToEmpty(ds_addMan01.getColumn(i,"공유율")) == ""){
            alert("공유율을 입력해주세요.");
            return;
        }
        
        numYul = numYul + toNumber(ds_addMan01.getColumn(i,"공유율"));	     
    }
    
    if (numYul > 100){
        alert("       공유율이 100 이 넘습니다. 다시 입력하세요. !");
        return false;
    }

	if(confirm("       추가 된 공유계약사원(일반) 정보를 저장하시겠습니까?", "Question", "question") ) {
        if(Tab00.tabpage2.conNum.value == '' || Tab00.tabpage2.conNum.value=='0'){
            alert("       계약내용을 먼저 저장하신후, 계약사원을 추가하세요. !");
            return false;
        }
	  
        fnc_saveData('0101','');
    }	  
}

/**
 * 계약상태 변경
 * @param strGbn 변경구분
 * @param strConNum 계약코드
 * @param strConCode 증권번호
 * @param strChgdate 변경일자
 * @param strcmbConStat 계약상태
 * @param strcmbConStatDtl 계약상태상세
 * @param strConInsurance 제휴사
*/
function fnc_changConStat(strGbn,strConNum,strConCode,strChgdate,strcmbConStat,strcmbConStatDtl,strConInsurance){
	if(strConNum == '') {
	   alert("      계약코드에 문제가 있습니다. 저장실패 ! ");
	   return false;
	}
	if(strConCode == '') {
	   alert("      증권번호에 문제가 있습니다. 저장실패 ! ");
	   return false;
	}
	if(strChgdate == '') {
	   alert("      계약변경일자를 선택하세요. ");
	   //Tab00.tabpage1.chgdate.setFocus();
	   return false;
	}
	if(!confirm("     계약상태를 변경 하시겠습니까?", "Question", "question") ){
        return;
	}

	ds_input_conState.clearData();
	ds_input_conState.addRow();
	ds_input_conState.setColumn(0,"계약코드",strConNum);
	ds_input_conState.setColumn(0,"제휴사",strConInsurance);
	ds_input_conState.setColumn(0,"증권번호",strConCode);
	ds_input_conState.setColumn(0,"시작일자",strChgdate);
	ds_input_conState.setColumn(0,"종료일자","");
	ds_input_conState.setColumn(0,"계약상태",strcmbConStat);
	ds_input_conState.setColumn(0,"변경구분",strGbn);
	ds_input_conState.setColumn(0,"비고","");
	ds_input_conState.setColumn(0,"계약상세상태",strcmbConStatDtl);
	
	fsp_clear();
    fsp_addSave(
        FV_FSP_ROOT+"contract:ContractRegF_sa_de_conState_ga_u"	// insert
        , FV_FSP_ROOT+"contract:ContractRegF_sa_de_conState_ga_u"	// update
        , ""	// delete
        , ""										// flag column 명
        , ""										// key sql id
        , 0											// key 증가 값
        , "" 
        , 0 
        , "N"										// 실행타입
    );
    
    // 서버 호출
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input=ds_input_conState:A" // inDs
        , "" // outDs
        , "" // args
        , "fn_afterSave" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "change_constat" // trId
    );
}

// // // // // function fn_insureCode_main(nw){
// // // // // 
// // // // //            ds_insureCode.url = "DataURL::Jsp/Organization/select_sawonRelData.jsp?Gbn1=91&Gbn2="+nw+"&cmpNam="+gv_DB; 
// // // // // 		   ds_insureCode.filter("결과3 =='"+nw+"'");
// // // // // 	       ds_insureCode.load(true, false); 
// // // // // 	       //cb_insure.index=0;
// // // // // 	       
// // // // // }

function fnc_calcYY(strDate,intYY){   // 만기일자 자동계산.
  
      var strVal = new String(strDate); 
      var strYY = strVal.substr(0,4);
      var strEdate = (toNumber(strYY)+toNumber(intYY))+strVal.substr(4,4);
      
      return strEdate;
  
}

/**
 * 수납관리 호출
*/
function fnc_openPopDeposit(strConCode,strInsuCode)
{	
	var aGbn = "";
	
	var oArgs = {
        a:"deposit"
        ,aVal:strConCode
        ,bVal:strInsuCode
    };
	   
    var sOption = "resizable=true";
    var rtn = comSys.openPopup("Contract::popDepositHisF_sa.xfdl", "popDepositHisF_sa", oArgs);
    
    if(Base.isEmpty(rtn)){
        return;
    }
}

/**
 * 배서팝업 호출
*/
function fnc_openPopBA(aGbn,strConCode,strInsuCode,intConAmt,intTranAmt,strConNo)
{	
    var oArgs = {
        a:aGbn
        ,aVal:strConCode
        ,bVal:strInsuCode
        ,cVal:intConAmt
        ,dVal:intTranAmt
        ,eVal:strConNo
    };
    
	var sOption = "resizable=true";
    var rtn = comSys.openPopup("Contract::ContractBAF.xfdl", aGbn, oArgs);
    
    if(Base.isEmpty(rtn)){
        return;
    }
}

var TestVar; //서버에서 넘겨주는 값을 받기 위해 폼변수를 생성한다.
function fnc_getConNum(sConNum, sInsuCode)
{
	transaction("Test", "DataURL::Jsp/BasicCode/select_return_value.jsp?gbn=71&strConNum="+sConNum+"&strInsuCode="+sInsuCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack01");
}

function fnc_getConNum_mega(sConNum, sInsuCode)
{
    transaction("Test", "DataURL::Jsp/BasicCode/select_return_value.jsp?gbn=70&strConNum="+sConNum+"&strInsuCode="+sInsuCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack01");
}

function fnc_getConNum2(sConNum, sInsuCode)
{
	transaction("Test", "DataURL::Jsp/BasicCode/select_return_value.jsp?gbn=71&strConNum="+sConNum+"&strInsuCode="+sInsuCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack02");
}

function fnc_getConNum_mega2(sConNum, sInsuCode)
{
	transaction("Test", "DataURL::Jsp/BasicCode/select_return_value.jsp?gbn=70&strConNum="+sConNum+"&strInsuCode="+sInsuCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack02");
}

function fnc_getConNum3(sConNum, sInsuCode)
{
	transaction("Test", "DataURL::Jsp/BasicCode/select_return_value.jsp?gbn=71&strConNum="+sConNum+"&strInsuCode="+sInsuCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack03");
}

function fnc_getConNum_mega3(sConNum, sInsuCode)
{
	transaction("Test", "DataURL::Jsp/BasicCode/select_return_value.jsp?gbn=70&strConNum="+sConNum+"&strInsuCode="+sInsuCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack03");
}

// 사원찾기 팝업
function fnc_openSawonList(nw,aVal,popNam){
	var oArgs = "";
	var sOption = "resizable=true";//,autosize=false,width=1200,height=900";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs,sOption);

	if(Base.isEmpty(rtn)) {
		return;
	}
	
	switch(aVal){
        case "f1" : // 계약사원검색시....장기생보.
            Tab00.tabpage1.sawonCode.value = rtn[0];  
            Tab00.tabpage1.find_sawonCode.value = rtn[0];  // 검색한 사원코드 
            Tab00.tabpage1.sawonName.value = rtn[1];
            Tab00.tabpage1.sawonCode.value = rtn[0];       // 검색한 사원코드
            Tab00.tabpage1.str_org.text = rtn[14];
            Tab00.tabpage1.str_org00.text = rtn[14];
            if(Tab00.tabpage1.btn_save.text=='저장'){
                Tab00.tabpage1.sawonName2.value = rtn[1];       // 관리(수금)사원
                Tab00.tabpage1.sawonCode2.value = rtn[0];       // 관리(수금)사원
            }
            break;
        case "f12" : // 계약사원검색시....일반.
            Tab00.tabpage2.sawonCode.value = rtn[0];  
            Tab00.tabpage2.find_sawonCode.value = rtn[0];  // 검색한 사원코드 
            Tab00.tabpage2.sawonName.value = rtn[1];
            Tab00.tabpage2.sawonCode.value = rtn[0];       // 검색한 사원코드
            Tab00.tabpage2.str_org.text = rtn[14];
            Tab00.tabpage2.str_org00.text = rtn[14];
            if(Tab00.tabpage2.btn_save.text=='저장'){
                Tab00.tabpage2.sawonName2.value = rtn[1];       // 관리(수금)사원
                Tab00.tabpage2.sawonCode2.value = rtn[0];       // 관리(수금)사원
            }
            break;
        case "f2" :  // 관리(수금)사원검색...
            Tab00.tabpage1.sawonName2.value = rtn[1];       // 관리(수금)사원
            Tab00.tabpage1.sawonCode2.value = rtn[0];       // 관리(수금)사원
            Tab00.tabpage1.str_org00.text = rtn[14];
            break;
        case "f22" :  // 일반 : 관리(수금)사원검색...
            Tab00.tabpage2.sawonName2.value = rtn[1];       // 관리(수금)사원
            Tab00.tabpage2.sawonCode2.value = rtn[0];       // 관리(수금)사원
            Tab00.tabpage2.str_org00.text = rtn[14];
            break;
        case "addman00" : // 공유사원 - 장기탭
            ds_addMan.addRow();    
            ds_addMan.setColumn(ds_addMan.rowposition,"계약코드",Tab00.tabpage1.conNum.value);
            ds_addMan.setColumn(ds_addMan.rowposition,"제휴사", Tab00.tabpage1.Combo17.value);    
            ds_addMan.setColumn(ds_addMan.rowposition,"증권번호",Tab00.tabpage1.strConNum.value);
            ds_addMan.setColumn(ds_addMan.rowposition,"사원코드",rtn[0]);
            ds_addMan.setColumn(ds_addMan.rowposition,"사원명",  rtn[1]);
            ds_addMan.setColumn(ds_addMan.rowposition,"등록자",  gv_EmpCode);
            Tab00.tabpage1.Grid00.setFocus(); 
			Tab00.tabpage1.Grid00.setCellPos(3);
			Tab00.tabpage1.Grid00.showEditor(true);
            break;
        case "addman01" : // 공유사원 - 일반탭
            ds_addMan01.addRow();    
            ds_addMan01.setColumn(ds_addMan01.rowposition,"계약코드",Tab00.tabpage2.conNum.value);
            ds_addMan01.setColumn(ds_addMan01.rowposition,"제휴사", Tab00.tabpage2.Combo17.value);    
            ds_addMan01.setColumn(ds_addMan01.rowposition,"증권번호",Tab00.tabpage2.strConNum.value);
            ds_addMan01.setColumn(ds_addMan01.rowposition,"사원코드",rtn[0]);
            ds_addMan01.setColumn(ds_addMan01.rowposition,"사원명",  rtn[1]);
            ds_addMan01.setColumn(ds_addMan01.rowposition,"등록자",  gv_EmpCode);
            Tab00.tabpage2.Grid00.setFocus(); 
			Tab00.tabpage2.Grid00.setCellPos(3);
			Tab00.tabpage2.Grid00.showEditor(true);
            break;
    } // End of switch
}

// // // // // function fnc_findSawon(sname,gbn)
// // // // // {
// // // // //    if (gv_sawon_level =="전체"){
// // // // //            gv_bonbu_code1='';
// // // // // 		   gv_jisa_code1='';
// // // // //            gv_jijum_code1='';
// // // // //            gv_team_code1='';
// // // // // 	}
// // // // // 	if (gv_sawon_level =="사업단스텝" || gv_sawon_level =="사업단"){ 
// // // // // 		   gv_jisa_code1='';
// // // // //            gv_jijum_code1='';
// // // // //            gv_team_code1='';
// // // // // 	}
// // // // // 	if (gv_sawon_level =="본부스텝" || gv_sawon_level =="본부"){ 		   
// // // // //            gv_jijum_code1='';
// // // // //            gv_team_code1='';
// // // // // 	}
// // // // // 	if (gv_sawon_level =="지점스텝" || gv_sawon_level =="지점"){ 	 
// // // // //            gv_team_code1='';
// // // // // 	}
// // // // //     // 권한, 지사코드, 지점코드, 팀코드 넘겨서, 권한별로 사원가져오는거 막기.
// // // // // 	var strURL = "DataURL::Jsp/Organization/fnd_sawon.jsp?gbn=01"+
// // // // // 	                   "&find1="+sname+
// // // // // 	                   "&gv_level="+gv_sawon_level+
// // // // // 	                   "&gv_bonbu_code="+gv_bonbu_code1+
// // // // // 	                   "&gv_jisa_code="+gv_jisa_code1+
// // // // // 	                   "&gv_jijum_code="+gv_jijum_code1+
// // // // // 	                   "&gv_team_code="+gv_team_code1+
// // // // // 	                   "&cmpNam="+gv_DB;
// // // // // 	ds_sawonInfo.url = strURL;                   
// // // // // 	ds_sawonInfo.load(true, false);  
// // // // // 	lv_gbn = gbn;
// // // // // 	
// // // // // }

function fnc_get_sawoninfo(){
 
   if(lv_gbn=='10'){
	Tab00.tabpage1.sawonCode.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	Tab00.tabpage1.sawonName.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	Tab00.tabpage1.str_org.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	// 수금사원도 동일하게 기본적으로 넣어준다.
	Tab00.tabpage1.sawonCode2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	Tab00.tabpage1.sawonName2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	Tab00.tabpage1.str_org00.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	Tab00.tabpage1.custNam.setFocus();
	}
	if(lv_gbn=='11'){ 
	// 수금사원 
	Tab00.tabpage1.sawonCode2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	Tab00.tabpage1.sawonName2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	Tab00.tabpage1.str_org00.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	Tab00.tabpage1.custNam.setFocus();
	}
	if(lv_gbn=='20'){
	Tab00.tabpage2.sawonCode.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	Tab00.tabpage2.sawonName.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	Tab00.tabpage2.str_org.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	// 수금사원도 동일하게 기본적으로 넣어준다.
	Tab00.tabpage2.sawonCode2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	Tab00.tabpage2.sawonName2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	Tab00.tabpage2.str_org00.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	Tab00.tabpage2.custNam.setFocus();
	}
	if(lv_gbn=='21'){ 
	// 수금사원 
	Tab00.tabpage2.sawonCode2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	Tab00.tabpage2.sawonName2.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	Tab00.tabpage2.str_org00.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	Tab00.tabpage2.custNam.setFocus();
	}
	Div01.visible=false;
}

function fnc_person_contract(nw,dw){
    // 개인일때는 수금,계약사원 변경 못하게.
    if(gv_sawon_level=='99' && dw =='장기'){  // 장기...
        if(nw == '신규'){
            Tab00.tabpage1.btn_fndsawon.enable=false;
            Tab00.tabpage1.Button05.enable=false;    
            Tab00.tabpage1.sawonCode.value = gv_EmpCode;
            Tab00.tabpage1.sawonCode2.value= gv_EmpCode;
            Tab00.tabpage1.sawonName.value = gv_EmpName;
            Tab00.tabpage1.sawonName2.value= gv_EmpName;
            Tab00.tabpage1.sawonName.enable=false;
            Tab00.tabpage1.sawonName2.enable=false;
        }
        
        if(nw == '기존'){
            Tab00.tabpage1.btn_fndsawon.enable=false;
            Tab00.tabpage1.Button05.enable=false;    
            Tab00.tabpage1.sawonName.enable=false;
            Tab00.tabpage1.sawonName2.enable=false;
        }
    }
    
    if(gv_sawon_level=='99' && dw =='일반'){  // 일반...
        if(nw == '신규'){
            Tab00.tabpage2.btn_fndsawon.enable=false;
            Tab00.tabpage2.Button05.enable=false;    
            Tab00.tabpage2.sawonCode.value = gv_EmpCode;
            Tab00.tabpage2.sawonCode2.value= gv_EmpCode;
            Tab00.tabpage2.sawonName.value = gv_EmpName;
            Tab00.tabpage2.sawonName2.value= gv_EmpName;
            Tab00.tabpage2.sawonName.enable=false;
            Tab00.tabpage2.sawonName2.enable=false;
        }
        
        if(nw == '기존'){
            Tab00.tabpage2.btn_fndsawon.enable=false;
            Tab00.tabpage2.Button05.enable=false;    
            Tab00.tabpage2.sawonName.enable=false;
            Tab00.tabpage2.sawonName2.enable=false;
        }
    }
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

// 조회조건 - 일자입력
// // // // // function fn_btn_setSearchDate(obj:Button,  e:ClickEventInfo){
// // // // //     switch(obj.name){
// // // // //         case "btn_today" : // 당일
// // // // //             div_search.sdate.value = today;
// // // // //             div_search.edate.value = today;
// // // // //             break;
// // // // //         case "btn_sday" : // 당월
// // // // //             div_search.sdate.value = sday;
// // // // //             div_search.edate.value = today;
// // // // //             break;
// // // // //         case "btn_lstm" : // 전월
// // // // //             div_search.sdate.value = lstMonth.substr(0,6)+"01";
// // // // //             div_search.edate.value = lstMonthDay;
// // // // //             break;
// // // // //         case "btn_allDay" : // 전체
// // // // //             div_search.sdate.value = "19000101";
// // // // //             div_search.edate.value = "99991231";
// // // // //             break;
// // // // //     } // End of switch
// // // // // }

function btn_new_onclick(obj:Button,  e:ClickEventInfo)
{
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	
    // // // // //fn_insureCode(0,'생보');
    
    gv_NewCon = 'Y';  // 신규계약등록...
    
    // 납입보험료, 환산보험료.
    Tab00.tabpage1.MaskEdit07.enable=true;
	Tab00.tabpage1.MaskEdit06.enable=true;
	
	Tab00.tabpage1.Button07.enable=true;   // 종피보험자추가버튼.
		
    Tab00.tabpage1.btn_save.text = "저장";
    ds_conAll.clearData();
    ds_conAll.addRow();
    Tab00.tabpage1.sawonName.value  = ""; //saName1;  // 계약사원
    Tab00.tabpage1.sawonCode.value  = ""; //saCode1;
    Tab00.tabpage1.sawonName2.value = ""; //saName2;  // 수금사원.
    Tab00.tabpage1.sawonCode2.value = ""; //saCode2; 
    Tab00.tabpage1.str_org.text = "";
    Tab00.tabpage1.str_org00.text = "";
     
    Tab00.tabpage1.sawonName.setFocus();
     
    Tab00.tabpage1.chk_conNcus.value=false; 
		
	Tab00.tabpage1.conManGbn.index=0;
	Tab00.tabpage1.conManGbn00.index=0;
	ds_addMan.clearData();
	
	Tab00.tabpage1.Combo20.index=0;
	Tab00.tabpage1.Combo19.index=0;
	Tab00.tabpage1.Combo21.index=0;
    Tab00.tabpage1.strDate1.value = today;
    Tab00.tabpage1.cmbSujum.index=0;
    Tab00.tabpage1.strDate2.index=0;
    
    Tab00.tabpage1.strDate3.value = today;
    Tab00.tabpage1.start_date.value = today;
    
    Tab00.tabpage1.cmbRef.index=-1;
    Tab00.tabpage1.Combo21.index = 0;
    Tab00.tabpage1.cmbSujum.index=0;
    Tab00.tabpage1.cmbConStat.enable=true;   // 계약상태
    Tab00.tabpage1.Combo09.enable=true;      // 계약상세상태 
    
    Tab00.tabpage1.Radio00.index = 0; //보험사구분
    ds_insureCode00.filter("STR_RELATION2 == 'L'");	//생보만 필터
	ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR100" ));
    //fds_Constat_dtl.filter("STR_RELATION2 == 'C01'"); // 걔약상태상세 필터 - 정상건만
    
    ds_conAll.setColumn(ds_conAll.rowposition, "계약상태", "C01");
    ds_conAll.setColumn(ds_conAll.rowposition, "계약상세상태", "01");
    ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
    
    Tab00.tabpage1.pay_cnt.value = 1;
    
	var str_yymm = today.substring(0,6); 
	 
	Tab00.tabpage1.msk_yymm.value = str_yymm;
	Tab00.tabpage1.msk_ymd.value  = today;
	
    ds_deposit_his00.clearData(); // 수납이력 clear
    
    ds_conAll.setColumn(ds_conAll.rowposition,"계약구분","장기"); // 2019.02.10 기준, 장기 고정
    
    fnc_person_contract('신규','장기');
}

/**
 * 계약상세정보 데이터셋 rowposition 변경 시
*/
function fn_ds_conDe_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var contState = comSys.transNullToEmpty(obj.getColumn(obj.rowposition,"계약상태"));
	
    switch(obj.name){
        case "ds_conAll" : // 장기탭
			
			if (contState == "C01") { // 정상
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
			} else if (contState == "C02") { // 청약철회
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C02);
			} else if (contState == "C04") { // 반송
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C04);
			} else if (contState == "C05") { // 해지
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C05);
			} else if (contState == "C07") { // 실효
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C07);
			} else if (contState == "C08") { // 해약
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C08);
			} else if (contState == "C10") { // 휴먼
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C10);
			} else {
				ds_ConStat_dtl.clearData();
				ds_conAll.setColumn(ds_conAll.rowposition, "계약상세상태", "");
			}
            
            fn_getPayList("장기",obj.getColumn(e.row,"보험사코드"),obj.getColumn(e.row,"증권번호")); // 수납이력 조회
            break;
        case "ds_conAll01" : // 일반탭
			
			if (contState == "C01") { // 정상
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
			} else if (contState == "C02") { // 청약철회
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C02);
			} else if (contState == "C04") { // 반송
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C04);
			} else if (contState == "C05") { // 해지
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C05);
			} else if (contState == "C07") { // 실효
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C07);
			} else if (contState == "C08") { // 해약
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C08);
			} else if (contState == "C10") { // 휴먼
				ds_ConStat_dtl.copyData(ds_Constat_dtl_C10);
			} else {
				ds_ConStat_dtl.clearData();
				ds_conAll01.setColumn(ds_conAll.rowposition, "계약상세상태", "");
			}
			
            fn_getPayList("일반",obj.getColumn(e.row,"보험사코드"),obj.getColumn(e.row,"증권번호")); // 수납이력 조회
            break;
    } // End of switch
}

/**
 * 계약상세정보 데이터셋 데이터 변경 시 
*/
function fn_ds_conDe_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{
	var contState = comSys.transNullToEmpty(obj.getColumn(obj.rowposition,"계약상태"));
	//trace("obj.name == "+obj.name);
    // 장기탭
    if(obj.name == "ds_conAll"){
        switch(e.columnid){
            case "계약상태" : 
            
				if (contState == "C01") { // 정상
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
				} else if (contState == "C02") { // 청약철회
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C02);
				} else if (contState == "C04") { // 반송
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C04);
				} else if (contState == "C05") { // 해지
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C05);
				} else if (contState == "C07") { // 실효
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C07);
				} else if (contState == "C08") { // 해약
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C08);
				} else if (contState == "C10") { // 휴먼
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C10);
				} else {
					ds_ConStat_dtl.clearData();
					ds_conAll.setColumn(ds_conAll.rowposition, "계약상세상태", "");
				}
				break;
        } // End of switch
    } // End of if
    
    // 일반탭
    if(obj.name == "ds_conAll01"){
        switch(e.columnid){
            case "계약상태" : 
            
				if (contState == "C01") { // 정상
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
				} else if (contState == "C02") { // 청약철회
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C02);
				} else if (contState == "C04") { // 반송
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C04);
				} else if (contState == "C05") { // 해지
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C05);
				} else if (contState == "C07") { // 실효
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C07);
				} else if (contState == "C08") { // 해약
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C08);
				} else if (contState == "C10") { // 휴먼
					ds_ConStat_dtl.copyData(ds_Constat_dtl_C10);
				} else {
					ds_ConStat_dtl.clearData();
					ds_conAll01.setColumn(ds_conAll01.rowposition, "계약상세상태", "");
				}
				break;
        } // End of switch
    } // End of if
}

/**
 * 수납내역팝업
*/
function fn_btn_depositPop_onclick(obj:Button,  e:ClickEventInfo)
{
	var p = {
        pv_insuCode : "" // 보험사코드
        ,pv_conNum : "" // 증권번호
    };
    
    switch(obj.name){
        case "btn_depositPop" : // 장기 탭
            p.pv_insuCode = comSys.transNullToEmpty(ds_conAll.getColumn(ds_conAll.rowposition,"보험사코드"))
            p.pv_conNum = comSys.transNullToEmpty(ds_conAll.getColumn(ds_conAll.rowposition,"증권번호"))
            break;
        case "btn_depositPop2" : // 일반 탭
            p.pv_insuCode = comSys.transNullToEmpty(ds_conAll01.getColumn(ds_conAll01.rowposition,"보험사코드"))
            p.pv_conNum = comSys.transNullToEmpty(ds_conAll01.getColumn(ds_conAll01.rowposition,"증권번호"))
            break;
        default :
            break;
    }
    
	var sOption = "resizable=true";//,autosize=false,width=1200,height=900";
	
	var rtn = comSys.openPopup("Contract::ContractReg_sa_payListF.xfdl", "payList", p, sOption);

	if(Base.isEmpty(rtn)) {
		return;
	}
}

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function btn_fndsawon_onclick(obj:Button,  e:ClickEventInfo)
{  
    var nw = comSys.transNullToEmpty(Tab00.tabpage1.sawonName.value);    
    fnc_openSawonList(nw,'f1','fnd_sawonCon');
    
}

// 생보, 장기 - 계약자 집주소 찾기
function Button01_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_openPopAddr("addr001", ds_conAll, "계약자우편번호", "계약자집주소", "Popaddr001");
}

// 생보, 장기 - 피보험자 주소 찾기
function Button02_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_openPopAddr("addr002", ds_conAll, "피보험자우편번호", "피보험자집주소", "Popaddr002");
}

function Button04_onclick(obj:Button,  e:ClickEventInfo)  // 피보험자 정보.
{
	fnc_openPopCust(Tab00.tabpage1.custNam00.value,'cust002','cust002');
}
function Button06_onclick(obj:Button,  e:ClickEventInfo)  // 피계약자 직장주소
{
	var arrRect  = fn_getScreenCenterXY(500, 480);
	var objNew = new ChildFrame();	
	// objNew.style.set_overlaycolor("#ff000039");
	objNew.init("Popaddr004", arrRect[0], arrRect[1], arrRect[0] + 200, arrRect[1] + 180, "Common::popAddrSearchF.xfdl"); 
    objRtnPopup = objNew.showModeless(this.getOwnerFrame(), {a:'addr004'});	
}

function Button03_onclick(obj:Button,  e:ClickEventInfo)  // 고객조회..
{
   fnc_openPopCust(Tab00.tabpage1.custNam.value,'cust001','cust001'); 
}

// // // // // function Tab00_tabpage1_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
// // // // // {
// // // // // 
// // // // //    var rdoVal = obj.value; 
// // // // //    
// // // // // 	 // 03:보험사코드 
// // // // //     fn_insureCode(0,rdoVal);
// // // // // }

function Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabpage1.Combo17.text == ''){
		alert("      보험사 구분을 선택하세요!");
		Tab00.tabpage1.Radio00.setFocus();
		return false;
	}
   
	if(Tab00.tabpage1.Combo17.text == ''){
		alert("      보험사를 선택하세요!");
		Tab00.tabpage1.Combo17.setFocus();
		return false;
	}  
   var insuCode = Tab00.tabpage1.Combo17.value; // 팝업창에 값올리기..1
   var insuName = Tab00.tabpage1.Combo17.text; // 팝업창에 값올리기..1
   fnc_openPopItem("itm0",insuCode,insuName,"","상품명");
}

function btn_save_onclick(obj:Button,  e:ClickEventInfo){

    //var ConDate = comSys.transNullToEmpty(Tab00.tabpage1.strDate3.value); // 계약일자.
    
    fnc_commonSave("save");  // 장기,생보 저장
}

function Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
   //getList();
}

function btn_select_onclick(obj:Button,  e:ClickEventInfo)
{
	// 기본 계약리스트 가져오기.. 
	fnc_getConmst(div_search.cp_periodCal.getData()[0],div_search.cp_periodCal.getData()[1],edtMnuCD.value);
}

function chk_conNcus_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == true) {
	   Tab00.tabpage1.conManGbn00.value = Tab00.tabpage1.conManGbn.value;
	   Tab00.tabpage1.custNam00.value = Tab00.tabpage1.custNam.value;
	   Tab00.tabpage1.conJuminNo00.value = Tab00.tabpage1.conJuminNo.value;
	   Tab00.tabpage1.MaskEdit08.value = Tab00.tabpage1.MaskEdit05.value;
	   Tab00.tabpage1.addrCode002.value = Tab00.tabpage1.addrCode001.value;
	   Tab00.tabpage1.addr002.value = Tab00.tabpage1.addr001.value;
	   Tab00.tabpage1.Edit06.value   = Tab00.tabpage1.Edit02.value;   
	   //addrCode004.value = addrCode003.value;
	  // addr004.value = addr003.value;
	   //Edit18.value  = Edit04.value;
	    Tab00.tabpage1.Edit08.value  = Tab00.tabpage1.Edit04.value;
	    Tab00.tabpage1.addr04.value = Tab00.tabpage1.addr03.value;
	 } 
	 else{
	   Tab00.tabpage1.conManGbn00.value = '';
	   Tab00.tabpage1.custNam00.value = '';
	   Tab00.tabpage1.conJuminNo00.value = '';
	   Tab00.tabpage1.MaskEdit08.value = '';
	   Tab00.tabpage1.addrCode002.value = '';
	   Tab00.tabpage1.addr002.value = '';
	   Tab00.tabpage1.Edit06.value   = ''; 
	   Tab00.tabpage1.Edit08.value  = '';
	   Tab00.tabpage1.addr04.value = '';
	   //addrCode004.value = '';
	  // addr004.value = '';
	  // Edit18.value  = '';
	  // Tab00.tabpage1.Edit07.value  = '';
	   //Tab00.tabpage1.Combo14.value = '';
	 }
	
}
 

function Tab00_tabpage2_btn_fndsawon00_onclick(obj:Button,  e:ClickEventInfo)
{	
	var arrRect  = fn_getScreenCenterXY(500, 480);
	var objNew = new ChildFrame();	 
	objNew.init("add_sawonCon", arrRect[0], arrRect[1], arrRect[0] + 200, arrRect[1] + 180, "Common::popSawonListF.xfdl");	
    objRtnPopup = objNew.showModeless("add_sawonCon",this.getOwnerFrame(), {a:'add_sawonCon',b:Tab00.tabpage4.addMan_name.value});	
    
       
}

function Tab00_tabpage2_addMan_new_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabpage2.strConNum.text == "" ){
	   alert("     증권번호를 먼저 입력하세요 !");
	   return false;
	}
	if(Tab00.tabpage2.conNum.text == "" ){
	   alert("     계약을 먼저 선택 하신후 추가하세요 !");
	   return false;
	}
	
    fnc_openSawonList("",'addman01','fnd_sawonCon');
}

function Tab00_tabpage2_btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	//ds_addMan.deleteRow(ds_addMan.rowposition);
	var ConDate = comSys.transNullToEmpty(Tab00.tabpage2.strDate3.value); // 계약일자.
	fnc_commonSave("del_01"); 
}

function Tab00_tabpage1_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
    var nw = comSys.transNullToEmpty(Tab00.tabpage1.sawonName2.value);    
    fnc_openSawonList(nw,'f2','fnd_sawonCon2');    
	 
}

function btn_dwnExcel_onclick(obj:Button,  e:ClickEventInfo)
{
    if (ds_conList.rowcount > 50000 ){	    
	   gfn_excel_down_csv("계약등록_리스트("+today+")",ds_conList);
	} else {	   
	  gfn_excel_down_form("계약등록_리스트("+today+")",Grid00);
	}
} 

function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{

	 
	   // 계약사원 추가시 공용코드에서 가져오기.
	  // ds_addMan_gbn.url = "DataURL::Jsp/Contract/select_contract.jsp?Gbn1=02&cmpNam="+gv_DB;
      // ds_addMan_gbn.load(true, false);	
       
// // // // //        if(e.postindex==2)  // 자동차선택시.  손보만 가져오게..
// // // // //        {
// // // // //          // fn_insureCode(e.postindex,'손보');
// // // // //        }
       
	//}
	//else {
	//   if(e.postindex == 1) {
	//      return false;
	//   }
	
	//}
}

function Tab00_tabpage1_strDate2_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.MaskEdit07.setFocus();
}

// 장기탭 - 계약상태 변경
function Tab00_tabpage1_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
       var strConNum		= Tab00.tabpage1.conNum.value;        // 계약코드
       var strConInsurance	= Tab00.tabpage1.Combo17.value; 	  // 제휴사
	   var strConCode		= Tab00.tabpage1.strConNum.text;      // 증권번호	   
	   var strChgdate		= Tab00.tabpage1.chgdate.value;       // 시작일자(변경일자)
	   var strcmbConStat	= Tab00.tabpage1.cmbConStat.value;    // 계약상태
	   var strcmbConStatDtl = comSys.transNullToEmpty(Tab00.tabpage1.Combo09.value);    // 계약상세상태
	   var strGbn        = '수기수정';                         // 변경구분
	   var orgChgDate = Tab00.tabpage1.Edit11.value;  // 상태변경일 org
	   if (strChgdate < orgChgDate ){
	       alert("    계약상태변경일자는 기존 상태변경일자 이후 여야 합니다 !");
	       return false;
	   }
	   
	   fnc_changConStat(strGbn,strConNum,strConCode,strChgdate,strcmbConStat,strcmbConStatDtl,strConInsurance)
}
 
function Tab00_tabpage1_chk_state_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value==true){
	  Tab00.tabpage1.cmbConStat.enable=true;
	  Tab00.tabpage1.Button01.enable  =true;
	  Tab00.tabpage1.chgdate.enable=true;
	  Tab00.tabpage1.Combo09.enable=true;
	}
	if(obj.value==false){
	  Tab00.tabpage1.cmbConStat.enable=false;
	  Tab00.tabpage1.Button01.enable  =false;
	  Tab00.tabpage1.chgdate.enable=false;
	  Tab00.tabpage1.Combo09.enable=false;
	}
}
 

function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
    var rdoVal = obj.value;  
    // // // // //fn_insureCode_main(rdoVal);
}

function ds_insureCode00_onload(obj:Dataset, e:DSLoadEventInfo)
{
	//cmbInsure.index=0;
}

var value='';
function Tab00_tabpage1_strDate2_ontextchanged(obj:Combo, e:TextChangedEventInfo)
{
	value = e.posttext;
}
  
function custNam_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
	   fnc_openPopCust(obj.value);
	  // conJuminNo.setFocus();
	}
}

function Tab00_tabpage1_Edit10_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
	   //Tab00.tabpage1.edate.value = fnc_calcYY(Tab00.tabpage1.strDate3.value,Tab00.tabpage1.Edit10.value);
	   //Tab00.tabpage1.Combo20.setFocus();
	   gf_getNextComponent(obj);
	}
}

function Tab00_tabpage1_strDate3_onchanged(obj:Calendar, e:ChangeEventInfo)
{
	 //Tab00.tabpage1.edate.value = fnc_calcYY(Tab00.tabpage1.strDate3.value,Tab00.tabpage1.Edit10.value);
	 Tab00.tabpage1.Combo21.setFocus();
}

function CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == true) {  
	
	   Tab00.tabpage1.addrCode002.value = Tab00.tabpage1.addrCode001.value;
	   Tab00.tabpage1.addr002.value = Tab00.tabpage1.addr001.value;
	   Tab00.tabpage1.Edit06.value   = Tab00.tabpage1.Edit02.value;   
	 } 
	 else{  
	   Tab00.tabpage1.addrCode002.value = '';
	   Tab00.tabpage1.addr002.value = '';
	   Tab00.tabpage1.Edit06.value   = '';   
	 }
}


function conManGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
  if (obj.value == "사업자") {
	Tab00.tabpage1.conJuminNo.mask = "@@@-@@-@@@@@";
	Tab00.tabpage1.stc_insureNum20.text = "사업자번호";
	}
   else {
    	if (gv_DB == 'koinsfn'){  // 생년월일을 주민등록번호로...       
        Static03.text = '주민번호';
        conJuminNo.mask = "@@@@@@-@@@@@@@"; 
        //trace(Static03.text);
       } else { 	
		Tab00.tabpage1.conJuminNo.mask = "@@@@-@@-@@";
		Tab00.tabpage1.stc_insureNum20.text = "생년월일";
	   }
   } 
   Tab00.tabpage1.custNam.setFocus();
}

function conManGbn00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
 
	if (obj.value == "사업자") {
	Tab00.tabpage1.conJuminNo00.mask = "@@@-@@-@@@@@";
	Tab00.tabpage1.stc_insureNum32.text = "사업자번호";
	}
   else { 
   	if (gv_DB == 'koinsfn'){  // 생년월일을 주민등록번호로...       
        Static17.text = '주민번호';
        conJuminNo00.mask = "@@@@@@-@@@@@@@";  
       } else { 	
		Tab00.tabpage1.conJuminNo00.mask = "@@@@-@@-@@";
		Tab00.tabpage1.stc_insureNum32.text = "생년월일";
	   }
   } 
   Tab00.tabpage1.custNam00.setFocus();
    
}

function Grid00_onheaddblclick(obj:Grid, e:GridClickEventInfo)
{
		//gf_GridSort(obj,e);
} 



function Tab00_tabpage1_Combo20_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	//Tab00.tabpage1.edate.value = fnc_calcYY(Tab00.tabpage1.strDate3.value,Tab00.tabpage1.Edit10.value);
	Tab00.tabpage1.edt_period.setFocus();
}

function Tab00_tabpage1_edt_period_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
	   Tab00.tabpage1.Combo19.setFocus();
	}
}

function Tab00_tabpage1_Combo19_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.strDate1.setFocus();
}

function Tab00_tabpage1_Combo21_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.pay_cnt.setFocus();
}

function Tab00_tabpage1_cmbSujum_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.strDate2.setFocus();
}

function Tab00_tabpage1_cmbRef_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.Edit01.setFocus();
}

function Tab00_tabpage1_MaskEdit07_onkeydown(obj:MaskEdit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
	   Tab00.tabpage1.MaskEdit06.setFocus();
	   
	}
}

function Tab00_tabpage1_Combo17_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.itemNam.setFocus();
	Tab00.tabpage1.strConNum.value = '';
}

function Tab00_tabpage1_itemNam_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13 && obj.text == "")
	{	  
	   // fnc_openPopItem();
	  // conJuminNo.setFocus();
	}
}

function Tab00_tabpage1_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.Edit10.setFocus();
}

function Tab00_tabpage1_Edit00_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
	  btn_save.setFocus();
	 
	}
}

function Grid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	//gf_GridSort(obj,e);
}

function edtFind_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13) fn_search();
}

function cmbFnd_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	div_search.edtFind.setFocus();
	div_search.edtFind.value = "";
}

function Tab00_tabpage1_Combo02_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.Edit06.setFocus();
}

function custNam00_onkeydown(obj:Edit, e:KeyEventInfo)
{
  if (e.keycode == 13)
	{
	   fnc_openPopCust2(obj.value);
	  // conJuminNo.setFocus();
	}
}

function Tab00_tabpage1_Combo03_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.MaskEdit01.setFocus();
}

function Tab00_tabpage1_Combo05_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	//Tab00.tabpage1.Combo06.setFocus();
}

function Tab00_tabpage1_Combo06_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	//Tab00.tabpage1.Combo08.setFocus();
}

function Tab00_tabpage1_Combo08_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	//Tab00.tabpage1.Combo10.setFocus();
}

function Tab00_tabpage1_Combo04_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	//Tab00.tabpage1.Combo07.setFocus();
}

function Tab00_tabpage1_Combo07_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.Combo11.setFocus();
}

function Tab00_tabpage1_Combo11_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage1.Edit03.setFocus();
}

function ds_insureCode01_onload(obj:Dataset, e:DSLoadEventInfo)
{
	div_search.cmbInsure.index=0;
}

function btn_new00_onclick(obj:Button,  e:ClickEventInfo)
{
	Radio00.index=-1;
	cmbInsure.index=0;
	chkNewCon.value=false;
	cb_status.index=0;
	rdoInsuType.index=0;
	cmbFnd.index=0;
	edtFind.value='';
	div_search.cp_periodCal.getData()[0] = sday;
    div_search.cp_periodCal.getData()[1] = today;
    chkMonth.index=0;
    
    //cb_Bonbu.index=0;
	//cb_Jisa.index=0;
	//ds_Jisa.clearData();
	//cb_Jijum.index=0;
	//ds_Jijum.clearData();
	//cb_Team.index=0;
	//ds_Team.clearData(); 
}
 
function Tab00_tabpage1_btn_sunap_onclick(obj:Button,  e:ClickEventInfo)
{
    var nInsuNo = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value);

	if(nInsuNo==''){
		alert("      기본입력 사항이 입력 안되었습니다.!(증권번호) ");
		return false;
	}
	var strConCode  = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value); // 팝업창에 값올리기..1 // 증번
	var strInsuCode = comSys.transNullToEmpty(Tab00.tabpage1.Combo17.value);  // 2                     // 보험사
	
	fnc_openPopDeposit(strConCode,strInsuCode);
}

// 장기탭 - 배서
function Tab00_tabpage1_btn_baeseo_onclick(obj:Button,  e:ClickEventInfo)
{
	var nInsuNo = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value);
	
	var strConCode  = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value); // 팝업창에 값올리기..1 // 증번
	var strInsuCode = comSys.transNullToEmpty(Tab00.tabpage1.Combo17.value);  // 2                     // 보험사
	var intConAmt   = comSys.transNullToEmpty(Tab00.tabpage1.MaskEdit07.value); // 3 cVal : 납입보험료
	var intTranAmt   = comSys.transNullToEmpty(Tab00.tabpage1.MaskEdit06.value); // 4 dVal : 환산
	var strConNo    = comSys.transNullToEmpty(Tab00.tabpage1.conNum.value); // 계약코드.
    var MnuCD = edtMnuCD.value;
    
    
	if(nInsuNo==''){
		alert("      기본입력 사항이 입력 안되었습니다.!(증권번호) ");
		return false;
	}
    else fnc_openPopBA('BA',strConCode,strInsuCode,intConAmt,intTranAmt,strConNo);
}

function Tab00_tabpage1_strConNum_canchange(obj:Edit,  e:ChangeEventInfo)
{   // 증권번호 중복체크...
    var sConNum   = comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value);  //증권번호
    var sInsuCode = comSys.transNullToEmpty(Tab00.tabpage1.Combo17.value);    //보험사	
    var MnuCD = edtMnuCD.value;
    
    if (MnuCD =='03010101') fnc_getConNum(sConNum, sInsuCode);       // 보험사계약 증번중복 체크
    if (MnuCD =='03010201') fnc_getConNum_mega(sConNum, sInsuCode);  // 메가계약 증번중복 체크
}

//-------------------------------------------------------------------------------------------------------
function Tab00_tabpage1_Button07_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=true;
	Div00.position.left = 568;
	Div00.position.top  = 362;	
	Div00.position.width = 454;
	Div00.position.height = 175;
}

function Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=false;
}

function Tab00_tabpage2_btn_new_onclick(obj:Button,  e:ClickEventInfo)
{
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	
	gv_NewCon1 = 'Y';  // 신규계약등록...
    
    // 납입보험료, 환산보험료.
    Tab00.tabpage2.MaskEdit07.enable=true;
		
    Tab00.tabpage2.btn_save.text = "저장";
    ds_conAll01.clearData();
    ds_conAll01.addRow();
    
    ds_deposit_his00.clearData(); // 수납이력 clear
    
    //btn_fndsawon.enable=true;
    Tab00.tabpage2.sawonName.value  = "";//saName1;  // 계약사원
    Tab00.tabpage2.sawonCode.value  = "";//saCode1;
    Tab00.tabpage2.sawonName2.value = "";//saName2;  // 수금사원.
    Tab00.tabpage2.sawonCode2.value = "";//saCode2;
    Tab00.tabpage2.str_org.text = "";
    Tab00.tabpage2.str_org00.text = "";
     
    Tab00.tabpage2.sawonName.setFocus();
     
	Tab00.tabpage2.chk_conNcus.value=false; 
		
	Tab00.tabpage2.conManGbn.index=0;
	Tab00.tabpage2.conManGbn00.index=0;
	//Tab00.tabpage1.insuName.value = '';
	ds_addMan.clearData();
	
	//Tab00.tabpage2.Combo20.index=0;
	//Tab00.tabpage2.Combo19.index=0;
	Tab00.tabpage2.Combo21.index=0;
    Tab00.tabpage2.strDate1.value = today;
    Tab00.tabpage2.cmbSujum.index=0;
    Tab00.tabpage2.strDate2.index=0;
    
    Tab00.tabpage2.strDate3.value = today;
    Tab00.tabpage2.start_date.value = today;
     
    
    Tab00.tabpage2.cmbRef.index=-1;
    //Tab00.tabpage2.Radio00.index=0;
    //sawonCode.value = find_sawonCode.text;
    Tab00.tabpage2.Combo21.index = 0;
    Tab00.tabpage2.cmbSujum.index=0;
    Tab00.tabpage2.cmbConStat.enable=true;   // 계약상태
    Tab00.tabpage2.Combo09.enable=true;      // 계약상세상태 
    Tab00.tabpage2.pay_cnt.value = 1;
    
    // // // // //fds_Constat_dtl01.filter("STR_RELATION2 == 'C01'"); // 걔약상태상세 필터 - 정상건만
    
    ds_conAll01.setColumn(ds_conAll01.rowposition, "계약상태", "C01");
    ds_conAll01.setColumn(ds_conAll01.rowposition, "계약상세상태", "01");
    ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
	
	var str_yymm = today.substring(0,6); 
	 
	Tab00.tabpage2.msk_yymm.value = str_yymm;
	Tab00.tabpage2.msk_ymd.value  = today;
	
	ds_conAll01.setColumn(ds_conAll01.rowposition,"계약구분","일반"); // 2019.02.10 기준, 장기 고정
	
	fnc_person_contract('신규','일반');
	
}

// 일반탭 수금사원조회
function Tab00_tabpage2_btn_fndsawon_onclick(obj:Button,  e:ClickEventInfo)
{
    var nw = comSys.transNullToEmpty(Tab00.tabpage2.sawonName.value);   
    fnc_openSawonList(nw,'f12','fnd_sawonCon1');
}

function Tab00_tabpage2_Button05_onclick(obj:Button,  e:ClickEventInfo)
{  
    var nw = comSys.transNullToEmpty(Tab00.tabpage2.sawonName2.value);   
    fnc_openSawonList(nw,'f22','fnd_sawonCon2');
}

function Tab00_tabpage2_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_openPopCust(Tab00.tabpage2.custNam.value,'cust0012','cust0012');
} 

function Tab00_tabpage2_Button06_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_openPopCust(Tab00.tabpage2.custNam00.value,'cust0022','cust0022');
} 

function Tab00_tabpage2_chk_conNcus_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == true) {
	   Tab00.tabpage2.conManGbn00.value = Tab00.tabpage2.conManGbn.value;
	   Tab00.tabpage2.custNam00.value = Tab00.tabpage2.custNam.value;
	   Tab00.tabpage2.conJuminNo00.value = Tab00.tabpage2.conJuminNo.value;
	   Tab00.tabpage2.MaskEdit08.value = Tab00.tabpage2.MaskEdit05.value;
	   Tab00.tabpage2.addrCode002.value = Tab00.tabpage2.addrCode001.value;
	   Tab00.tabpage2.addr002.value = Tab00.tabpage2.addr001.value;
	   //Tab00.tabpage2.Edit06.value   = Tab00.tabpage2.Edit02.value;   
	   //addrCode004.value = addrCode003.value;
	  // addr004.value = addr003.value;
	   //Edit18.value  = Edit04.value;
	    Tab00.tabpage2.Edit08.value  = Tab00.tabpage2.Edit04.value;
	    Tab00.tabpage2.addr04.value = Tab00.tabpage2.addr03.value;
	 } 
	 else{
	   Tab00.tabpage2.conManGbn00.value = '';
	   Tab00.tabpage2.custNam00.value = '';
	   Tab00.tabpage2.conJuminNo00.value = '';
	   Tab00.tabpage2.MaskEdit08.value = '';
	   Tab00.tabpage2.addrCode002.value = '';
	   Tab00.tabpage2.addr002.value = '';
	   //Tab00.tabpage2.Edit06.value   = ''; 
	   Tab00.tabpage2.Edit08.value  = '';
	   Tab00.tabpage2.addr04.value = '';
	   //addrCode004.value = '';
	  // addr004.value = '';
	  // Edit18.value  = '';
	  // Tab00.tabpage1.Edit07.value  = '';
	   //Tab00.tabpage1.Combo14.value = '';
	 }
}

function Tab00_tabpage2_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == true) {  
	
	   Tab00.tabpage2.addrCode002.value = Tab00.tabpage2.addrCode001.value;
	   Tab00.tabpage2.addr002.value = Tab00.tabpage2.addr001.value;
	   //Tab00.tabpage2.Edit06.value   = Tab00.tabpage2.Edit02.value;   
	 } 
	 else{  
	   Tab00.tabpage2.addrCode002.value = '';
	   Tab00.tabpage2.addr002.value = '';
	   //Tab00.tabpage2.Edit06.value   = '';   
	 }
}

// 일반 - 계약자 주소 찾기
function Tab00_tabpage2_Button02_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_openPopAddr("addr0012", ds_conAll01, "계약자우편번호", "계약자집주소", "Popaddr0012");
}

// 일반 - 피보험자 주소 찾기
function Tab00_tabpage2_Button04_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_openPopAddr("addr0022", ds_conAll01, "피보험자우편번호", "피보험자집주소", "Popaddr0022");
}

function Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
   if(Tab00.tabpage2.Combo17.text == ''){
      alert("      보험사를 선택하세요!");
      Tab00.tabpage2.Combo17.setFocus();
      return false;
    }  
   var insuCode = Tab00.tabpage2.Combo17.value; // 팝업창에 값올리기..1
   var insuName = Tab00.tabpage2.Combo17.text; // 팝업창에 값올리기..2
   fnc_openPopItem("itm1",insuCode,insuName,"","상품명");
}

// 종피보험자 추가 - 주소 찾기
function Div00_Button04_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_openPopAddr("addr004", ds_conAll, "종피보험자우편번호", "종피보험자집주소", "Popaddr004");
}

function Div00_Button06_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_openPopCust(Div00.custNam00.value,'cust004','cust004');
}

function Div00_chk_conNcus_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == true) {
	   Div00.conManGbn00.value = Tab00.tabpage1.conManGbn.value;
	   Div00.custNam00.value = Tab00.tabpage1.custNam.value;
	   Div00.conJuminNo00.value = Tab00.tabpage1.conJuminNo.value;
	   Div00.MaskEdit08.value = Tab00.tabpage1.MaskEdit05.value;
	   Div00.addrCode002.value = Tab00.tabpage1.addrCode001.value;
	   Div00.addr002.value = Tab00.tabpage1.addr001.value; 
	    Tab00.tabpage1.Edit08.value  = Tab00.tabpage1.Edit04.value;
	    Tab00.tabpage1.addr04.value = Tab00.tabpage1.addr03.value;
	 } 
	 else{
	   Div00.conManGbn00.value = '';
	   Div00.custNam00.value = '';
	   Div00.conJuminNo00.value = '';
	   Div00.MaskEdit08.value = '';
	   Div00.addrCode002.value = '';
	   Div00.addr002.value = ''; 
	   //Div00.Edit08.value  = '';
	   Div00.addr04.value = ''; 
	 }
}

function Div00_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == true) {  
	
	   Div00.addrCode002.value = Tab00.tabpage1.addrCode001.value;
	   Div00.addr002.value = Tab00.tabpage1.addr001.value;
	   //Div00.Edit06.value   = Tab00.tabpage1.Edit02.value;   
	 } 
	 else{  
	   Div00.addrCode002.value = '';
	   Div00.addr002.value = '';
	   //Tab00.tabpage1.Edit06.value   = '';   
	 }
}

function Tab00_tabpage2_btn_baeseo_onclick(obj:Button,  e:ClickEventInfo)
{
	var nInsuNo = comSys.transNullToEmpty(Tab00.tabpage2.strConNum.value);
	
	var strConCode  = comSys.transNullToEmpty(Tab00.tabpage2.strConNum.value); // 팝업창에 값올리기..1 // 증번
	var strInsuCode = comSys.transNullToEmpty(Tab00.tabpage2.Combo17.value);  // 2                     // 보험사
	var intConAmt   = comSys.transZeroToEmpty(Tab00.tabpage2.MaskEdit07.value); // 3 cVal : 납입보험료
	var intTranAmt   = '0';//gfn_nullToZero(Tab00.tabpage2.MaskEdit06.value); // 4 dVal : 환산
	var strConNo    = comSys.transNullToEmpty(Tab00.tabpage2.conNum.value); // 계약코드.

	if(nInsuNo==''){
		alert("      기본입력 사항이 입력 안되었습니다.!(증권번호) ");
		return false;
	}
    else fnc_openPopBA('BA',strConCode,strInsuCode,intConAmt,intTranAmt,strConNo);
}

// 일반탭 - 계약상태 변경
function Tab00_tabpage2_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    var strConNum		= Tab00.tabpage2.conNum.value;        // 계약코드
    var strConInsurance	= Tab00.tabpage2.Combo17.value; 	  // 제휴사
    var strConCode		= Tab00.tabpage2.strConNum.text;      // 증권번호	   
    var strChgdate		= Tab00.tabpage2.chgdate.value;       // 시작일자(변경일자)
    var strcmbConStat	= Tab00.tabpage2.cmbConStat.value;    // 계약상태
    var strcmbConStatDtl = comSys.transNullToEmpty(Tab00.tabpage2.Combo09.value);    // 계약상세상태
    var strGbn        = '수기수정';                         // 변경구분
    var orgChgDate = Tab00.tabpage2.Edit11.value;  // 상태변경일 org
    if (strChgdate < orgChgDate ){
        alert("    계약상태변경일자는 기존 상태변경일자 이후 여야 합니다 !");
        return false;
    }
   
    fnc_changConStat(strGbn,strConNum,strConCode,strChgdate,strcmbConStat,strcmbConStatDtl,strConInsurance)
}

function Tab00_tabpage2_chk_state_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value==true){
	  Tab00.tabpage2.cmbConStat.enable=true;
	  Tab00.tabpage2.Button01.enable  =true;
	  Tab00.tabpage2.chgdate.enable=true;
	  Tab00.tabpage2.Combo09.enable=true;
	}
	if(obj.value==false){
	  Tab00.tabpage2.cmbConStat.enable=false;
	  Tab00.tabpage2.Button01.enable  =false;
	  Tab00.tabpage2.chgdate.enable=false;
	  Tab00.tabpage2.Combo09.enable=false;
	}
}

function Tab00_tabpage2_btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
    var ConDate = (Tab00.tabpage2.strDate3.value); // 계약일자.
	fnc_commonSave('save11');  // 일반계약 저장
}

function Tab00_tabpage2_strConNum_canchange(obj:Edit,  e:ChangeEventInfo)
{
	 // 증권번호 중복체크...
    var sConNum   = comSys.transNullToEmpty(Tab00.tabpage2.strConNum.value); //증권번호
    var sInsuCode = comSys.transNullToEmpty(Tab00.tabpage2.Combo17.value);   //보험사
	var MnuCD = edtMnuCD.value;
	
    if (MnuCD =='03010101') fnc_getConNum2(sConNum, sInsuCode);  // 보험사계약 증번중복 체크
    if (MnuCD =='03010201') fnc_getConNum_mega2(sConNum, sInsuCode);  // 메가계약 증번중복 체크
}

function Tab00_tabpage1_btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
    var ConDate = comSys.transNullToEmpty(Tab00.tabpage1.strDate3.value); // 계약일자.
    fnc_commonSave("del_00");
}

function Tab00_tabpage2_btn_sunap_onclick(obj:Button,  e:ClickEventInfo)
{
	var nInsuNo = comSys.transNullToEmpty(Tab00.tabpage2.strConNum.value);

	if(nInsuNo==''){
		alert("      기본입력 사항이 입력 안되었습니다.!(증권번호) ");
		return false;
	}
	var strConCode  = comSys.transNullToEmpty(Tab00.tabpage2.strConNum.value); // 팝업창에 값올리기..1 // 증번
	var strInsuCode = comSys.transNullToEmpty(Tab00.tabpage2.Combo17.value);  // 2                     // 보험사
	
	fnc_openPopDeposit(strConCode,strInsuCode);
}

function Tab00_tabpage1_addMan_new_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabpage1.strConNum.text == "" ){
	   alert("     증권번호를 먼저 입력하세요 !");
	   return false;
	}
	if(Tab00.tabpage1.conNum.text == "" ){
	   alert("     계약을 먼저 (등록)선택 하신후 추가하세요 !");
	   return false;
	}
    
    fnc_openSawonList("",'addman00','fnd_sawonCon');
}

function Tab00_tabpage1_btn_delete00_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_addMan.deleteRow(ds_addMan.rowposition);
}

function Tab00_tabpage2_btn_delete00_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_addMan01.deleteRow(ds_addMan01.rowposition);
}

function Tab00_tabpage1_edt_period_canchange(obj:Edit,  e:ChangeEventInfo)
{
	if (obj.value > 150) {
	   alert("    입력범위 초과 입니다.! ");
	   obj.setFocus();
	   return false;
	}
}

function Tab00_tabpage2_conManGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if (obj.value == "사업자") {
        Tab00.tabpage2.conJuminNo.mask = "@@@-@@-@@@@@";
        Tab00.tabpage2.stc_insureNum20.text = "사업자번호";
	}else {
        Tab00.tabpage2.conJuminNo.mask = "@@@@-@@-@@";
        Tab00.tabpage2.stc_insureNum20.text = "생년월일";
    }
    
    Tab00.tabpage1.custNam.setFocus();
}

function Tab00_tabpage2_conManGbn00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if (obj.value == "사업자") {
        Tab00.tabpage2.conJuminNo00.mask = "@@@-@@-@@@@@";
        Tab00.tabpage2.stc_insureNum32.text = "사업자번호";
	}else { 
        Tab00.tabpage2.conJuminNo00.mask = "@@@@-@@-@@";
        Tab00.tabpage2.stc_insureNum32.text = "생년월일";
    }
    Tab00.tabpage2.custNam00.setFocus();
}

function ds_sawonInfo_onload(obj:Dataset, e:DSLoadEventInfo)
{
    Div01.position.left   = 179;
    Div01.position.top    = 312;	
    Div01.position.width  = 621;
    Div01.position.height = 167;	
	   
    // 검색사원이 2명 이상일때..;.
    if (ds_sawonInfo.rowcount > 1) Div01.visible=true;
    else {
        if(ds_sawonInfo.rowcount==1){ 
            if(lv_gbn == '10'){
                Tab00.tabpage1.sawonCode.value = ds_sawonInfo.getColumn(0,'사원코드');
                Tab00.tabpage1.sawonName.value = ds_sawonInfo.getColumn(0,'사원명');
                Tab00.tabpage1.str_org.text= ds_sawonInfo.getColumn(0,'조직도'); 
                // 수금사원도 동일하게 기본적으로 넣어준다.
                Tab00.tabpage1.sawonCode2.value = ds_sawonInfo.getColumn(0,'사원코드');
                Tab00.tabpage1.sawonName2.value = ds_sawonInfo.getColumn(0,'사원명');
                Tab00.tabpage1.str_org00.text= ds_sawonInfo.getColumn(0,'조직도'); 
                Tab00.tabpage1.custNam.setFocus();
            }
            
            if(lv_gbn == '11'){ 
                // 수금사원 
                Tab00.tabpage1.sawonCode2.value = ds_sawonInfo.getColumn(0,'사원코드');
                Tab00.tabpage1.sawonName2.value = ds_sawonInfo.getColumn(0,'사원명');
                Tab00.tabpage1.str_org00.text= ds_sawonInfo.getColumn(0,'조직도'); 
                Tab00.tabpage1.custNam.setFocus();
            }
            
            if(lv_gbn == '20'){
                Tab00.tabpage2.sawonCode.value = ds_sawonInfo.getColumn(0,'사원코드');
				Tab00.tabpage2.sawonName.value = ds_sawonInfo.getColumn(0,'사원명');
				Tab00.tabpage2.str_org.text= ds_sawonInfo.getColumn(0,'조직도'); 
				// 수금사원도 동일하게 기본적으로 넣어준다.
				Tab00.tabpage2.sawonCode2.value = ds_sawonInfo.getColumn(0,'사원코드');
				Tab00.tabpage2.sawonName2.value = ds_sawonInfo.getColumn(0,'사원명');
				Tab00.tabpage2.str_org00.text= ds_sawonInfo.getColumn(0,'조직도'); 
				Tab00.tabpage2.custNam.setFocus();
            }

			if(lv_gbn == '21'){ 
				// 수금사원 
				Tab00.tabpage2.sawonCode2.value = ds_sawonInfo.getColumn(0,'사원코드');
				Tab00.tabpage2.sawonName2.value = ds_sawonInfo.getColumn(0,'사원명');
				Tab00.tabpage2.str_org00.text= ds_sawonInfo.getColumn(0,'조직도'); 
				Tab00.tabpage2.custNam.setFocus();
			}
        }
    }
}

function Div01_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	Div01.visible=false;
}

function Div01_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	fnc_get_sawoninfo();
}

function Tab00_tabpage1_strDate3_canchange(obj:Calendar, e:ChangeEventInfo)
{
   var chgValue = e.postvalue;
   
   Tab00.tabpage1.start_date.value = chgValue;
   Tab00.tabpage1.strDate1.value = chgValue;
   Tab00.tabpage1.msk_ymd.value = chgValue;
}

function Tab00_tabpage2_strDate3_canchange(obj:Calendar, e:ChangeEventInfo)
{
    var chgValue = e.postvalue;
   
    Tab00.tabpage2.start_date.value = chgValue;
    Tab00.tabpage2.strDate1.value = chgValue;
    Tab00.tabpage2.msk_ymd.value = chgValue;
}

function btn_dwnExcel00_onclick(obj:Button,  e:ClickEventInfo)
{
	gfn_excel_down_csv("계약등록_리스트("+today+")",ds_conList);
}

function ds_deposit_his_onload(obj:Dataset, e:DSLoadEventInfo)
{
	obj.rowposition = -1;
}

function ds_deposit_his00_onload(obj:Dataset, e:DSLoadEventInfo)
{
	obj.rowposition = -1;
}

function Tab00_tabpage2_Combo17_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	Tab00.tabpage2.itemNam.setFocus();
	Tab00.tabpage2.strConNum.value = '';	
}

function ds_conList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	getList();
}

// 장기탭 계약상태값 변경시
function Tab00_tabpage1_cmbConStat_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	// // // // //fds_Constat_dtl.filter("STR_RELATION2 == '"+ obj.value +"'"); // 걔약상태상세 필터 - 정상건만
	//fds_Constat_dtl.filterstr =  "구분 == '"+ obj.value +"'";
	var contState = comSys.transNullToEmpty(ds_conAll.getColumn(ds_conAll.rowposition,"계약상태"));
			
		if (contState == "C01") { // 정상
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
		} else if (contState == "C02") { // 청약철회
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C02);
		} else if (contState == "C04") { // 반송
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C04);
		} else if (contState == "C05") { // 해지
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C05);
		} else if (contState == "C07") { // 실효
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C07);
		} else if (contState == "C08") { // 해약
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C08);
		} else if (contState == "C10") { // 휴먼
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C10);
		} else {
			ds_ConStat_dtl.clearData();
			ds_conAll.setColumn(ds_conAll.rowposition, "계약상세상태", "");
		}
}

// 일반탭 계약상태값 변경시
function Tab00_tabpage2_cmbConStat_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	// // // // //fds_Constat_dtl.filter("STR_RELATION2 == '"+ obj.value +"'"); // 걔약상태상세 필터 - 정상건만
	//fds_Constat_dtl.filterstr =  "구분 == '"+ obj.value +"'";
	var contState = comSys.transNullToEmpty(ds_conAll01.getColumn(ds_conAll01.rowposition,"계약상태"));
			
		if (contState == "C01") { // 정상
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C01);
		} else if (contState == "C02") { // 청약철회
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C02);
		} else if (contState == "C04") { // 반송
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C04);
		} else if (contState == "C05") { // 해지
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C05);
		} else if (contState == "C07") { // 실효
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C07);
		} else if (contState == "C08") { // 해약
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C08);
		} else if (contState == "C10") { // 휴먼
			ds_ConStat_dtl.copyData(ds_Constat_dtl_C10);
		} else {
			ds_ConStat_dtl.clearData();
			ds_conAll01.setColumn(ds_conAll01.rowposition, "계약상세상태", "");
		}
}

/**
* 조회조건 보험사구분 설정
*/
function Tab00_tabpage3_div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
}

/**
* 입력부분 보험사구분 설정
*/
function Tab00_tabpage1_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
// 	if (Tab00.tabpage1.Radio00.index > -1) {
// 	Tab00.tabpage1.Combo17.enable = true;
// 	}
	
	if (obj.value == "생보") {
		
		ds_insureCode00.filter("STR_RELATION2 == 'L'");	//생보만 필터
		ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR100" ));
		
	} else { // if (obj.value == "N")
		
		ds_insureCode00.filter("STR_RELATION2 == 'N'");	//생보만 필터
		ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR200" ));
		
	}
}


function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if (Tab00.tabindex == 0) {  //생보,장기TAB
					if (tooltip == "계약사원") {  
						if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
							ds_conAll.setColumn(ds_conAll.rowposition, "모집사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
							ds_conAll.setColumn(ds_conAll.rowposition, "모집사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
							Tab00.tabpage1.str_org.text = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"));
							
							ds_conAll.setColumn(ds_conAll.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
							ds_conAll.setColumn(ds_conAll.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
							Tab00.tabpage1.str_org00.text = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"));
							Tab00.tabpage1.custNam.setFocus();
						}
							return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
					}
					
					if (tooltip == "수금사원") {  
						if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
							ds_conAll.setColumn(ds_conAll.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
							ds_conAll.setColumn(ds_conAll.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
							Tab00.tabpage1.str_org00.text = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"));
							Tab00.tabpage1.custNam.setFocus();
						}
							return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
					}
				} else { // Tab00.tabindex == 1 일반TAB
					if (tooltip == "계약사원") {
						if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
							ds_conAll01.setColumn(ds_conAll01.rowposition, "모집사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
							ds_conAll01.setColumn(ds_conAll01.rowposition, "모집사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
							Tab00.tabpage2.str_org.text = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"));
							
							ds_conAll01.setColumn(ds_conAll01.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
							ds_conAll01.setColumn(ds_conAll01.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
							Tab00.tabpage2.str_org00.text = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"));
							Tab00.tabpage2.custNam.setFocus();
							
						}
							return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
					}
					
					if (tooltip == "수금사원") {
						if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
							ds_conAll01.setColumn(ds_conAll01.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
							ds_conAll01.setColumn(ds_conAll01.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
							Tab00.tabpage2.str_org00.text = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"));
							Tab00.tabpage2.custNam.setFocus();
						}
							return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
					}
				}
			}
		});
	}
}


//csv 다운
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	//var   today		= Base.date.getDate();				// 오늘날짜
	var fileNm = form.titletext;
	
	if (gv_orgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_conList_csv.copyData(ds_conList);
			ds_conList_csv.updatecontrol = false;
			ds_conList_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_conList_csv);
			ds_conList_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_conList);
		}
	}
}


/* 화면사이즈구하기 - Script::Script_ExtCommonAPI_Resolution.xfdl 참조 */
function fn_getScreenCenterXY(nWidth, nHeight) 
{
	var nMarginX = 0;
	var nMoniterIndex = system.getMonitorIndex(system.cursorx, system.cursory);
	
	if (nMoniterIndex > 1) 
	{
		var strMarginRes = system.getScreenResolution(nMoniterIndex - 1);
		nMarginX = new Number(strMarginRes.split(" ")[0]);
	}

	var strScreenRes = system.getScreenResolution(nMoniterIndex);
	var arrRes 		 = strScreenRes.split(" ");

	var nScreenX 	 = new Number(arrRes[0]);
	var nScreenY 	 = new Number(arrRes[1]);
	var nLeft 		 = Math.round((nScreenX - nWidth)  / 2) + nMarginX;
	var nTop 		 = Math.round((nScreenY - nHeight) / 2);

	var arrRtn = new Array(2);
	arrRtn[0]  = nLeft;
	arrRtn[1]  = nTop;

	return arrRtn;
}
function Tab00_tabpage1_MaskEdit01_oneditclick(obj:MaskEdit,  e:EditClickEventInfo)
{
	
}
