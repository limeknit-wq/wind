// /********************************************************************************
//  * Name			: StaffInsuranceCharge.xfdl
//  * Title			: 수수료정산 담당 지정
//  * Desc			: 수수료정산 담당 지정
//  * 작성자		: S.H.J
//  * 작성일		: 2016.05.25
//  * 변경사항	:  2017.03.07 담당자 선택 버그픽스 BSPARK
//  *******************************************************************************/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");
var fv_NM_JOBRES = comSys.getUserInfo("NM_JOBRES");

// 승인권한
var sRight; 

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	fn_getCode();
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
function fn_getCode()
{
	fsp_clear();
	fsp_addSearch("company:StaffInsuranceCharge_Code_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_Code=ds_output"	// outDs
			,""
			,""
			,true
			);
			
}
function fn_search()
{
	
	var sFPcd = div_search.edt_FPcd.value;
	var sFPnm = div_search.Edit00.value;
	if (Base.isEmpty(sFPcd)) sFPcd = '';
	 if (Base.isEmpty(sFPnm)) sFPnm = '';
		//ds_input.setColumn(0,"MOD","M");
		var nRow = ds_input.addRow;
		ds_input.setColumn(nRow,"사원코드",sFPcd);
		ds_input.setColumn(nRow,"사원명",sFPnm);

		fsp_clear();
		fsp_addSearch("company:StaffInsuranceCharge_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_output"	// outDs
			,"사원코드="+sFPcd+" 사원명="+sFPnm
			,"fn_afterSearch"
			,true
			);
			
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
 // 오늘날짜 가져오기
	var objDate = new Date();
	
	fv_sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow; 
	nRow = ds_list.addRow();
		
		
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{

	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}



 /**
 * 출력
 */

function fn_print()
{
this. print(false);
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


   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"company:StaffInsuranceCharge_iu"	// insert
			, "company:StaffInsuranceCharge_iu"	// update
			, "company:StaffInsuranceCharge_d"	// delete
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
			,"ds_list=ds_output"	// outDs
			,"NO_MODIFY="+gv_userId	// args 
			,"fn_afterSave"
			,false
		);
	}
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
	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
//        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        fn_search();
    }
}



/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/


function fn_sawonSearch(obj:Dataset){


	var oArgs = "" 

    var rtn =  comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
	if(!Base.isEmpty(rtn))
	{	
		obj.setColumn(obj.rowposition,"사원코드",rtn[0]);
		obj.setColumn(obj.rowposition,"사원명",rtn[1]);

	} 
	
}
/**
 * 승인 정보
 */
 function fn_approval()
{
		var i_NO_EMP, SEQ_NO, i_CD_DEPT;
		
		i_NO_EMP = ds_list.getColumn(ds_list.rowposition,"퇴사자사번");
		SEQ_NO = ds_list.getColumn(ds_list.rowposition,"일련번호");
		i_CD_DEPT = ds_list.getColumn(ds_list.rowposition,"퇴사자소속지점코드")
		
		fsp_clear();
		
		fsp_addSearch("insaorg:ApprovalLine_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_approvalLine=ds_output"	// outDs
			,"발급구분=A02 발급대상사번="+i_NO_EMP+" 일련번호="+SEQ_NO+" 점포코드="+i_CD_DEPT+" MOD=L" // args 
			,"fn_afterApproval"
			,true
			);	
}

/**
 * 로그인사원 승인권한 정보
 */
 function fn_rightSet()
{
		fsp_clear();
		
		fsp_addSearch("insaorg:ApprovalLine_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_rightSet=ds_output"	// outDs
			,"MOD=R"// 사원코드="+fv_NO_EMP // args 
			,"fn_afterSearch2"
			,true
			);	
}

function fn_approvalInfo()
{		
	var sLine = ds_approvalLine.getColumn(ds_approvalLine.rowposition,"결재라인");
	var sO_emp = ds_approvalLine.getColumn(ds_approvalLine.rowposition,"원결재자사원코드");
	var sO_auth = ds_approvalLine.getColumn(ds_approvalLine.rowposition,"원결재자직책");
	
	ds_list.setColumn(ds_list.rowposition,"결재라인",sLine);
	ds_list.setColumn(ds_list.rowposition,"원결재사번","120006");//sO_emp);
	ds_list.setColumn(ds_list.rowposition,"원결재자직책","E00");//sO_auth);
	
}


