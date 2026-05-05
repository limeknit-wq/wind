/********************************************************************************
 * Name			: JisaEtcDeduct.xfdl
 * Title		: 지사 기타 공제 내역
 * Desc			: 지사 기타 공제 내역
 * 작성자		: JM,Oh
 * 작성일		: 2016.03.29
 * 변경사항	: 
 
 2016.10.19 S.H.J 기타항목 엑셀업로드 추가
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000001"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

// 오늘날짜 셋팅 변수
var objDate, fv_sDate;

// Tabpage에 따라 다른 Dataset, 조회결과 Text Obj, Grid, FspName 셋팅 변수
var fv_Ds, fv_DstTxt, fv_cntTxt, fv_Grd, fv_ExGrd, fv_ExFileName, fv_FspName;

var fv_TABINDEX = 0;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	// 오늘날짜 가져오기
	objDate = new Date();
	fv_sDate = objDate.toFormatString("%Y%m%d");

	gfn_loadForm(obj);
	
	// 항목 구분
	fn_searchObj();

	// 밸리데이션 설정
	Tab00.tabpage1.grd_list.valid = "지사명|required^지점명|required^접수사원코드|required^장소|required";
	Tab00.tabpage2.grd_list.valid = "지사명|required^지점명|required^구매사원코드|required^적요|required^적립금사용액|required";
	Tab00.tabpage3.grd_list.valid = "지사명|required^지점명|required^지점장코드|required^증권번호|required^보험료공제액|required";
	Tab00.tabpage4.grd_list.valid = "항목구분|required^지사명|required^지점명|required^적요|required";
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	//div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	fv_Ds = ds_MutualGoods;
	fv_DstTxt = "ds_MutualGoods";
	fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
	fv_Grd = Tab00.tabpage1.grd_list;
	fv_ExGrd = Tab00.tabpage1.grd_list_2;
	fv_ExFileName = "지사수수료_기타정산_상조용품_리스트";
	fv_FspName = "JisaEtcDeduct_MutualGoods";
	
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    if (gv_orgAuthCode == '00')  // 회사레벨
        Tab00.tabpage3.btn_04.enable = true;
    else
        Tab00.tabpage3.btn_04.enable = false;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search() {
	var sDeptCd = fn_ogranLastVal();
    var sYYMM 	= div_search.cp_monthCal00.getData();
    
	ds_input.setColumn(0, "TABINDEX",		fv_TABINDEX);								// CD_DEPT 담기
	ds_input.setColumn(0, "점포코드",		sDeptCd);								// CD_DEPT 담기
	ds_input.setColumn(0, "업적년월",		sYYMM);								// 
	//ds_input.setColumn(0, "신청시작일자",	div_search.cp_periodCal.getData()[0]);	// FROM_DATE 담기
	//ds_input.setColumn(0, "신청종료일자",	div_search.cp_periodCal.getData()[1]);	// TO_DATE 담기
	
	if(fv_TABINDEX == 3){
		ds_input.setColumn(0, "항목",	comSys.transNullToEmpty(div_search.cbo_obj.value));	// TO_DATE 담기
	}
	
	
	fsp_clear();
	fsp_addSearch("pay:JisaEtcDeduct_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input_JED=ds_input"	// inDs
		, fv_DstTxt + "=ds_output_JED"		// outDs
		, ""						// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(fv_Ds)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
    // 밸리데이션 체크
    if(!comValid.isValid(fv_Grd)) return;
   
    // 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:" + fv_FspName + "_u"		// insert
			, "pay:" + fv_FspName + "_u"	// update
			, "pay:" + fv_FspName + "_d"	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=" + fv_DstTxt + ":U"	// inDs
			, ""								// outDs
			, ""								// args
			, "fn_afterSave"
			, false
		);
	}
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	/*var exFileName = "";
	exFileName = fv_ExFileName + " (" + div_search.cp_periodCal.getData()[0] + "~" + div_search.cp_periodCal.getData()[1] + ")";

	comSys.exportExcel(fv_ExGrd, exFileName, "Sheet1", false);*/

  var grdName;
  grdName = "Tab00.tabpage"+(Tab00.tabindex+1)+".grd_list";   
  grdName = eval(grdName);
  if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(grdName, "","Sheet1",false);   
   }
   
}


