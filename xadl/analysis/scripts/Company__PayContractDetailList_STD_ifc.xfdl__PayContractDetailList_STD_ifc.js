/********************************************************************************
 * Name			: PayContractDetailList_STD.xfdl
 * Title		: 수수료 건별 리스트(표준)
 * Desc			: 수수료 건별 리스트(표준)
 * 작성자		: 손혜진
 * 작성일		: 2020.02.07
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
	   ,{code:"IS01", dsName:"ds_insure_2"				, targetObj:exGrid00, bindcolumn:"제휴사명", edit:false}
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
	
	//그리드 버튼 또는 기능 SetCellProperty 설정
	fn_gridSetCellProperty("F", "Body" , 11, "edittype", "", "none"	, "text");		//보험사코드

 	//fn_gridSetCellProperty2();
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
	
	var nDeptCD	 = fn_ogranLastVal()
	var	cntrCd	 = comSys.transNullToEmpty(div_search.Edit00.value);
	var insGbn 	 = comSys.transNullToEmpty(div_search.rdo_insGbn.value);
	var insureCD = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var empCode  = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
	var gbn 	 = comSys.transNullToEmpty(div_search.Combo01.value);

	ds_input.setColumn(0,"구분",gbn);
	ds_input.setColumn(0,"업적년월",sDate);
	
/*	ds_input.setColumn(0,"본부코드",nDeptCD[0].code);
	ds_input.setColumn(0,"지사코드",nDeptCD[1].code);
	ds_input.setColumn(0,"지점코드",nDeptCD[2].code);
	ds_input.setColumn(0,"센터코드",nDeptCD[3].code);
	ds_input.setColumn(0,"팀코드",nDeptCD[4].code);
*/
    ds_input.setColumn(0,"점포코드",nDeptCD);
	ds_input.setColumn(0,"사원코드",empCode);
	ds_input.setColumn(0,"증권번호",cntrCd);
	ds_input.setColumn(0,"보험사구분",insGbn);
	ds_input.setColumn(0,"보험사코드",insureCD);
	 
	fsp_clear();
	//P_Pay_증권번호별수수료 
	fsp_addSearch("pay:PayContractDetailList_STD_ifc_s", false);	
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

 //선택된 조직 최종값
 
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



/**
 * 그리드내용 CSV로 내려받기
 * @param sheetName 생성되는 기본파일명
 * @param grd CSV로 내려받을 그리드 객체
 * @param isDsForm true:데이터셋 레이아웃으로,false:그리드레이아웃으로, 기본값 : false
 * @return 내려받기성공여부 true:성공,false:실패
*/

