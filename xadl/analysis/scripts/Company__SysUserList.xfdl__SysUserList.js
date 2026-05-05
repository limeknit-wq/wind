// /********************************************************************************
//  * Name			: SysUserList.xfdl
//  * Title			: 사용자관리
//  * Desc			: 사용자관리
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.01
//  * 변경사항		:
  
//	권한그룹 여러개로..비밀번호 암호화 가져오기
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 //var fv_key = "AJIJHDSI(U#&U(*USIAFJU)Q(W@IPOASWJD";
 var fv_sDate;
 var fv_deptLevel = 5;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
	
 	        {code:"IS09", dsName:"ds_IS09", targetObj:exGrid00,bindcolumn:"직위코드",edit:false} // 직책
 	        ,{code:"IS10", dsName:"ds_IS10", targetObj:exGrid00,bindcolumn:"직책코드",edit:false} // 직책
 	        //,{code:"SY00", dsName:"ds_SY00", targetObj:exGrid00,bindcolumn:"CD_AUTHORITY",edit:false} // 직책
 	        ,{code:"IS98", dsName:"ds_IS98", targetObj:exGrid00,bindcolumn:"YN_ADMIN",edit:false} // 직책
 	        ,{code:"IS98", dsName:"ds_IS98_1", targetObj:exGrid00,bindcolumn:"퇴직여부",edit:false} // 직책
 	        
 	        ,{code:"IS98", dsName:"ds_IS98_2", targetObj:div_detail01.cbo_admin} // 관리자권한
 	        //,{code:"SY00", dsName:"ds_SY00_1", targetObj:div_detail01.cbo_CA} // 권한그룹
 	        ,{code:"IS98", dsName:"ds_IS98_3", targetObj:div_detail01.cbo_use} // 직

 	        
 	        
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	
	
	//지사 불러오기
	//fn_searchOrg();
	
	// 권한 불러오기
	fnc_getComboData();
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
 * 조회
 */
function fn_search()
{ 
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	var sNoEmp = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	var sUseId = comSys.transNullToEmpty(div_search.edt_useId.value);
	var sNmEmp = comSys.transNullToEmpty(div_search.edt_useNm.value);
	var sYN	   = div_search.chk_YN.value;

		ds_input.setColumn(0,"지점",sDeptCd);
		ds_input.setColumn(0,"사원코드",sNoEmp);
		ds_input.setColumn(0,"아이디",sUseId);
		ds_input.setColumn(0,"사원명",sNmEmp);
		ds_input.setColumn(0,"퇴직여부",sYN);
		
		fsp_clear();
		fsp_addSearch("company:SysUserList_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""// args 
			,"fn_afterSearch"
			,true
			);
			
}

/**
 * 저장 호출
 */
function fn_save()
{	
	
    
     //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
   if(!comValid.isValid(exGrid00)) return;

   //비밀번호 암호화 Encrypt 데이터 -------------------------------------////
		
	//objCrypto = new Crypto();
	//objCrypto.init("seed", 256,'ANSI-X.923');
	//objKey = objCrypto.getKey(fv_key);
	    var no_password = ds_list.getColumn(ds_list.rowposition,'IMSI_PWD');
		
		//var buffer = new Buffer(no_password);
		//var objBuffer = objCrypto.encrypt(buffer, objKey);		
		//var ExtObj = new ExtCommon();
		//var base64 = ExtObj.encodeBase64(objBuffer);
				
		ds_list.setColumn(ds_list.rowposition,"NO_PASSWORD",no_password);	  
	    
	    ds_input_pwd.setColumn(0,"사원코드",ds_list.getColumn(ds_list.rowposition,'ID_USER'));
	    ds_input_pwd.setColumn(0,"비밀번호",no_password);	  


	// 비번 암호화.. ----------------------------------------------------////
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "company:SysUserList_u"	// update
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
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}


 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//div_detail01.Edit06.readonly=true;
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
       // div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        fn_search();
    }
}

function fn_afterPwdSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    { 
        comSys.showMsg("I0004","I");
       
       // div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
          fn_search();
    }
}

/**
 * 조직 콜백
 */
function fn_afterSearchOrg(ErrorCode, ErrorMsg) {
	//div_search.cbo_org.index = 1;
}
function fn_afterUserCheck(ErrorCode, ErrorMsg) {

 if(ErrorCode > -1)
    {
      var rtnChk = ds_out_check.getColumn(0,'RTNVAL');
      if (rtnChk == "Y"){
          comSys.showMsg(" 사용자ID  [중복] 입니다!!.","E");
       }
      else {
           comSys.showMsg(" 사용가능한 ID 입니다.","I");  
      }
     }  
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
/**
 * 지사 조회
 */
function fn_searchOrg() {
	fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_org=ds_output"	// outDs
		, "구분=A"		// args
		, "fn_afterSearchOrg"
		, true
	);
} 
// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"" //---- 콜백
					,true);
						
     
}

