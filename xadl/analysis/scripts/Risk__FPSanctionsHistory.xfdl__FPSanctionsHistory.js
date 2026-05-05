/********************************************************************************
 * Name			: FPSanctionsHistory.xfdl
 * Title		: FP제재이력
 * Desc			: FP제재이력
 * 작성자		: S.H.J
 * 작성일		: 2016.06.01
 * 변경사항	: 2016.12.23 김종원차장 항목 수정요청
	
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;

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
			
			 {code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_Insure} // 보험사
			, {code:"IS01", dsName:"ds_IS01_1", targetObj:exGrid00,bindcolumn:"보험사코드", edit:false} // 보험사
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	//밸리데이션 설정
	exGrid00.valid = "보험사코드|required^제재FP사원코드|required^제재사유|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
    
   
 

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
	var sInsure = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	var sNoEmp = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	var sDateS = div_search.cp_periodCal00.getData()[0];
	var sDateE = div_search.cp_periodCal00.getData()[1];
	
		ds_input.setColumn(0,"점포코드",sDeptCd);
		ds_input.setColumn(0,"시작일자",sDateS);
		ds_input.setColumn(0,"종료일자",sDateE);
		ds_input.setColumn(0,"제재FP사원코드",sNoEmp);
		ds_input.setColumn(0,"보험사코드",sInsure);
		
		
		fsp_clear();
		fsp_addSearch("risk:FPSanctionsHistory_s", false);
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
			"risk:FPSanctionsHistory_iu"	// insert
			, "risk:FPSanctionsHistory_iu"	// update
			, "risk:FPSanctionsHistory_d"	// delete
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
 // 오늘날짜 가져오기
	var objDate = new Date();
	
	fv_sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow; 
		nRow = ds_list.addRow();
		
		ds_list.setColumn(nRow,"접수일자",fv_sDate);
	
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
        
        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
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


/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(obj:Dataset){


	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

			
			if(!Base.isEmpty(rtn))
			{	
				if(obj.name == "ds_info"){
					ds_info.setColumn(ds_info.rowposition,"사원코드",rtn[0]);
					ds_info.setColumn(ds_info.rowposition,"사원명",rtn[1]);
				 }
				 
				 if(obj.name == "ds_list"){
				 
					obj.setColumn(obj.rowposition,"제재FP사원코드",rtn[0]);
					obj.setColumn(obj.rowposition,"제재FP사원명",rtn[1]);
					obj.setColumn(obj.rowposition,"제재FP소속코드",rtn[2]);
					obj.setColumn(obj.rowposition,"본부명",rtn[6]);
					obj.setColumn(obj.rowposition,"지사명",rtn[8]);
					obj.setColumn(obj.rowposition,"지점명",rtn[10]);
				
				} 
		}
						
		
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	
	ds_info.setColumn(0,"사원코드","");
	ds_info.setColumn(0,"사원명","");
	fn_sawonSearch(ds_info);
	
}

/**
 * 그리드내 사번찾기 버튼클릭시 
 */
 
 function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_list.getRowType(ds_list.rowposition);
	
	if(e.col==7 && nRow==2){	// 4번째...col

		fn_sawonSearch(ds_list);
		
  }  
	
}

