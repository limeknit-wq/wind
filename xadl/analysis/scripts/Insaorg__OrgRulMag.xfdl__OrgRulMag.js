/********************************************************************************
 * Name			: BasicCode.xfdl
 * Title		: 코드 등록
 * Desc			: 코드 등록
 * 작성자		: 손혜진
 * 작성일		: 2016.1.29
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
 
 
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME   = comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");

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
	//grd_list.valid = "CL_CODE|required^NM_CODE|required^NUM_RELATION1|required^NUM_RELATION2|required";
	//grd_detail.valid = "CD_CODE|required^NM_CODE|required^NO_SORT|required^NUM_RELATION1|required^NUM_RELATION2|required";
	
	//공통코드 설정
	var param = [
	         {code:"IS21", dsName:"ds_IS21",    selecttype:"S",targetObj:div_search.cbo_sysGbn}   			// 점포구분
	        ,{code:"IS65_01", dsName:"ds_IS65_01"		, selecttype:"S",targetObj:div_search.cbo_sysGbn00}	// 점포규정등급
	        
 	        ,{code:"IS21", dsName:"ds_IS21_grid"		, targetObj:grd_list,bindcolumn:"점포구분"}		// 점포구분
	        ,{code:"IS65_01", dsName:"ds_IS65_01_grid"	, targetObj:grd_list,bindcolumn:"등급"}				// 점포규정등급
	        
	        ,{code:"IS21", dsName:"ds_IS21_grid2"		, targetObj:grd_detail,bindcolumn:"점포구분"}		// 점포구분
	        ,{code:"IS65_01", dsName:"ds_IS65_01_grid2"	, targetObj:grd_detail,bindcolumn:"등급"}			// 점포규정등급
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	
	
	fn_search();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search()
{
	var sOrgGbn = comSys.transNullToEmpty(div_search.cbo_sysGbn.value);
	var sLvl    = comSys.transNullToEmpty(div_search.cbo_sysGbn00.value);
	var sDate   = div_search.cp_monthCal00.getData();
		 	
    //if(!comValid.isValid(div_search)) return; 
	
	//if(!Base.isEmpty(gbnCDName)){ // 분류코드, 코드명으로 상세정보만 조회하기
	ds_list.enableevent = false;
    ds_list.clearData();
	ds_list.enableevent = true;  
	// 로우체인지 이벤트로 인해,  트랜젝션중복 방지처리.. clear,deleteall 들어가는거..자동이벤트발생시키는함수들사용시.
	
	ds_detail.enableevent = false;
	ds_detail.clearData();
	ds_detail.enableevent = true;
	
	fsp_clear();
	fsp_addSearch("insaorg:OrgRulMag_mst_s", false);  // fsp_addSearch는 주로 조회할때 사용
	// connect the server 
			fsp_callService("",""
							,""	// inDs
							,"ds_list=ds_output"	// outDs
							,"기준년월="+sDate+  //+" NM_CODE="+gbnCDName	// args 
							" 점포구분="+sOrgGbn+
							" 등급="+sLvl+
							" GBN=s"
							,"fn_afterSearch" //---- 콜백
							,true);	
	
	
}


/**
 * 저장 호출
 */
