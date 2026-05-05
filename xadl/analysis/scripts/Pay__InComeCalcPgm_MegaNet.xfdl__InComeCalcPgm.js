/********************************************************************************
 * Name			: InComeCalcPgm.xfdl
 * Title		: 지사수수료 정산
 * Desc			: 지사수수료 정산 및 조회
 * 작성자		: B.S.H
 * 작성일		: 2016.2.24
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 var fv_sNoEmp = gv_userId;  //사원코드
 
 var sDate      = '';
 var sCdDept    = '';
 var sCdDeptNm  = '';
 var sInsureCd  = '';
 var sInsureNm  = '';
 var sSaveProcChk = ''; 

 var sInitemgbCd  = '';  //항목구분코드
 var sInitemCd    = '';  //항목코드
 var sInitemName  = '';  //항목명
 var sYN_CALC_BTN = '';  //지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
 var sWorkGubun   = '';  //작업구분(BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목))
 var sWorkContent = '';  //작업내용(JISA(지사) / COMPANY(회사))
 
 var uploadCheck = '';
 var REDISTCheck = '';   //재분배 계산여부
 
 var sMagam = 'F';
 var sAuthCheck = 'F';
 
 //var gv_LastMonth = gds_date.getColumn(0,"전월");
 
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

	//공통코드 설정
	var param = [ 	        
 	        {code:"IS01", dsName:"ds_IS01",  selecttype:"",targetObj:null} // 보험사...
		];
		
	
	//공통코드 가져오기
	gfn_comCode(param);
	
	//보험사 정렬
	//ds_IS01.updateSortGroup("S:+NO_SORT");
	ds_IS01.filter("STR_RELATION2 == 'L'");
	ds_insCdLife.copyData(ds_IS01,true);
	ds_insCdLife.updateSortGroup("S:+NO_SORT");
	ds_IS01.filter("STR_RELATION2 == 'N'");
	ds_insCdNonLife.copyData(ds_IS01,true);
    ds_insCdNonLife.updateSortGroup("S:+NO_SORT");
    ds_IS01.filter("");
 	    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
	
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
 * 소득합 조회
 */ 
function fn_search()
{   
	sInsureCd = fn_insReturn("value");
	var fRow = ds_IS01.findRow("CD_CODE",sInsureCd);
    sInsureNm = ds_IS01.getColumn(fRow,"STR_RELATION5");
	

	var sMonth = div_search.cp_monthCal00.getData();
//	var strTblName = 'Pay_'+sInsureNm;
	if(Base.isEmpty(sInsureCd)){
		alert("보험사를 선택하세요.")
		return;
	}

	
	ds_result00.clearData();
	ds_deduct.clearData();
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "보험사코드", sInsureCd);
	ds_input.setColumn(nRow, "보험사명", sInsureNm);
	ds_input.setColumn(nRow, "테이블명", sInsureNm);
	ds_input.setColumn(nRow, "업적년월", sMonth);
	
	fsp_clear();
	fsp_addSearch("pay:InComeCalcPgm_sum_s", false);

	//connect server
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_result=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true   //isErrorNotCall
	);
}

/**
* 예외처리 조회
**/
function fn_searchEx()
{   
	sInsureCd = fn_insReturn("value");
	var fRow = ds_IS01.findRow("CD_CODE",sInsureCd);
    sInsureNm = ds_IS01.getColumn(fRow,"STR_RELATION5");
    
    var sMonth = div_search.cp_monthCal00.getData();
//	var strTblName = 'Pay_'+sInsureNm;
	if(Base.isEmpty(sInsureCd)){
		alert("보험사를 선택하세요.")
		return;
	}

	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "보험사코드", sInsureCd);
	ds_input.setColumn(nRow, "보험사명", sInsureNm);
	ds_input.setColumn(nRow, "테이블명", sInsureNm);
	ds_input.setColumn(nRow, "업적년월", sMonth);
	
	fsp_clear();
	fsp_addSearch("pay:InComeCalcPgm_exc_s", false);

	//connect server
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_income=ds_output"	// outDs
		,""
		,"fn_afterSearchEx"
		,true   //isErrorNotCall
	);
}

