/********************************************************************************
 * Name			: OrgRegPgm.xfdl
 * Title		: 조직등록 관리 
 * Desc			: 조직등록, 이동.
 * 작성자		: IC,KIM
 * 작성일		: 2016.1.18
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 5;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
  
  // 조직변수 1~10개 생성...   
  var fv_deptCode01 = '';
  var fv_deptCode02 = '';
  var fv_deptCode03 = '';
  var fv_deptCode04 = '';
  var fv_deptCode05 = '';
  var fv_deptCode06 = '';
  var fv_deptCode07 = '';
  var fv_deptCode08 = '';
  var fv_deptCode09 = '';
  var fv_deptCode10 = '';
  
  // 날짜 변수 셋팅
	today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
  var FV_DOCU_ROOT = application.services["FSPService"].url; 
  var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
  var fv_fileDownloadPath = '';
  var gv_IsGridCheckAll = 0; // 그리드 전체 체크
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	trace(FV_DOCU_ROOT)
	
	//공통코드 설정
	var param = [
	         {code:"IS10", dsName:"ds_IS10",  selecttype:"A",targetObj:div_search.cbo_jobres}
	        ,{code:"HU202", dsName:"ds_HU202", selecttype:"A",notCd:["003"] , targetObj:div_search.cbo_sgbn}
// 	        ,{code:"OG25", dsName:"ds_OrgGbn",  selecttype:"S",targetObj:div_detail00.Combo00} // 점포분류
// 	        //,{code:"OG25", dsName:"ds_cdGbn2",  selecttype:"S",targetObj:div_detail01.Combo00,bindcolumn:"NO_SORT",edit:"false"} // 점포분류
// 	       // ,{code:"OG02", dsName:"ds_OG02",    selecttype:"S",targetObj:div_detail00.Combo01} // 점포레벨
// 	        
// 	        ,{code:"IS20", dsName:"ds_IS20",    selecttype:"S",targetObj:div_detail00.Combo03} // 지역..
// 	        ,{code:"IS21", dsName:"ds_IS21",    selecttype:"S",targetObj:div_detail01.Combo02,bindcolumn:"점포구분",edit:"false"}
// 	        ,{code:"IS65", dsName:"ds_IS65",    selecttype:"S",targetObj:div_detail01.Combo06,bindcolumn:"지사등급"}  // 지사등급
            ,{code:"HU217" ,dsName:"ds_HU217",    selecttype:"",targetObj:exGrid00,bindcolumn:"결과반영여부"}
// 	        ,{code:"IS159",dsName:"ds_IS159",   selecttype:"S",targetObj:div_detail01.Combo01,bindcolumn:"점포유형"}  
// 	        ,{code:"IS153",dsName:"ds_IS153",   selecttype:"S",targetObj:div_detail01.Combo07,bindcolumn:"평가공제율"}  
// 	        ,{code:"IS27" ,dsName:"ds_IS27",    selecttype:"S",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"ACC_ITEMCD"}  
// 	        ,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드"}  
// 	       //,{code:"OG25", dsName:"ds_OrgGbn", selecttype:"S"}
		];
		
	
		 
	//공통코드 가져오기
	gfn_comCode(param);
	//ds_HU202.filter("STR_RELATION1 == '001' || STR_RELATION1 == null");
	//gfn_comCode_STR_RELATION(param2);
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_schSawon.enable = true;
        div_search.btn_initSawon.enable = true;
        div_search.edt_sawon_nm.enable = true;
        
	}else{
        div_search.btn_schSawon.enable = false;
        div_search.btn_initSawon.enable = false;
        div_search.edt_sawon_nm.enable = false;
	}
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	div_search.cp_periodCal_btn00.setData([thisMonthFirstDate, today]);
 
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{ 
    
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDate = div_search.cp_periodCal_btn00.getData()[0];
	var eDate = div_search.cp_periodCal_btn00.getData()[1];
	var sFP_CD = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
	var sGbn = div_search.cbo_sgbn.value;
	var sDocuYN = div_search.cbo_docuYN.value;
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow, "위촉상태", sGbn);
	ds_input.setColumn(nRow, "조회시작일", sDate);
	ds_input.setColumn(nRow, "조회종료일", eDate);
	ds_input.setColumn(nRow, "점포코드", sCd_Dept);
	ds_input.setColumn(nRow, "사원코드", sFP_CD);
	ds_input.setColumn(nRow, "제출여부", sDocuYN);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:FpNewDocument_s", false);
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


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	 //grd_tree.setTreeStatus(0,true);
	 sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	 
}

function fn_afterSearch2(ErrorCode, ErrorMsg) 
{

   if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["생성"]); 
    }
    else
    {
        comSys.showMsg("독립FP 자격평가 대상자 데이터가 생성되었습니다.");
        fn_search();  
    }
    
	 //grd_tree.setTreeStatus(0,true);
	// sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	// fn_applyDate();
 
}

 function fn_afterPrint(){
 
	fsp_clear();
	fsp_addSave(
		""	// insert
		, "10.metlife/insaorg:CertificateIssuePgm_NEW_u2"	// update
		, ""	// delete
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
		,""// args 
		,"fn_afterSave"
		,false
	)
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   return sDeptCd;
 }
 

 // 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_sawon_cd.value = rtn[0];
			div_search.edt_sawon_nm.value = rtn[1];
			//nDataset.setColumn(0, nSawonCD, rtn[0]);
			//nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지사명",		rtn[8]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "사원코드",		rtn[0]);
			nDataset.setColumn(nRow, "주민번호",		rtn[18]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",		rtn[19]);
		}
    } else {
		div_search.edt_sawon_cd.value = "";
		div_search.edt_sawon_nm.value = "";
    }   
}
 // 위촉서류찾기
function fn_schDocu() {
	var oArgs = {pv_sEmpCd: ds_list.getColumn(ds_list.rowposition, "사원코드") };
	var rtn;

	rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_p01.xfdl", "FpNewDocumentPop_p01", oArgs);

	if(!Base.isEmpty(rtn)) {
		fn_search();
	}
  
}

 
 /**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
	
	obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);

	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	if(e.col == 0 && gv_IsGridCheckAll==0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "선택", "0");
		}
	}
	
	if(e.col == 0 && gv_IsGridCheckAll == 1){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "선택", "1");
		}
	}
		
	dsObj.enableevent = true;
		
		
}


/**
* 위촉서류 체크리스트 열기
**/
function fn_ReportOutput()
{
	var rtn;
	
// 	if(ds_list.getColumn(ds_list.rowposition,"위촉서류제출여부") == "N") 
// 	{
// 		alert("제출된 서류가 없습니다.");
// 		return;
// 	}
	var cRow = ds_list.rowposition;
	var sawonCD = ds_list.getColumn(cRow, "사원코드");
	
    popJrfName = "인사_FP위촉관련서류CheckList";
	
// 	var args = { popJrfName:popJrfName
// 				 ,popArgs:"sawonCD#"+sawonCD//+"#"
// 				 ,popTitle:"증명서 출력"
// 				 ,popDataList:null
// 				 ,popCnt:0 //여러건 출력아니면 : 0
// 			   };  
// 
// 	var rtn = comSys.openPopup("Report::popReportViewerF4_NEW.xfdl", "popReportViewerF4_NEW", args);
	var oArgs = { pv_sEmpCd: ds_list.getColumn(ds_list.rowposition, "사원코드") 
					 ,popJrfName:""
					 ,popArgs:""
					 ,popTitle:"위촉계약서 출력"
					 ,popDataList:null
					 ,popCnt:0 //여러건 출력아니면 : 0
				};
	var rtn;
	
	rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_p02.xfdl", "FpNewDocumentPop_p02", oArgs);
		
	if(rtn == 0) { //성공		
		//ds_list.setColumn(cRow, "발행여부", "T");
		return;
		fn_afterPrint();
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


 /**
 * 조직명 선택시 변경전 팀원 조회
 */
 
 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var sCdDept = ds_tree.getColumn(e.row, "점포코드");  // GET 조직코드 
	var sLvl  = ds_tree.getColumn(e.row, "레벨");  // 레벨...
	//trace(sLvl);
	if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {
			// if(sLvl==6 || ){ 
			   fn_GetOrgDept(sCdDept);
            // }
            // else {
            //      ds_list.enableevent=false; 
            //      ds_list.clearData()
            //      ds_list.enableevent=true;                
            // }
		}
		else
		{
		    
		    var nTreeRow = obj.getTreeRow(e.row);		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;
	        obj.setTreeStatus(nTreeRow,bStatus);
	        if(sLvl==4 || sLvl==5){   
			 fn_GetOrgDept(sCdDept);
            }
			else {
                  ds_list.enableevent=false; 
                  ds_list.clearData()
                  ds_list.enableevent=true;                
             }	
		}
	}
	
	
}


