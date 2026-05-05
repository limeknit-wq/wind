// /********************************************************************************
//  * Name		: InsureIncomeS.xfdl
//  * Title		: 지사수수료 (증권번호)건별조회 내역
//  * Desc		: 지사수수료 (증권번호)건별조회 내역
//  * 작성자		: 백성흠
//  * 작성일		: 2016.04.37
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sDate;
 var fv_deptLevel = 4; 
 var fv_sNoEmp = gds_userInfo.getColumn(0,'NO_EMP');  //사원코드
 
 var today = Base.date.getDate();
 
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{

	//화면상에서는 색깔을 넣었지만(개발시 해당 컴포넌트 알리기 위함), 실행시에는 색깔 제외    
    Div00.style.background = '#f9f9f7';
    
	gfn_loadForm(obj);
	
	
	//공통코드 설정
	var param = [ 	        
 	       //{code:"IS74", dsName:"ds_IS74", selecttype:"",targetObj:div_search.cbo_ConStat} //계약구분 	       
 	       {code:"IS74", dsName:"ds_IS74", targetObj:exGrd_detail, bindcolumn:"계약구분", edit: "false"}
 	       ,{code:"IS01", dsName:"ds_IS01", targetObj:exGrd_detail, bindcolumn:"보험사코드", edit: "false"} 
 	       ,{code:"IS75", dsName:"ds_IS75", targetObj:exGrd_detail, bindcolumn:"계약상태", edit: "false"} 
 	       ,{code:"IS73", dsName:"ds_IS73", targetObj:exGrd_detail, bindcolumn:"장단구분",edit:"false"}	
		];
	//공통코드 가져오기
	gfn_comCode(param);	
	
	//계약구분 가져오기
	fn_getContractCD();
	
	//보험사 가져오기
	fn_getInSureCD();
			
		
	//밸리데이션 설정
	//grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
    div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화    
    
    div_search.cp_periodCal00.setData(["19000101",today]);  
      
      // 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //시스템관리자, 본사팀장, 본사사무직원인 경우 수정 가능 항목 설정
    //G99시스템관리자=00008,G00본사팀장=00030,G01본사팀원=00030
//     if (fv_sAuth == "00008" ||
//         fv_sAuth == "00030" )
//     {
//         div_search.cb_ISRALL.visible = true;  
//     }
//     else
//     {
// 		div_search.cb_ISRALL.visible = false;
// 		div_search.cb_ISRALL.isChecked = false;
//     }
    
    div_search.cp_periodCal00.cal_to.value = '20991231';
    
    fn_dept();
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
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	//보험사 선택필수
	var sIS;
	
	var sChk = div_search.cb_ISRALL.isChecked();
	
	if ( sChk == true ) {
		sIS = 'ISR000';
	} else {
		sIS = div_search.cbo_Insure.value;
	}

	if (Base.isEmpty(sIS))
    {
        alert("보험사를 선택하세요");
        return;
    }   
    
    
    //생보전체, 손보전체, 모두 인 경우 지점선택 필수
//     if ( sIS == 'ISR000' || sIS == 'ISR100' || sIS == 'ISR200' )
//     {
// 		var aData = div_search.exOrg_dept.getData();
// 		
// 		if (Base.isEmpty(aData[2].code))
// 		{
// 			alert("지점을 선택하세요.");
// 			return;
// 		}
//     }
   
   // 데이터셋 초기화..
   GridClear();
   fn_DataSearch("ds_susuBasic_mst","01");  //조회  	
}

/**
* 계약구분 가져오기
*/
function fn_getContractCD(){

    fsp_clear();
	fsp_addSearch("company:CommonCode_01_s", false);
	// connect the server 
	fsp_callService(
		 ""
		,""
		,""	                    // inDs
		,"ds_IS74=ds_output"    // outDs
		,"MOD=CONT CL_CODE=IS74"  // args 
		,"fn_afterDataSearch"	  // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,"Contract"  //서비스요청 ID	
	);  
}


/**
* 보험사 가져오기
*/
function fn_getInSureCD(){

    fsp_clear();
	fsp_addSearch("pay:InComeContractPgm_Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	   // inDs
		,"ds_InsureCD=ds_output"   // outDs
		,""	// args 
		,"fn_afterDataSearch"	  // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,"InSure"  //서비스요청 ID	
	);   	 
}