function fn_exportGrid2CSV(sheetName,grd,isDsForm){
    var isSuc = false;
    var fileName = sheetName+".csv";
    var fileFullName = ""; // 파일 - 경로 + 파일
    var csv = null; // 내용을 쓸 파일객체
    var data = null; // csv에 들어갈 내용
    var parentForm = null; // 그리드객체를 가지고 있는 Form 객체, 프로그래스바 및 데이터셋 객체를 찾기 위해 필요
    var whileLimit = 0; // parentForm 을 찾을때 무한루프 방지용
    var ds = null; // 그리드에 바인딩된 데이터셋 객체
    var oldFilter = ""; // 데이터셋의 기존 필터조건
    var splitCnt = 10000; // 분할기준 건수
    var filterInfo = null; // 분할정보를 기지고 있는 객체배열
    var isDsLayout = false; // 데이터셋 레이아웃으로 CSV 생성여부
    
    // 데이터셋형식으로 내려받는 경우 처리
    if(comSys.transNullToEmpty(isDsForm) != ""){
        if(isDsForm){
            isDsLayout = true;
        } // End of if
    } // End of if

    // 1. 그리드에 바인딩된 데이터셋 객체찾기 시작 ---------------------------------
    parentForm = grd.parent;
    while(true){
        ds = parentForm[grd.binddataset];
        
        if(ds instanceof Dataset) break; // 데이터셋을 찾으면 반복종료
        
        parentForm = parentForm.parent;
        
        if(whileLimit == 100) break; // 무한루프방지 100번안에 못찾으면 강제종료
    } // End of if
    
    if(!(ds instanceof Dataset)){
        trace("export error : csv - Dataset net found");
        return isSuc;
    }
    oldFilter = new String(ds.filterstr); // 기존 필터조건 임시저장
    // 1. 그리드에 바인딩된 데이터셋 객체찾기 종료 ---------------------------------

    // 2. CSV파일 생성 시작 -------------------------------------------------------
    var fd = new FileDialog();
    var vf =  fd.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    
    if(vf == null || vf == "undefined" || vf == ""){
        return isSuc;
    } // End of if
    // 2. CSV파일 생성 종료- ------------------------------------------------------
    
    // 3. 내용을 쓸 CSV파일 불러오기 시작 -----------------------------------------
    fileFullName = vf.fullpath;
    
    // 윈도우에서 확장자 숨기기가 설정된 경우 확장자가 없어지는 현상 수정
    if(fileFullName.search(".csv") < 0){
        fileFullName = fileFullName+".csv";
    } // End of if
    
    csv = new VirtualFile(fileFullName, VirtualFile.openWrite | VirtualFile.openText);
    // 3. 내용을 쓸 CSV파일 불러오기 종료 -----------------------------------------
    
    // 4. CSV 타이틀 생성 시작 -------------------------------------------------------
    data = new Array();
    
    // 그리드형식 또는 데이터셋형식에 따른 헤더정보 세팅
    if(isDsLayout){
        for(var i=0; i < ds.getColCount(); i++){
            data.push("\""+ds.getColID(i)+"\"");
        } // End of for
    }else{
        for(var i=0; i < grd.getCellCount("Head"); i++){
            data.push("\""+grd.getCellText(-1,i)+"\"");
        } // End of for
    } // End of if-else
    
    csv.write(data.join(",")); // 타이틀
    data = null;
    // 4. CSV 헤더생성 종료 -------------------------------------------------------

    // 5. 필터조건생싱 시작 -------------------------------------------------------
    // 파일을 나눠서 쓰기 위한 필터조건 생성
    filterInfo = new Array();
    for(var i = 0, j = 0, startCurrow = 0; i < ds.rowcount; i++, j++){
        if(i == (ds.rowcount-1) && j < splitCnt){
            filterInfo.push("currow >= "+startCurrow+" && currow <= "+i); // 분할조건추가
            
            j = 0;
        } // End of if
    
        if(j == splitCnt){
            filterInfo.push("currow >= "+startCurrow+" && currow <= "+i); // 분할조건추가
            
            j = 0;
            startCurrow = i+1;
        } // End of if
    } // End of for
    // 5. 필터조건생싱 종료 -------------------------------------------------------
    
    // 6. CSV 데이터생성 시작 -----------------------------------------------------
    ds.enanbleevent = false;
    grd.enableevent = false;
    grd.enableredraw = false;
    // this.setWaitCursor(true);
    
    try{
        // 필터조건을 적용하여 나눠서 CSV파일에 내용 입력
        for(var i = 0; i < filterInfo.length; i++){
            this.setWaitCursor(true);
            ds.filter(filterInfo[i]);
            
            if(isDsLayout){
                var rowData = ds.saveCSV().split("\n");
                
                // 데이터셋명,인코딩방식,데이터타입포함된헤더 삭제
                // 데이터 마지막 케리지리턴 제거
                rowData.shift();
                rowData.shift();
                rowData.shift();
                rowData.pop();
                rowData.pop();
                
                csv.write("\r\n"+rowData.join("\n")); // 데이터         
                rowData = null;
            }else{
                csv.write("\n" + grd.getCsvData()); // 데이터
            } // End of if-else
            
            this.setWaitCursor(false);
        } // End of for
        
        ds.filter(oldFilter);
        
        // /* 메모리 가비지 정리 */
        var ext = null;
        ext = new ExtCommon();
        ext.EmptyWorkingSet();
        ext = null;
        ext = new ExtCommon();
        ext.SetProcessWorkingSetSize(); 
        ext = null;
        
        isSuc = true;
    }catch(error){
        trace("export error : csv");
    }finally{
        ds.enanbleevent = true;
        grd.enableevent = true;
        grd.enableredraw = true;
        this.setWaitCursor(false);
    } // End of try-catch-finally
    // 6. CSV 데이터생성 종료 -----------------------------------------------------

    // 7. 자원정리 시작 -----------------------------------------------------------
    filterInfo = null;
    csv.close();
    csv = null;
    vf.close();
    vf = null;
    fd = null;
    data = null;
    ds = null;
    // 7. 자원정리 종료 -----------------------------------------------------------
    
    return isSuc;
}

/**
 * 그리드 setCellProperty 설정
 * @uniqueness	{string} 특이사항
 * @strBand 	{string} 설정하고자 하는 셀의 영역입니다.'Head'/'Body'/'Summ'('Summary')를 지정합니다.
 * @nCellIdx	{number} 설정하고자 하는 셀의 인덱스입니다.
 * @strPropID	{string} 설정하고자 하는 셀의 속성명입니다.
 * @varValue	{string} 설정할 속성값입니다.
 * @type		{string} none OR normal
 * @component	{string} button,combo 등등....
 */
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){

	if (uniqueness == "F") {
		exGrid00.setCellProperty( strBand
								, nCellIdx
								, strPropID
								, "expr:"
								+"(gv_orgAuthCode != '00') ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								, nCellIdx
								, strPropID
								, "expr:"
								+"(gv_orgAuthCode != '00') ? '"+type+"' : '"+component+"'");
	}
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

function div_search_btn_dwnExcel01_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_exportGrid2CSV("수수료건별리스트CSV",exGrid00,true);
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