/**
* 상세내역 조회
**/ 
function fn_searchDetail(){

	var sinsureCd = ds_input.getColumn(0,"보험사코드");
	var sInsureNm = ds_input.getColumn(0,"보험사명");
	var sMonth = ds_input.getColumn(0,"업적년월");
//	var strTblName = 'Pay_'+sInsureNm;
	
// 	if (sInsureNm == "DB손보") {
// 		sInsureNm = "DB화재"
// 	} 
	
	//P_수입수수료_상세내역
	fsp_clear();
	fsp_addSearch("pay:InComeCalcPgm_detail_s", false);

	//connect server
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_deduct=ds_output"	// outDs
		,""
		,"fn_afterSearchDt"
		,true   //isErrorNotCall
	);
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
//보험사코드 리턴
function fn_insReturn(gbn){
	
	var life = "";
	var nonLife = "";
	
	if(gbn == "value"){
		life = comSys.transNullToEmpty(div_search.rdo_life.value);
		nonLife = comSys.transNullToEmpty(div_search.rdo_nonLife.value);
	}else{
		life = comSys.transNullToEmpty(div_search.rdo_life.text);
		nonLife = comSys.transNullToEmpty(div_search.rdo_nonLife.text);
	}
	
	var ins = (Base.isEmpty(life) ? nonLife : life)
	
	return ins;
	
}

/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) 
{

	var ColCnt = ds_result.colcount;
	for(var i=0; i<ColCnt; i++)
   {
      var RowVal = ds_result.getColumn(0, i);
      var ColVal = ds_result.getColID(i);
      var nRow = ds_result00.addRow();
      ds_result00.setColumn(nRow, "항목명", ColVal);
      ds_result00.setColumn(nRow, "금액", RowVal);
      
   }

	
	fn_searchEx();
}
function fn_afterSearchEx(ErrorCode, ErrorMsg, TrId) 
{

}

function fn_afterSearchDt(){
	div_detail01.exGrid02.formats = '<Formats><Format id="default"></Format></Formats>';
	div_detail01.exGrid02.createFormat();
	div_detail01.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_deduct);
	
}


//보험사별집계후콜백
function fn_CallBackIncomeBatch(ErrorCode, ErrorMsg, TrId)
{
   if(ErrorCode < 0) {              
        Display_Message("", false);  ////작업진행시 진행상태 Display
   }
   else {
	    Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("보험사별 수입수수료 [집계] 작업이 완료되었습니다.","I");	 
	    fn_search();	     
   }
}

//[건별생성,건별삭제,총소득재생성,보험사초기화] 저장 후
function fn_CallBackIncomeEtc(ErrorCode, ErrorMsg, TrId)
{
	if(ErrorCode < 0) {              
        Display_Message("", false);  //작업진행시 진행상태 Display
	} else {
		Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("수입수수료 집계 작업이 완료되었습니다.","I");	 
	}
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

 //정산 전 업로드 데이터 검증
 function fn_upload_check()
 {
	
	var chkdate = div_search.cp_monthCal00.getData();  
	var isrCD  = fn_insReturn("value"); 
	
	ds_upload_input.setColumn(0,"업적년월",chkdate);
	ds_upload_input.setColumn(0,"보험사코드",isrCD);
	    
	//trace(ds_upload_input.saveXML());
	                 
	fsp_clear();
	fsp_addSingle("pay:PayUpload_check_2", "", 0, "", "N");
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_upload_input:A"	// inDs
		,"ds_upload_result=ds_output"	// outDs 
 		,""
		,"fn_upload_check_result"
		,false
		,false
		,true
		,''
	);
}