function fn_change_pwd(gbn){
   //비밀번호 암호화 Encrypt 데이터 -------------------------------------////
		
	//objCrypto = new Crypto();
	//objCrypto.init("seed", 256,'ANSI-X.923');
	//objKey = objCrypto.getKey(fv_key);
	   // var no_password = ds_list.getColumn(ds_list.rowposition,'NO_PASSWORD');
		var no_password;
		if (gbn =='A'){
		    no_password = div_detail01.Div00.Edit00.value;
		}    
		else{ // 초기화...
		    no_password =  ds_list.getColumn(ds_list.rowposition,'주민번호앞자리');
		}
		
		//var buffer = new Buffer(no_password);
		//var objBuffer = objCrypto.encrypt(buffer, objKey);		
		//var ExtObj = new ExtCommon();
		//var base64 = ExtObj.encodeBase64(objBuffer);
				
				
		ds_input_pwd.setColumn(0,"사원코드",ds_list.getColumn(ds_list.rowposition,'ID_USER'));
	    ds_input_pwd.setColumn(0,"비밀번호",no_password);	  


   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "company:SysUserList_u3"	// update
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
			,""
			,"ds_input=ds_input_pwd:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterPwdSave"
			,false
		);
	}
}

function fnc_grd_btn_click(sGbn){

	var oArgs = "" 
 
    var rtn;
    
    
    switch(sGbn){
		case "S":
			rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs); 
			break;
		case "E":
			rtn = comSys.openPopup("Insaorg::SawonFPList_p01.xfdl", "SawonFPList_p01", oArgs); 		 
	     	break;
	     
	}
    
		if(!Base.isEmpty(rtn))
		{
			switch(sGbn){
				case "S":
					div_detail01.Edit01.value = rtn[0];
					div_detail01.Edit05.value = rtn[0];
	                div_detail01.Edit04.value = rtn[1];
					break;
				case "E":
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"수금설계사코드",rtn[0]);
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"수금사원코드",rtn[1]);
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"사원명",rtn[2]);
					ds_excelUpload.setColumn(ds_excelUpload.rowposition,"점포명",rtn[5]);					 
			     	break;
			}
			
		}
			
}

// 사용자 중복 체크...
function fn_UserCheck(ID_USER) {
	fsp_clear();
	fsp_addSearch("company:P_SysUserList_Check", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_out_check=ds_out_check"	// outDs
		, "ID_USER="+ID_USER		// args
		, "fn_afterUserCheck"
		, true
	);
} 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
    div_detail01.Edit06.readonly=false;
    div_detail01.cbo_admin.index=0;
    div_detail01.cbo_use.index=1;
    
//	ds_list.setColumn(nRow,"사용여부",0);
//	ds_list.setColumn(nRow,"등록사원코드",gv_userId);
//	ds_list.setColumn(nRow,"수정사원코드",gv_userId);
//	ds_list.setColumn(nRow,"등록일자",fv_sDate);
//	ds_list.setColumn(nRow,"수정일자",fv_sDate);
}

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	div_detail01.Div00.visible = false;
    //Decrypt 데이터 => 복호화...
//     objCrypto = new Crypto();
// 	objCrypto.init("seed", 256,'ANSI-X.923');
// 	objKey = objCrypto.getKey(fv_key);
// 	
// 	    var NO_CRYP_PASSWORD = ds_list.getColumn(ds_list.rowposition,'NO_CRYP_PASSWORD');
//  
// 		var ExtObj = new ExtCommon();		
// 		var debase64 = ExtObj.decodeBase64(NO_CRYP_PASSWORD, "OBJ"); 
// 		
// 		bufObj = new Buffer(debase64);
// 		var deData = objCrypto.decrypt(bufObj, objKey); 
// 		
// 		ds_list.setColumn(ds_list.rowposition,"NO_PASSWORD",deData.getText(0));
// 		
}

function div_detail01_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
     div_detail01.Div00.visible = true;
//Decrypt 데이터 => 복호화...
    /*
     objCrypto = new Crypto();
 	 objCrypto.init("seed", 256,'ANSI-X.923');
 	 objKey = objCrypto.getKey(fv_key);
 	
 	    var NO_CRYP_PASSWORD = ds_list.getColumn(ds_list.rowposition,'NO_CRYP_PASSWORD');
  
 		var ExtObj = new ExtCommon();		
 		var debase64 = ExtObj.decodeBase64(NO_CRYP_PASSWORD, "OBJ"); 
 		
 		bufObj = new Buffer(debase64);
 		var deData = objCrypto.decrypt(bufObj, objKey); 
 	*/	
 		//ds_list.setColumn(ds_list.rowposition,"NO_PASSWORD",deData.getText(0));
 		
      // div_detail01.Div00.Edit00.value = deData.getText(0);
	//Div00.Static00.text = "비밀번호 : "+deData.getText(0);
}

function div_search_edt_FPcd_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function div_search_edt_useId_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function div_search_edt_useNm_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function div_detail01_Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{ 
   fn_change_pwd('A');
}

function div_detail01_Div00_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    fn_change_pwd('B');	
}
 
function div_detail01_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo)
{
	div_detail01.Edit01.value = "";
	div_detail01.Edit05.value = "";	
	div_detail01.Edit04.value = "";
	fnc_grd_btn_click("S");
}

function div_detail01_btn_FPsc00_onclick(obj:Button,  e:ClickEventInfo)
{
    var ID_USER = div_detail01.Edit01.value;
    trace(ID_USER);
	fn_UserCheck(ID_USER);
}
