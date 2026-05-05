/********************************************************************************
 * Name			: FPCodeRegistRequestPgm.xfdl
 * Title		: FP코드 등록신청
 * Desc			: FP코드 등록신청
 * 작성자		: S.H.J
 * 작성일		: 2016.05.23
 * 변경사항	: 2017.01.04 처브라이프 추가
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
      {code:"IS01", dsName:"ds_excel_insure",targetObj:Grid01}
      , {code:"IS01", dsName:"ds_IS01_1", targetObj:exGrid00,bindcolumn:"보험사코드", edit:false} // 보험사
	]
	
	//공통코드 가져오기
	gfn_comCode(param);
	
	//ds_codelist0.filter("STR_RELATION2 != ''");
	//ds_codelist1.filter("STR_RELATION2 != ''");
	
	
	// 조직(지점) 불러오기
	fn_searchOrg();
	
	//엑셀매칭정보 불러오기
	fn_searchInfo();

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
		
	var sDate = div_search.cp_dayCal.getData();
	
	ds_input.setColumn(0, "점포코드"		, sCd_Dept);
	ds_input.setColumn(0, "업로드_등록일자"	, sDate);

	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:NewFPCodeUpload_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"" 					// args 
		,"fn_afterSearch"
		,true
		);
		
}

/**
 * 저장 호출
 */
function fn_save()
{	

   // 보험사코드 체크
   var sInsuCode;
   
 	for (var i=0; i<ds_list.getRowCount(); i++) {			
 			
 		sInsuCode =	 ds_list.getColumn(i,"보험사코드");  
 		
 		if(Base.isEmpty(sInsuCode)){ 
 			
 			 alert(" 보험사코드 미매칭건이 있습니다!, 확인하세요 ");
 			 return false;
 		}
 	}
 	
	
    
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
	{
		comSys.showMsg("I0010","I");
		
		return;
	}
   
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:NewFPCodeUpload_iu"	// insert
			, "10.metlife/insaorg:NewFPCodeUpload_iu"	// update
			, "10.metlife/insaorg:NewFPCodeUpload_d"	// delete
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
	
	comSys.ExportMultSheet("사용인코드업로드_양식", "Grid00::업로드폼::TITLE1,Grid01::(참고)보험사명::TITLE2"); //Sheet1 여러개일 때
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
		fn_search();
    }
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

// 조직(지점) 불러오기
function fn_searchOrg() {
	fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_org=ds_output"	// outDs
		, "구분=F1"		// args
		, ""
		, true
	);
} 


// 엑셀매칭정보 불러오기
function fn_searchInfo() {
	fsp_clear();
	fsp_addSearch("insaorg:NewFPCodeUpload_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_excel=ds_output_excel"// outDs
		,""// args
		,""
		,true   //isErrorNotCall
		);
} 

 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_sawonSearch();
  	}
    
    this.setWaitCursor(false, true);
    
 

}

/**
 * 엑셀 매칭
 */
function fn_sawonSearch(){

	var sSawonCode ="";
	var nRow;
 
	for (var i=0; i<ds_list.getRowCount(); i++) {
			
		sSawonCode = comSys.transNullToEmpty(ds_list.getColumn(i,"사원코드"));
		
		if(!Base.isEmpty(sSawonCode)){
			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			ds_excel.filter( "사원코드 == '" + ds_list.getColumn(i,"사원코드") + "'" );
			
			//ds_list.setColumn(i,"사원코드",ds_excel.getColumn(0,"사원코드"));
			//ds_list.setColumn(i,"사원명"  ,ds_excel.getColumn(0,"사원명"));
// 			ds_list.setColumn(i,"본부"  ,ds_excel.getColumn(0,"본부명"));
// 			ds_list.setColumn(i,"지사"  ,ds_excel.getColumn(0,"지사명"));
// 			ds_list.setColumn(i,"지점"  ,ds_excel.getColumn(0,"지점명"));
			
			// 보험사코드			
            nRow = ds_excel_insure.findRow( "NM_CODE", ds_list.getColumn(i,"보험사명") );
            ds_list.setColumn(i,"보험사코드"  ,ds_excel_insure.getColumn(nRow,"CD_CODE")); 
		}
	}
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "G") {
		
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			//trace(rtn);
			
			nDataset.setColumn(nRow, "사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명",	rtn[1]);
			//nDataset.setColumn(nRow, "위촉일자",	rtn[19]);
			//nDataset.setColumn(nRow, "해촉일자",	rtn[20]);
			//nDataset.setColumn(nRow, "사용인코드",	rtn[38]);
			nDataset.setColumn(nRow, "본부명",	rtn[6]);
			nDataset.setColumn(nRow, "지점명",	rtn[10]);
			nDataset.setColumn(nRow, "팀명",	rtn[12]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
* 행추가/행삭제
**/
//행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow; 
		nRow = ds_list.addRow();
}
//행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.deleteRow(ds_list.rowposition);
}

/**
* 그리드 내 셀 클릭
**/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var choiceRow = ds_list.getRowType(ds_list.rowposition);
	if(e.col == 2) {
		fn_schSawon("G", ds_list, "", "");
	} 
}
 
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "보험사명"){
		var InsuCd = obj.getColumn(obj.rowposition, "보험사명");
		obj.setColumn(obj.rowposition,"보험사코드", InsuCd);
	}
}
