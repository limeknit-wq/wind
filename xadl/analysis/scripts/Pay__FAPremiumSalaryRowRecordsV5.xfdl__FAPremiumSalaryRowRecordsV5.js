// /********************************************************************************
//  * Name			: FAPremiumSalaryRowRecordsV5.xfdl
//  * Title			: FP정산결과 건별리스트
//  * Desc			: FP정산결과 건별리스트
//  * 작성자		: 
//  * 작성일		: 2016.08.17
//  * 변경사항	:  
//  *******************************************************************************/

/**

**/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
var gv_IsGridCheckAll = 0; // 그리드 전체 체크
  
// 로그인 사원정보 가져오기
//var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
//var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
//var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
//var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
//var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
    
// 	//공통코드 설정
// 	var param = [
// 	
// 	          {code:"IS01", dsName:"ds_IS01", targetObj:Div00.exGrid00, bindcolumn:"ISRCORPCD", edit: "false"} //
// 	         ,{code:"IS01", dsName:"ds_cdGbn", selecttype:"A", targetObj:div_search.Combo00} // 보험사...
//  	         ,{code:"IS71", dsName:"ds_IS71",  targetObj:Div00.exGrid00, bindcolumn:"ACCITEMCODE", edit: "false"} // 
//  	         ,{code:"IS73", dsName:"ds_IS73", targetObj:Div00.exGrid00, bindcolumn:"LONGSHORT_GB", edit: "false"}
//  	         ,{code:"IS74", dsName:"ds_IS74", targetObj:Div00.exGrid00, bindcolumn:"CONTRACT_GB", edit: "false"} // 
// 
// 			];
// 		
// 	//공통코드 가져오기
// 	gfn_comCode(param);	
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //Excel2 다운 권한 설정
    if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
	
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
	//var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sNO_EMP = div_search.edt_btn18Nm.value;
	var sJumboNm = div_search.edt_nmJumpo.value;
	
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	if (new String(sNO_EMP).valueOf() == "undefined") sNO_EMP = '';
	
	//trace(sDeptCd + '  ' + sYYMM);
	ds_input.setColumn(0, "업적년월", sYYMM);
	ds_input.setColumn(0, "사원코드", sNO_EMP);
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "점포명", sJumboNm);
	
	//trace(ds_input.saveXML());
		
				
		fsp_clear();
		fsp_addSearch("pay:FAPremiumSalaryRowRecordsV5_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_output=ds_output"	// outDs
			,""						// args 
			,"fn_afterSearch"
			,true
			);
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
function fn_save()
{
	
}

/**
 * 평가 업데이트
 */

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    
	if (ds_output.getRowCount() == 0)
	{
		comSys.showMsg("I0011","I",["결과"]);
		return;
	}
	
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_output);
	//trace(ds_list.saveXML());
	//trace(ds_list01.saveXML());
}


/**
 * 저장 콜백
 */
 function fn_afterSave(ErrorCode, ErrorMsg)
 {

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
      sDeptCd = '';  /// 회사전체...0000000001
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// function fn_excel(obj:Button,  e:ClickEventInfo)
// {
//    var sGrid;  // 그리드명
//    var sSheetName = 'Sheet1'; // 시트명
//    var sFileName = 'FP정산결과건별리스트'; // 파일명
//   
//    if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
//    
//       comSys.exportExcel2(Div00.exGrid00, sFileName, sSheetName); 
// 
//    }   
// }

function fn_excel() {
	  
   if (ds_output.rowcount < 5000 ){
	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(Div00.exGrid00, "","건별리스트",false);   
	   }	
   } else {
	   if(comSys.showMsg(" [속도향상] [CSV]화일로 내문서 폴더에 작업을 진행하시겠습니까?  [취소버튼] 선택시 [엑셀Export] 작업됩니다.","Q")){ 
	      excel_down_csv("FP정산결과_건별리스트",Div00.exGrid00);		  
	   } else {
	     comSys.exportExcel2(Div00.exGrid00, "","건별리스트",false);   
	   }
   }
}

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";
    
    var csvdata=  "";
	
	//Head추가
	var nCount = dsNam.getCellCount("Head");
	
	for(var i=0;i<nCount;i++){
		//trace(i+' '+dsNam.getCellText(-1,i));
		
		csvdata= csvdata+ "\""+dsNam.getCellText(-1,i)+"\"";
		if(i!=nCount-1){
			csvdata=csvdata+",";
		}
	}
	
	//return;
	
	//body추가
	 csvdata = csvdata + "\n" +  dsNam.getCsvData() 
	
	//Summary추가
     nCount = dsNam.getCellCount("Summary");
     if(nCount>0){
      csvdata = csvdata + "\n";
     }
 	for(var i=0;i<nCount;i++){
 		csvdata= csvdata+ "\""+dsNam.getCellText(-2,i)+"\"";
 		if(i!=nCount-1){
 		csvdata=csvdata+",";
 		}
 	}
		

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
    /*
		170517 FileDialog00생성 방법 변경.송하나
		var virtualFile = FileDialog00.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
	*/
 	var fdlg = new FileDialog;    
    var virtualFile =  fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;     
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(csvdata);
	vfile.close();
	

}


function div_detail00_btn_00_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

	if(!Base.isEmpty(rtn))
	{	
		//trace('rtn0'+rtn[0]);
		//obj.setColumn(0,"도입자사원코드",rtn[0]);			
		div_search.edt_btn18Nm02.value = rtn[1];
		div_search.edt_btn18Nm.value = rtn[0];
				
		//trace("점포명="+rtn[3]);
		//trace("본부명="+rtn[6]);
		//trace("지사명="+rtn[8]);
		//trace("지점명="+rtn[10]);
		//trace("팀명="+rtn[12]);
				
	} 
}

// //Excel2
// function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var GridNam = Div00.exGrid00;
// 	
// 	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
// 		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
//     }
// }

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	   var GridNam = Div00.exGrid00;
 
 	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
 		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
      }
}