function fn_save()
{	

	
    //데이터셋의 데이터가 없으면 취소
    //if(ds_list.rowcount == 0) return;
    
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    
    //밸리데이션 체크
   // if(!comValid.isValid(div_detail)) return;
   
  // if(!comValid.isValid(grd_list)) return;
  // if(!comValid.isValid(grd_detail)) return;
   
     
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  "insaorg:OrgRulMag_mst_i"	// insert
			, "insaorg:OrgRulMag_mst_i"	// update
			, "insaorg:OrgRulMag_mst_d"	// delete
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
			,"ds_input=ds_list:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
		
		 fn_btn_enable();
		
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
								// ----------------- 그리드위 조회건수 표시
	 sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);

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
        
        bMainUpdate = false; 
		bDetailUpdate = false;
       
    }
    

}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 행 추가, 삭제 버튼 사용가능하게 해주기
function fn_btn_enable()
{	
	
    
    
	if(comSys.isDsUpdateChk(ds_detail))
	{	
		btn_01.enable = true;
		btn_02.enable = true;
	}
}
// 익월지급율,최종지급율,최종공제비율 구하기.... Row 변경시....
function fnc_columnChanged(row,colid){
   
   var iCostYul    = ds_list.getColumn(row,"비례경비");      // 비례경비
   var iRiskYul1   = ds_list.getColumn(row,"위험충당금1");   // 위험충당금1
   var iRecruitYul = ds_list.getColumn(row,"리쿠르팅1");     // 리쿠르팅
   var iRiskYul2   = ds_list.getColumn(row,"위험충당금2");   // 위험충당금2
   
   var iNxtPayYul  = ds_list.getColumn(row,"익월지급율");    // 익월지급율
   var iLastPayYul = ds_list.getColumn(row,"최종지급율");    // 최종지급율
   var iLastCostYul= ds_list.getColumn(row,"최종공제비율");  // 최종공제비율

   // 익월지급율 = 1- 비례경비-위험충당금1-리쿠르팅-위험충당금2
   // 최종지급율 = (1- 비례경비-위험충당금1-리쿠르팅-위험충당금2) + 위험충당금1
   // 최종공제비율 = 1 - ((1- 비례경비-위험충당금1-리쿠르팅-위험충당금2) + 위험충당금1)
   
   iNxtPayYul = 1- iCostYul - iRiskYul1 - iRecruitYul - iRiskYul2;
   iLastPayYul  = iNxtPayYul + iRiskYul1;
   iLastCostYul = 1 - iLastPayYul;  
   
   ds_list.setColumn(row,"익월지급율"    ,iNxtPayYul);
   ds_list.setColumn(row,"최종지급율"    ,iLastPayYul);
   ds_list.setColumn(row,"최종공제비율"  ,iLastCostYul);
      
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


/**
 * grd_list 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//if(ds_list.rowcount == 0) return;
	if(!comValid.isValid(grd_list)) return;
	
	var nRow = ds_list.addRow();
	//ds_list.setColumn(nRow,"CD_CODE","*");
	ds_list.setColumn(nRow,"종료년월","999912"); 
	ds_list.setColumn(nRow,"기본경비","0"); 
	ds_list.setColumn(nRow,"비례경비","0"); 
	ds_list.setColumn(nRow,"위험충당금1","0"); 
	ds_list.setColumn(nRow,"리쿠르팅1","0"); 
	ds_list.setColumn(nRow,"위험충당금2","0"); 
	ds_list.setColumn(nRow,"익월지급율","0"); 
	ds_list.setColumn(nRow,"최종공제비율","0"); 
	bMainUpdate = true;
	 

}

/**
 * grd_detail 행추가
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
/*
	if (ds_list.rowcount == 0)
        {
            alert("복사할 행이 없습니다.")
            return;
        }	
    var rRow = ds_list.rowposition;  // 현재위치  
	var nRow = rRow + 1;		     // 복사할위치
        ds_list.insertRow(nRow);	
	    ds_list.copyRow(nRow,ds_list,rRow);     
	    ds_list.rowposition = nRow;   
	    
*/	    

	
	if(ds_list.rowcount == 0) return;
	
	//if(!comValid.isValid(div_detail)) return;
	
	var nRow = ds_list.rowposition+1;
	var sGbn = ds_list.getColumn(ds_list.rowposition,"점포구분");
	var sLvl = ds_list.getColumn(ds_list.rowposition,"등급");
	var rRow = ds_list.rowposition;  // 현재위치  
	 
	ds_list.insertRow(nRow);
	ds_list.setColumn(nRow,"점포구분",sGbn);
	ds_list.setColumn(nRow,"등급",sLvl); 
	ds_list.setColumn(nRow,"종료년월","999912"); 
	ds_list.setColumn(nRow,"기본경비",ds_list.getColumn(rRow,"기본경비")); 
	ds_list.setColumn(nRow,"비례경비",ds_list.getColumn(rRow,"비례경비")); 
	ds_list.setColumn(nRow,"위험충당금1",ds_list.getColumn(rRow,"위험충당금1")); 
	ds_list.setColumn(nRow,"리쿠르팅1",ds_list.getColumn(rRow,"리쿠르팅1")); 
	ds_list.setColumn(nRow,"위험충당금2",ds_list.getColumn(rRow,"위험충당금2")); 
	ds_list.setColumn(nRow,"익월지급율",ds_list.getColumn(rRow,"익월지급율")); 
	ds_list.setColumn(nRow,"최종공제비율",ds_list.getColumn(rRow,"최종공제비율")); 
	ds_list.setColumn(nRow,"정렬순서",ds_list.getColumn(rRow,"정렬순서")); 
	ds_list.rowposition = nRow;
 
}