// Excel Upload 함수
function fnc_exUpload(upObj:Dataset,upObj2:Dataset) {
	
	upObj.enableevent = false;
	upObj.clearData();
	upObj.enableevent = true;
	
	upObj2.enableevent = false;
	upObj2.clearData();
	upObj2.enableevent = true;
 
	//upObj.deleteAll();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    //this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
   
    if(bSucc==-1){
      // this.setWaitCursor(false, true);
       return false;
    }
    else {
    
     /* 탭별 엑셀 업로드 처리... */
    
     // var inDate = div_search.cp_dayCal00.getData();
      switch(Tab00.tabindex) {
      
		case 0 : // 상조용품		
              Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1);       
			  for(var j=0; j < ds_tab1.rowcount ;j++){ 	
				  var nRow = ds_MutualGoods.addRow(); 
				  //ds_MutualGoods.setColumn(nRow,"신청일자",inDate); 
				  var sYYMM = ds_tab1.getColumn(j,"업적년월");
				   ds_MutualGoods.setColumn(nRow,"업적년월",sYYMM.substring(0,6));
				   
				  var sYYMM_bf = ds_tab1.getColumn(j,"신청일자");
				  ds_MutualGoods.setColumn(nRow,"신청일자",sYYMM_bf.substring(0,8));
				  //받는사원 셋팅
				  ds_MutualGoods.setColumn(nRow,"받는사원코드",ds_tab1.getColumn(j,"받는분사번"));
				  
				  //접수사원 셋팅
				  ds_MutualGoods.setColumn(nRow,"접수사원코드",ds_tab1.getColumn(j,"접수자사번"));
				  ds_MutualGoods.setColumn(nRow,"접수사원명",ds_tab1.getColumn(j,"접수사원명"));
				  
				  ds_MutualGoods.setColumn(nRow,"장소",ds_tab1.getColumn(j,"장소"));
				  ds_MutualGoods.setColumn(nRow,"상조용품금액",ds_tab1.getColumn(j,"상조용품"));
				  ds_MutualGoods.setColumn(nRow,"배송료",ds_tab1.getColumn(j,"배송료")); 
			  } 
			  fn_DeptSearch(ds_MutualGoods,"접수사원코드");
			  break;
			  	  
	   case 1:	// 증권파일
	   	    Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab2);  
	   	    for(var j=0; j < ds_tab2.rowcount ;j++){ 	
				  var nRow = ds_InsuredFile.addRow(); 
				  //ds_MutualGoods.setColumn(nRow,"신청일자",inDate); 
				  var sYYMM = ds_tab2.getColumn(j,"업적년월");
				   ds_InsuredFile.setColumn(nRow,"업적년월",sYYMM.substring(0,6));
				   
				  var sYYMM_bf = ds_tab2.getColumn(j,"주문일자");
				  ds_InsuredFile.setColumn(nRow,"신청일자",sYYMM_bf.substring(0,8));
				  
				  //구매사원 셋팅
				  ds_InsuredFile.setColumn(nRow,"구매사원코드",ds_tab2.getColumn(j,"구매사원코드"));
				   
				  ds_InsuredFile.setColumn(nRow,"적요"        ,ds_tab2.getColumn(j,"적요"));
				  ds_InsuredFile.setColumn(nRow,"적립금사용액",ds_tab2.getColumn(j,"적립금사용액"));				  
				  ds_InsuredFile.setColumn(nRow,"비고"        ,ds_tab2.getColumn(j,"비고")); 		  
			  } 
			  fn_DeptSearch(ds_InsuredFile,"구매사원코드");
			  break;
			  
	   case 2:	// 화재보험
	   	    Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab3);  
	   	    for(var j=0; j < ds_tab3.rowcount ;j++){ 	
				  var nRow = ds_FireInsurance.addRow(); 
				  //ds_MutualGoods.setColumn(nRow,"신청일자",inDate); 
				  var sYYMM = ds_tab3.getColumn(j,"업적년월");
				   ds_FireInsurance.setColumn(nRow,"업적년월",sYYMM.substring(0,6));
				   
				   var sYYMM_bf = ds_tab3.getColumn(j,"신청일자");
				  ds_FireInsurance.setColumn(nRow,"신청일자",sYYMM_bf.substring(0,8));
				   
				  //구매사원 셋팅
				  ds_FireInsurance.setColumn(nRow,"지점장코드"  ,ds_tab3.getColumn(j,"지점장코드"));
				   
				  ds_FireInsurance.setColumn(nRow,"증권번호"    ,ds_tab3.getColumn(j,"증권번호"));
				  ds_FireInsurance.setColumn(nRow,"보험료공제액",ds_tab3.getColumn(j,"보험료공제액"));				  
				  ds_FireInsurance.setColumn(nRow,"비고"        ,ds_tab3.getColumn(j,"비고")); 		  
			  } 
			  fn_DeptSearch(ds_FireInsurance,"지점장코드");
			  break;	
			  
		case 3:	// 화재보험
	   	    Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(ds_Etc);  
	   	    ds_Etc.updatecontrol = false;
			fn_excelMatching();
			  break;	
	} // ~ end of switch
    //this.setWaitCursor(false, true);
  
  }  // ~ end of else  
 
}
 /**
 * 엑셀 업로드시 사원의 소속정보 가져오기
 */