function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 0) {
		gf_SetGridCheckAll(obj, e);
	}
}


function fn_save(obj:Button,  e:ClickEventInfo)
{
  //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
//    if (Base.isEmpty(ds_list.getColumn(0,"사원코드"))){	
// 	    alert("대상사원정보가 없는 데이터가 있습니다. 조직정보에서 대상사원을 선택해야합니다.");
// 	    return;
// 	}
   if(!comValid.isValid(exGrid00)) return;

   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  "10.metlife/insaorg:IndepFpQualEval_u"	// insert
			, "10.metlife/insaorg:IndepFpQualEval_u"	// update
			, ""	// delete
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
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, TrId) 
{
 
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        
        fn_search();  
    }
}
function fn_afterSave_detail(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["조직이동 저장"]); 
            
    }
}
// 초기화..
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	 for (var i=0; i<ds_list.getRowCount(); i++) { // 선택된건만 처리하기..    
	        ds_list.setColumn(i, "선택", "0");
            ds_list.setColumn(i, "변경조직명", "");      	 
		    ds_list.setColumn(i, "이동조직코드", "");		    
	  }
}
// 팝업열기

function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}
//사원찾기 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

/**
* 최종생성년월
**/ 
function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{
	var YY = ds_genDate.getColumn(0,"최종생성년도");
	var QQ = ds_genDate.getColumn(0,"최종생성분기");
	div_search.sta_FP03.text = "최종생성년월 : "+YY+"년 "+QQ+"분기";
}
/**
* 일괄적용
**/
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(ds_list.rowcount <= 0){
		comSys.showMsg("적용할 데이터가 없습니다.", "E");
		return;
	}
	var YYMM = Static00.text;
	if(comSys.showMsg(YYMM + "을 기준으로 결과반영여부를 일괄 적용합니까?"
						 +"\n\n기존에 적용된 결과 반영여부가 존재하면 업데이트 됩니다.", "Q")) {
		
		
		if (ds_list.getColumn(0, '평가분기') == '1'){
			nxMonth = '04';
		} else if (ds_list.getColumn(0, '평가분기') == '2'){
			nxMonth = '07';
		} else if (ds_list.getColumn(0, '평가분기') == '3'){
			nxMonth = '10';
		} else if (ds_list.getColumn(0, '평가분기') == '4'){
			nxMonth = '01';
		} 
		
		for (var i=0; i<ds_list.getRowCount(); i++) {
			var YY = ds_list.getColumn(i, '평가년도');
			var evResult = ds_list.getColumn(i, '임시평가결과');
			var stMonth = YY + nxMonth;
			
			if (ds_list.getColumn(i, '평가분기') == '4'){
				//parseInt(YY); //Int로 변환하는 JAVA구문
				var stMonth = (parseInt(YY) + 1) + nxMonth;
			} 
				
			ds_list.setColumn(i, '결과반영여부', evResult);
			ds_list.setColumn(i, '시작년월', stMonth);
		}
	
	}
	
}

