// /********************************************************************************
//  * Name			: FPDepositAccount.xfdl
//  * Title			: FP입금계좌관리
//  * Desc			: FP입금계좌관리
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.23
//  * 변경사항	:  


//	마감로직 추가해주기..
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_Close = '';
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
	
			  {code:"IS46", dsName:"ds_IS46", targetObj:exGrid00, bindcolumn:"BANKNM",edit:"false"}	//은행
	         ,{code:"IS12", dsName:"ds_IS12", targetObj:exGrid00, bindcolumn:"ACCTARGETYN",edit:"false"}	//정산
	         ,{code:"IS12", dsName:"ds_IS12_1", targetObj:exGrid00, bindcolumn:"DIVTARGETYN",edit:"false"} //분급
	         ,{code:"IS12", dsName:"ds_IS12_2", targetObj:exGrid00, bindcolumn:"STANDARDYN",edit:"false"} // 활동

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	fn_CloseCheck();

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
	var sDeptCd = fn_ogranLastVal();
	 
	fsp_clear();
	fsp_addSearch("pay:FPDepositAccount_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"MOD=S 점포코드="+sDeptCd	// args 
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


		// 서버 호출 
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"pay:FPDepositAccount_u"	// insert
			, ""	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		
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
        
        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        
        alert("정상 처리후 재조회 합니다.");
               
        fn_search();
    }
}


/**
 * 마감 콜백
 */
function fn_afterClose(){

	fv_Close = ds_close.getColumn(0,"YN_CLOSE");
	
	if (fv_Close == 'T'){
		
		pdp_commonBtn.btn_save.visible = false;
		
	}else{
	
		pdp_commonBtn.btn_save.visible = true;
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

 /**
 * 마감 체크
 */
function fn_CloseCheck()
{

	fsp_clear();
	fsp_addSearch("pay:FPDepositAccount_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_close=ds_output"	// outDs
		,"MOD=C"	// args 
		,"fn_afterClose"
		,true
		);
		
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 마감 등록, 취소
 */

function btn_CLOSE_onclick(obj:Button,  e:ClickEventInfo)
{
	alret("마감등록");
}

function btn_OPEN_onclick(obj:Button,  e:ClickEventInfo)
{
		alret("마감취소");
}