function fn_DeptSearch(objDS:Dataset,colNam){
	
	var sNo_Emp = '';
	var sDataQuery = '';
	var sInDate = ''; //div_search.cp_monthCal00.getData();
//	if(Tab00.tabindex==2){
	   sDataQuery = "pay:JisaEtcDeduct_MutualGoods_s2"; // 지점장, 지점 정보가져오기...화재보험용...
// 	}
// 	else {
// 	   sDataQuery = "insaorg:FPInformationS_01_s";
// 	}
	
	for (var i=0; i<objDS.getRowCount(); i++) {
	
		        sNo_Emp = objDS.getColumn(i,colNam);
		        sInDate = objDS.getColumn(i,'업적년월');
		        
		     	fsp_clear();
				fsp_addSearch(sDataQuery, false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_sawon_info=ds_output1"	// outDs
					,"사원코드="+sNo_Emp+       // args 
					 " 업적년월="+sInDate
					,"fn_afterSawonSearch"
					,true   //isErrorNotCall
					,false  //isNotShow
					,true  //isSync
					,i  //서비스요청 ID
					);
			}

}

/**
 * 엑셀 매칭
 */
function fn_excelMatching(){
 
	var sCD_CODE = "";
	var sYYMM_bf = "";
	var sYYMM = "";
	var strYYMM= "";
	for (var i=0; i<ds_Etc.getRowCount(); i++) {
	
	 sCD_CODE = comSys.transNullToEmpty(ds_Etc.getColumn(i,"지점명"));

		if(!Base.isEmpty(sCD_CODE)){
			var sMoney = comSys.transNullToEmpty(ds_Etc.getColumn(i,"공제액",''));
			if(Base.isEmpty(sMoney)){
				
				 ds_Etc.setRowType(i,Dataset.ROWTYPE_NORMAL);
				 
			}else{
				ds_Etc.setRowType(i,Dataset.ROWTYPE_INSERT);
			}
				strYYMM = gfn_dateReplace(ds_Etc.getColumn(i,"업적년월"));				
				sYYMM_bf = ds_Etc.getColumn(i,"신청일자");
				sYYMM = gfn_dateReplace(sYYMM_bf);
				
				ds_excel.filter( "점포코드 == '" + ds_Etc.getColumn(i,"지점") + "'" ); 
				ds_obj.filter( "공제항목명 == '" + ds_Etc.getColumn(i,"항목구분") + "'" );
				 
				ds_Etc.setColumn(t,"업적년월",strYYMM.substring(0,6));  
				ds_Etc.setColumn(i,"신청일자",sYYMM);
				ds_Etc.setColumn(i,"항목구분",ds_obj.getColumn(0,"공제항목코드"));
				
				ds_Etc.setColumn(i,"지사",ds_excel.getColumn(0,"지사"));
				ds_Etc.setColumn(i,"지사명",ds_excel.getColumn(0,"지사명"));
				
				ds_Etc.setColumn(i,"등록사원코드",gv_userId);
				ds_Etc.setColumn(i,"등록사원명",gv_userName);
			
		}
	}
	ds_Etc.updatecontrol = true;
	ds_excel.filter("사용여부 == 'T'");	
}

