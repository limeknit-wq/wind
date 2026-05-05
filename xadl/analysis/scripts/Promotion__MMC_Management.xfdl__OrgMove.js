/********************************************************************************
 * Name			: MMC_Management.xfdl
 * Title		: MMC 관리
 * Desc			: MMC 관리
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.08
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

	//공통코드 설정
	var param = [
				{code:"IS188",  dsName:"ds_grade", targetObj:exGrid00} // 구분(MDRT, COT, TOT)
	];	 
	
	//공통코드 가져오기
	//gfn_comCode(param);	
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
    
	
	fn_search();
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
     //fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{ 
	//조회시 행삭제 활성화, 엑셀 업로드시 grid에 업로드 된 데이터는 insert 기능만 가능하도록 제한을 둔다.
	btn_del.enable = true;
	
	var schDateS 	= div_search.cp_yearCal00.getData();//조회년도시작
	var schDateE 	= div_search.cp_yearCal01.getData();//조회년도종료
	var sawonCode 	= div_search.edt_sawon_cd.value;	//사원코드
	var sawonName	= div_search.edt_sawon_nm.value;	//사원명
	
	
	if(schDateS > schDateE) {
		alert("조회년도 to date가 from date보다 작을 수 없습니다.");
		return;
	}
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.


	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "조회년도시작", schDateS);
	ds_input.setColumn(0, "조회년도종료", schDateE);
	ds_input.setColumn(0, "사원코드", sawonCode);
	ds_input.setColumn(0, "사원명", sawonName);

	ds_list.enableevent=false;
	ds_list.clearData()
	ds_list.enableevent=true;

	fsp_clear();
	fsp_addSearch("10.metlife/promotion:MMC_Management_s", false);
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
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	//엑셀파일 업로드시에는 행삭제 기능 제어(수정포함)
	btn_del.enable = false;
	
	fnc_exUpload(ds_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	//comSys.exportExcel2(Grid00, "FP코드등록신청_양식", "Sheet1", false);
	
	comSys.ExportMultSheet("MMC_관리_양식", "exGrid01::업로드폼::TITLE1"); //Sheet1 여러개일 때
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


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   return sDeptCd;
}


 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();
	sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
	
    if(sPath != ""){
		this.setWaitCursor(true, true);
		
		var bSucc = comSys.oExtComp.excelMultiImportByIndex(
			sPath
			,[0, upObj.name, 1, 1, 0, 3] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
		);
		
		sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
		
		var rowCnt, i;
		var rowType;
	
		rowCnt = upObj.getRowCount();
		
		ds_list.updatecontrol = false;//false 일때에만 setRowType 설정이 가능하다.
		for ( var i = 0; i < rowCnt; i++ ) {
			rowType = upObj.setRowType(i, Dataset.ROWTYPE_UPDATE);
		}
		
		this.setWaitCursor(false, true);
    }
	
	
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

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
    
	// 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			""		// insert
			, "10.metlife/promotion:MMC_Management_i"	// update
			, "10.metlife/promotion:MMC_Management_d"	// delete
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
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, ""	// args
			, "fn_afterSave"
			, false
		);
	}
}


/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 	if(ErrorCode == 0) {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 사원 찾기
function div_search_btn_sawonSch_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_sawonReset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

// 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "점포코드",		rtn[2]);
			nDataset.setColumn(nRow, "사원코드",		rtn[0]);
			nDataset.setColumn(nRow, "사원명",			rtn[1]);			
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

//MMC POINT기준 등록 팝업창 호출
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {};
	
	var rtn = comSys.openPopup("Promotion::MMC_Management_p01.xfdl", "MMC_Management_p01", oArgs); 
}