/**
* 위촉서류 검색버튼 클릭
**/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if (Base.isEmpty(tooltip)){
		return;
	}
	if(tooltip == "제출서류보기") {
		fn_schDocu();
	}
	else if (tooltip == "제출서류출력") {
		fn_ReportOutput(); //리포트출력
	}
	
}

/**
* 위촉서류 다운로드 버튼
**/
function btn_making_onclick(obj:Button,  e:ClickEventInfo)
{	
	ds_result.clearData();
	if(ds_list.rowcount == 0) {
		comSys.showMsg("조회된 항목이 없습니다.", "E");
		return;
	}
	if (ds_list.getCaseCount("CHK == 1") <= 0) {
		comSys.showMsg("선택된 사원이 없습니다.", "E");
		return;
	}
	fn_docu_download();
	
}
function gfn_objHttpObject_onstatus(obj:HttpObject, e:HttpObjStatusEventInfo)
{ 
	 
   //  trace("HttpObject00_onstatus::" + e.status);
	ProgressBar00.pos = e.status;
	updateWindow();

}
function fn_docu_download(){
// 	var copy = ds_list2.copyData(ds_list, true);
// 	ds_list2.filter("CHK == 1");
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
		if (ds_list.getColumn(i, "CHK") == 1){
			
			if(ds_list.getColumn(i, "파일건수") < 1){ //파일없을때 스킵
				
// 				comSys.showMsg("위촉서류가 없는 사원이 있습니다. 위촉서류가 존재하는 사원만 다운로드해주세요.","I");
// 				return;
				//alert(i+1+"번째는 조회 스킵")
			} else if(ds_list.getColumn(i, "파일건수") > 0){
			
				ds_input.clearData();
				var sFpCd = ds_list.getColumn(i, "사원코드");
				var nRow = ds_input.addRow();
				ds_input.setColumn(nRow ,"사원코드", sFpCd);
				
				//comSys.showMsg("사원코드 "+ds_list.getColumn(i, "사원코드")+" 처리중");
				
				fsp_clear();
				fsp_addSearch("10.metlife/insaorg:FpNewDocument_download_s", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,"ds_input=ds_input"    // inDs
					,"ds_list2=ds_output"	// outDs
					,""	// args 
					,"fn_afterDocuSearch"
					,true
					,false
					,true //비동기화
					,"" //TrId
					);
				
			}//파일건수 >0
				
			
		}//CHK ==1
		
	} //for문종료
	
	fileDownload("file");
	
}
function fn_afterDocuSearch(){
	for (var i=0; i<ds_list2.getRowCount(); i++) {
		var nRow=ds_result.addRow();
		ds_result.copyRow(nRow, ds_list2,i);
	}
	
	
}

