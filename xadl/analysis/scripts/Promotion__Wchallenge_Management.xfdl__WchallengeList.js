/********************************************************************************
 * Name			: Wchallenge_Management.xfdl
 * Title		: W-Challenge 관리
 * Desc			: W-Challenge 관리
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.12
 * 변경사항	: 
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	//밸리데이션 설정
	//grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";
    var param = [
		{code:"IS191", dsName:"ds_challengeField",selecttype:"A",targetObj:div_search.Combo00}
	]
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	//공통코드 가져오기
	gfn_comCode(param);
	
	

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
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.

	ds_input.setColumn(0,"누적달성주차_시작",div_search.Radio00.value);
	var wCount = div_search.Radio00.value;//누적달성주차 선택값
	
	if(wCount == 12)
		ds_input.setColumn(0,"누적달성주차_종료",24);
	else if(wCount == 25)
		ds_input.setColumn(0,"누적달성주차_종료",49);
	else if(wCount == 50)
		ds_input.setColumn(0,"누적달성주차_종료",-1);
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"도전부문",div_search.Combo00.value);
	ds_input.setColumn(0,"도전년월",div_search.cp_monthCal00.getData());
	ds_input.setColumn(0,"조회조건포함여부",div_search.chk_monthCal00.value);
	ds_input.setColumn(0,"사원코드",div_search.edt_FPcd00.value);
	ds_input.setColumn(0,"사원명",div_search.edt_FPnm00.value);

	fsp_clear();
	fsp_addSearch("10.metlife/promotion:Wchallenge_Management_01_s", false);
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

	var sProcGbn = "";
    var sDsGbn = "";
    
    //==== 데이터셋 구분해주기
	if(comSys.isDsUpdateChk(ds_list))
	{	
		sProcGbn = "main";
		sDsGbn	= "M";
		
		if(!comValid.isValid(exGrid00)) return;
		
	}
	
	else if(comSys.isDsUpdateChk(ds_detail))
	{	
		sProcGbn = "detail";
		sDsGbn	= "DT";
		
		if(!comValid.isValid(exGrid02)) return;
		
	}
    
    //밸리데이션 체크
    var sInds = "";    //== 데이터셋 구분해서 넣기

	switch(sProcGbn){
		case "main" : //평가현황 메인
			sInds = "ds_input=ds_list:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					""		// insert
					, "10.metlife/promotion:Wchallenge_Management_02_u"	// update
					, ""	// delete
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
					, sInds			// inDs
					, ""							// outDs
					, ""	// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		case "detail" : //평가상세현황
			sInds = "ds_input=ds_detail:U";
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					""		// insert
					, "10.metlife/promotion:Wchallenge_Management_01_u"	// update
					, ""	// delete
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
					, sInds			// inDs
					, ""							// outDs
					, ""	// args
					, "fn_afterSave"
					, false
				);
			}
			
			break;
		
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
      comSys.exportExcel2(exGrid03, "","Sheet1",false);   
   }

}

/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	//comSys.exportExcel2(Grid00, "FP코드등록신청_양식", "Sheet1", false);
	
	comSys.ExportMultSheet("WChallenge_도전현황업로드_양식", "Grid00::업로드폼::TITLE1"); //Sheet1 여러개일 때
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
	
	if(ds_list.rowcount == 0){
		ds_contract.deleteAll();
		ds_detail.deleteAll();
	}
	
}
/**
 * 상세조회 콜백
 */

function fn_afterSearchDetail(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
	
}

/**
 * 계약조회 콜백
 */

function fn_afterSearchContract(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt01.text = comSys.getGridRowCntText(ds_contract);
	
}
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
		fn_search();
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 }

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

 
function div_search_Radio00_onitemclick(obj:Radio, e:RadioMouseEventInfo)
{
	
}

//w-challenge 평가 상세현황, w-challenge 계약현황 동시에 보이기
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	//w-challenge 평가 상세현황
	//var achiveDate = ds_list.getColumn(ds_list.rowposition, "업적년월");
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
	
	fsp_clear();
	fsp_addSearch("10.metlife/promotion:Wchallenge_Management_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_detail=ds_output"	// outDs
		,"사원코드="+empCode// args //,"업적년월="+achiveDate+" 사원코드="+empCode// args 
		,"fn_afterSearchDetail"
		,true
		);
		
	//w-challenge 계약현황	
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드"	);
	fsp_clear();
	fsp_addSearch("10.metlife/promotion:WchallengeList_03_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_contract=ds_output"	// outDs
		,"모집사원코드="+empCode// args 
		,"fn_afterSearchContract"
		,true
		);
}

/**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    
    
	if(!Base.isEmpty(rtn))
	{
			ds_input.setColumn(0,"사원코드",rtn[0]);
			ds_input.setColumn(0,"사원명",rtn[1]);
	}
			
}

//유예기간 등록(전체)
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var gbn = "01";//회사
	var empCode = "0000";
	
	delayDatePopOpen(gbn, empCode);
}

//유예기간 등록(개별)
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var gbn = "02";//개인
	var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
	
	if(e.col==7){	
		delayDatePopOpen(gbn, empCode);
	}
}

//유예기간 등록 팝업 이동
function delayDatePopOpen(gbn, empCode){
	var oArgs = {
		pv_gbn				: gbn
		,pv_empCode			: empCode
	};
	
	var rtn = comSys.openPopup("Promotion::Wchallenge_Management_p01.xfdl", "Wchallenge_Management_p01", oArgs); 
}

//멘티사원정보 초기화 버튼
function div_search_btn_sawonReset_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_input.setColumn(0,"사원코드", "");
	ds_input.setColumn(0,"사원명", "");
}

function exGrid00_oncloseup(obj:Grid, e:GridEditEventInfo)
{	
	
	for(var i = 0; i < ds_list.rowcount; i++){
		if(comSys.transNullToEmpty(ds_list.getColumn(i, "최종평가")) != ''){
			ds_list.updatecontrol = false;
			ds_list.setRowType(i, Dataset.ROWTYPE_UPDATE);
		}
	}
	ds_list.updatecontrol = true;
}