// 점포리스트 가져오기
function fnc_getDept(){
	
	if(ds_excel.rowcount != 0 ) return;
 
    fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_excel=ds_output"	// outDs
		,"구분=G"	// args  //2016.10.19 정리된후 G1으로 바꾸기		 
		,"fn_afterExcel"
		,true
		);
}
	
function fn_afterExcel(){
		
	 ds_excel.filter("사용여부 == 'T'");	
	 
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);
}

function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

// 항목 조회 콜백
function fn_afterObjSearch() {
	div_search.cbo_obj.index = 0;
}

// 지점에 대한 정보 삽입
function fn_afterOrgAssoSearch() {
	var nRow = ds_FireInsurance.rowposition;
	var mRow = ds_org.rowposition;
	
	ds_FireInsurance.setColumn(nRow, "우편번호",		ds_org.getColumn(mRow, "우편번호"));
	ds_FireInsurance.setColumn(nRow, "주소",			ds_org.getColumn(mRow, "주소"));
	ds_FireInsurance.setColumn(nRow, "협회신고일",		ds_org.getColumn(mRow, "협회신고일"));
	ds_FireInsurance.setColumn(nRow, "협회지점번호",	ds_org.getColumn(mRow, "협회지점번호"));
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		div_search.exOrg_dept.exFn_compoClear(); // 조직콤포넌트 초기화
		fn_search();
	}
}
function fn_afterSawonSearch(ErrorCode, ErrorMsg, TrId){  
		 
 
	if (Base.isEmpty(ds_sawon_info.getColumn(0,"지점")) || Base.isEmpty(ds_sawon_info.getColumn(0,"사원명"))){
	  
	    alert("사원정보가 맞지 않습니다..!!, 확인후 다시 올려주세요!!");
	    return;
	}
	else {
	
	  switch(Tab00.tabindex){
	   case 0:
	  
		ds_MutualGoods.setColumn(TrId,"지사"       ,ds_sawon_info.getColumn(0,"지사"));
		ds_MutualGoods.setColumn(TrId,"지사명"     ,ds_sawon_info.getColumn(0,"지사명"));		
		ds_MutualGoods.setColumn(TrId,"지점"       ,ds_sawon_info.getColumn(0,"지점"));
		ds_MutualGoods.setColumn(TrId,"지점명"     ,ds_sawon_info.getColumn(0,"지점명"));		
		//ds_MutualGoods.setColumn(TrId,"받는사원명" ,ds_sawon_info.getColumn(0,"사원명"));
		break;
		
	  case 1:
	  	ds_InsuredFile.setColumn(TrId,"지사"      ,ds_sawon_info.getColumn(0,"지사"));
		ds_InsuredFile.setColumn(TrId,"지사명"    ,ds_sawon_info.getColumn(0,"지사명"));		
		ds_InsuredFile.setColumn(TrId,"지점"      ,ds_sawon_info.getColumn(0,"지점"));
		ds_InsuredFile.setColumn(TrId,"지점명"    ,ds_sawon_info.getColumn(0,"지점명"));		
		ds_InsuredFile.setColumn(TrId,"구매사원명",ds_sawon_info.getColumn(0,"사원명"));
		break;
		
	   case 2:  // 화재보험
	  	ds_FireInsurance.setColumn(TrId,"지사"         ,ds_sawon_info.getColumn(0,"지사"));
		ds_FireInsurance.setColumn(TrId,"지사명"       ,ds_sawon_info.getColumn(0,"지사명"));		
		ds_FireInsurance.setColumn(TrId,"지점"         ,ds_sawon_info.getColumn(0,"지점"));
		ds_FireInsurance.setColumn(TrId,"지점명"       ,ds_sawon_info.getColumn(0,"지점명"));		
		ds_FireInsurance.setColumn(TrId,"지점장사원명" ,ds_sawon_info.getColumn(0,"사원명"));
		ds_FireInsurance.setColumn(TrId,"우편번호"     ,ds_sawon_info.getColumn(0,"우편번호"));
		ds_FireInsurance.setColumn(TrId,"주소"         ,ds_sawon_info.getColumn(0,"주소"));		
		ds_FireInsurance.setColumn(TrId,"협회신고일"   ,ds_sawon_info.getColumn(0,"협회신고일"));
		ds_FireInsurance.setColumn(TrId,"협회지점번호" ,ds_sawon_info.getColumn(0,"협회지점번호"));
		break;	
	 }	
   }		 
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

// Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
function fn_allReset(tIdx) {
	switch(tIdx) {
		case 0 :
			fv_Ds = ds_MutualGoods;
			fv_DstTxt = "ds_MutualGoods";
			fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
			fv_Grd = Tab00.tabpage1.grd_list;
			fv_ExGrd = Tab00.tabpage1.grd_list_2;
			fv_ExFileName = "지사수수료_기타정산_상조용품_리스트";
			fv_FspName = "JisaEtcDeduct_MutualGoods";
			
			div_search.sta_schObj.visible = false;
			div_search.cbo_obj.visible = false;
			//Button00.visible=true;
			//Button01.visible=true;
			break;
			
		case 1 :
			fv_Ds = ds_InsuredFile;
			fv_DstTxt = "ds_InsuredFile";
			fv_cntTxt = Tab00.tabpage2.sta_gridListCnt;
			fv_Grd = Tab00.tabpage2.grd_list;
			fv_ExGrd = Tab00.tabpage2.grd_list_2;
			fv_ExFileName = "지사수수료_기타정산_증권파일_리스트";
			fv_FspName = "JisaEtcDeduct_InsuredFile";
			
			div_search.sta_schObj.visible = false;
			div_search.cbo_obj.visible = false;
			//Button00.visible=true;
			//Button01.visible=true;
			break;
			
		case 2 :
			fv_Ds = ds_FireInsurance;
			fv_DstTxt = "ds_FireInsurance";
			fv_cntTxt = Tab00.tabpage3.sta_gridListCnt;
			fv_Grd = Tab00.tabpage3.grd_list;
			fv_ExGrd = Tab00.tabpage3.grd_list_2;
			fv_ExFileName = "지사수수료_기타정산_화재보험_리스트";
			fv_FspName = "JisaEtcDeduct_FireInsurance";
			
			div_search.sta_schObj.visible = false;
			div_search.cbo_obj.visible = false;
			//Button00.visible=true;
			//Button01.visible=true;
			break;
			
		case 3 :
			fv_Ds = ds_Etc;
			fv_DstTxt = "ds_Etc";
			fv_cntTxt = Tab00.tabpage4.sta_gridListCnt;
			fv_Grd = Tab00.tabpage4.grd_list;
			fv_ExGrd = Tab00.tabpage4.grd_list_2;
			fv_ExFileName = "지사수수료_기타정산_기타항목_리스트";
			fv_FspName = "JisaEtcDeduct_Etc";
						
			div_search.sta_schObj.visible = true;
			div_search.cbo_obj.visible = true;
			//Button00.visible=false;
			//Button01.visible=false;
			
			//엑셀용 점포리스트
			fnc_getDept();
			break;
	}
}

// 사원조회 팝업
function fnc_searchSawon(inputObj:Dataset, sawonCD, sawonNM, jisaCD, jisaNM, jijumCD, jijumNM) {
	var oArgs = "";
	var nRow = inputObj.rowposition;
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	var sDeptCd = "";

	if(!Base.isEmpty(rtn)) {
		inputObj.setColumn(nRow, sawonCD, rtn[0]);
		inputObj.setColumn(nRow, sawonNM, rtn[1]);
		
		sDeptCd = rtn[2]; // 점포코드
		
		if(jisaCD != "" && jisaNM != "") {
			inputObj.setColumn(nRow, jisaCD, rtn[7]);
			inputObj.setColumn(nRow, jisaNM, rtn[8]);
		}
		
		if(jijumCD != "" && jijumNM != "") {
			inputObj.setColumn(nRow, jijumCD, rtn[9]);
			inputObj.setColumn(nRow, jijumNM, rtn[10]);
		}
	}
	
	if(Tab00.tabindex == 2) {
		fn_searchOrgAsso(rtn[9]);
	}
}

// 조직조회 팝업
function fnc_searchOrg(inputObj:Dataset, jisaCD, jisaNM, jijumCD, jijumNM) {
	var oArgs = "";
	var nRow = inputObj.rowposition;
	var rtn = comSys.openPopup("Insaorg::OrgList_p02.xfdl", "OrgList_p02", oArgs);

	if(!Base.isEmpty(rtn)) {
		if(jisaCD != "" && jisaNM != "") {
			inputObj.setColumn(nRow, jisaCD, rtn[2]);
			inputObj.setColumn(nRow, jisaNM, rtn[3]);
		}
		
		if(jijumCD != "" && jijumNM != "") {
			inputObj.setColumn(nRow, jijumCD, rtn[4]);
			inputObj.setColumn(nRow, jijumNM, rtn[5]);
		}
	}
}

// 항목구분 불러오기
function fn_searchObj() {
	fsp_clear();
	fsp_addSearch("pay:JisaEtcDeductObj_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="				// inDs
		, "ds_obj=ds_output"		// outDs
		, ""						// args
		, "fn_afterObjSearch"
		, true
	);
}

// 해당 점포의 우편번호, 주소, 협회신고일, 협회지점번호 찾기
function fn_searchOrgAsso(sDeptCd) {
	fsp_clear();
	fsp_addSearch("organization:OrgSocInfo_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="				// inDs
		, "ds_org=ds_output"		// outDs
		, "점포코드=" + sDeptCd	// args
		, "fn_afterOrgAssoSearch"
		, true
	);
}
 

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	
	fv_TABINDEX = e.postindex;
	fn_allReset(obj.tabindex);
}


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	
	
	var sYYMM 	= div_search.cp_monthCal00.getData();
	// 기본값 셋팅
	var nRow = fv_Ds.addRow();
	
	fv_Ds.setColumn(nRow, "업적년월",		sYYMM);
	fv_Ds.setColumn(nRow, "신청일자",		fv_sDate);
	fv_Ds.setColumn(nRow, "일련번호",		0);
	fv_Ds.setColumn(nRow, "등록사원코드",	gv_userId);
	fv_Ds.setColumn(nRow, "등록일자",		fv_sDate);
	fv_Ds.setColumn(nRow, "수정일자",		fv_sDate);
	
	switch(Tab00.tabindex) {
		case 0 : 
			fv_Ds.setColumn(nRow, "상조용품금액",	0);
			fv_Ds.setColumn(nRow, "배송료",		    0);
			fv_Ds.setColumn(nRow, "공제대상금액",	0);
			//fv_Ds.setColumn(nRow, "합계",			0);
			break;
			
		case 1 :
			fv_Ds.setColumn(nRow, "적립금사용액",	0);
			break;
			
		case 2 :
			fv_Ds.setColumn(nRow, "보험료공제액",	0);
			break;
			
		case 3 :
			fv_Ds.setColumn(nRow, "공제액",0);
			break;
 
	}
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	if(fv_Ds.rowcount == 0) return;
	fv_Ds.enableevent = false;
	fv_Ds.deleteRow(fv_Ds.rowposition);
	fv_Ds.enableevent = true;
}


