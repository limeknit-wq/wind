/********************************************************************************
 * Name			: PremiumAccountTransferRequest.xfdl
 * Title		: FP수수료 계좌이체 요청(본사)
 * Desc			: FP수수료 계좌이체 요청(본사)
 * 작성자		: BSPARK
 * 작성일		: 2016.10.11
 * 변경사항	:  
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 2;
 
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');

var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");
var fv_OrgAuthCode = gv_orgAuthCode;

var fv_deptCode = gv_DeptCode;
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
	 
	//공통코드 설정
	var param = [
			
	          {code:"IS10", dsName:"ds_IS10", selecttype:"A",targetObj:div_search.cbo_type01}		// 직책코드         
	        // ,{code:"IS630", dsName:"ds_IS630", selecttype:"A",targetObj:exGrid00} 					// 송금상태
	        // ,{code:"IS630", dsName:"ds_IS630_1", selecttype:"A", targetObj:div_search.cbo_type02}	// 송금상태
	         
	       //  ,{code:"CM001", dsName:"ds_CM001", selecttype:"A", targetObj:div_search.cbo_type03}	// 입보상태
	        // ,{code:"CM002", dsName:"ds_CM002", selecttype:"A", targetObj:div_search.cbo_type04}	// 지급가능상태
	         
	        ,{code:"SY24", dsName:"_ds_SY24",targetObj:exGrid00, bindcolumn:"은행코드", edit: false}
	       //  ,{code:"CM002", dsName:"ds_CM002_1", selecttype:"B", targetObj:exGrid00}	// 그리드용 지급가능상태
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 기본적으로 전월 셋팅.//////////////////////
   // div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
 
    //점포
    fn_searchDept();
    
    //권한별 설정
    fn_setColumnProp();
    
    //마감, 송금파일 버튼 숨김
   // div_search.btn_01.visible = false;
    //div_search.btn_02.visible = false;
    //기타기능
	//btn_03.visible = false;   
	//btn_04.visible = false;   
	//btn_05.visible = false;   
	//btn_06.visible = false;   
	//btn_07.visible = false;   
	//btn_08.visible = false;   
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
	//if (Base.isEmpty(sDeptCd)) sDeptCd = ''; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var fv_sDate = div_search.cp_monthCal00.getData();
	var sTSt  = comSys.transNullToEmpty(div_search.cbo_type02.value);
	 
		
	ds_input.setColumn(0, "지급년월", fv_sDate);
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "조회구분", sTSt); 
	
	fsp_clear();
	fsp_addSearch("pay:PremiumAccountTransferRequest_s", false);
	//fsp_addSearch("pay:PremiumAccountTransferRequest_closecheck", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"	// outDs	ds_close=ds_output1
		,""
		//,"ACCYYMM=" + fv_sDate + " CD_BRANCH=" + sDeptCd	// args 
		,"fn_afterSearch"
		,true
		);
}

 /**
 * 삭제
 */
function fn_delete()
{

 	var aData = div_search.exOrg_dept.getData();
 	
    
    var sYYMM 	= div_search.cp_monthCal00.getData();
    var sDeptNm1 = 	aData[0].data; 
    var sDeptNm2 = 	aData[1].data; 
    //var sDeptNm3 = 	aData[2].data;
    
    var sDeptCd1 = 	aData[0].code; 
    var sDeptCd2 = 	aData[1].code; 
    //var sDeptCd3 = 	aData[2].code;
    
    
    
    var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
    if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
   
   
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("업적년월 [" + sYYMM + "]의 FP수수료 계좌이체 요청 [" + sDeptNm1 + ">" + sDeptNm2 +"] 자료 전체 데이터를 삭제하시겠습니까?","Q"))
    {	

		fsp_clear();
		fsp_addSingle("pay:PremiumAccountTransferRequest_delete", "",0,"","N");
		// 서버 호출 		
		fsp_callService(
			""
			,""
			,"" 										// inDs
			,""											// outDs
			,"업적년월=" + sYYMM + " 점포코드=" + sCd_Dept						// args 
			,"fn_afterDelete"
			,false
		);
	}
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
	
// 	trace(ds_list.saveXML());
// 	return;
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if (!comSys.isDsUpdateChk(ds_list))
	{
		comSys.showMsg("I0010","I"); 
		return;
	}
	
	//if(!comValid.isValid(exGrid00)) return;
	
	
	//저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	

		
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "pay:PremiumAccountTransferRequest_iu"	// update
			, "pay:PremiumAccountTransferRequest_d" 	// delete
			, ""										// flag column 명
			, ""										// key sql id
			, 0											// key 증가 값
			, "" 
			, 0 
			, "N"										// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U" 						// inDs
			,""											// outDs
			,""						// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 마감 처리
 */
