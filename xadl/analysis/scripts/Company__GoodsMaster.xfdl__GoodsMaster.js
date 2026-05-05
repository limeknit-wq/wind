// /********************************************************************************
//  * Name			: InsuranceNM.xfdl
//  * Title			: 상품명-보종 등록/조회
//  * Desc			: 상품명-보종 등록/조회
//  * 작성자		: 손혜진
//  * 작성일		: 2016.02.19
//  * 변경사항	:  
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
	
	exGrid00.valid = "보험사코드|required^상품명|required^보종코드|required";
    
    //공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_codelist0",selecttype:"A",targetObj:div_search.cbo_WSS}
			 ,{code:"IS22", dsName:"ds_codelist1",targetObj:div_search.cbo_bohum}
			 ,{code:"IS01", dsName:"ds_codelist2",targetObj:exGrid00,bindcolumn:"보험사코드"}
			 ,{code:"IS22", dsName:"ds_codelist3",targetObj:exGrid00,bindcolumn:"보종코드"}
			 //,{code:"IS106", dsName:"ds_codelist4",targetObj:exGrid00,bindcolumn:"보종상세코드"}	
			 ,{code:"IS22", dsName:"ds_codelist5",targetObj:cbo_setBohum1}
			 ,{code:"IS106", dsName:"ds_codelist6",targetObj:cbo_setBohum2}	
		];
		
	//공통코드 가져오기
	gfn_comCode2(param);
	
	ds_codelist0.filter("STR_RELATION2 != ''");
	//ds_codelist1.filter("STR_RELATION2 != ''");
	
// 	var nrow = ds_codelist1.addRow();
// 	ds_codelist1.setColumn(nrow,"CL_CODE","IS22");
// 	ds_codelist1.setColumn(nrow,"CD_CODE","없음");
// 	ds_codelist1.setColumn(nrow,"NM_CODE","없음");
	
	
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
 	 var gbnWonsuGbn, gbnWonsusa, gbnBohum, pNM, PCODE;
 	     gbnWonsuGbn = comSys.transNullToEmpty(div_search.Radio00.text);
		 gbnWonsusa = comSys.transNullToEmpty(div_search.cbo_WSS.value);
		 gbnBohum = comSys.transNullToEmpty(div_search.cbo_bohum.value);
		 pNM = comSys.transNullToEmpty(div_search.edt_pNM.value);
		 PCODE = comSys.transNullToEmpty(div_search.edt_PCODE.value);
		 
		 ds_input.setColumn(0,"보험사구분",gbnWonsuGbn);
		 ds_input.setColumn(0,"보험사코드",gbnWonsusa);
		 ds_input.setColumn(0,"보종코드",gbnBohum);
		 ds_input.setColumn(0,"상품명",pNM);
		 ds_input.setColumn(0,"보험사상품코드",PCODE);
	 
		fsp_clear();
		fsp_addSearch("company:InsuranceNM_01_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""//"보험사코드="+gbnWonsusa+" 보종코드="+gbnBohum+" 상품명="+pNM	// args 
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


    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		fsp_clear();
		fsp_addSave(
			"company:InsuranceNM_01_i"	// insert
			, "company:InsuranceNM_01_u"	// update
			, "company:InsuranceNM_01_d" // delete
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
 * 조회 콜백
 */
function fn_afterMatching(){
	comSys.showMsg("보종매칭이 완료되었습니다.","I");
}

/**
 * 엑셀업로드 원수사 매칭
 */
function fn_afterSearch2(ErrorCode, ErrorMsg, TrId)
{	
	
	if (Base.isEmpty(ds_list.getColumn(TrId,"보험사코드")) || Base.isEmpty(ds_list.getColumn(TrId,"보종코드")) || Base.isEmpty(ds_list.getColumn(TrId,"보종상세코드"))){
	  
	    alert("입력정보가 맞지 않습니다..!!, 확인후 다시 올려주세요!!");
	    return;
	}


	ds_list.setRowType(TrId,Dataset.ROWTYPE_INSERT);
	
	ds_list.setColumn(TrId,"보험사코드",ds_insure.getColumn(0,"ISRCORPCD"));
    ds_list.setColumn(TrId,"보종코드",ds_bojong.getColumn(0,"ISRCORPCD"));
	ds_list.setColumn(TrId,"보종상세코드",ds_bojongD.getColumn(0,"ISRCORPCD"));
	
	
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
		//fv_saveBtn.enable = true;
	}
    
    this.setWaitCursor(false, true);
    
    fn_InsureSearch();
}

/**
 * 엑셀 매칭
 */
function fn_InsureSearch(){

	var sInsure = '';
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
	
		sInsure = ds_list.getColumn(i,"보험사코드");
		sBojong = ds_list.getColumn(i,"보종코드");
		sBOjongD = ds_list.getColumn(i,"보종상세코드");
		
		     	fsp_clear();
				fsp_addSearch("company:ItemCodePgm_excel_insure", false);
				fsp_addSearch("company:ItemCodePgm_excel_bojong", false);
				fsp_addSearch("company:ItemCodePgm_excel_bojongD", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_insure=ds_output"
						+" ds_bojong=ds_output2"
						+" ds_bojongD=ds_output3"// outDs
					,"보험사코드="+sInsure+" 보종코드="+sBojong+" 보종상세코드="+sBOjongD// args 
					,"fn_afterSearch2"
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
// 보험사 구분
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	if(obj.value <> "") {
		ds_codelist0.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + obj.value + "'");
	} else {
		ds_codelist0.filter("STR_RELATION2 != ''");
	}
}

/**
 * 엑셀 업로드
 */
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_exUpload(ds_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo) {
    
    var sInsure = '';
	  
		
		     	fsp_clear();
				fsp_addSearch("company:ItemCodePgm_s_excelform", false); 
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_excel2=ds_output" 
					,""// args 
					,"dwn_excel"
					,true   //isErrorNotCall
					,false  //isNotShow
					,true  //isSync
					,""  //서비스요청 ID
					);
		 

}
function dwn_excel(){
	//comSys.exportExcel2(Grid00, "상품코드_양식", "상품코드_양식", false);
	comSys.ExportMultSheet("상품명_보종_양식", "Grid00::Sheet1::TITLE1,Grid01::참고::TITLE2"); //Sheet1 여러개일 때
}
function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.cell == 0) { // 전체 체크
		var chkVal = obj.getCellProperty("Head", 0, "text");
		var setVal = "";
		
		if(chkVal == "1") {
			setVal = "1";
		} else {
			setVal = "0";
		}
		
		var ds = obj.binddataset;
		
		obj.redraw(false);
		ds.enableevent = false;
		
		for(var i = 0; i < ds.rowcount; i++) {
			ds.setColumn(i, "체크", setVal);
		}
		
		obj.redraw(true);
		ds.enableevent = true;
	}
}