// 사원찾기 - Tabpage 1
function Tab00_tabpage1_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.col == 10) {
		fnc_searchSawon(ds_MutualGoods, "접수사원코드", "접수사원명", "", "", "", "");
	}
	
	if(e.col == 7) {
		fnc_searchSawon(ds_MutualGoods, "받는사원코드", "받는사원명", "지사", "지사명", "지점", "지점명");
	}
}

// 사원찾기 - Tabpage 2
function Tab00_tabpage2_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.col == 7) {
		fnc_searchSawon(ds_InsuredFile, "구매사원코드", "구매사원명", "지사", "지사명", "지점", "지점명");
	}
}

// 사원찾기 - Tabpage 3
function Tab00_tabpage3_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.col == 7) {
		fnc_searchSawon(ds_FireInsurance, "지점장코드", "지점장사원명", "지사", "지사명", "지점", "지점명");
	}
}

// 조직찾기 - Tabpage 4
function Tab00_tabpage4_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	if(e.col == 6) {
		fnc_searchOrg(ds_Etc, "지사", "지사명", "지점", "지점명");
	}
}

function Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    var iTabIdx = Tab00.tabindex;
    
    switch(iTabIdx){
       case 0:
          fnc_ExcelDown(Tab00.tabpage1.Grid00,"상조용품");
          break;
       case 1:
          fnc_ExcelDown(Tab00.tabpage2.Grid00,"증권파일");
          break;
       case 2:
          fnc_ExcelDown(Tab00.tabpage3.Grid00,"화재보험");
          break;
       case 3:
		fnc_ExcelDown(Tab00.tabpage4.Grid00,"기타항목");
          break;
       default:
          return;   
    
    }    
}

