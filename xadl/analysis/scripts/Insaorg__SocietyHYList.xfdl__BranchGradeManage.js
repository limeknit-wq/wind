/********************************************************************************
 * Name			: SocietyRegistedBranchList.xfdl
 * Title		: 점포현황
 * Desc			: 점포현황
 * 작성자		: 
 * 작성일		: 2016.05.17
 * 변경사항	: S.H.J 2017.02.19 조직컴포넌트, 권한셋팅 수정
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
  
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
	
	//var param = [
	
	       //   {code:"IS20", dsName:"ds_is20", selecttype:"B",targetObj:exGrid00, bindcolumn:"지역코드", edit: "false"} // 점포구분 	  

	//	];
		
	//공통코드 가져오기
	//gfn_comCode(param);	
	
	//div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode;  //소속상위코드 	
	
	if(gv_orgAuthCode != '00'){
	
		//exGrid00.deleteContentsCol(4); //개인정보유출관련 핸드폰번호 본사직원만 보이게 
	}
	
	div_search.cbo_cdType.index=1;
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
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = gv_DeptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sBonjumYN = div_search.cbo_cdType.value; // 협회등록여부
	var deptNm = comSys.transNullToEmpty(div_search.edt_JumpoNm.value);
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "협회등록유무", sBonjumYN);
	ds_input.setColumn(0, "점포명", deptNm);

	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_HYList", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs 
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		);
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	  
		//마감상태체크
	fn_CloseCheck("btn_01");

}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	//마감상태체크
	fn_CloseCheck("btn_02");
}



 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}


/**
 * 저장 호출
 */


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	 
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition = -1;
	
}

/**
 * 저장 콜백
 */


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
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//조직명 모두표시
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	var sGrid;  // 그리드명
	var sSheetName = 'Sheet1'; // 시트명
	var sFileName = '점포현황'; // 파일명
  
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid01, sFileName,sSheetName);   
	} 
}


function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}