function fn_dept()
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_All", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   					// inDs
		,"ds_dept=ds_output1"	// outDs
		,"사용여부=Y 점포레벨="			// args 
		,"fn_afterSearch1"
		,true
		);
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterDataSearch(ErrorCode, ErrorMsg, TrId) 
{
   if (TrId == 'Contract'){
		//동적으로 체크박스 생성 (시작)  ----------------------------------    
		//Div00 위치가 변동되면.. 반드시.. left,right,top,bottom 위치값 변경해야 함.
		var sleft  = 0;
		var sRight = 50;
			
		for(var i = 0; i < ds_IS74.getRowCount(); i++){
			var objChk = new CheckBox();
			
			if (i == 0) {
			   objChk.init("chkBox"+i, sleft, 5, sRight, 18 );
			}
			else {
			   objChk.init("chkBox"+i, sleft, 5, sRight, 18 );		
			}
			
			Div00.addChild( "chkBox"+i, objChk); 
			objChk.show();
			objChk.truevalue = ds_IS74.getColumn(i,"CD_CODE");
			objChk.value     = ds_IS74.getColumn(i,"CD_CODE");
			objChk.text      = ds_IS74.getColumn(i,"NM_CODE");
			objChk.cursor 	 = 'hand';
			if (ds_IS74.getColumn(i,"CD_CODE") == 'C13'){
			   sRight = sRight+80;		   
			} else if (ds_IS74.getColumn(i,"CD_CODE") == 'C15'){
			   sRight = sRight+80;	
			} else {
			   if (i == 0) {
				 sRight = sRight;
			   }
			   else {
				 sRight = sRight+55;
			   }
			}
			sleft = sleft + 200;		
		}	
		//동적으로 체크박스 생성 (끝)  ----------------------------------	   
   }
   else if (TrId == 'InSure') {
   
		ds_InsureCD.insertRow(0);
		ds_InsureCD.setColumn(0, "ISRCORPCD", "ISR100");
		ds_InsureCD.setColumn(0, "ISRCORPNM", "생보전체");
		ds_InsureCD.setColumn(0, "STR_RELATION2", "L");
		ds_InsureCD.setColumn(0, "NO_SORT", "100");
		
		ds_InsureCD.insertRow(1);
		ds_InsureCD.setColumn(1, "ISRCORPCD", "ISR200");
		ds_InsureCD.setColumn(1, "ISRCORPNM", "손보전체");
		ds_InsureCD.setColumn(1, "STR_RELATION2", "N");
		ds_InsureCD.setColumn(1, "NO_SORT", "200");
		
		ds_InsureCD.filter("STR_RELATION2 == 'L'");	
		ds_InsureCD.updateSortGroup("S:+NO_SORT");	
		div_search.cbo_Insure.index = 0;
   }
}

function fn_afterSearch1(ErrorCode, ErrorMsg) 
{
		//trace();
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
 

//데이터 조회
function fn_DataSearch(sDs,sWorkC){
	
	var strDat  = div_search.cp_monthCal00.getData();  // 마감일자..
	var sDeptCd = fn_ogranLastVal();
	var sInSureGbn = comSys.transNullToEmpty(div_search.Radio00.value);  //전체(A),생보(L),손보(N)
	var sInSureCd  = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	var sChk = div_search.cb_ISRALL.isChecked();
	
	//보험사 전체선택인 경우
 	if ( sChk == true ) {
 		sInSureGbn = 'C';
 		sInSureCd = 'ISR000';
 	}
	
	var sTime_S = comSys.transNullToEmpty(div_search.edt_Time_s.text);  //시작 회차
 	var sTime_E = comSys.transNullToEmpty(div_search.edt_Time_e.text);  //종료 회차
	
	var sDate_S = div_search.cp_periodCal00.getData()[0];  //계약 시작년월
	var sDate_E = div_search.cp_periodCal00.getData()[1];  //계약 종료년월
	 	
 	var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
 	
 	var sContStat = "";    //계약상태
 	
 	var sNoemp = comSys.transNullToEmpty(div_search.edt_sawon_cd.text);
 	
 	var sContStat = "";    //계약상태
 	//계약상태값 체크 (시작) ----------------------------------------
    var chk_Obj;
    for(var i = 0; i < ds_IS74.getRowCount(); i++){
		chk_Obj = eval("Div00.chkBox"+i);
        
		if (chk_Obj.value != false){           
           if (sContStat == "") 
           {
              sContStat = chk_Obj.truevalue;
           }   
           else
           {
              sContStat = sContStat + ","+chk_Obj.truevalue;
           }   
		}
	}
 	//계약상태값 체크 (끝) ----------------------------------------
	
	ds_input.setColumn(0,"업적년월",strDat);
	ds_input.setColumn(0,"점포코드",sDeptCd);
	ds_input.setColumn(0,"보험사구분",sInSureGbn);
	ds_input.setColumn(0,"보험사코드",sInSureCd);
	ds_input.setColumn(0,"시작회차",sTime_S);
	ds_input.setColumn(0,"종료회차",sTime_E);
	ds_input.setColumn(0,"계약시작일",sDate_S);
	ds_input.setColumn(0,"계약종료일",sDate_E);
	ds_input.setColumn(0,"증권번호",sContractNo);
	ds_input.setColumn(0,"사원코드",sNoemp);	
	ds_input.setColumn(0,"조회시작년월",sDate_S);
	ds_input.setColumn(0,"조회종료년월",sDate_E);
	ds_input.setColumn(0,"계약상태",sContStat);
	ds_input.setColumn(0,"조회구분",sWorkC);
	

	fsp_clear();
	fsp_addSearch("pay:FPInComeCalcPgm_view", false);
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,sDs+"=ds_output"	// outDs
		,""
		,"fn_afterDataSearch" // 데이터셋 후처리..
		,true
	);
				
}