function fnc_ExcelDown(grid,sheetNam){
  
	comSys.exportExcel2(grid, sheetNam, "Sheet1", false);
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{ 
  // 업로드 처리
  
	var iTabIdx = Tab00.tabindex;
    
    switch(iTabIdx){
       case 0:
          fnc_exUpload(ds_tab1, ds_MutualGoods);
          break;
       case 1:
          fnc_exUpload(ds_tab2, ds_InsuredFile);
          break;
       case 2:
          fnc_exUpload(ds_tab3, ds_FireInsurance);
          break;  
         case 3:
          fnc_exUpload(ds_Etc, ds_Etc);
          break;
       default:
          return;   
    
    }
}

function ds_MutualGoods_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	//if(e.columnid =="상조용품금액" || e.columnid=="배송료"){
	   iAmt1 = Math.floor(comSys.transZeroToEmpty(ds_MutualGoods.getColumn(e.row,"상조용품금액")));
	   iAmt2 = Math.floor(comSys.transZeroToEmpty(ds_MutualGoods.getColumn(e.row,"배송료")));
	   //trace(iAmt1 + iAmt2);
	   ds_MutualGoods.setColumn(e.row,"공제대상금액",iAmt1 + iAmt2);
	//}
}

function Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	 fn_DeptSearch();
}