function fn_sawonSearch_grid(obj:Dataset){


	var oArgs = "" 

    var rtn =  comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
	if(!Base.isEmpty(rtn))
	{	
		obj.setColumn(obj.rowposition,"사원코드",rtn[0]);
		obj.setColumn(obj.rowposition,"사원명",rtn[1]);

	} 
	
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	ds_info.setColumn(0,"사원코드","");
	ds_info.setColumn(0,"사원명","");

	fn_sawonSearch(ds_info);
	
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_list.getRowType(ds_list.rowposition);
	
	if(e.col==2 && nRow==2){
		ds_info.setColumn(nRow,"사원코드","");
		ds_info.setColumn(nRow,"사원명","");
		fn_sawonSearch_grid(ds_list);
		
  }  
}

/**
 * 해당 신청의 승인 정보 가져오기 
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{

	var SEQ_NO = ds_list.getColumn(ds_list.rowposition,"일련번호");
	if(!Base.isEmpty(SEQ_NO)){
		fn_approval();
	}else{
		ds_approvalLine.deleteAll();
	}
}

/**
 * 승인,반려시 값 반영
 */
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{

	fn_approvalInfo();
	var sAf_Data = ds_list.getColumn(ds_list.rowposition,"처리상태");
	
	// 오늘날짜 가져오기
	var objDate = new Date(); 
	fv_sDate = objDate.toFormatString("%Y%m%d");

	if (e.columnid == "처리상태" && sRight == "02" ){ //지점장
	
		ds_list.setColumn(e.row,"지점장확인자코드",fv_NO_EMP);
		ds_list.setColumn(e.row,"지점장확인자명",fv_NM_KORNAME);
		ds_list.setColumn(e.row,"지점장확인일자",fv_sDate);	
	}
	
	if (e.columnid == "처리상태" && sRight == "03" ){ //지사장
		ds_list.setColumn(e.row,"지사장확인자코드",fv_NO_EMP);
		ds_list.setColumn(e.row,"지사장확인자명",fv_NM_KORNAME);
		ds_list.setColumn(e.row,"지사장확인일자",fv_sDate);
	
	}
	
	if (e.columnid == "처리상태" && sRight == "04" ){ //본사
	
		ds_list.setColumn(e.row,"본사승인자코드",fv_NO_EMP);
		ds_list.setColumn(e.row,"본사승인자명",fv_NM_KORNAME);
		ds_list.setColumn(e.row,"본사승인일자",fv_sDate);
	}
		ds_list.setColumn(e.row,"승인처리사원번호",fv_NO_EMP);
		ds_list.setColumn(e.row,"승인처리일자",fv_sDate);
		ds_approvalLine.setColumn(ds_approvalLine.rowposition,"결재상태",sAf_Data);
		ds_approvalLine.setColumn(ds_approvalLine.rowposition,"결재일자",fv_sDate);
		ds_approvalLine.setColumn(ds_approvalLine.rowposition,"실결재자사원코드",fv_NO_EMP);
		ds_approvalLine.setColumn(ds_approvalLine.rowposition,"실결재자명",fv_NM_KORNAME);
		ds_approvalLine.setColumn(ds_approvalLine.rowposition,"실결재자직책",fv_CD_AUTHORITY);
		ds_approvalLine.setColumn(ds_approvalLine.rowposition,"실결재자지점명",fv_NM_DEPT);

		
	
	
}


 /**
 * 권한에따른 상태 콤보값 설정
 */
function exGrid00_oncloseup(obj:Grid, e:GridEditEventInfo)
{
	ds_state.filter("");
}

function exGrid00_ondropdown(obj:Grid, e:GridEditEventInfo)
{
	ds_state.filter( "gbn == '" + ds_rightSet.getColumn(0,"gbn") + "'" );
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPcd.value = '';
	div_search.Edit00.value = '';
}