//그리드 클리어
function GridClear(){     
   ds_susuBasic_mst.deleteAll();
   sta_gridListCnt1.text = '[총 0건]';
}

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";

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
	vfile.write(dsNam.saveCSV());
	vfile.close();
}	

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

//보험사 선택시
function div_search_cbo_Insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{ 
   GridClear(); 
}

function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value; 
	ds_InsureCD.filter("STR_RELATION2 == '"+rdoVal+"'" ); 
	div_search.cbo_Insure.index=0;
	GridClear(); 
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sISName = div_search.cbo_Insure.text;
    
   if (ds_susuBasic_mst.rowcount < 5000 ){
	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(exGrd_detail, "","Sheet1",false);   
	   }	
   } else {
	   if(comSys.showMsg(" [속도향상] [CSV]화일로 내문서 폴더에 작업을 진행하시겠습니까?  [취소버튼] 선택시 [엑셀Export] 작업됩니다.","Q")){ 
	      excel_down_csv(sISName+"_지사수수료 건별조회("+today+")",ds_susuBasic_mst);		  
	   } else {
	     comSys.exportExcel2(exGrd_detail, "","Sheet1",false);   
	   }
   }  	
}


//구간조회

function ds_susuBasic_mst_onload(obj:Dataset, e:DSLoadEventInfo)
{
   sta_gridListCnt1.text = comSys.getGridRowCntText(obj);	
}


// function div_search_cb_ISRALL_onclick(obj:CheckBox,  e:ClickEventInfo)
// {
// 	var sChk = div_search.cb_ISRALL.isChecked();
// 	
// 	if ( sChk == true ) {
// 		div_search.Radio00.enable = false;
// 		div_search.cbo_Insure.enable = false;
// 	} else {
// 		div_search.Radio00.enable = true;
// 		div_search.cbo_Insure.enable = true;
// 	}
// 	
// 	
// }

// 수금사원 찾기
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}
// 수금사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}
/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, nDataset:Dataset, nCode, nName) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nCode, rtn[0]);
			nDataset.setColumn(0, nName, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nCode, "");
		nDataset.setColumn(0, nName, "");
    }
}

function div_search_Btn_Gugan_Search_onclick(obj:Button,  e:ClickEventInfo)
{
	//보험사선택필수
	var sIS = div_search.cbo_Insure.value;
    var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
	
    //ISR000(생손보전체),ISR100(생보전체),ISR200(손보전체)
    //증권번호가 없을 경우 보험사 선택해야 함.
    if (Base.isEmpty(sContractNo))  
    {
		if ((Base.isEmpty(sIS)) || (sIS == "ISR000") || (sIS == "ISR100") || (sIS == "ISR200"))
		{
			alert("보험사를 선택하세요.[전체]를 선택할 수 없습니다.");
			return;
		}	
    }
    
   // 데이터셋 초기화..
   ds_susuBasic_mst.clearData();      
   fn_DataSearch("ds_susuBasic_mst","02");  //구간조회  		
}


function div_search_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	var chk_Obj;
    for(var i = 0; i < ds_IS74.getRowCount(); i++){
		chk_Obj = eval("Div00.chkBox"+i);

		if (obj.value == true){
           chk_Obj.value = ds_IS74.getColumn(i,"CD_CODE");
		}
		else
		{
		   chk_Obj.value = obj.value;
		}
	}
}

function div_search_cb_ISRALL_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	var sChk = div_search.cb_ISRALL.isChecked();
	
	if ( sChk == true ) {
		div_search.Radio00.enable = false;
		div_search.cbo_Insure.enable = false;
	} else {
		div_search.Radio00.enable = true;
		div_search.cbo_Insure.enable = true;
	}
}
