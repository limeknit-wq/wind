/********************************************************************************
 * Name			: JijumPayListMasterViewPoint.xfdl
 * Title		: 지점수수료 내역 총괄
 * Desc			: 지점수수료 내역 총괄
 * 작성자		: S.H.J
 * 작성일		: 2016.11.21
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_TabIndex = 0;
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
	
			{code:"IS01", dsName:"ds_IS01",  selecttype:"A",targetObj:div_search.cbo_insure}
			,{code:"IS112", dsName:"ds_IS112", selecttype:"A",targetObj:div_search.cbo_gbn}
			//,{code:"IS01", dsName:"ds_IS01_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"ISRCORPCD"}
			
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	fn_getInsureCD(); //보험사코드
	
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 } 
	  
	// 20170517 S 로그인자의 레벨이 팀장B 이하일땐 공제를 숨겨 버린다.
	switch(gv_AuthCode){
		case "06001":
		case "06002":
		case "99001":
		case "99002":
		case "99003":
		case "99004":
		case "99007":
		case "99008":
			Tab00.removeChild("tabpage4");
		break;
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
	var sOutDs = "";
	var sFspNm = "";
	switch(fv_TabIndex){
		case 0:
			sOutDs = "ds_tab00=ds_output_s";
			sFspNm = "pay:JijumPayListMasterViewPoint_s";
			break;
 		case 1:
 			sOutDs = "ds_tab02=ds_output_02_s";
 			sFspNm = "pay:JijumPayListMasterViewPoint_02_s";
 			break;
// 		case 2:
// 			sOutDs = "ds_tab02=ds_output_s";
// 			break;''
// 		case 3:
// 			sOutDs = "ds_tab03=ds_output_s";
// 			break;
		case 4:
			break;
		//공제
	}
	
	var aData = div_search.exOrg_dept.getData();
	if(aData[2].code == ""){
		comSys.showMsg("조직의 지점까지 선택하십시오.");
		return;
	}
	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sTYPE   = comSys.transNullToEmpty(div_search.cbo_gbn.value);
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	
	if ( sInsure == '' ) sInsure = 'ISR000';
	
	ds_input_s.setColumn(0, "TABINDEX", fv_TabIndex);
	ds_input_s.setColumn(0, "점포코드", sDeptCd);
	ds_input_s.setColumn(0, "업적년월", sYYMM);
	ds_input_s.setColumn(0, "보험사코드", sInsure);
	ds_input_s.setColumn(0, "수수료구분", sTYPE);
	
	fsp_clear();
	fsp_addSearch(sFspNm, false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_s=ds_input_s"	// inDs
		,sOutDs	// outDs
		,""						// args 
		,"fn_afterSearch"
		,true
		);

}

/**
 * 저장 호출
 */