/**
 * 상세조회하기
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
   
    if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return;
    
	var sOrgGbn = ds_list.getColumn(ds_list.rowposition,"점포구분");
	var sLvl = ds_list.getColumn(ds_list.rowposition,"등급"); 
	
	//if(!comValid.isValid(div_search)) return;
     
	fsp_clear();
	fsp_addSearch("insaorg:OrgRulMag_mst_s", false);  // fsp_addSearch는 주로 조회할때 사용
	// connect the server 
	
			fsp_callService("",""
							,""	// inDs
							,"ds_detail=ds_output"	// outDs
							,"점포구분="+sOrgGbn+ 	// args 
							" 등급="+sLvl+
							" GBN=h"
							,"fn_afterSearch" //---- 콜백
							,true);	
		 			 
}

/**
 * 분류 행 삭제하기
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;

	 
	bMainUpdate = false; 

	
	

}

/**
 * 상세 행 삭제하기
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_detail.rowcount == 0) return;
	ds_detail.enableevent = false;
	ds_detail.deleteRow(ds_detail.rowposition);
	ds_detail.enableevent = true;
	
	// 분류 행추가, 삭제 제어
	btn_01.enable = true;
	btn_02.enable = true;
	
	bDetailUpdate = false;

}





/**
 * 상세 행 추가or 수정시 제어
 */
function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{	
	/*var gbnCDName = comSys.transNullToEmpty(div_search.edt_gbnCDName.value);
	if(Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_detail)==true){ 
		alert("        수정중 상세로 이동 불가 ");
		return false;
	}
*/
}

/**
 * 코드명으로 검색할 시 분류명 입력 제어
 */
function div_search_edt_gbnCDName_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	div_search.edt_gbnCode.value = "";
	div_search.edt_gbnName.value = "";
	div_search.edt_gbnName.enable = false;
	div_search.edt_gbnCode.enable = false;
	
}

function div_search_edt_gbnCDName_onkillfocus(obj:Edit, e:KillFocusEventInfo)
{
	div_search.edt_gbnName.enable = true;
	div_search.edt_gbnCode.enable = true;
}


/**
 * 분류명으로 검색할 시 코드명 입력 제어
 */

function div_search_edt_gbnName_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	div_search.edt_gbnCDName.value = "";
	div_search.edt_gbnCDName.enable = false;
	
}

function div_search_edt_gbnName_onkillfocus(obj:Edit, e:KillFocusEventInfo)
{
	div_search.edt_gbnCDName.enable = true;
}

function div_search_edt_gbnCode_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	div_search.edt_gbnCDName.value = "";
}
 

function div_search_cbo_sysGbn00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	fn_search();
}

function div_search_cbo_sysGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	fn_search();
}

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{ 
	fnc_columnChanged(e.row,e.columnid);
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(grd_list, "","Sheet1",false);   
    }
}