function fn_btnClose()
{
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    // if(ds_list.rowcount == 0)
    //{
    //    comSys.showMsg("I0011","I");
    //    return;
    //}
    
	//지점선택필수
 	/*var aData = div_search.exOrg_dept.getData();
 	
	if (Base.isEmpty(aData[2].code))
    {
         comSys.showMsg("마감할 지점을 선택해 주십시오.","W");
         return;
    }
    */
    //var sYYMM 	=	ds_list.getColumn(0,"ACCYYMM");
    //var sDeptCd = 	aData[2].code; 
    var fv_sDate = div_search.cp_monthCal00.getData();
    
     var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
    if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    
    //저장하시겠습니까 질의
    if(comSys.showMsg( "[ " + fv_sDate + " ]년월의 FC계좌이체 자료생성을 하시겠습니까","Q"))
    {	

		
		fsp_clear();
		fsp_addSingle("pay:PremiumAccountTransferRequest_batch", "",0,"","N");
		// 서버 호출 		
		fsp_callService(
			""
			,""
			,"" 										// inDs
			,""											// outDs
			,"업적년월=" + fv_sDate+" 점포코드="+sCd_Dept				// args 
			,"fn_afterBatch"
			,false
		);
 
	}
}

/**
 * 송금 출력 처리
 */
function fn_transfer()
{
	 
	var sDeptCd   = fn_ogranLastVal(); 
	//if (Base.isEmpty(sDeptCd)) sDeptCd = ''; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var fv_sDate = div_search.cp_monthCal00.getData(); 
	 
		
	ds_input.setColumn(0, "지급년월", fv_sDate);
	ds_input.setColumn(0, "점포코드", sDeptCd); 
	
	fsp_clear();
	fsp_addSearch("pay:PremiumAccountTransferRequest_send", false); 
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_send=ds_input"    // inDs
		,"ds_list_excel=ds_output_send"	// outDs
		,""
		//,"ACCYYMM=" + fv_sDate + " CD_BRANCH=" + sDeptCd	// args 
		,"fn_afterSend"
		,true
		);
		
}

function fn_afterSend(){
	for(var i = 0; i < ds_list_excel.rowcount; i++){
		ds_list_excel.setColumn(i, "계좌번호", ds_list.getColumn(i, "계좌번호").trim().replace('-', ""));
		
		var dateY = ds_list.getColumn(i, "지급년월").substring(0,4);
		var dateD = ds_list.getColumn(i, "지급년월").substring(4,7);
		ds_list_excel.setColumn(i, "지급년월", dateY+"."+dateD+" 지급수당");
	}
	
	comSys.exportExcel2(exGrid01, "계좌이체요청_송금파일","계좌이체요청_송금파일",false);   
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
	
	fn_setColumnProp();
}

/**
 * 저장 콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg) 
{
    
    if(ErrorCode > -1) {   
					
		comSys.showMsg("성공적으로 생성되었습니다.","I");
		
		//조회후 조회
        fn_search();
    }
}

function fn_afterSave(ErrorCode, ErrorMsg) 
{
    
    if(ErrorCode > -1) {   
					
		comSys.showMsg("성공적으로 저장되었습니다.","I");
		
		//조회후 조회
        fn_search();
    }
}
/**
 * 마감 콜백
 */
function fn_afterClose(ErrorCode, ErrorMsg) 
{
    
    if(ErrorCode > -1) {   
					
		comSys.showMsg("월 마감처리가 완료되었습니다.","I");
		
		//조회후 조회
        fn_search();
    }
}

/**
 * 삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) 
{
    
    if(ErrorCode > -1) {   
					
		comSys.showMsg("삭제처리가 완료되었습니다.","I");
		
		//조회후 조회
        fn_search();
    }
}



function fn_afterSearchDept(ErrorCode, ErrorMsg) 
{
	if(ErrorCode <> 0 )
    {
       // trace("Dept Load ErrorMsg="+ErrorMsg);
    }
    
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 권한별 컨트롤
 */
