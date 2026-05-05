/********************************************************************************
 * Name			: FPPayHoldingRequest.xfdl
 * Title		: FP정산 수수료 지급보류 신청
 * Desc			: FP정산 수수료 지급보류 신청
 * 작성자		: S.H.J
 * 작성일		: 2016.05.02
 * 변경사항	:  

없어진 소속은 안나옴,......
마감수정하기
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
			
 	        {code:"IS129", dsName:"ds_IS129", targetObj:exGrid00,bindcolumn:"CD_APPROVE"} // 직책
 	        
 	        
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
		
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
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sDeptCd = fn_ogranLastVal(); 
	var sNo_Emp	= comSys.transNullToEmpty(div_search.edt_FPcd.text);
	
	
		ds_input.setColumn(0,"ACCYYMM",sYYMM);
		ds_input.setColumn(0,"CD_DEPT",sDeptCd);
		ds_input.setColumn(0,"NO_EMP",sNo_Emp);
		
		
		fsp_clear();
		fsp_addSearch("pay:FPPayHoldingRequest_s", false);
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
			"pay:FPPayHoldingRequest_iu"	// insert
			, "pay:FPPayHoldingRequest_iu"	// update
			, "pay:FPPayHoldingRequest_d"	// delete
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

// 	//지점선택필수
// 	var aData = div_search.exOrg_dept.getData();
// 	if (Base.isEmpty(aData[2].code))
//        {
//             alert("등록할 지점을 선택하세요");
//             return;
//         }
        
//     // 마감 체크
// 	var sColseCK = ds_close.getColumn(0,"CLOSE_YN");
// 	var sDate = div_search.cp_monthCal00.getData();
// 	
// 	if(sColseCK == 'T'){
// 		 alert("'"+sDate+"'"+"의 "+sName+"은(는) 마감되었습니다.");
// 		 return;
// 	} 

	var sDate = div_search.cp_monthCal00.getData();


	//기본값 셋팅
	var nRow; 
		nRow = ds_list.addRow();
		
		//ds_list.setColumn(nRow,"CD_BRANCH",aData[2].code);
		ds_list.setColumn(nRow,"ACCYYMM",sDate);
		ds_list.setColumn(nRow,"CD_APPROVE","A"); 
		
		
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
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}

 /**
 * 출력
 */

function fn_print()
{
this. print(false);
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


function fn_afterSearch2(ErrorCode, ErrorMsg, TrId)
{	

		var sCD_DEPT, sBonbu, sJisa, sjijum;//, sNM_EMP;
	
		sCD_DEPT = ds_dept.getColumn(0,"점포코드");
		//sBonbu = ds_dept.getColumn(0,"본부명");
		//sJisa = ds_dept.getColumn(0,"지사명");
		sjijum = ds_dept.getColumn(0,"지점명");
		//sNM_EMP = ds_dept.getColumn(0,"사원명");
		
		
		ds_list.setColumn(TrId,"CD_BRANCH",sCD_DEPT);
		//ds_list.setColumn(TrId,"본부명",sBonbu);
		//ds_list.setColumn(TrId,"지사명",sJisa);
		ds_list.setColumn(TrId,"지점명",sjijum);
		//ds_list.setColumn(TrId,"지점명",sNM_EMP);
		//ds_list.setColumn(TrId,"ACCITEMCODE","F9990");
		
		ds_list.setColumn(TrId,"CD_APPROVE","A");
	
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
        
    }
}


/**
 * 저장 콜백
 */
 
function fn_afterClose()
{
	// 마감 체크
	var sColseCK = ds_close.getColumn(0,"CLOSED");
	var sDate = div_search.cp_monthCal00.getData();
	var sNM_Jijum = ds_list.getColumn(ds_list.rowposition,"지점명");
	
	if(sColseCK == 'T'){
		alert("'"+sDate+"'"+"해당 년월의"+"'"+sNM_Jijum+"'"+"은 마감되었습니다.");
		 
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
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
    
    if(obj.name == "ds_info"){
		
		if(!Base.isEmpty(rtn))
			{
			//	ds_info.deleteAll();
				
				ds_info.setColumn(0,"NO_EMP",rtn[0]);
				ds_info.setColumn(0,"NM_EMP",rtn[1]);
			} 
	
    }
    
    
    if(obj.name == "ds_list"){
		
		if(!Base.isEmpty(rtn))
			{
				ds_list.setColumn(ds_list.rowposition,"NO_EMP",rtn[0]);
				ds_list.setColumn(ds_list.rowposition,"NM_KORNAME",rtn[1]);
				ds_list.setColumn(ds_list.rowposition,"CD_BRANCH",rtn[9]);
				ds_list.setColumn(ds_list.rowposition,"본부명",rtn[6]);
				ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);
				
				
				
				fn_CloseCheck();//마감체크
			} 
	
    }

}

// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		//fv_saveBtn.enable = true;
	}
    
    this.setWaitCursor(false, true);
    
    fn_DeptSearch();
}

 /**
 * 엑셀 업로드시 사원의 소속정보 가져오기
 */
function fn_DeptSearch(){
	
	var sNo_Emp = '';
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
		sNo_Emp = ds_list.getColumn(i,"NO_EMP");
	

		     	fsp_clear();
				fsp_addSearch("pay:FPPayHoldingRequest_sawon_s", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_dept=ds_output"	// outDs
					,"NO_EMP="+sNo_Emp// args 
					,"fn_afterSearch2"
					,true   //isErrorNotCall
					,false  //isNotShow
					,true  //isSync
					,i  //서비스요청 ID
					);
			}

}


 /**
 * 마감 체크
 */
 function fn_CloseCheck()
{	
		var sACCYYMM = ds_list.getColumn(ds_list.rowposition,"ACCYYMM");
		var sCD_DEPT = ds_list.getColumn(ds_list.rowposition,"CD_BRANCH");
		
		fsp_clear();
		fsp_addSearch("pay:FPPayHoldingRequest_close_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_close=ds_output"	// outDs
			,"ACCYYMM="+sACCYYMM+" CD_DEPT="+sCD_DEPT// args 
			,"fn_afterClose"
			,true
			);
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(exGrid01, "통합FP정산_지급보류신청_양식", "Sheet1", false);
}


/**
 * 그리드내 사번찾기 버튼클릭시 
 */
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{

	var nRowType = ds_list.getRowType(ds_list.rowposition);

	if(e.col == 5 && nRowType == 2){
		fn_sawonSearch(ds_list);
	}
}

/**
 * 사번찾기 버튼클릭시 
 */
function fnc_grd_btn_click(obj:Button,  e:ClickEventInfo)
{
		fn_sawonSearch(ds_info);
}

//Excel2
// function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var GridNam = exGrid00;
// 	
// 	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
// 		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
//     }
// }
