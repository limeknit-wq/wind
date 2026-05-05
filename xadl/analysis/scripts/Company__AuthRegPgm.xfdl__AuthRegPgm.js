// /********************************************************************************
//  * Name			: AuthRegPgm.xfdl
//  * Title			: 권한등록
//  * Desc			: 권한등록
//  * 작성자		: 손혜진
//  * 작성일		: 2016.07.19
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 // 오늘날짜 가져오기
var objDate = new Date();	
fv_sDate = objDate.toFormatString("%Y%m%d");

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
	
	exGrid00.valid = "권한코드|required^권한명|required^권한분류|required^순서|required";
    
    //공통코드 설정
	var param = [
			 {code:"OG25", dsName:"ds_codelist0",selecttype:"A",targetObj:div_search.cbo_gbn}
			 ,{code:"OG25", dsName:"ds_codelist2",targetObj:exGrid00,bindcolumn:"권한분류"}//, edit:"false"} 
			 	 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 조직권한 가져오기.
	fnc_getComboData();
	//fn_comboSearch();
	
    div_search.Combo00.index = 0;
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
 	 var sGbn = comSys.transNullToEmpty(div_search.cbo_gbn.value);
		 
		 
		 ds_input.setColumn(0,"조직레벨",sGbn);
	
		
		fsp_clear();
		fsp_addSearch("10.metlife/company:AuthRegPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,"MOD=L"// args 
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
			  "10.metlife/company:AuthRegPgm_i"	// insert
			, "10.metlife/company:AuthRegPgm_u"	// update
			, "10.metlife/company:AuthRegPgm_d"    // delete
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
  
	
	var nRow = ds_list.addRow();

	ds_list.setColumn(nRow,"사용여부",0);
	//ds_list.setColumn(nRow,"등록사원코드",gv_userId);
	//ds_list.setColumn(nRow,"수정사원코드",gv_userId);
	//ds_list.setColumn(nRow,"등록일자",fv_sDate);
	//ds_list.setColumn(nRow,"수정일자",fv_sDate);
	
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

function fn_afterSearch2(ErrorCode, ErrorMsg)
{
     sta_gridListCnt00.text = comSys.getGridRowCntText(ds_sawon);
     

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
 * 권한리스트 가져오기
 */
function fn_comboSearch()
{
		fsp_clear();
		fsp_addSearch("10.metlife/company:AuthRegPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_combo=ds_output"	// outDs
			,"MOD=C"// args 
			,""
			,true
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


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
 * 사원리스트 조회
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	 var sRowData = ds_list.getColumn(ds_list.rowposition,"권한코드");
		 
		fsp_clear();
		fsp_addSearch("10.metlife/company:AuthRegPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_sawon=ds_output"	// outDs
			,"MOD=S 권한코드="+sRowData// args 
			,"fn_afterSearch2"
			,true
			);
			
			
}

function ds_combo_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	fn_search();
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_sawon))
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("권한을 변경 하시겠습니까?","Q"))
    {	
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "10.metlife/company:AuthRegPgm_02_u"	// update
			, "" // delete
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
			,"ds_input=ds_sawon:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}
