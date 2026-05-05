/********************************************************************************
 * Name			: SocietyRegistedBranchList.xfdl
 * Title		: 점포현황
 * Desc			: 점포현황
 * 작성자		: 
 * 작성일		: 2016.05.17
 * 변경사항	: 2017.01.24 S.H.J 일괄 이수처리 추가 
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

var gv_IsGridCheckAll_L = 0; // 그리드 전체 체크
var gv_IsGridCheckAll_F = 0; // 그리드 전체 체크


var today = Base.date.getDate();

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
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var	todayMinus = today-1;
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate,  String(todayMinus)]);
	
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
    
	//공통코드 설정
	var param = [
	
	         {code:"IS21", dsName:"ds_IS133", selecttype:"B",targetObj:exGrid00, bindcolumn:"점포구분", edit: "false"} // 점포구분 	         
	        ,{code:"IS65", dsName:"ds_IS65",  targetObj:exGrid00, bindcolumn:"지사등급", edit: "false"} // 점포평가기준
	        ,{code:"IS48", dsName:"ds_IS48",  selecttype:"A",targetObj:div_search.cbo_cdZone}
			,{code:"HU98", dsName:"ds_HU98",  selecttype:"A",targetObj:div_search.cbo_gbn} //구분(조회조건)
	        ,{code:"HU226", dsName:"ds_HU226_G", targetObj:exGrid00, bindcolumn:"보수교육종류"} //보수교육종류(그리드)
	         //,{code:"IS98" ,dsName:"ds_IS98", targetObj:exGrid00,bindcolumn:"생보보수교육이수여부",edit:"false"}
	        // ,{code:"IS98" ,dsName:"ds_IS98", targetObj:exGrid00,bindcolumn:"손보보수교육이수여부",edit:"false"}
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부	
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
	ds_input.clearData();
	
	var sDeptCd   = fn_ogranLastVal(); //선택한 최종조직코드
	if (Base.isEmpty(sDeptCd)) sDeptCd = '0000000000'; // 선택이 없으면 기본 회사전체코드 넣어주기		
	var nSDate = div_search.cp_periodCal.getData()[0]; //신청기간시작
	var nEDate = div_search.cp_periodCal.getData()[1]; //신청기간종료
	var nHNum = comSys.transNullToEmpty(div_search.edt_hNum.value);
	
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "점포코드", sDeptCd);
	ds_input.setColumn(nRow, "조회시작일", nSDate);
	ds_input.setColumn(nRow, "조회종료일", nEDate);
	ds_input.setColumn(nRow, "협회고유번호", nHNum);
	
	//trace(ds_input.saveXML());
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:FPBosuEducationRenewal_s", false);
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

}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	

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
	

	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    if(comSys.showMsg("C0001","Q"))
    {
						
		fsp_clear();
		fsp_addSave(
					  "10.metlife/insaorg:FPBosuEducationRenewal_iu"   									// insert
					, "10.metlife/insaorg:FPBosuEducationRenewal_iu"	// update
					, "" 	    							// delete
					, ""									// flag column 명
					, ""									// key sql id
					, 0										// key 증가 값
					, "" 
					, 0 
					, "N"									// 실행타입 //프로시저는 N:normal
				);
		// 서버 호출 
		fsp_callService(
					""
					,""
					,"ds_input=ds_list:U"		// inDs
					,""							// outDs
					,"구분=IU"							// args 
					,"fn_afterSave"
					,false
					,false
					,true
					,""
				);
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
	ds_list.rowposition = -1;
	
	//trace(ds_list.saveXML());	
// 	
// 	for(i=0;i < ck_arrL.length;i++)
// 	{
// 		ck_arrL[i] = 0;
// 	}
// 	
// 	for(i=0;i < ck_arrN.length;i++)
// 	{
// 		ck_arrN[i] = 0;
// 	}

}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
    
        comSys.showMsg("E0002","E",["저장"]); 
        //trace("SAVE ErrorMsg="+ErrorMsg);
    }
     else
    {
		comSys.showMsg("I0004","I",["저장"]);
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
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '보수교육현황'; // 파일명
  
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


function div_search_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if (div_search.CheckBox00.isChecked() == true)
	{
		div_search.cp_periodMonthCal00.enable = true;
	}
	else
	{
		div_search.cp_periodMonthCal00.enable = false;
	}
}

/**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{

	var dsObj = eval(obj.binddataset);
	var sData = "";
	var sData2 = "";
	
	if(e.col == 10){
		gv_IsGridCheckAll_L = (gv_IsGridCheckAll_L ? 0 : 1);
		
			for(var i=0; i<dsObj.getRowCount(); i++) {
				sData = dsObj.getColumn(i,"생보협회등록일자");
				sData2 = dsObj.getColumn(i,"생보보수교육시작일자");
				
				if(!Base.isEmpty(sData) && !Base.isEmpty(sData2) && today >= sData2){
					dsObj.setColumn(i, "생보보수교육이수여부", gv_IsGridCheckAll_L);
				}
			}
	}else if(e.col == 13){
		gv_IsGridCheckAll_F = (gv_IsGridCheckAll_F ? 0 : 1);
			
		for(var i=0; i<dsObj.getRowCount(); i++) {
				sData = dsObj.getColumn(i,"손보협회등록일자");
				sData2 = dsObj.getColumn(i,"손보보수교육시작일자");
				
				if(!Base.isEmpty(sData) && !Base.isEmpty(sData2) && today >= sData2){
					dsObj.setColumn(i, "손보보수교육이수여부", gv_IsGridCheckAll_F);
				}
			}
	}

}

function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 10 || e.col == 13){

		gf_SetGridCheckAll(obj,e);

	}
}

function btn_exSample_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(exGrid01, '보수교육_업로드양식', "Sheet1", false);
}

function btn_loadFile_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload();
}
// Excel Upload 함수
function fnc_exUpload() {
	ds_list_excelUp.deleteAll();
	ds_list_excelUp.clearData();
	ds_list.deleteAll();
	ds_list.clearData();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);

    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, "ds_list_excelUp", 1, 1, 0,4] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc > -1) {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_excelUp);

 		for(var i = 0; i < ds_list_excelUp.rowcount; i++) {
 			var sCode = ds_list_excelUp.getColumn(i, '협회고유번호');
 			var nRow = ds_list.addRow(); //ds_list에 생성
 			ds_list.copyRow(nRow, ds_list_excelUp, i);
 		}
// 			
// 			// 대상 사원의 조직 가져오기
// 			fsp_clear();
// 			fsp_addSearch("10.metlife/insaorg:sawonOrg_s2", false);
// 			// connect the server 
// 			fsp_callService(
// 				""
// 				, ""
// 				, ""  	// inDs
// 				, "ds_sawonList=ds_output"	// outDs
// 				, "협회고유번호="+sCode+" 순서="+i						// args
// 				, "fn_afterSearchSawonOrg"
// 				, true
// 				, ''
// 				, true
// 			);
// 		
// 		}
	
		
	}
	
	this.setWaitCursor(false, true);
}
//비매칭로그보기
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	//var oArgs = {pv_sNoEmp:ds_list.getColumn(ds_list.rowposition,"사원코드"),
	//			 pv_sNoEmpNm:ds_list.getColumn(ds_list.rowposition,"사원명")}; 
	   /*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
	var oArgs = '';
    var rtn = comSys.openPopup("Insaorg::FPBosuEducationRenewal_p01.xfdl", "FPBosuEducationRenewal_p01", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {       
        //trace("0="+rtn[0]+" 1="+rtn[1]+" 2="+rtn[2]+" 3="+rtn[3]+" 4="+rtn[4]+" 5="+rtn[5]+" 6="+rtn[6]+" 7="+rtn[7]+" 8="+rtn[8]+" 9="+rtn[9]);
    }  
}

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sEmpCode = ds_list.getColumn(ds_list.rowposition,"사원코드");
	fnc_popUPSawonInfo(sEmpCode); // 팝업...
}

function fnc_popUPSawonInfo(sEmpCode){
	var oArgs = {pv_sEmpCode:sEmpCode};    
    var rtn = comSys.openPopup("Insaorg::SawonRegMain_S.xfdl", "sawonView_login", oArgs);	
}