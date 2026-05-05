/********************************************************************************
 * Name			: PayContractDetailList_INSU.xfdl
 * Title		: 수수료 건별 리스트(보험사별)
 * Desc			: 수수료 건별 리스트(보험사별)
 * 작성자		: 임준용
 * 작성일		: 2020.05.11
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
		{code:"IS01", dsName:"ds_insure", selecttype:"S", targetObj:div_search.cbo_insure} // 보험사(검색영역)
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.exOrgan00.SetComboCnt = 5;//gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrgan00.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////

	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
	
	sta_gridListCnt.expr = "expr:comSys.getGridRowCntText(ds_list)"; // 건수처리
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search(){
	var	sDate = div_search.cp_monthCal00.getData();
	var orgCode = fn_ogranLastVal();
	var	cntrNo = comSys.transNullToEmpty(div_search.edt_cntrNo.value);
	var insureCode = comSys.transNullToEmpty(div_search.cbo_insure.value);
	

    if (Base.isEmpty(sDate)) {
		comSys.showMsg("업적년월을 입력해 주세요!","I");
		div_search.cp_monthCal00.setFocus();
		return;
	}
	

    // ds_list.clearData();
    ds_list.clear();
    grd_list.formats = '<Formats><Format id="default"></Format></Formats>';
    
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"업적년월",sDate);	
	ds_input.setColumn(0,"보험사코드",insureCode);
	ds_input.setColumn(0,"점포코드",orgCode);
	ds_input.setColumn(0,"증권번호",cntrNo);
	
	fsp_clear();
	//P_Pay_증권번호별수수료 
	fsp_addSearch("pay:PayContractDetailList_INSU_s", false);	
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
    grd_list.createFormat();
    
    var summaryYN = "N";
    
    for(var i = 0; i < ds_list.colcount; i++){
        var colName = ds_list.getColID(i);
        var colType = ds_list.getColumnInfo(colName);
			colType = colType.type.toUpperCase();
        var cell = grd_list.getBindCellIndex("body",colName);
        
        switch(colType){
            case "BIGDECIMAL" :
                grd_list.setCellProperty("body",cell,"displaytype","number");
                grd_list.setCellProperty("body",cell,"align","right");
                break;
            default :
                grd_list.setCellProperty("body",cell,"displaytype","text");
                grd_list.setCellProperty("body",cell,"align","left");
                break;
        } // End of switch
        
        if(summaryYN == "N" && colType == "BIGDECIMAL"){
			summaryYN = "Y";
			grd_list.appendContentsRow("summ");
        }
        
        if(summaryYN == "Y" && colType == "BIGDECIMAL"){
			grd_list.setCellProperty("summ",cell,"displaytype","number");
			grd_list.setCellProperty("summ",cell,"expr","expr:getSum('"+colName+"')");
			grd_list.setCellProperty("summ",cell,"align","right");
			grd_list.setCellProperty("summ",cell,"padding","0 5 0 0");
        }
    } // End of for
    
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
        sDeptCd = gv_DeptCode;  /// 회사전체...
    }
    return sDeptCd;
}
 	
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
    if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
        comSys.exportExcel2(grd_list, "","Sheet1",false);   
    }
}

function btn_dwnExcel00_onclick(obj:Button,  e:ClickEventInfo)
{
    //CSV Save
	fn_excel_down("수수료건별리스트_보험사_CSV",ds_list);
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

function div_search_rdo_insGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value;
	
	if(rdoVal == ""){
		ds_insure.filter(""); 
	}else{
		ds_insure.filter("CD_CODE == '' || STR_RELATION2 == '"+rdoVal+"'"); 
	}
}