function btnApply_onclick(obj:Button,  e:ClickEventInfo)
{
	var sBo1 = cbo_setBohum1.value;
	var sBo2 = cbo_setBohum2.value;
	var curRow = '';
	
	for ( var i = 0; i < ds_list.rowcount; i++)
	{
		curRow = ds_list.getColumn(i,"체크");
		
		if (curRow == '1')
		{
			ds_list.setColumn(i,"보종코드",sBo1);
			//ds_list.setColumn(i,"보종상세코드",sBo2);
		}
	}
	
}

//보종 매칭
function Matching(obj:Button,  e:ClickEventInfo)
{	
	var Gbn = div_search.Radio00.value;
	var insu = div_search.cbo_WSS.value;
	
	if(Gbn=="L") Gbn = "생보";
	else if(Gbn=="N") Gbn = "손보";
	else if(Base.isEmpty(Gbn)) Gbn = "";
	
	
	if(Base.isEmpty(insu)) insu ="전체"
	else{
		var idx = ds_codelist0.findRow("CD_CODE",insu);
		insu = ds_codelist0.getColumn(idx,"NM_CODE");
	}
	
	var gbnWonsuGbn = comSys.transNullToEmpty(div_search.Radio00.text);
	var gbnWonsusa = comSys.transNullToEmpty(div_search.cbo_WSS.value);
	
	ds_input.setColumn(0,"보험사구분",gbnWonsuGbn);
	ds_input.setColumn(0,"보험사코드",gbnWonsusa);
	
    if(comSys.showMsg(Gbn+" "+insu+" 보종 매칭을 진행하시겠습니까?","Q"))
    {	
		fsp_clear();
		fsp_addSearch("company:Complementary_matching", false); 
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,""	// outDs
			,""//
			,"fn_afterMatching"
			,true
			);
	}
}
