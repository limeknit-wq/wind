// /********************************************************************************
//  * Name			: FPCodeRegistRequestPgm.xfdl
//  * Title			: FP코드 등록신청
//  * Desc			: FP코드 등록신청
//  * 작성자		: S.H.J
//  * 작성일		: 2016.05.23
//  * 변경사항	: 
 
//	엑셀매칭 (주민번호로) 해주기..
//	삭제하는 시점은 언제...?
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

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

	
	// 조직(지점) 불러오기
	fn_searchOrg();
	
	// 동적으로 그리드 사이즈 조정하오기
	//exGrid00.autosizingtype = 'col';
	


}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	var sDeptCd = div_search.cbo_org.value;
	
		fsp_clear();
		fsp_addSearch("company:SyAccountMst_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_output"	// outDs
			,"" // args 
			,"fn_afterSearch"
			,true
			);
			//CD_COMPANY="+sDeptCd // args
			//exGrid00.autosizebandtype = 'head';
			//exGrid00.autosizingtype = 'col';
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
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"company:SyAccountMst_iu"	// insert
			, "company:SyAccountMst_iu"	// update
			, "company:SyAccountMst_d"	// delete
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
			,"NO_MODIFY="+gv_userId	// args 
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
 * 조직 콜백
 */
function fn_afterSearchOrg(ErrorCode, ErrorMsg) {
	div_search.cbo_org.index = 1;
}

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

/**
 * 엑셀매칭 콜백
 */
function fn_afterExcel(ErrorCode, ErrorMsg, TrId)
{	
	ds_list.setRowType(TrId,Dataset.ROWTYPE_INSERT);
	
	var sJUMIN = ds_list.getColumn(TrId,"SAWOONNAME");
	
	if (Base.isEmpty(ds_insure.getColumn(0,"사원명"))){	
	    alert(sJUMIN+" 사원명이 맞지 않습니다..!!, 확인후 다시 올려주세요!!");
	    //ds_list.setColumn(TrId,"보험사코드","");
	    return;
	}
	else {
		
		ds_list.setColumn(TrId,"CD_COMPANY",ds_insure.getColumn(0,"점포코드"));
		
		ds_list.setColumn(TrId,"CUR_JIJUMNAME",ds_person.getColumn(0,"지점명"));
		ds_list.setColumn(TrId,"CUR_JISANAME",ds_person.getColumn(0,"지사명"));
		ds_list.setColumn(TrId,"CHIEFNAME",ds_person.getColumn(0,"대표자"));
		ds_list.setColumn(TrId,"DELEGATEMPNO",ds_person.getColumn(0,"사원코드"));
		ds_list.setColumn(TrId,"DELEGATEMPNM",ds_person.getColumn(0,"사원명"));
		
	}
	
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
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
		//fv_saveBtn.enable = true;
	}
    
    this.setWaitCursor(false, true);
    
   
    //fn_sawonSearch();

}

/**
 * 엑셀 매칭
 */
function fn_sawonSearch(){

	var sJUMIN = '';
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
	
		sJUMIN = ds_list.getColumn(i,"주민번호");
		
		     	fsp_clear();
				fsp_addSearch("insaorg:NewFPCodeUpload_excel", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_insure=ds_output1"// outDs
					,"주민번호="+sJUMIN// args
					,"fn_afterExcel"
					,true   //isErrorNotCall
					,false  //isNotShow
					,true  //isSync
					,i  //서비스요청 ID
					);
			}

}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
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
	comSys.exportExcel2(Grid00, "FP코드등록신청_양식", "Sheet1", false);
}


function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"YN_USE","F");
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.deleteRow(ds_list.rowposition);
}
