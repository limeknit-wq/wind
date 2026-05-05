/********************************************************************************
 * Name			: OrgRecuritRul.xfdl
 * Title		: 점포_경과차별리쿠르팅비율
 * Desc			: 점포_경과차별리쿠르팅비율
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
var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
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
	           
	         // code:"IS21", dsName:"ds_IS21",    selecttype:"S",targetObj:div_search.cbo_sysGbn}   // 점포구분
	        {code:"IS65", dsName:"ds_IS65",    selecttype:"S",targetObj:div_search.cbo_sysGbn00}  // 지사등급
	        
	        
 	        // ,{code:"IS21", dsName:"ds_IS21_grid", targetObj:grd_list,bindcolumn:"점포구분"} // 점포구분
	        ,{code:"IS65", dsName:"ds_IS65_grid", targetObj:grd_list,bindcolumn:"점포등급코드"} // 지사등급
	        
	       // ,{code:"IS21", dsName:"ds_IS21_grid2", targetObj:grd_detail,bindcolumn:"점포구분"} // 점포구분
	       // ,{code:"IS65", dsName:"ds_IS65_grid2", targetObj:grd_detail,bindcolumn:"등급"} // 지사등급
	         
	       //,{code:"OG25", dsName:"ds_OrgGbn", selecttype:"S"}
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	 
	// 바로실행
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
	 
	var sLvl    = comSys.transNullToEmpty(div_search.cbo_sysGbn00.value);
	var sDate   = div_search.cp_monthCal00.getData();
		 	
    //if(!comValid.isValid(div_search)) return; 
	
	//if(!Base.isEmpty(gbnCDName)){ // 분류코드, 코드명으로 상세정보만 조회하기
	
	ds_list.clearData();
	ds_detail.clearData();
	 
	fsp_clear();
	fsp_addSearch("insaorg:OrgRecuritRul_s", false);  // fsp_addSearch는 주로 조회할때 사용
	// connect the server 
			fsp_callService("",""
							,""	// inDs
							,"ds_list=ds_output"	// outDs
							,"기준년월="+sDate+  
							" 점포등급="+sLvl+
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
   
    var sDate   = div_search.cp_monthCal00.getData(); 
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  "insaorg:OrgRecuritRul_i"	// insert
			, "insaorg:OrgRecuritRul_i"	// update
			, "insaorg:OrgRecuritRul_d"	// delete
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
			,"기준년월="+sDate	// args 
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

}

function fn_afterdtlSearch(ErrorCode, ErrorMsg) 
{       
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
    
	if(comSys.isDsUpdateChk(ds_list))
	{	
		btn_01.enable = true;
		btn_02.enable = true;
	}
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
	ds_list.setColumn(nRow,"종료년월","999912");
	//ds_list.setColumn(nRow,"등록사원코드",gv_userId); 
	bMainUpdate = true;
	
	// 상세정보 행추가, 삭제 제어
	//btn_03.enable = false;
	//btn_04.enable = false;

}

/**
 * grd_detail 행추가
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{	
	//if(ds_detail.rowcount == 0) return;
	if(!comValid.isValid(grd_detail)) return;

	var nRow = ds_detail.addRow();
	ds_detail.setColumn(nRow,"CL_CODE",ds_list.getColumn(ds_list.rowposition,"CL_CODE"));
	ds_detail.setColumn(nRow,"NUM_RELATION1",0);
	ds_detail.setColumn(nRow,"NUM_RELATION2",0);
	
	
	bDetailUpdate = true;
	
	// 분류 행추가, 삭제 제어
	btn_01.enable = false;
	btn_02.enable = false;
}

/**
 * 상세조회하기
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
   
    if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return;
    
	var sLvl    = ds_list.getColumn(ds_list.rowposition,"점포등급코드");
	var sPeriod = ds_list.getColumn(ds_list.rowposition,"경과차년도코드"); 
	var sDate   = div_search.cp_monthCal00.getData();
	//if(!comValid.isValid(div_search)) return;
     
      
	ds_detail.clearData();
	fsp_clear();
	fsp_addSearch("insaorg:OrgRecuritRul_dtl_s", false);  // fsp_addSearch는 주로 조회할때 사용
	// connect the server 
			fsp_callService("",""
							,""	// inDs
							,"ds_detail=ds_output"	// outDs
							,"기준년월="+sDate+  
							" 점포등급="+sLvl+
							" 경과차년도코드="+sPeriod+
							" GBN=a"
							,"fn_afterdtlSearch" //---- 콜백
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
 
function div_search_cbo_sysGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	fn_search();
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
    var sGrid = grd_list; // 그리드,   pv_menuTitle:메뉴명
    
	comSys.exportExcel2(sGrid,pv_menuTitle,pv_menuTitle,false); 
}
