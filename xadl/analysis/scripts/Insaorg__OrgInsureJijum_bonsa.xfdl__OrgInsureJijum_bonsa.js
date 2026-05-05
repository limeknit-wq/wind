/********************************************************************************
 * Name			: OrgInsureJijumF.xfdl
 * Title		: 보험사지점코드조회
 * Desc			: 보험사지점코드조회
 * 작성자		: 박지영
 * 작성일		: 2020.02.27
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

// 탭관련
var tpgId; // 탭페이지
var workGbn; // 업무구분
var objDs; // 데이터셋
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	  //공통코드 설정
	var param = [
			  {code:"IS01" ,dsName:"ds_IS01", targetObj:Tab00.tab_search.exgrid_search, bindcolumn:"보험사코드",edit:"false"}
			  ,{code:"IS01" ,dsName:"ds_IS01", targetObj:Tab00.tab_upload.exgrid_upload, bindcolumn:"보험사코드",edit:"false"}
			  ,{code:"IS01" ,dsName:"ds_IS01_2",selecttype:"A", targetObj:div_search.cbo_insure}
		];
		
			
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 초기 탭페이지
	tpgId = Tab00.components[Tab00.tabindex];
	workGbn = "조회";
	objDs = ds_list;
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

	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var	cType		= comSys.transNullToEmpty(div_search.Combo00.value);	 //콤보박스(지점명/관리지점코드)
	var	inputType	= comSys.transNullToEmpty(div_search.edt_gbn.value); //입력조건
	var	PGbn		= comSys.transNullToEmpty(div_search.Combo01.value);	 //폐쇄여부
	var	sInsuCd		= comSys.transNullToEmpty(div_search.cbo_insure.value);	 //보험사코드
	

	
	ds_input.setColumn(0,"업무구분",workGbn);
	ds_input.setColumn(0,"점포코드",sCd_Dept); 
	ds_input.setColumn(0,"조건",cType);
	ds_input.setColumn(0,"입력조건",inputType);
	ds_input.setColumn(0,"폐쇄여부",PGbn);
	ds_input.setColumn(0,"보험사코드",sInsuCd);


	fsp_clear();
	fsp_addSearch("insaorg:OrgInsureJijum_bonsa_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		, objDs.name+"=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
	);   	 
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      	var flieNM;
		var forExcelGrid;
		switch(tpgId.name){
			case "tab_search":
				flieNM = "조회"; 
				forExcelGrid = Tab00.tab_search.exgrid_search_excel;
			break;
			case "tab_upload":
				flieNM = "업로드"; 
				forExcelGrid = Tab00.tab_upload.exgrid_upload; 
			break;
		}	
		comSys.exportExcel2(forExcelGrid, flieNM, flieNM, false);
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

	switch(tpgId.name){
		case "tab_search":
			Tab00.tab_search.sta_gridListCnt_search.text = comSys.getGridRowCntText(objDs);
		break;
		case "tab_upload":
			Tab00.tab_upload.sta_gridListCnt_upload.text = comSys.getGridRowCntText(objDs);
		break;
	}
	
	//trace("objDs->"+objDs.saveXML());
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{    
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("MST ErrorMsg="+ErrorMsg);
    }
     else
     {
         comSys.showMsg("I0004","I",["저장"]);
         fn_search();          
     }
}

 /*===============================================================================
  * 5.사용자 FUNCTION 영역
  *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

//탭 변경시 처리
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	tpgId = obj.components[e.postindex];

	switch(tpgId.name){
		case "tab_search":
			workGbn = "조회"; 
			objDs = ds_list;
		break;
		case "tab_upload":
			workGbn = "업로드"; 
			objDs 	= ds_list_upload;
		break;
	}
}

function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list_upload.clearData();
	comSys.exportExcel2(Tab00.tab_upload.exgrid_upload_ex, "대상사원관리업로드_양식", "Sheet1", false);
}

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	objDs.clearData();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
	if(Base.isEmpty(sPath)){
		return;
    }
    
    this.setWaitCursor(true, true);
    
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, objDs.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    Tab00.tab_upload.sta_gridListCnt_upload.text = comSys.getGridRowCntText(objDs);
    
    //trace("objDs->"+objDs.saveXML());
    if(objDs.rowcount > 0) {
  		fn_MatchSearch(objDs);
  	}
    
    this.setWaitCursor(false, true);
}

function fn_MatchSearch(upObj:Dataset){
	upObj.updatecontrol = false;
	for (var i=0; i<upObj.rowcount; i++) {
		var oksetRowType = upObj.setRowType(i,"I"); 
		//objDs.setColumn(i,"업적년월",div_search.cp_monthCal_btn00.getData());
		//objDs.setColumn(i,"사업단코드","0000000003");	
		//trace(i+":"+upObj.getColumn(i));
	}
	upObj.updatecontrol = true;
}

// 저장 
function Tab00_tabpage2_btn_tab5_save_onclick(obj:Button,  e:ClickEventInfo)
{
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(objDs)) {
		comSys.showMsg("I0010", "I");
        return;
    } 
	
	//var sDeptLevel = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"점포레벨");
	//trace(sDeptLevel);
	
// 	if (sDeptLevel != '4'){
// 	    alert("      지점에서만 지점코드 관리가 가능합니다.!!");
// 	    return;
// 	}

	//trace("ds_input->"+objDs.saveXML());
	
	        fsp_clear();
			fsp_addSave(
				  "10.metlife/insaorg:OrgCmpPgm_jisacode_bonsa_iu"   	// insert
				, "10.metlife/insaorg:OrgCmpPgm_jisacode_bonsa_iu"	    // update
				, "10.metlife/insaorg:OrgCmpPgm_jisacode_bonsa_d" 	    // delete
				, ""									// flag column 명
				, ""									// key sql id
				, 0										// key 증가 값
				, "" 
				, 0 
				, "N"									// 실행타입 //프로시저는 N:normal
			);
			// 서버 호출 		
			fsp_callService(
				""
				,""
				,"ds_input="+objDs.name+":U"	// inDs 
				,""									// outDs
				,"MOD=i"							// args 
				,"fn_afterSave"
				,false
			); 
}

// 행삭제
function Tab00_tab_upload_btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list_upload.deleteRow(Tab00.tab_upload.exgrid_upload.currentrow);
}