function fn_setColumnProp()
{
	var strClosedYN = ds_close.getColumn(0, "YN_CLOSE");
	
	//trace('strClosedYN='+strClosedYN);
	
	
	//마감
	if (strClosedYN == "T")
    {
		div_search.btn_03.enable = false;
		div_search.btn_02.ebable = true;
		
		/* exGrid00.setCellProperty("Body",9,"edittype","none");		//ACCOUNTNUM
        exGrid00.setCellProperty("Body",10,"edittype","none");		//BANKNAME
        exGrid00.setCellProperty("Body",11,"edittype","none");		//DEPOSITOR
        exGrid00.setCellProperty("Body",12,"edittype","none");		//TRANSFER_AMT
        exGrid00.setCellProperty("Body",13,"edittype","none");		//BONSAHOLD_AMT
        exGrid00.setCellProperty("Body",14,"edittype","none");		//PAY_AMOUNT
        exGrid00.setCellProperty("Body",15,"edittype","none");		//SENDER_MEMO
        exGrid00.setCellProperty("Body",16,"edittype","none");		//RECEIVE_MEMO
	 */
		//trace(gv_orgAuthCode);
		
        //G99시스템관리자=00008,G00본사팀장=00030,G01본사팀원=00030
		//if (fv_CD_AUTHORITY == "00008" ||
		//	fv_CD_AUTHORITY == "00030" )
		if ( gv_orgAuthCode == '00' )
        {//마감버튼 본사만 보이게
             
			
			pdp_commonBtn.btn_save.visible = true;
		/*				
			exGrid00.setCellProperty("Body",17,"edittype","combo");		//YN_SEND
			exGrid00.setCellProperty("Body",12,"edittype","normal");	//TRANSFER_AMT
			exGrid00.setCellProperty("Body",13,"edittype","normal");	//BONSAHOLD_AMT
			exGrid00.setCellProperty("Body",14,"edittype","none");		//PAY_AMOUNT
			exGrid00.setCellProperty("Body",20,"edittype","normal");	//ETC_REMARK
          */          
        } 
        else
        {
        /*
            div_search.btn_01.visible = false;
			div_search.btn_02.visible = false;
            
           

            exGrid00.setCellProperty("Body",17,"edittype","none");		//YN_SEND
			exGrid00.setCellProperty("Body",12,"edittype","none");		//TRANSFER_AMT
			exGrid00.setCellProperty("Body",13,"edittype","none");		//BONSAHOLD_AMT
			exGrid00.setCellProperty("Body",14,"edittype","none");		//PAY_AMOUNT
			exGrid00.setCellProperty("Body",20,"edittype","none");		//ETC_REMARK
			*/
        }
    }
    else
    {
        
		div_search.btn_03.enable = true;
		div_search.btn_02.ebable = false;
           // exGrid00.setCellProperty("Body",17,"edittype","none");		//YN_SEND

       
    }

}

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
 * 조직
 */
function fn_searchDept()
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_All_1", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""    // inDs
		,"ds_dept_1=ds_output_1 ds_dept_2=ds_output_2 ds_dept_3=ds_output_3"	// outDs
		,"구분=''"	// args 
		,"fn_afterSearchDept"
		,true
		);
		
}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}

function fn_btnBatch(obj:Button,  e:ClickEventInfo){
	
	if(obj.name == "btn_03"){ // 일괄송금완료
		for(var i = 0; i < ds_list.rowcount; i++){
			ds_list.setColumn(i, "YN_SEND", "T");
		}
	}else if(obj.name == "btn_04"){// 일괄송금보류
		for(var i = 0; i < ds_list.rowcount; i++){
			ds_list.setColumn(i, "YN_SEND", "B");
		}
	}else if(obj.name == "btn_05"){// 일괄송금대기
		for(var i = 0; i < ds_list.rowcount; i++){
			ds_list.setColumn(i, "YN_SEND", "F");
		}
	}else if(obj.name == "btn_06"){// 일괄미입보보류
		for(var i = 0; i < ds_list.rowcount; i++){
			ds_list.setColumn(i, "YN_SEND", "C");
		}
	}else if(obj.name == "btn_07"){// 일괄지급가능
		for(var i = 0; i < ds_list.rowcount; i++){
			ds_list.setColumn(i, "YN_PAYABLE", "T");
		}
	}else if(obj.name == "btn_08"){// 일괄지급보류
		for(var i = 0; i < ds_list.rowcount; i++){
			ds_list.setColumn(i, "YN_PAYABLE", "F");
		}
	}
}


// >>>>>>>>>>>>>>>>> 그리드 값 변경여부 표시 <<<<<<<<<<<<<<<<<
//
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	//trace(e.col);
	
	// 20170425 S 위치가 다름
	//if ( e.col == 12 || e.col == 13 )
	/*if ( e.col == 12 || e.col == 15 )
		{		
			
			obj.setColumn(e.row,"PAY_AMOUNT", Math.floor
                                              (  obj.getColumn(e.row, "TRANSFER_AMT")
                                              -  obj.getColumn(e.row, "BONSAHOLD_AMT")  ));
                                                      
		}
		*/
}
// >>>>>>>>>>>>>>>>>>>>>>>>  [끝]  <<<<<<<<<<<<<<<<<<<<<<<<<<<<<


// >>>>>>> 그리드 엔터 입력시 편집모드에서 포커스 상태로 전환 <<<<<<< 
function exGrid00_onenterdown(obj:Grid, e:GridEditEventInfo)
{
	//obj.showEditor(false);
}
// >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>  [끝]  <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<







function fn_close(obj:Button,  e:ClickEventInfo)
{
	
}

// //excel2
// function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var GridNam = exGrid00;
// 	
// 	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
// 		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
//     }
// }

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}