/*
   파일다운로드 
*/
function fileDownload(oArgs) {

	//var nCnt = ds_file.getCaseCount("CHK == '1'");
	var sChk;
	var fileGbn = ds_result.getColumn(0, "구분");
    
	if(ds_result.rowcount == 1) {
		var fileNm = ds_result.getColumn(ds_result.rowposition, "위촉서류명");
		fv_fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
	} else {
		fv_fileDownloadPath = comSys.fileDialog("FOLDER", "");
	}
	
	if(!Base.isEmpty(fv_fileDownloadPath)) {
	
		if(oArgs == "file")
		{
			//trace(ds_fileInput.saveXML());
			
			var fileCont;
			var fileNm,fileURL;
			var vfile;
			var sFilePath;
            var arr = new Array(); //여러개의 VirtualFile을 담기 위한 배열 생성
            var vFile_down = new VirtualFile();
            var strUrl;
            
			if(ds_result.rowcount == 1) { 
			
				fileNm  = ds_result.getColumn(ds_result.rowposition, "위촉서류명");
				fileURL = ds_result.getColumn(ds_result.rowposition, "파일경로");
				//file_view(fileURL,fileNm);
				sFilePath = fv_fileDownloadPath;// + "\\" + fileNm;
				//trace("sFilePath==>"+sFilePath);
				vFile_down.open(sFilePath , VirtualFile.openWrite );
				strUrl = "FSPService::FILE/FPDocufileDownload.jsp?cmpNam="+gv_DB+"&fileurl=ENT"+"&file="+fileNm;  
				 
				var rtn = HttpObject00.download(strUrl,vFile_down,false); 		 
				vFile_down.close();
				trace("rtn="+rtn);
				if(!rtn){
					alert("다운로드중 오류 발생");
					trace(strUrl);
					return false; 
				}
		
			} else {
				for(var j=0; j<ds_result.rowcount; j++) {   /// 먼제 배열에 파일 생성...
					fileNm  = ds_result.getColumn(j, "위촉서류명");
					fileURL = ds_result.getColumn(j, "파일경로");
					
					sFilePath = fv_fileDownloadPath + "\\" + fileNm;
					//trace("sFilePath==>"+sFilePath);
					vFile_down.open(sFilePath , VirtualFile.openWrite );
		            //arr[i] = vFile_down; //배열에 VirtualFile을 담음
		            //vFile_down.close();
		
		
		             strUrl = "FSPService::FILE/FPDocufileDownload.jsp?cmpNam="+gv_DB+"&fileurl=ENT"+"&file="+fileNm;  
					 
					 var rtn = HttpObject00.download(strUrl,vFile_down,false); 		 
					 trace("rtn="+rtn);
					 if(!rtn){
					     alert("다운로드중 오류 발생");
					     trace(strUrl);
					     return false;
					 }
					 vFile_down.close();
									
				}
			}	

			 
			
			comSys.showMsg("I0124","I"); //다운로드완료

		}
		
	}
}


function fn_excel(obj:Button,  e:ClickEventInfo)
{
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
  
	
	var sFileName	= "위촉서류조회";	// 파일명
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);  
	}
}

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
					div_search.edt_sawon_cd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_sawon_nm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}

}
