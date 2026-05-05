/********************************************************************************
 * Name			: ContractDataUploadList.xfdl
 * Title		: 계약데이터업로드현황
 * Desc			: 계약데이터업로드현황
 * 작성자		: 손혜진
 * 작성일		: 2020.12.03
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
	
	
	if(gv_orgAuthCode == '00'){ //전체권한자 일괄적용 버튼 활성화
		div_search.cbo_appDate.visible = true;
		div_search.btn_appDate.visible = true;
		div_search.edt_baseYYMM.visible = true;
		div_search.btn_baseYYMM.visible = true;
		div_search.cal_upWorkDate.visible = true;
		div_search.btn_upWorkDate.visible = true;
	}
	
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

	fsp_clear();
	fsp_addSearch("contract:ContractDataUploadList_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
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
			  ""	// insert
			, "contract:ContractDataUploadList_u"	// update
			, ""    // delete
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
     
     div_search.cal_workDate.value = ds_list.getMax("최종작업일");
     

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

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 수금반영일자/반영기준월/보유업로드작업일자 일괄 적용
**/
function fn_appBatch(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg(obj.text+" 하시겠습니까? \n ※일괄 적용 후 저장 필수!","Q")) return;
	
	var colNm = "";
	var appData = "";
	
	switch(obj.name){
		case "btn_appDate": //수금반영일자
			colNm = "수금반영일자";
			appData = comSys.transNullToEmpty(div_search.cbo_appDate.value);
			break;
		case "btn_baseYYMM": //반영기준월
			colNm = "보유반영기준월";
			appData = comSys.transNullToEmpty(div_search.edt_baseYYMM.value);
			break;
		case "btn_upWorkDate": //보유업로드작업일자
			colNm = "보유업로드일자";
			appData = comSys.transNullToEmpty(div_search.cal_upWorkDate.value);
			break;
	}
	
	for(var i=0;i<ds_list.rowcount;i++){
	
		ds_list.setColumn(i,colNm,appData);
	}

}
