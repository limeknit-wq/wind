// /********************************************************************************
//  * Name			: EmployeeSalaryPayTablePgm.xfdl
//  * Title			: 내근직 급여 테이블
//  * Desc			: 내근직 급여 테이블
//  * 작성자		: 손혜진
//  * 작성일		: 2016.04.20
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_Date;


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
	exGrid00.valid = "APP_YYMM|required^CD_JOBRES|required^YN_USE|required";

	//공통코드 설정
	var param = [

			 {code:"IS10", dsName:"ds_IS10", targetObj:exGrid00, bindcolumn:"CD_JOBRES",edit:"false"} // 직책
	         ,{code:"IS98", dsName:"ds_IS98", targetObj:exGrid00, bindcolumn:"YN_USE",edit:"false"} // 상태

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var bToday = Base.date.addMonth(today, -1);
	
	div_search.cp_periodMonthCal00.setData([bToday, today]);
	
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
	var sDateS = div_search.cp_periodMonthCal00.getData()[0];
	var sDateE = div_search.cp_periodMonthCal00.getData()[1];
	var sYN	= comSys.transNullToEmpty(div_search.cbo_YN.value);
	
	
	
		ds_input.setColumn(0,"YN_USE",sYN);
		ds_input.setColumn(0,"SAPP_YYMM",sDateS);
		ds_input.setColumn(0,"EAPP_YYMM",sDateE);
		
		
		fsp_clear();
		fsp_addSearch("account:EmployeeSalaryPayTablePgm_s", false);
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
			"account:EmployeeSalaryPayTablePgm_iu"	// insert
			, "account:EmployeeSalaryPayTablePgm_iu"	// update
			, "account:EmployeeSalaryPayTablePgm_d"	// delete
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
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	//기본값 셋팅
		var nRow = ds_list.addRow();
		
		
		ds_list.setColumn(nRow,"BASE_SALARY",0);
		ds_list.setColumn(nRow,"BASE_SALARY",0);
		ds_list.setColumn(nRow,"NOTAX_FOOD",0); 
		ds_list.setColumn(nRow,"NOTAX_CAR",0);
		ds_list.setColumn(nRow,"BONUS_AMT",0);
		ds_list.setColumn(nRow,"PREPAY_AMT",0);
		ds_list.setColumn(nRow,"ETC_AMT",0);
		ds_list.setColumn(nRow,"PS_FOURINS1",0);
		ds_list.setColumn(nRow,"PS_FOURINS2",0);
		ds_list.setColumn(nRow,"PS_FOURINS3",0);
		ds_list.setColumn(nRow,"PS_FOURINS4",0);
		ds_list.setColumn(nRow,"TAX_INCOME",0);
		ds_list.setColumn(nRow,"TAX_AREA",0);
		ds_list.setColumn(nRow,"TAX_RURAL",0);
		ds_list.setColumn(nRow,"RTNTAX_INCOME",0);
		ds_list.setColumn(nRow,"RTNTAX_AREA",0);
		ds_list.setColumn(nRow,"ETC_DEDUCT",0);
		ds_list.setColumn(nRow,"CP_FOURINS1",0);
		ds_list.setColumn(nRow,"CP_FOURINS2",0);
		ds_list.setColumn(nRow,"CP_FOURINS3",0);
		ds_list.setColumn(nRow,"CP_FOURINS4",0);
		ds_list.setColumn(nRow,"CP_FOURINS5",0);
		ds_list.setColumn(nRow,"RETIRE_FUND",0);
		ds_list.setColumn(nRow,"PAY_TOTAL",0);
		ds_list.setColumn(nRow,"PERS_TOTAL",0);
		ds_list.setColumn(nRow,"CORP_TOTAL",0);
		ds_list.setColumn(nRow,"DEDUCT_TOTAL",0);
		ds_list.setColumn(nRow,"SALARY_AMOUNT",0);
		ds_list.setColumn(nRow,"ADD_DEDUCT",0);

                   	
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
 * 행복사
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if (ds_list.rowcount == 0)
        {
            alert("복사할 행이 없습니다.")
            return;
        }
	
	var sRP = ds_list.rowposition
	
	var nRow = ds_list.addRow();
	
        ds_list.copyRow(nRow,ds_list,sRP);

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
 * 출력
 */

function fn_print()
{
this. print(false);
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




/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/




function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{	
	if(e.columnid == "BASE_SALARY" 	|| e.columnid == "NOTAX_FOOD" 	|| e.columnid == "NOTAX_CAR" 	|| e.columnid == "BONUS_AMT" 	|| 
	   e.columnid == "PREPAY_AMT" 	|| e.columnid == "ETC_AMT" 		|| e.columnid == "PS_FOURINS1" 	|| e.columnid == "PS_FOURINS2"	||
	   e.columnid == "PS_FOURINS3" 	|| e.columnid == "PS_FOURINS4" 	|| e.columnid == "TAX_INCOME" 	|| e.columnid == "TAX_AREA" 	||
       e.columnid == "TAX_RURAL" 	|| e.columnid == "RTNTAX_INCOME"|| e.columnid == "RTNTAX_AREA" 	|| e.columnid == "ETC_DEDUCT" 	|| 
       e.columnid == "CP_FOURINS1"  || e.columnid == "CP_FOURINS2" 	|| e.columnid == "CP_FOURINS3" 	|| e.columnid == "CP_FOURINS4" 	|| 
       e.columnid == "CP_FOURINS5" 	|| e.columnid == "RETIRE_FUND" 	|| e.columnid == "ADD_DEDUCT" 	|| e.columnid == "PAY_TOTAL" 	||
       e.columnid == "PERS_TOTAL" 	|| e.columnid == "CORP_TOTAL" 	|| e.columnid == "DEDUCT_TOTAL" || e.columnid == "SALARY_AMOUNT" )
       {
			//지급총액
			ds_list.setColumn(e.row,"PAY_TOTAL",  ds_list.getColumn(e.row,"BASE_SALARY")
                                                + ds_list.getColumn(e.row,"NOTAX_FOOD")
                                                + ds_list.getColumn(e.row,"NOTAX_CAR"));
            //본인부담합계
            ds_list.setColumn(e.row,"PERS_TOTAL",  ds_list.getColumn(e.row,"PS_FOURINS1")
                                               + ds_list.getColumn(e.row,"PS_FOURINS2")
                                               + ds_list.getColumn(e.row,"PS_FOURINS3")
                                               + ds_list.getColumn(e.row,"PS_FOURINS4")
                                               + ds_list.getColumn(e.row,"TAX_INCOME")
                                               + ds_list.getColumn(e.row,"TAX_AREA")
                                               + ds_list.getColumn(e.row,"ETC_DEDUCT"));
            //회사부담합계                                           
            ds_list.setColumn(e.row,"CORP_TOTAL",ds_list.getColumn(e.row,"CP_FOURINS1")
                                               + ds_list.getColumn(e.row,"CP_FOURINS2")
                                               + ds_list.getColumn(e.row,"CP_FOURINS3")
                                               + ds_list.getColumn(e.row,"CP_FOURINS4")
                                               + ds_list.getColumn(e.row,"CP_FOURINS5")
                                               + ds_list.getColumn(e.row,"RETIRE_FUND")
                                               + ds_list.getColumn(e.row,"ADD_DEDUCT"));
            //공제총액                                                
            ds_list.setColumn(e.row,"DEDUCT_TOTAL",ds_list.getColumn(e.row,"PS_FOURINS1")
                                                 + ds_list.getColumn(e.row,"PS_FOURINS2")
                                                 + ds_list.getColumn(e.row,"PS_FOURINS3")
                                                 + ds_list.getColumn(e.row,"PS_FOURINS4")
                                                 + ds_list.getColumn(e.row,"TAX_INCOME")
                                                 + ds_list.getColumn(e.row,"TAX_AREA")
                                                 + ds_list.getColumn(e.row,"ETC_DEDUCT")
                                                 + ds_list.getColumn(e.row,"ADD_DEDUCT"));
            
            //차감지급액                                                  
            ds_list.setColumn(e.row,"SALARY_AMOUNT",ds_list.getColumn(e.row,"PAY_TOTAL")-ds_list.getColumn(e.row,"PERS_TOTAL"));
	                                                
	}
}