function fn_upload_check_result(strSvcId, nErrorCode, strErrorMsg)
{
	if( nErrorCode < 0 ){
		comSys.showMsg("E0002","E",[strErrorMsg]);  
		return;
	}	 
	else {
		
		var rtbl;
		var r1;
		var rX1;
		var rMsg = '';
		
		for(i = 0; i < ds_upload_result.rowcount; i++)
		{
			rtbl = ds_upload_result.getColumn(i,"테이블명");
			r1 = ds_upload_result.getColumn(i,"증번미매칭");
			
			if (r1 == "0"){
				rX1 = '';
			} else {
				rX1 = '증번미매칭 [' + r1 + '] 건';
			}
			
			
			
			if (rX1 != '' )
			{
				rMsg = rMsg + '원장::' + rtbl + ' : \t' + rX1 + '\n';
			}

		}
				
		
		if(rMsg != ''){
			comSys.showMsg("보험사 원장에 미매칭 건이 있습니다!!!\n\n" + 
						"[미매칭건]\n" +
						rMsg,"I");
						
			uploadCheck = 'FALSE';

		} else {
			//comSys.showMsg("보험사 원장 체크 완료!" ,"I");
			
			uploadCheck = 'TRUE';
		}
	}    
}
 



       
// 보험사별 수수료 집계작업 proc 호출 .. 
function fn_Income_Batch_Proc(WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = fn_insReturn("value");
	var fRow = ds_IS01.findRow("CD_CODE",sInsureCd);
    sInsureNm = ds_IS01.getColumn(fRow,"STR_RELATION5");
    
    
    sCdDept = '0000000001';  //일괄정산 처리시 기본값(회사)
	
    ds_input.clearData();
    var nRow = ds_input.addRow();
    ds_input.setColumn(nRow, "보험사코드",sInsureCd); 
    ds_input.setColumn(nRow, "보험사명",sInsureNm); 
    ds_input.setColumn(nRow, "업적년월",sDate);
    //타임아웃 설정 30분
	application.httptimeout = 1800;
	
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_i_new", false); // SP :P_수입수수료_보험사별집계  

	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,"ds_input=ds_input"	 //inDs
		,""	 //outDs
		,""  //otherArg
		,"fn_CallBackIncomeBatch" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,WORKNAME  //서비스요청 ID
	); 

}

//수수료전체집계작업 proc 호출 .. 
function fn_Income_ETC_Proc(insCd)
{
	sDate = div_search.cp_monthCal00.getData();	
	if(!Base.isEmpty(insCd)){
		var iRow = ds_IS01.findRow("CD_CODE",insCd);
		var insNm = ds_IS01.getColumn(iRow,"NM_CODE");
		var gbn = insNm+ " 집계";
	}
	else {
		var gbn = "전체집계";
	};

	fsp_clear();
	//fsp_addSearch("pay:InComeCalcPgm_chlAll_s", false);  //SP호출(SP_Name : P_Pay_증권번호별수수료집계)
	fsp_addSingle("pay:InComeCalcPgm_chlAll_s" , "" , 0, "", "B") ;
	
	
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 업무구분="+gbn+" 보험사코드="+insCd
		,"fn_CallBackIncomeEtc" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,''  //서비스요청 ID
	); 
}

//Form Clear
function FormClear(ClearGBN)
{
   //1.DataSet Clear
   if (ClearGBN == '전체')
   {
     sCdDept   = "";
     sCdDeptNm = "";

   }
	ds_result00.clearData();   //실적
	ds_income.clearData();   //소득   
	ds_deduct.clearData();   //공제
	ds_detail.clearData();   //항목코드
	ds_magam.clearData();    //마감체크
	div_detail01.exGrid02.createFormat();
	div_detail01.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_deduct);
//   BtnEnable('true');
}

