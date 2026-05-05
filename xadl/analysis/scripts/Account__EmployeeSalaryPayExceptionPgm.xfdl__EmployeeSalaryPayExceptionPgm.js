// /********************************************************************************
//  * Name			: EmployeeSalaryPayExceptionPgm.xfdl
//  * Title			: 내근직 급여 예외자
//  * Desc			: 내근직 급여 예외자
//  * 작성자		: 손혜진
//  * 작성일		: 2016.04.21
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_Date;

 var gv_IsGridCheckAll = 0; // 그리드 전체 체크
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
	//exGrid00.valid = "APP_YYMM|required^CD_JOBRES|required^YN_USE|required";

	//공통코드 설정
	var param = [

			 {code:"IS10", dsName:"ds_IS10", targetObj:exGrid00, bindcolumn:"CD_JOBRES",edit:"false"} // 직책
			 ,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid01, bindcolumn:"CD_JOBRES",edit:"false"} // 직책
	         ,{code:"IS98", dsName:"ds_IS98", targetObj:exGrid00, bindcolumn:"YN_USE",edit:"false"} // 상태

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
	var sDeptCd = fn_ogranLastVal();
	
	var sDate = div_search.cp_monthCal00.getData();
	var sYN	= comSys.transNullToEmpty(div_search.cbo_status.value);
	
	
	
		ds_input.setColumn(0,"CD_DEPT",sDeptCd); 
		ds_input.setColumn(0,"SPAY_YYMM",sDate);
		ds_input.setColumn(0,"YN_SEND",sYN);
		
		fsp_clear();
		fsp_addSearch("account:EmployeeSalaryPayExceptionPgm_M_s", false);
		fsp_addSearch("account:EmployeeSalaryPayExceptionPgm_ET_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output1"
			+" ds_excep=ds_output2"// outDs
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
    if(!comSys.isDsUpdateChk(ds_excep))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
  // if(!comValid.isValid(exGrid00)) return;


   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
        
		fsp_clear();
		fsp_addSave(
			"account:EmployeeSalaryPayExceptionPgm_iu"	// insert
			, "account:EmployeeSalaryPayExceptionPgm_iu"	// update
			, "account:EmployeeSalaryPayExceptionPgm_d"	// delete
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
			,"ds_input=ds_excep:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}




/**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
	
	obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);

	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	if(e.col == 1 && gv_IsGridCheckAll==0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "YN_TARGET", "0");
		}
	}
	
	if(e.col == 1 && gv_IsGridCheckAll == 1){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "YN_TARGET", "1");
		}
	}
		
	dsObj.enableevent = true;
		
		
}
/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	  
  
	if (ds_list.rowcount == 0)
        {
            alert("추가할 데이터가 없습니다.")
            return;
        }
  
	var sData = "";
	var nRow = "";

	for (var i=0; i<ds_list.getRowCount(); i++) {
	
		sData = ds_list.getColumn(i,"YN_TARGET");
		
		if(sData == '1'){
			nRow = ds_excep.addRow();
			ds_excep.copyRow(nRow,ds_list,i);
		}
	
	}
               	
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_excep.enableevent = false;
	ds_excep.deleteRow(ds_excep.rowposition);
	ds_excep.enableevent = true;

}




/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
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
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_excep);
		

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


/**
 * 정산대상 전체 선택
 */
function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{	
	
	if (e.col == 0) {
		gf_SetGridCheckAll(obj, e);
	}
}

//ds_list.getRowType(currow)==16
//ds_list.getRowLevel(currow)<0



// function div_search_rdo_subsum_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
// {
// 	if(obj.value=='T'){ //열기	   
// 	    ds_list.keystring = "G:지점명";
// 	} 
// 	else {// 닫기	   
// 	   ds_list.keystring = "";   
// 	}
// 	
//     
// }

function div_search_rdo_subsum_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	
	if(obj.value == 'T'){
		ds_list.keystring = "G:CD_BRANCH,S:+순서2";
	}else{
		ds_list.keystring = "";
	}
}

