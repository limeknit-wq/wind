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
	
	exGrid00.valid = "업적년월|required^지급일자|required^항목구분|required^수당항목명|required";
    
    //공통코드 설정
	var param = [
			  {code:"IS330", dsName:"ds_codelist0",selecttype:"A",targetObj:div_search.cbo_gbn} 
			 ,{code:"IS330", dsName:"ds_codelist2",selecttype:"A",targetObj:exGrid00,bindcolumn:"항목구분"}  
		];
		
	//공통코드 가져오기
	gfn_comCode(param); 
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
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
        var sDate = div_search.cp_monthCal00.getData();  // 업적년월
	    var sGbn  = comSys.transNullToEmpty(div_search.cbo_gbn.value); // 항목구분
	     
		fsp_clear();
		fsp_addSearch("account:PayEtcDeductMaster_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,"업적년월="+sDate+" 항목구분="+sGbn	// args 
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
			"account:PayEtcDeductMaster_i"	// insert
			, "account:PayEtcDeductMaster_i"	// update
			, "account:PayEtcDeductMaster_d" // delete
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
    var sDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	ds_list.setColumn(ds_list.rowposition,"업적년월",sDate);
	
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
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	
	var sYYMM = ds_list.getColumn(ds_list.rowposition,"업적년월");
	var sDate = ds_list.getColumn(ds_list.rowposition,"지급일자");
	//if(!comValid.isValid(div_detail)) return; 
	var nRow = ds_list.rowposition+1; 
	ds_list.insertRow(nRow);
	ds_list.setColumn(nRow,"업적년월",sYYMM);
	ds_list.setColumn(nRow,"지급일자",sDate);
	  
	ds_list.rowposition = nRow;
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
   if(confirm( "  [ 전월자동복사 ] 작업을 시작하겠습니까?", "Question", "Question"))
    {   
       fn_copyPreMonth();
    }
}
function fn_copyPreMonth()
{
        var sDate = div_search.cp_monthCal00.getData();  // 업적년월
        
	    fsp_clear();
		fsp_addSingle("account:PayEtcDeductMaster_c", "", 0, "", "N");
		
		fsp_callService(
			 ""  //actionName
			,""  //cmdName
			,""	 //inDs
			,""	 //outDs
			,"업적년월="+sDate  //otherArg
			,"fn_afterSave" // 데이터셋 후처리..
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,""  	//서비스요청 ID
		)
}

//지사용 데이터 생성
function btn_genJisa_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"업적년월",sDate);
	ds_list.setColumn(nRow,"항목구분","B");
	ds_list.setColumn(nRow,"수당항목명","지급수수료");
	ds_list.setColumn(nRow,"비고","지사용");
	
	nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"업적년월",sDate);
	ds_list.setColumn(nRow,"항목구분","B");
	ds_list.setColumn(nRow,"수당항목명","기타세전수수료");
	ds_list.setColumn(nRow,"비고","지사용");
	
	nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"업적년월",sDate);
	ds_list.setColumn(nRow,"항목구분","C");
	ds_list.setColumn(nRow,"수당항목명","기타세후수수료");
	ds_list.setColumn(nRow,"비고","지사용");
	
	nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"업적년월",sDate);
	ds_list.setColumn(nRow,"항목구분","C");
	ds_list.setColumn(nRow,"수당항목명","세후경비(경리)");
	ds_list.setColumn(nRow,"비고","지사용");
	
}
