/********************************************************************************
 * Name			: InsuranceNM.xfdl
 * Title		: 상품명-보종 등록/조회
 * Desc			: 상품명-보종 등록/조회
 * 작성자		: 손혜진
 * 작성일		: 2016.02.19
 * 변경사항	:  
 *******************************************************************************/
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
	
	exGrid00.valid = "보험사코드|required^보험상품코드|required^보험상품명|required";
    
    //공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_codelist0",selecttype:"A",targetObj:div_search.cbo_WSS}
			 ,{code:"IS22", dsName:"ds_codelist1",selecttype:"A",targetObj:div_search.cbo_bojong}
			,{code:"IS01", dsName:"ds_codelist2",targetObj:exGrid00,bindcolumn:"보험사코드", edit:"true"}
			// ,{code:"IS01", dsName:"ds_codelist2",targetObj:exGrid00,bindcolumn:"보험사코드"}
			 ,{code:"IS22", dsName:"ds_codelist3",targetObj:exGrid00,bindcolumn:"보종코드"}
			,{code:"IS106", dsName:"ds_codelist4",targetObj:exGrid00,bindcolumn:"보종상세코드"}		 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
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
 	 var gbnWonsusa, gbnBohum, pCD, pNM;
		 gbnWonsusa = comSys.transNullToEmpty(div_search.cbo_WSS.value);
		 pCD = comSys.transNullToEmpty(div_search.edt_pCD.value);
		 pNM = comSys.transNullToEmpty(div_search.edt_pNM.value);
		 gbnBojong = comSys.transNullToEmpty(div_search.cbo_bojong.value);
		 
		 
		 ds_input.setColumn(0,"보험사코드",gbnWonsusa);
		 ds_input.setColumn(0,"보험상품코드",pCD);
		 ds_input.setColumn(0,"보험상품명",pNM);
		 ds_input.setColumn(0,"보종코드",gbnBojong);
		 
	 
		fsp_clear();
		fsp_addSearch("company:ItemCodePgm_s", false);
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
// 	if(!comSys.isDsUpdateChk(ds_list))
// 	{
// 		comSys.showMsg("I0010","I"); 
// 		return;
// 		}	
    
    
    //밸리데이션 체크
   if(!comValid.isValid(exGrid00)) return;


	//trace(ds_list.saveXML());
	
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		fsp_clear();
		fsp_addSave(
			"company:ItemCodePgm_iu"	// insert
			, "company:ItemCodePgm_iu"	// update
			, "company:ItemCodePgm_d" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	
	
	ds_list.addRow();

	ds_list.setColumn(ds_list.rowposition,"상품군코드","*");
	ds_list.setColumn(ds_list.rowposition,"사용유무","T");	
	ds_list.setColumn(ds_list.rowposition,"보험사코드",div_search.cbo_WSS.value);
	
	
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
        
        fn_search();
        
    }
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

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
		ds_list.updatecontrol = false;
		fn_InsureSearch();
	}
    
    this.setWaitCursor(false, true);
}

/**
 * 엑셀 매칭
 */
function fn_InsureSearch(){

	var sInsure = '';
	var sBojong = '';
	var sBojongD = '';
	var nRow = -1;
	
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
	
		sInsure = ds_list.getColumn(i,"보험사코드");
		sBojong = ds_list.getColumn(i,"보종코드");
		sBojongD = ds_list.getColumn(i,"보종상세코드");
	
		if (!Base.isEmpty(sInsure) && !Base.isEmpty(sBojong)){	
			
			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);

			nRow = ds_codelist2.findRow("NM_CODE",sInsure);
			ds_list.setColumn(i,"보험사코드",ds_codelist2.getColumn(nRow,"CD_CODE"));
			
			nRow = ds_codelist3.findRow("NM_CODE",sBojong);
			ds_list.setColumn(i,"보종코드",ds_codelist3.getColumn(nRow,"CD_CODE"));
			
			nRow = ds_codelist4.findRow("NM_CODE",sBojongD);
			ds_list.setColumn(i,"보종상세코드",ds_codelist4.getColumn(nRow,"CD_CODE"));

			
		}

	} 
	
	ds_list.updatecontrol = true;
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
	//comSys.exportExcel2(Grid00, "상품코드_양식", "상품코드_양식", false);
	comSys.ExportMultSheet("상품코드_양식", "Grid00::Sheet1::TITLE1,Grid01::참고::TITLE2"); //Sheet1 여러개일 때
}
