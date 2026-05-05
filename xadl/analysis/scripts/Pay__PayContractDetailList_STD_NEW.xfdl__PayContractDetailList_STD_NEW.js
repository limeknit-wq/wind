/********************************************************************************
 * Name			: PayContractDetailList_STD_NEW.xfdl
 * Title		: 수수료건별리스트(표준)_조직기준
 * Desc			: 수수료건별리스트(표준)_조직기준
 * 작성자		: 백성흠
 * 작성일		: 2020.08.06
 * 변경사항	    : 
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
	
	//공통코드 설정
	var param = [ 	        
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사(검색영역)
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.exOrgan00.exFn_compoClear();
	div_search.exOrgan00.SetComboCnt = 5; //콤보갯수변경
	div_search.exOrgan00.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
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
	ds_list.clearData();
	ds_input.clearData();
	ds_input.addRow();
	
	var	sDate    = div_search.cp_monthCal00.getData();
	
	if (Base.isEmpty(sDate)) {
		comSys.showMsg("업적년월을 입력해 주세요!","I");
		div_search.cp_monthCal00.setFocus();
		return;
	}
	
	var nDeptCD	 = div_search.exOrgan00.getData();
	var	cntrCd	 = comSys.transNullToEmpty(div_search.Edit00.value);
	var insGbn 	 = comSys.transNullToEmpty(div_search.rdo_insGbn.value);
	var insureCD = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var empCode  = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
	var gbn 	 = comSys.transNullToEmpty(div_search.Combo01.value);
	var JojicGBN = comSys.transNullToEmpty(div_search.rdo_JojicGbn.value);  //모집/수금   

    //수금자선택시에는 업적년월 2020.06월 이후부터 가능(※2020.08.07 백성흠)
	if (JojicGBN == "수금" && sDate <= "202005") {
		comSys.showMsg("수금자 선택 조회시에는 [업적년월: 2020.06월] 이후부터 가능","I");
		div_search.cp_monthCal00.setFocus();
		return;
	}
	
	ds_input.setColumn(0,"구분",gbn);
	ds_input.setColumn(0,"업적년월",sDate);
	ds_input.setColumn(0,"본부코드",nDeptCD[0].code);
	ds_input.setColumn(0,"지사코드",nDeptCD[1].code);
	ds_input.setColumn(0,"지점코드",nDeptCD[2].code);
	ds_input.setColumn(0,"센터코드",nDeptCD[3].code);
	ds_input.setColumn(0,"팀코드",nDeptCD[4].code);
	ds_input.setColumn(0,"사원코드",empCode);
	ds_input.setColumn(0,"증권번호",cntrCd);
	ds_input.setColumn(0,"보험사구분",insGbn);
	ds_input.setColumn(0,"보험사코드",insureCD);
	ds_input.setColumn(0,"조회조직구분",JojicGBN); //모집,수금
	
	fsp_clear();
	//SP : P_Pay_증권번호별수수료_표준_조직
	fsp_addSearch("pay:PayContractDetailList_STD_NEW_S", false);	
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"" // args 
		,"fn_afterSearch"
		,false
		,false
		,false
	);
	
	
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
 
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrgan00.getData();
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

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }
}

function btn_dwnExcel00_onclick(obj:Button,  e:ClickEventInfo)
{
    //CSV Save
	fn_excel_down("수수료건별리스트CSV",ds_list);
}

function fn_excel_down(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
     var virtualFile = FileDialog00.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
     var fileName = virtualFile.fullpath;     
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(dsNam.saveCSV());
	vfile.close();
}

function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value; 
	if(rdoVal == ""){
		ds_insure.filter(""); 
	}else{
		ds_insure.filter("STR_RELATION2 == '"+rdoVal+"' || NM_CODE == '- 전체 -'" ); 
	}
}

// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    div_search.edt_sawon_cd.value = rtn[0];
	div_search.edt_sawon_nm.value = rtn[1];
}
//사원조회 클리어
function fn_initSawon(inputCD, inputNM) {
	div_search.edt_sawon_cd.value = "";
	div_search.edt_sawon_nm.value = "";

}

//사원찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_searchSawon("사원코드", "사원명");
}
//사원찾기클리어
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_initSawon("사원코드", "사원명");
}