//false -> 마감(O) : 버튼 비활성화, true -> 마감(X) 버튼 활성화
function BtnEnable(GBN)
{  
  if ( sAuthCheck == 'T')
  {
	  pdp_commonBtn.btn_save.visible   = GBN; //저장
	  pdp_commonBtn.btn_new.visible    = GBN; //신규
	  pdp_commonBtn.btn_delete.visible = GBN; //삭제
		
	  //div_detail05.Btn_Indiv_Proc.visible  = GBN; //개별정산
	  div_detail05.Btn_Batch_Proc.visible  = GBN; //일괄정산
	  //div_detail05.Btn_Indiv_Mgm.visible   = GBN; //개별마감
	  div_detail05.Btn_Batch_Mgm.visible   = GBN; //일괄마감   
	  //div_detail05.Btn_Total_Proc.visible  = GBN; //총소득재생성  
	  //div_detail05.Btn_REDIST_Proc.visible = GBN; //재분배정산
	  div_detail05.Btn_ALL_Del.visible     = GBN; //전체삭제(초기화)
	  
	  div_detail05.Btn_Pay_ProcAll.visible    = GBN; //건별 생성(전체)
	  div_detail05.Btn_Pay_Del.visible     = GBN; //건별 삭제
	  
	  //div_detail05.Btn_FPBatch_Proc.visible = GBN;	//FP건별 일괄정산
	  
	  
	  div_detail01.Btn_All_Add.visible = GBN; //전체추가  
	  div_detail01.Btn_Del.visible     = GBN; //행삭제
	  
	  //소득
	  div_detail01.Btn_All_Add00.visible = GBN; //전체추가  
	  div_detail01.Btn_Del00.visible     = GBN; //행삭제 
	  //공제
	  div_detail01.Btn_All_Add01.visible = GBN; //전체추가  
	  div_detail01.Btn_Del01.visible     = GBN; //행삭제
  } else {
	  pdp_commonBtn.btn_save.visible   = false; //저장
	  pdp_commonBtn.btn_new.visible    = false; //신규
	  pdp_commonBtn.btn_delete.visible = false; //삭제
		
	  //div_detail05.Btn_Indiv_Proc.visible  = false; //개별정산
	  div_detail05.Btn_Batch_Proc.visible  = false; //일괄정산
	  //div_detail05.Btn_Indiv_Mgm.visible   = false; //개별마감
	  div_detail05.Btn_Batch_Mgm.visible   = false; //일괄마감   
	  //div_detail05.Btn_Total_Proc.visible  = false; //총소득재생성  
	  //div_detail05.Btn_REDIST_Proc.visible = false; //재분배정산
	  div_detail05.Btn_ALL_Del.visible     = false; //전체삭제(초기화)
	  
	  div_detail05.Btn_Pay_ProcAll.visible    = false; //건별 생성
	  div_detail05.Btn_Pay_Del.visible     = false; //건별 삭제
	  
	  //div_detail05.Btn_FPBatch_Proc.visible = false;	//FP건별 일괄정산
	  
	  div_detail01.Btn_All_Add.visible 		= false; //전체추가  
	  div_detail01.Btn_Del.visible     		= false; //행삭제
	  
	  //소득
	  div_detail01.Btn_All_Add00.visible 	= false; //전체추가  
	  div_detail01.Btn_Del00.visible     	= false; //행삭제 
	  //공제
	  div_detail01.Btn_All_Add01.visible 	= false; //전체추가  
	  div_detail01.Btn_Del01.visible     	= false; //행삭제
  }
  
  //trace(GBN);
  
  if (GBN == 'true' && sAuthCheck == 'T' )
  {
		div_detail01.exGrid00.readonly = false;
		div_detail01.exGrid01.readonly = false;
		div_detail01.exGrid02.readonly = false;

  } else {
		div_detail01.exGrid00.readonly = true;
		div_detail01.exGrid01.readonly = true;
		div_detail01.exGrid02.readonly = true;
  }
}