function fn_save()
{	

	var sInds ="";
	var sDsGbn ="";
	 
	 switch(fv_TabIndex){
		case 0:
			// sDsGbn = comSys.isDsUpdateChk(ds_tab00);
			//sInds = "ds_tab00";
			 break;
		case 1:
			sDsGbn = comSys.isDsUpdateChk(ds_tab02);
			sInds = "ds_tab02";
			break;
		 
		}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!sDsGbn)
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
    

  
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {

    
    	// 서버 호출 
		fsp_clear();
		fsp_addSave(
			"pay:JijumPayListMasterViewPoint_02_i"	// insert
			, "pay:JijumPayListMasterViewPoint_02_i"	// update
			, "pay:JijumPayListMasterViewPoint_02_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_tab02:U"	// inDs
			,""	// outDs
			,"TABINDEX="+fv_TabIndex	// args 
			,"fn_afterSave"
			,false
		);
	}
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(fv_TabIndex){
		 
		case 1:
			ds_tab02.enableevent = false;
			ds_tab02.deleteRow(ds_tab02.rowposition);
			ds_tab02.enableevent = true;
			break;
		 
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
 * 엑셀 다운로드 호출
 */
function fn_excel() { 

	var fv_TabGbn = Tab00.tabindex;
	var sDSName,sOutds;
	
	switch(fv_TabGbn){
		case "0":
			sDSName = ds_tab00;
			sOutds = Tab00.tabpage1.exGrid00;
			break;
		case "1":
			sDSName = ds_tab01;
			sOutds = Tab00.tabpage2.exGrid00;
			break;
		case "2":
			sDSName = ds_tab02;
			sOutds = Tab00.tabpage3.exGrid00;
			break;
		case "3":
			sDSName = ds_tab03;
			sOutds = Tab00.tabpage4.exGrid00;
			break;
		case "4":
			sDSName = ds_tab04;
			sOutds = Tab00.tabpage5.exGrid00;
			break;
		default:;
		}

   
   if (sDSName.rowcount < 5000 ){
	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(sOutds, "","Sheet1",false);   
	   }	
   } else {
	   if(comSys.showMsg(" [속도향상] [CSV]화일로 내문서 폴더에 작업을 진행하시겠습니까?  [취소버튼] 선택시 [엑셀Export] 작업됩니다.","Q")){ 
	      excel_down_csv("지점수수료내역총괄",sOutds);		  
	   } else {
	     comSys.exportExcel2(sOutds, "","Sheet1",false);   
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
 
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{	
	switch(fv_TabIndex){
		case 0:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case 2:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case 3:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab03);
			break;
	}
	
   
}

function fn_aftergetInsureCD(ErrorCode, ErrorMsg)
{
	ds_insureCD.addRow();
	ds_insureCD.setColumn(ds_insureCD.rowposition, "CD_CODE", "소계");	
	ds_insureCD.setColumn(ds_insureCD.rowposition, "NM_CODE", "소계");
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
 * 자료생성  콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["생성"]);   
     
    }
    else
    {
		comSys.showMsg("I0004","I",["생성"]);
		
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
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
   
 } 
 
 /**
 * 보험사코드
 */
function fn_getInsureCD(){

    fsp_clear();
	fsp_addSearch("pay:JijumPayListMasterViewPoint_insure", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_insureCD=ds_output_insure"	// outDs
		,""	// args 
		,"fn_aftergetInsureCD"
		,true
	);   	 
}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 

function fn_batch(obj:Button,  e:ClickEventInfo)
{
	var aData = div_search.exOrg_dept.getData();
	
	if(fv_TabIndex == 3){

		if(Base.isEmpty(aData[2].code)){
			alert("지점을 선택하세요.");
			return;
		}
		
		var sInsureCD = div_search.cbo_insure.value;
		if(Base.isEmpty(sInsureCD)){
			alert("보험사를 선택하세요.");
			return;
		}
		
		var sCdGbn = div_search.cbo_gbn.value;
		if(Base.isEmpty(sCdGbn)){
			alert("수수료구분을 선택하세요.");
			return;
		}		
	
		ds_input_b.setColumn(0,"MOD",sCdGbn);
		ds_input_b.setColumn(0,"ISRCORPCD",sInsureCD);
		ds_input_b.setColumn(0,"PREMIUM_GB",sCdGbn);
	}else{
		if(Base.isEmpty(aData[1].code)){
			alert("지사는 필수입니다.");
			return;
		}
	}
	
	var sYYMM 	= div_search.cp_monthCal00.getData();
	
	var sDeptCd = fn_ogranLastVal(); 
		
		ds_input_b.setColumn(0,"ACCYYMM", sYYMM);
		ds_input_b.setColumn(0,"CD_BRANCH",sDeptCd);
		ds_input_b.setColumn(0,"TABINDEX",fv_TabIndex);
 
	
	if(comSys.showMsg("'"+sYYMM+"'년월 정산하시겠습니까?","Q"))
	{	
		
		fsp_clear();
		fsp_addMulti("pay:JijumPayListMasterViewPoint_batch", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input_b:U"		// inDs
			,""							// outDs
			,""							// args 
			,"fn_afterBatch"
			,false
	 
		)
	}
}

function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabIndex = e.postindex; 
		
	if(fv_TabIndex == 1){
	  
	  if(Number(gv_orgAuthCode) < 5){  // 지사이상권한에서만, 행추가/삭제 할수 있게
		btn_01.enable = true;
        btn_02.enable = true;
        Tab00.tabpage4.btn_02.visible=true;
        Tab00.tabpage4.btn_03.visible=true;
      }  
      else {
        btn_01.enable = false;
        btn_02.enable = false;
        Tab00.tabpage4.btn_02.visible=false;
        Tab00.tabpage4.btn_03.visible=false;
	  }
	}else{
	    btn_01.enable = false;
        btn_02.enable = false;
		div_search.sta_gbn.visible = false;
		div_search.cbo_gbn.visible = false;
	}
 
}

//엑셀2
// function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var GridNam;
// 	var sheetNam;
// 	var tabGbn = Tab00.tabindex;
// 	
// 	if (tabGbn == 0){
// 	    GridNam = Tab00.tabpage1.exGrid00;
// 	}
// 	if (tabGbn == 1){
// 	    GridNam = Tab00.tabpage2.exGrid00;
// 	}
// 	if (tabGbn == 2){
// 	    GridNam = Tab00.tabpage3.exGrid00;
// 	}
// 	if (tabGbn == 3){
// 	    GridNam = Tab00.tabpage4.exGrid00;
// 	}
// 	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
// 	  comSys.exportExcel3(GridNam, "","Sheet1",false);   
//     }
// }

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	
var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrid00;
	}
	if (tabGbn == 3){
	    GridNam = Tab00.tabpage4.exGrid00;
	}
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//기본값 셋팅
	var nRow;	
	var TabGbn = Tab00.tabindex;	
	fv_Date = div_search.cp_monthCal00.getData();
	 
	switch(TabGbn){
		case "0": 
			break;
		case "1":
			nRow = ds_tab02.addRow();
		 
			ds_tab02.setColumn(nRow,"업적년월",fv_Date); 
			ds_tab02.rowposition = -1;

			break;
 
		default:;
		}	
}