function div_search_onkeydown(obj:Combo, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

function div_search_onkeydown1(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

//시작 ==========================권한에 따른 조직컴포넌트 셋팅 ====================================================
/**
 *	점포리스트 조회
 */
function fn_searchCdDept(){

    fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_cdDept=ds_output"	// outDs
		,"구분=AL"	// args  //2016.10.19 정리된후 G1으로 바꾸기		 
		,"fn_afterCdDept"
		,true
		);
}

 /**
 *	조직 Dataset 셋팅
 */
function fn_afterCdDept(){
	var oCodeInputDs;
	var oComp;
	var sCodeColumn = "점포코드";
	var sDataColumn = "점포명";
	
	var nComboCnt = div_search.cbo_cdDept.components.length;
	
	for(var i=0; i<nComboCnt; i++)
    {
		oComp = div_search.cbo_cdDept.components["cdDept_"+i]; 
		oCodeInputDs = comSys.isCheckDs(this,"ds_cdDept_"+i);
		oCodeInputDs.addColumn("점포코드","string");
		oCodeInputDs.addColumn("점포명","string");
	 
		if(i == 0){
			ds_cdDept.filter("점포코드 =='' || 점포분류 < 03");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.keystring = "S:+순서";
			
		}else if(i == 1){
			ds_cdDept.filter("점포코드 =='' || 점포분류 == 04");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.filter("점포코드 == ''");
		}else if(i == 2){
			ds_cdDept.filter("점포코드 =='' || 점포분류 == 05");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.filter("점포코드 == ''");
		}else if(i == 3){
			ds_cdDept.filter("점포코드 =='' || 점포분류 >= 06");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.filter("점포코드 == ''");
		}

		oComp.innerdataset = oCodeInputDs;
        oComp.codecolumn = sCodeColumn;
        oComp.datacolumn = sDataColumn;
		oComp.index = 0;
    }    
    
    //권한셋팅
    fn_AuthSetting();
}

 /**
 *	권한셋팅 (이 부분만 권한 수정 하면 됩니다.)
 */
function fn_AuthSetting(){
	
	//if(gv_orgAuthCode != '00'){
	//	ds_cdDept_0.filter("점포코드 !='0000000010'");
	//}
	
// 	//G99시스템관리자=00008,
// 		if (fv_sAuth == "00008")
// 		{
// 			div_search.cbo_cdDept.cdDept_0.enable = true;
// 			div_search.cbo_cdDept.cdDept_1.enable = true;
// 			div_search.cbo_cdDept.cdDept_2.enable = true;
// 			div_search.cbo_cdDept.cdDept_3.enable = true;
// 			
// 		}
// 
// 		//2014.12.29
// 		//A00대표이사=00001
// 		//A01대표이사(비상근)=00002
// 		//A02고문=00003
// 		//A03감사(비상근)=00004
// 		//A04사외이사=00005
// 		//A05자문위원=00006
// 		//G00본사팀장=00030
// 		//G01본사팀원=00030
// 		//G90???
// 		else if ((fv_sAuth == "00001") ||
// 				 (fv_sAuth == "00002") ||
// 				 (fv_sAuth == "00003") ||
// 				 (fv_sAuth == "00004") ||
// 				 (fv_sAuth == "00005") ||
// 				 (fv_sAuth == "00006") ||
// 				 (fv_sAuth == "00030")  )
// 		{
// 		
// 			div_search.cbo_cdDept.cdDept_0.enable = true;
// 			div_search.cbo_cdDept.cdDept_1.enable = true;
// 			div_search.cbo_cdDept.cdDept_2.enable = true;
// 			div_search.cbo_cdDept.cdDept_3.enable = true;
// 							
// 		}
// 		//B00본부장=02001본부장A
// 		else if (fv_sAuth == "02001")
// 		{
// 		
// 			div_search.cbo_cdDept.cdDept_0.enable = true;
// 			div_search.cbo_cdDept.cdDept_1.enable = true;
// 			div_search.cbo_cdDept.cdDept_2.enable = true;
// 			div_search.cbo_cdDept.cdDept_3.enable = true;
// 				
// 		}
// 		//B01본부사무국장=02003본부관리자A
// 		else if (fv_sAuth == "02003")
// 		{
// 		
// 			div_search.cbo_cdDept.cdDept_0.enable = true;
// 			div_search.cbo_cdDept.cdDept_1.enable = true;
// 			div_search.cbo_cdDept.cdDept_2.enable = true;
// 			div_search.cbo_cdDept.cdDept_3.enable = true;
// 				
// 		}
// 		//C00지사장=04001지사장A
// 		//C01지사총무=04007지사총무A
// 		//C02지사관리자=04004지사관리자A
// 		else if ((fv_sAuth == "04001") ||
// 				 (fv_sAuth == "04007") ||
// 				 (fv_sAuth == "04004"))  
// 		{                             
// 			if ( gv_userId <> '205669'){
// 			
// 				div_search.cbo_cdDept.cdDept_0.enable = false;
// 				div_search.cbo_cdDept.cdDept_0.value  = fv_bonbu;
// 				fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_0);
// 			    div_search.cbo_cdDept.cdDept_1.enable = true;
// 			    div_search.cbo_cdDept.cdDept_2.enable = true;
// 			    div_search.cbo_cdDept.cdDept_3.enable = true;
// 			    
// 			}
// 				
// 		}
// 		//E00지점장=05001지점장A
// 		//E01지점총무=05007지점총무A
// 		//E02지점관리자=05004
// 		else if ((fv_sAuth == "05001") ||
// 				 (fv_sAuth == "05007") ||
// 				 (fv_sAuth == "05004"))
// 		{
// 		
// 			div_search.cbo_cdDept.cdDept_0.enable = false;
// 			div_search.cbo_cdDept.cdDept_1.enable = false;
// 			div_search.cbo_cdDept.cdDept_2.enable = false;
// 			div_search.cbo_cdDept.cdDept_0.value = fv_bonbu;
// 			fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_0);
// 			div_search.cbo_cdDept.cdDept_1.value = fv_jisa;
// 			fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_1);
// 			div_search.cbo_cdDept.cdDept_2.value = fv_jijum;
// 			fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_2);
//                                            
// 			div_search.cbo_cdDept.cdDept_3.enable = true; 
// 				
// 		}
// 		else 
// 		{
// 			//	
// 		}
// 		
// 		
// 		//2016.08.03
//         //이정근 회장님 지시사항(박종규 차장)
//         //대전지사 김동겸대표
// 		if ( gv_userId == '205669')
// 		{
// 			div_search.cbo_cdDept.cdDept_0.enable = true;
// 			div_search.cbo_cdDept.cdDept_1.enable = true;
// 			div_search.cbo_cdDept.cdDept_2.enable = true;
// 			div_search.cbo_cdDept.cdDept_3.enable = true;
// 		}   

}

/**
 *	조직콤보 값 바뀔시 해당 조직 셋팅
 */
function fn_deptComboItemChanged(obj:Combo, e:ItemChangeEventInfo)
{
	if(obj.name == "cdDept_0"){				//본부
		ds_cdDept_1.filter("점포코드 == '' || 직상점포코드 == '"+obj.value+"'");
		ds_cdDept_2.filter("점포코드 == ''");
		ds_cdDept_3.filter("점포코드 == ''");
		div_search.cbo_cdDept.cdDept_1.index = 0;
		div_search.cbo_cdDept.cdDept_2.index = 0;
		div_search.cbo_cdDept.cdDept_3.index = 0;
	}else if(obj.name == "cdDept_1"){		//지사
		ds_cdDept_2.filter("점포코드 == '' || 직상점포코드 == '"+obj.value+"'");
		ds_cdDept_3.filter("점포코드 == ''");
		div_search.cbo_cdDept.cdDept_2.index = 0;
		div_search.cbo_cdDept.cdDept_3.index = 0;
	
	}else if(obj.name == "cdDept_2"){		//지점
		ds_cdDept_3.filter("점포코드 == '' || 직상점포코드 == '"+obj.value+"'");
		div_search.cbo_cdDept.cdDept_3.index = 0;
	}
}

/**
 *	조직콤보 값 가져오기
 */
function getData()
{
    var aVal = [];
    var oVal = {};
    var oComp;
    
    for(var i=0; i<div_search.cbo_cdDept.components.length; i++)
    {
        oVal = {};
        
        oComp = div_search.cbo_cdDept.components["cdDept_"+i]; 
        oVal.code = oComp.value;
        oVal.data = oComp.text;
        //oVal.id   = oComp.name;
        
        aVal[i] = oVal;
    }
    
    return aVal;
}

/**
 *	최종선택 조직값 가져오기
 */
function fn_ogranLastVal2(){

	var aData = getData();
	
	var sDeptCd = "";

	for(var i=0; i<aData.length; i++)
	{
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd ==''){
		sDeptCd = '0000000000';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
	}
	
	return sDeptCd;
}


// 끝 ==========================권한에 따른 조직컴포넌트 셋팅 ====================================================