function ErrCheck(GBN)
{
  var rtnVal = 'TRUE';
  
  //--------------- ERROR CHECK (START) ---------------------//
  var sYYMM = div_search.cp_monthCal00.getData();                   //업적년월
  
  sInsureCd = fn_insReturn("value");
  var fRow = ds_IS01.findRow("CD_CODE",sInsureCd);
  var sInsureNm = ds_IS01.getColumn(fRow,"STR_RELATION5");
   
   
   if ( div_detail05.cbLife.isChecked() == true && div_detail05.cbFire.isChecked() == true )
    {
		
		sInsureNm = '전체';
    } else if ( div_detail05.cbLife.isChecked() == true && div_detail05.cbFire.isChecked() == false )
    {
		sInsureNm = '생보전체';
    } else if ( div_detail05.cbLife.isChecked() == false && div_detail05.cbFire.isChecked() == true )
    {
		sInsureNm = '손보전체';
    }    
    
    
  //원수사명 체크
  if((Base.isEmpty(sInsureNm))) 
  {
     comSys.showMsg("보험사는 필수항목 입니다.","E");
     rtnVal = 'F01';
     return rtnVal;    
  }
  
  //업적년월 체크
  if((Base.isEmpty(sYYMM))) 
  {
     comSys.showMsg("업적년월은 필수항목 입니다.","E");
     rtnVal = 'F02';
     return rtnVal;    
  }     
     
  //그리드 전체추가 버튼 클릭시만 사용   
//   if ((GBN == '전체추가') || (GBN == '개별정산') || (GBN == '개별마감'))
//   {
//      if (Base.isEmpty(sCdDept))
//      {
//      comSys.showMsg("점포는 필수항목 입니다.(점포를 선택하십시오.)","E");
//      rtnVal = 'F04';
//      return rtnVal;
//      }
//   }
  //--------------- ERROR CHECK (END) ---------------------//
    
  return rtnVal;
}


/*
 * CSV 다운
*/
function fn_excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
     var fd = new FileDialog();
     var virtualFile = virtualFile = fd.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
     var fileName = "";

     if(virtualFile == null){
        return;
     } // End of if
    
     fileName = virtualFile.fullpath;
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(dsNam.saveCSV());
	vfile.close();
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

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//보험사 선택
function fn_alterInsCd(obj:Radio, e:ItemChangeEventInfo)
{

	if(obj.name == "rdo_life"){
		div_search.rdo_nonLife.value = "";
	}else{
		div_search.rdo_life.value = "";
	}
	
	FormClear('전체');
}


//작업진행시 진행상태 Display
function Display_Message(MSG, GBN)
{
   Div90000.text = MSG;
   Div90000.visible = GBN;
}


////소득 상세조회
function div_detail01_btn_detailSearch_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_result.rowcount <= 0){
		alert("보험사 소득 조회 후 상세내역 보기가 가능합니다.");
		return;
	}
	div_detail01.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_deduct);
	fn_searchDetail();
}
//수입수수료 상세내역
function div_detail02_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
  
  //담당자 외 제외처리
  if( sAuthCheck == 'F' ) return;
  
  //정산 버튼은 회사전체(0000000001)일때만 실행함(※ 정산버튼 로직 : 1.지사전체 실행 2.회사실행)
  if(e.col == 2 && sCdDept == '0000000001'){	
    
    if(sMagam == 'T'){
		comSys.showMsg("이미 마감되어 정산을 할 수 없습니다!","W");        
        return; 
	}
	
    sInitemgbCd  = '';  //항목구분코드
    sInitemCd    = '';  //항목코드
    sInitemName  = '';  //항목명
   	sYN_CALC_BTN = '';  //지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
   	
    sInitemgbCd  = ds_income.getColumn(e.row, '항목구분코드');
    sInitemCd    = ds_income.getColumn(e.row, '항목코드');	
    sInitemName  = ds_income.getColumn(e.row, '항목명');
    sYN_CALC_BTN = ds_income.getColumn(e.row, 'YN_CALC_BTN');    	
    
    if (sYN_CALC_BTN == 'T') {    
       Special_Proc(sInitemgbCd, sInitemCd, sInitemName);  //SPECIAL(특정수수료항목) 정산 시작
       //trace(sInitemgbCd+' '+sInitemCd+' '+sInitemName);
       return;
    }
  }
}


//일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
function div_detail05_Btn_Batch_Proc_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
//     if(ErrCheck('일괄정산') != 'TRUE') 
//     {
//         return;    
//     }    
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    if(Base.isEmpty(fn_insReturn("value"))){
		alert("보험사를 선택하세요.");
		return; 
    }
	//수수료업로드 체크
   // fn_upload_check();