//Excel2
// function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var GridNam;
// 	var sheetNam;
// 	var tabGbn = Tab00.tabindex;
// 	
// 	if (tabGbn == 0){
// 	    GridNam = Tab00.tabpage1.grd_list;
// 	}
// 	if (tabGbn == 1){
// 	    GridNam = Tab00.tabpage2.grd_list;
// 	}
// 	if (tabGbn == 2){
// 	    GridNam = Tab00.tabpage3.grd_list;
// 	}
// 	if (tabGbn == 3){
// 	    GridNam = Tab00.tabpage4.grd_list;
// 	}
// 	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
// 		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
//     }
// }

function Tab00_tabpage3_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_monthCal00.getData(); // 마감월 값
	 if(comSys.showMsg( sDate+" 년월의 [화재보험] 자료를 전체삭제 하시겠습니까?","Q")){
	     fn_del_list(); 
	 }
}

function fn_del_list(){

    var sDate = div_search.cp_monthCal00.getData(); // 마감월 값
    
    fsp_clear();
	fsp_addSearch("pay:JisaEtcDeduct_FireInsurance_d_all", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,""	// outDs
		,"업적년월="+sDate	// args 
		,"fn_afterdel"
		,true
		);
}
function fn_afterdel(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");               
        fn_search();
    }
    else {
        alert("삭제 오류발생, 전산실문의! ");
        return;
        
    }
}