function Tab00_tabpage4_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 4){
	
		fnc_searchOrg(ds_tab02, "지사코드", "지사명", "점포코드", "점포명");
	
	}
}
function fnc_searchOrg(inputObj:Dataset, jisaCD, jisaNM, jijumCD, jijumNM) {
	var oArgs = "";
	var nRow = inputObj.rowposition;
	var rtn = comSys.openPopup("Insaorg::OrgList_p02.xfdl", "OrgList_p02", oArgs);
  
		if(!Base.isEmpty(rtn)) {
		
		    if(rtn[4] != "") {
			    inputObj.setColumn(nRow, jisaCD,  rtn[2]);
				inputObj.setColumn(nRow, jisaNM,  rtn[3]);
				inputObj.setColumn(nRow, jijumCD, rtn[4]);
				inputObj.setColumn(nRow, jijumNM, rtn[5]);
				
			} else if (rtn[4] == ""){
			
				alert("지사이하 조직을 선택하세요.");
				
			}
		}
 
}

function Tab00_tabpage4_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
        // 로그인 사용자의 지사코드를 가지고, 필요양식 셋팅..
        var sYYMM 	= div_search.cp_monthCal00.getData();
        
        fsp_clear();
		//fsp_addMulti("pay:JijumPayListMasterViewPoint_02_e", "", 0, "", "N");
		fsp_addSearch("pay:JijumPayListMasterViewPoint_02_e", false);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""		// inDs
			,"ds_tab02_excel=ds_output"							               // outDs
			,"지사코드="+gv_org4+" 업적년월="+sYYMM		// args 
			,"fn_afterExcel"
			,true
	 
		)
}

function fn_afterExcel(){	
		
	comSys.exportExcel2(Tab00.tabpage4.Grid00, "지점공제양식", "지점공제양식", false);
}

function Tab00_tabpage4_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_tab02_tmp);
}

/**
 * Excel Upload 함수
 */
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
		ds_tab02.updatecontrol = false;
		 fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
    
    
}

/**
 * 엑셀 매칭
 */
function fn_excelMatching(){

	var sCD_CODE = "";
	var sYYMM_bf = "";
	var sYYMM = "";
	    
	for (var i=0; i<ds_tab02_tmp.getRowCount(); i++) {
	
	// sCD_CODE = comSys.transNullToEmpty(ds_tab02.getColumn(i,"점포코드"));
	 
		
	//	if(!Base.isEmpty(sCD_CODE)){
		
	//		var sMoney = comSys.transNullToEmpty(ds_tab02.getColumn(i,"공제금액",''));
			
	//		if(Base.isEmpty(sMoney)){
			
	//			 ds_tab02.setRowType(i,Dataset.ROWTYPE_NORMAL);
				 
	//		}else{
			
			    ds_tab02.addRow();
				ds_tab02.setRowType(i,Dataset.ROWTYPE_INSERT);
				
				//sYYMM_bf = ds_tab02.getColumn(i,"업적년월");
				//sYYMM = gfn_dateReplace(sYYMM_bf);
				
				//ds_DeptList.filter( "과거조직코드 == '" + ds_tab02.getColumn(i,"점포코드") + "'" );//임시
				//ds_DeptList.filter( "점포코드 == '" + ds_tab02.getColumn(i,"점포코드") + "'" );//정리후 점포코드로 매칭
				//ds_itemCD_g.filter( "항목명 == '"+ds_tab02.getColumn(i,"항목구분")+"'");
				
				ds_tab02.setColumn(i,"업적년월"  ,ds_tab02_tmp.getColumn(i,"업적년월"));
				ds_tab02.setColumn(i,"점포코드"  ,ds_tab02_tmp.getColumn(i,"점포코드"));
				ds_tab02.setColumn(i,"점포명"    ,ds_tab02_tmp.getColumn(i,"점포명"));
				ds_tab02.setColumn(i,"지사코드"  ,ds_tab02_tmp.getColumn(i,"지사코드"));	
				ds_tab02.setColumn(i,"지사명"    ,ds_tab02_tmp.getColumn(i,"지사명"));	
				ds_tab02.setColumn(i,"공제명"    ,ds_tab02_tmp.getColumn(i,"공제명"));	
				ds_tab02.setColumn(i,"공제구분"  ,ds_tab02_tmp.getColumn(i,"공제구분"));		
				ds_tab02.setColumn(i,"과세여부"  ,ds_tab02_tmp.getColumn(i,"과세여부"));	
				ds_tab02.setColumn(i,"공제금액"  ,ds_tab02_tmp.getColumn(i,"공제금액"));
				ds_tab02.setColumn(i,"비고"      ,ds_tab02_tmp.getColumn(i,"비고"));
	//		}
			
	//	}
	}
	ds_tab02.updatecontrol = true;
}