//     
//     //trace(uploadCheck);
//     
    var uploadCheckMSG = '';
    
    if(uploadCheck == 'FALSE') {
		uploadCheckMSG = '  원장에 미매칭건이 있습니다!! 그래도\n\n';	
	}
	sInsureCd = fn_insReturn("value");
	var fRow = ds_IS01.findRow("CD_CODE",sInsureCd);
    sInsureNm = ds_IS01.getColumn(fRow,"STR_RELATION5"); //원수사명
	
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(confirm( uploadCheckMSG + "  [ "+sInsureNm +" ] 수입수수료 보험사별 정산 작업을 시작하겠습니까?", "Question", "Question")){         
			  
		FormClear('일괄정산');
			
		Display_Message("보험사별 집계 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
			
		fn_Income_Batch_Proc('BATCH', 'JISA', "", "");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	} else {
		comSys.showMsg("[보험사별 집계] 작업을 취소하셨습니다.","I");        
		return;    
	}
		
}

//보험사별/전체 집계
function div_detail05_Btn_Pay_ProcAll_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
//     if(ErrCheck('건별생성') != 'TRUE') 
//     {
//         return;    
//     }    
//  
	sInsureCd = "";
	sInsureNm = "수입수수료 전체 집계";
	if(obj.name == "Btn_Pay_ProcIns"){ //보험사별 수입수수료집계
		sInsureCd = fn_insReturn("value");
		
		if(Base.isEmpty(sInsureCd)){
			alert("보험사 정보가 없습니다.");
			return;
		}
		
		sInsureNm = fn_insReturn("text");
		sInsureNm = sInsureNm+" 수입수수료 집계"
    }
    
    var tMonth = div_search.cp_monthCal00.cal_Month.text;
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "[" + tMonth + "] 업적월의 "+sInsureNm+" 작업을 시작하시겠습니까? ", "Question", "Question")){         
          
        //FormClear('일괄정산');
        
        Display_Message("수입수수료 집계작업 중 입니다.", true);  //작업진행시 진행상태 Display
        
        //보험사별 [건별생성] 집계작업 proc 호출 .. 
        fn_Income_ETC_Proc(sInsureCd);
        //fn_Income_ETC_Proc('11', '건별생성');  //WORKGBN, WORKNAME
    }
    else {
        comSys.showMsg("["+obj.text+"] 작업을 취소하셨습니다.","I");        
        return;    
    }	
}

function gf_IsEmpty(inVal) 
{ 
	var v_ChkStr = new String();
	v_ChkStr = inVal;
	var i_ChkStr = parseInt(v_ChkStr);
	
	var v_toDay = Base.date.getDate().substring(0,6);
	var i_toDay = parseInt(v_toDay);

	if ( i_toDay > i_ChkStr) {
		return 'red';
	}
	else {
		return '';
	}
} 


//펑션키 F2, F9
 function fn_onkeydown(obj:Form, e:KeyEventInfo)
{

	//trace(e.keycode);
	
	if (e.keycode == '120' && pdp_commonBtn.btn_save.visible == true ){				//F9
		fn_save();
	}
	else if (e.keycode == '113' && pdp_commonBtn.btn_search.visible == true ){		//F2
		fn_search();
	}   
	
}


function fn_excelDown(obj:Button,  e:ClickEventInfo)
{	
	switch (obj.name) {
		case "btn_downExcel" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
				comSys.exportExcel2(div_detail01.exGrid00, "","Sheet1",false);   
			}
			break;
		case "btn_downExcel00" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
				comSys.exportExcel2(div_detail01.exGrid01, "","Sheet1",false);   
			}
			break;
		case "btn_downExcel01" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
				comSys.exportExcel2(div_detail01.exGrid02, "","Sheet1",false);   
			}
			break;
        case "btn_dwnCSV" : // CSV다운로드
            if(comSys.showMsg(" CSV Export 작업을 진행하시겠습니까?","Q")){ 
				// fn_excel_down_csv("수입수수료상세내역",ds_deduct);
				fn_exportGrid2CSV("수입수수료상세내역",div_detail01.exGrid02,true);
			} // End of if
            break;
		default : break;
	}
}