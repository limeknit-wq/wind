// /********************************************************************************
//  * Name			: FPInComeCalcDataPgm.xfdl
//  * Title			: FP수수료 정산자료(본사)
//  * Desc			: FP수수료 정산자료(본사)
//  * 작성자		: S.H.J
//  * 작성일		: 2016.04.12
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var CONST_ASC_MARK = "▼";
 var CONST_DESC_MARK = "▲";
 var fv_sDate  = "";
 var fv_TabGbn = "";
 var sInsureCd = "";
 var sMsg = "";
 var gbSearch = false;
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
var fv_ePos = '';   // 엑셀내린 column의 클릭 위치
 var fv_fName = '';  // 엑셀 선택..항목명...
 
 // Tabpage에 따라 다른 Dataset, 조회결과 Text Obj, Grid, FspName 셋팅 변수
var fv_Ds, fv_DsTxt, fv_FspName;
var fv_cntTxt, fv_Grd, fv_saveBtn;
var fv_sampleDs, fv_sampleGrd, fv_sampleTitle;
var fv_Dataset ,fv_DatasetTxt ,fv_Grid ,fv_sDataset ,fv_sDatasetTxt;
var fv_fspSearch ,fv_fspSave ,fv_fspDelete ,fv_afterSearch ,fv_afterSave ,fv_afterDelete ,fv_gbn;	
var fv_outHeadName,fv_outBodyName;
// fv_fspBatch1:자료생성, fv_fspBatch2:보종연결, fv_fspBatch3:타입연결, fv_fspBatch4:정산
// fv_fspBatch5:성과마감, fv_fspBatch6:최종마감
var fv_fspBatch1,fv_fspBatch2, fv_fspBatch3, fv_fspBatch4, fv_fspBatch5, fv_fspBatch6   

// 보종 매칭 여부
var BJMatchDone = false;
var	lv_pattern = false;

var sTime = '';
var eTime = '';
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
 	       // {code:"IS74", dsName:"ds_IS74", selecttype:"",targetObj:div_search.cbo_ConStat} //계약구분 	       
 	       {code:"IS74", dsName:"ds_IS74", targetObj:Tab00.tabpage1.exGrd_detail, bindcolumn:"계약상태", edit: "false"}
 	       ,{code:"IS74", dsName:"ds_IS74", targetObj:Tab00.tabpage1.exGrd_detail00, bindcolumn:"계약상태", edit: "false"}
 	      // ,{code:"IS74", dsName:"ds_IS74_1", targetObj:Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01, bindcolumn:"계약상태", edit: "false"}
 	       ,{code:"IS01", dsName:"ds_IS01", targetObj:Tab00.tabpage1.exGrd_detail, bindcolumn:"보험사코드", edit: "false"} 
 	       ,{code:"IS01", dsName:"ds_IS01", targetObj:Tab00.tabpage1.exGrd_detail00, bindcolumn:"보험사코드", edit: "false"} 
 	      // ,{code:"IS01", dsName:"ds_IS01_1", targetObj:Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01, bindcolumn:"보험사코드", edit: "false"}
 	       ,{code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_searchf1.cbo_Insure} //원수사
 	       ,{code:"IS22", dsName:"ds_IS22",selecttype:"A",targetObj:div_searchf1.cbo_bojong} //보종	
 	       ,{code:"IS22", dsName:"ds_IS221",targetObj:Tab00.tabpage1.exGrd_detail ,bindcolumn:"보종코드", edit: "false"} //보종	
 	       ,{code:"IS22", dsName:"ds_IS222",targetObj:Tab00.tabpage1.exGrd_detail00,bindcolumn:"보종코드", edit: "false"} //보종
 	      // ,{code:"IS22", dsName:"ds_IS22_1",targetObj:Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01,bindcolumn:"보종코드", edit: "false"} //보종	
 	       ,{code:"IS39", dsName:"ds_IS39",targetObj:Tab00.tabpage1.exGrd_detail, bindcolumn:"납입방법", edit: "false"} //납입방법
 	       ,{code:"IS39", dsName:"ds_IS39",targetObj:Tab00.tabpage1.exGrd_detail00, bindcolumn:"납입방법", edit: "false"} //납입방법
		   //,{code:"IS39", dsName:"ds_IS39_1",targetObj:Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01, bindcolumn:"납입방법", edit: "false"} //납입방법
		];
		
		
	//공통코드 가져오기
	gfn_comCode(param);	
	ds_IS74.filter("STR_RELATION2=='T'");
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_searchf1.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    	
	var today = Base.date.getDate();
	
	div_searchf1.cp_periodCal00.setData(["19000101",today]);
		
// 	fv_Ds = ds_susuBasic_mst;
// 	fv_DatasetTxt = "ds_susuBasic_mst";
// 
// 	fv_Grid = Tab00.tabpage1.exGrd_detail;

	
	//btn_exSample.visible = false;
	btn_loadFile.visible = false;
	
	//fn_ableCalc("LOAD");
	
	fn_setColumnEditable();
	
	// Target Dataset 및 Grid, Fsp, Callback 함수 초기 지정
	fv_Dataset		= ds_susuBasic_mst;
	fv_DatasetTxt	= "ds_susuBasic_mst";
	fv_Grid			= Tab00.tabpage1.exGrd_detail;
	
	fv_sDataset		= ds_susuBasic_mst;
	fv_sDatasetTxt	= "ds_susuBasic_mst";
		
	if ( cb_test.value == false )
	{
		fv_fspSearch	= "FPInComeCalcDataPgm_s";
		fv_fspSave		= "FPInComeCalcDataPgm_save_iu";
		fv_fspDelete	= "FPInComeCalcDataPgm_save_d";
		fv_fspBatch1	= "FPInComeCalcDataPgm_batch";
		fv_fspBatch2 	= "ContractUpload_BojongMatch_CH_i";
		fv_fspBatch3	= "FPInComeCalcDataPgm_batch2";
		fv_fspBatch4	= "FPInComeCalcDataPgm_calculate";
		fv_fspBatch5	= "FPInComeCalcDataPgm_batch6";
		fv_fspExcel		= "FPInComeCalcDataPgm_excel";
	} else {
		fv_fspSearch	= "FPInComeCalcDataPgm_s_test";
		fv_fspSave		= "FPInComeCalcDataPgm_save_iu_test";
		fv_fspDelete	= "FPInComeCalcDataPgm_save_d_test";
		fv_fspBatch1	= "FPInComeCalcDataPgm_batch_test";
		fv_fspBatch2 	= "ContractUpload_BojongMatch_CH_i_test";
		fv_fspBatch3	= "FPInComeCalcDataPgm_batch2_test";
		fv_fspBatch4	= "FPInComeCalcDataPgm_calculate_test";
		fv_fspBatch5	= "FPInComeCalcDataPgm_batch6_test";
		fv_fspExcel		= "FPInComeCalcDataPgm_excel_test";

	}

	fv_afterSearch	= "fn_afterSearch";
	fv_afterSave	= "fn_afterSave";
	fv_afterDelete	= "fn_afterDelete";
	fv_gbn			= "";

//Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_searchf1.Button00.visible = true;
	 }
	 else {
	     div_searchf1.Button00.visible = false;
	 }
	 
	 fn_dept();
	 
	 if ( gv_userId == '150410002' || gv_userId == 'ADMIN' || gv_userId == '1712010' )
	 {
		btn_batch.visible = true;
	 }
	
}  

 
 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	
	ds_IS01.insertRow(1);
	ds_IS01.setColumn(1, "CD_CODE", "ISR100");
	ds_IS01.setColumn(1, "NM_CODE", "생보전체");
	ds_IS01.setColumn(1, "STR_RELATION2", "L");
	
	ds_IS01.insertRow(2);
	ds_IS01.setColumn(2, "CD_CODE", "ISR200");
	ds_IS01.setColumn(2, "NM_CODE", "손보전체");
	ds_IS01.setColumn(2, "STR_RELATION2", "N");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

//탭변경시 
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	
	
	switch(obj.tabindex) {
		case 0 :
		
			fv_Dataset		= ds_susuBasic_mst;
			fv_DatasetTxt	= "ds_susuBasic_mst";
			fv_Grid			= Tab00.tabpage1.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst;
			fv_sDatasetTxt	= "ds_susuBasic_mst";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s";
			fv_fspSave		= "FPInComeCalcDataPgm_save_iu";
			fv_fspDelete	= "FPInComeCalcDataPgm_save_d";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "";
			break;
		
		case 1 :
		
			fv_Dataset		= ds_susuBasic_mst02;
			fv_DatasetTxt	= "ds_susuBasic_mst02";
			fv_Grid			= Tab00.tabpage2.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst02;
			fv_sDatasetTxt	= "ds_susuBasic_mst02";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s1";
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "성과";
			
			
			break;
		
		case 2 :
			
			fv_Dataset		= ds_susuBasic_mst03;
			fv_DatasetTxt	= "ds_susuBasic_mst03";
			fv_Grid			= Tab00.tabpage3.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst03;
			fv_sDatasetTxt	= "ds_susuBasic_mst03";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s1";//
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "유지";
			
			
			break;
		
		case 3 :
			
			fv_Dataset		= ds_susuBasic_mst04;
			fv_DatasetTxt	= "ds_susuBasic_mst04";
			fv_Grid			= Tab00.tabpage4.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst04;
			fv_sDatasetTxt	= "ds_susuBasic_mst04";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s1";//
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "환수";
			
			
			break;
		
		case 4 :
			
			fv_Dataset		= ds_susuBasic_mst05;
			fv_DatasetTxt	= "ds_susuBasic_mst05";
			fv_Grid			= Tab00.tabpage5.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst05;
			fv_sDatasetTxt	= "ds_susuBasic_mst05";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s1";//
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "부활";
			
			
			break;
			
		case 5 :
			
			fv_Dataset		= ds_susuBasic_mst06;
			fv_DatasetTxt	= "ds_susuBasic_mst06";
			fv_Grid			= Tab00.tabpage6.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst06;
			fv_sDatasetTxt	= "ds_susuBasic_mst06";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s1";//
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "감액";
			
			
			break;
		
		case 6 :
			
			fv_Dataset		= ds_susuBasic_mst07;
			fv_DatasetTxt	= "ds_susuBasic_mst07";
			fv_Grid			= Tab00.tabpage7.exGrd_detail;
			
			fv_sDataset		= ds_susuBasic_mst07;
			fv_sDatasetTxt	= "ds_susuBasic_mst07";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s1";//
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "승환";
			
			
			break;
			
		case 7 :
			
			fv_Dataset		= ds_susuBasic_mst08;
			fv_DatasetTxt	= "ds_susuBasic_mst08";
			fv_Grid			= Tab00.tabpage8.exGrd_detail00;
			
			fv_sDataset		= ds_susuBasic_mst08;
			fv_sDatasetTxt	= "ds_susuBasic_mst08";
			
			fv_fspSearch	= "FPInComeCalcDataPgm_s2";//
			//fv_fspSave		= "ContractInsaExcptF_i2";
			//fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_gbn			= "M";
			
			
			break;
		
		case 8 :
			
			if (Tab00.tabpage9.Tab00.tabindex ==0) {
				var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
				if (tableGbn == "건별") {
					fv_Dataset		= ds_susuBasic_mst10;
					fv_DatasetTxt	= "ds_susuBasic_mst10";
					fv_Grid			= Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01;
					
					fv_sDataset		= ds_susuBasic_mst10;
					fv_sDatasetTxt	= "ds_susuBasic_mst10";
				}
				if (tableGbn == "고능률") {
					fv_Dataset		= ds_susuBasic_mst00;
					fv_DatasetTxt	= "ds_susuBasic_mst00";
					fv_Grid			= Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid00;
					
					fv_sDataset		= ds_susuBasic_mst00;
					fv_sDatasetTxt	= "ds_susuBasic_mst00";
					
				}
			} else {
				var tableGbn = Tab00.tabpage9.Tab00.tabpage2.Radio00.value;
				
					fv_Dataset		= ds_susuBasic_mst11;
					fv_DatasetTxt	= "ds_susuBasic_mst11";
					fv_Grid			= Tab00.tabpage9.Tab00.tabpage2.exGrid01;
					
					fv_sDataset		= ds_susuBasic_mst11;
					fv_sDatasetTxt	= "ds_susuBasic_mst11";
				if (tableGbn == "건별") {
					fv_Grid.formatid = "건별"
				}
				if (tableGbn == "고능률") {
					fv_Grid.formatid = "고능률"
				}
			}
			break;
			
			
		default :
			break;
	}
	
}
/**
 * 조회
 */
function fn_search(gbn1)
{

	var sOutds;
	var sDeptCd  = fn_ogranLastVal(); 
	 	fv_sDate = div_searchf1.cp_monthCal00.getData();
	var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
	var sDate_s  = div_searchf1.cp_periodCal00.getData()[0];
	var sDate_e  = div_searchf1.cp_periodCal00.getData()[1];
 	var sTime_s  = comSys.transNullToEmpty(div_searchf1.edt_Time_s.text);
 	var sTime_e  = comSys.transNullToEmpty(div_searchf1.edt_Time_e.text);
	var sConNo	 = comSys.transNullToEmpty(div_searchf1.edt_contactNO.text);
	var sBojong	 = comSys.transNullToEmpty(div_searchf1.cbo_bojong.value); 
	var sNo_Emp	 = comSys.transNullToEmpty(div_searchf1.edt_FPcd.text); 	
	var searchGbn = comSys.transNullToEmpty(div_searchf1.cbo_search.value); 	
	var insureGbn ="";
	
	fv_Dataset.clearData();
	
	//if (sInsure == "") sInsure = 'ISR000';
// 	if (Base.isEmpty(sInsure)) {
// 		alert("보험사를 선택해 주세요.");
// 		return;
// 	}
	if (Tab00.tabindex == 1) {
		insureGbn= Tab00.tabpage2.Radio01.value;
		fn_setFilter(Tab00.tabpage2.Radio01.index); 
		
	}
	
	if (Tab00.tabindex == 2) {
		insureGbn= Tab00.tabpage3.Radio01.value;
		fn_setFilter(Tab00.tabpage3.Radio01.index); 
	}
	
	if (Tab00.tabindex == 3) {
		insureGbn= Tab00.tabpage4.Radio01.value;
		fn_setFilter(Tab00.tabpage4.Radio01.index); 
		
	}
	
	if (Tab00.tabindex == 4) {
		insureGbn= Tab00.tabpage5.Radio01.value;
		fn_setFilter(Tab00.tabpage5.Radio01.index); 
	}
	
	if (Tab00.tabindex == 5) {
		insureGbn= Tab00.tabpage6.Radio01.value;
		fn_setFilter(Tab00.tabpage6.Radio01.index); 
		
	}
	
	if (Tab00.tabindex == 6) {
		insureGbn= Tab00.tabpage7.Radio01.value;
		fn_setFilter(Tab00.tabpage7.Radio01.index); 
	}
	
	if (Tab00.tabindex == 7 && gbn1 != 'D') {
	
		GridClear();
		
		fv_Dataset		= ds_susuBasic_mst08;
		fv_DatasetTxt	= "ds_susuBasic_mst08";
		fv_Grid			= Tab00.tabpage8.exGrd_detail00;
			
		fv_sDataset		= ds_susuBasic_mst08;
		fv_sDatasetTxt	= "ds_susuBasic_mst08";
			
		fv_fspSearch	= "FPInComeCalcDataPgm_s2";//
		//fv_fspSave		= "ContractInsaExcptF_i2";
		//fv_fspDelete	= "ContractInsaExcptF_d2";
			
		fv_afterSearch	= "fn_afterSearch";
		fv_afterSave	= "fn_afterSave";
		fv_afterDelete	= "fn_afterDelete";
		fv_gbn			= "M";
	}
	
	if (Tab00.tabindex == 7 && gbn1 == 'D') {
		sNo_Emp	 = ds_susuBasic_mst08.getColumn(ds_susuBasic_mst08.rowposition,"사원코드"); 
		insureGbn= Tab00.tabpage8.Div00.Radio01.value;
		fn_setFilter(Tab00.tabpage8.Div00.Radio01.index); 
	}
	
	if (Tab00.tabindex == 8) {
		//Tab00.tabpage9.Tab00.tabindex=1;
		var tableGbn = Tab00.tabpage9.Tab00.tabpage2.Radio00.value;
		Tab00.tabpage9.Tab00.tabindex=1;
		if (Tab00.tabpage9.Tab00.tabindex=1){
			if (tableGbn =="건별") {
				//insureGbn= Tab00.tabpage9.Tab00.tabpage2.Radio00.value;
				//fn_setFilter(Tab00.tabpage9.Tab00.tabpage2.Radio00.index); 
				//Tab00.tabpage9.Tab00.tabpage2.Radio00.value = "건별";
				fv_fspSearch	= "FPInComeCalcDataPgm_excelExcel_s";
				fv_sDatasetTxt	= "ds_susuBasic_mst11";
				fv_afterSearch  = "fn_afterSearch"
			
			}
			if (tableGbn =="고능률") {
				//insureGbn= Tab00.tabpage9.Tab00.tabpage2.Radio00.value;
				//fn_setFilter(Tab00.tabpage9.Tab00.tabpage2.Radio00.index); 
				//Tab00.tabpage9.Tab00.tabpage2.Radio00.value = "고능률";
				fv_fspSearch	= "FPInComeCalcDataPgm_high_s";//
				fv_sDatasetTxt	= "ds_susuBasic_mst11";
				fv_afterSearch  = "fn_getHigh";
				
			}
		}
	}
	ds_input.setColumn(0,"업적년월",fv_sDate); 
	ds_input.setColumn(0,"점포코드",sDeptCd); 
	ds_input.setColumn(0,"보험사코드",sInsure);
	ds_input.setColumn(0,"증권번호",sConNo);
	ds_input.setColumn(0,"계약시작일자",sDate_s); 
	ds_input.setColumn(0,"계약종료일자",sDate_e); 
	ds_input.setColumn(0,"시작회차",sTime_s); 
	ds_input.setColumn(0,"종료회차",sTime_e);  
	ds_input.setColumn(0,"보종코드",sBojong); 		
	ds_input.setColumn(0,"사원코드",sNo_Emp);
	ds_input.setColumn(0,"보험사구분",insureGbn);
	ds_input.setColumn(0,"구분",fv_gbn);
	ds_input.setColumn(0,"조회구분",searchGbn);
	 		
	fsp_clear();
	fsp_addSearch("pay:" + fv_fspSearch, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"				// inDs
		, fv_sDatasetTxt	+ "=ds_output"	// outDs
		, ""// args 
		, fv_afterSearch
		, true
	);

}


/**
 * 저장 호출
 */
function fn_save()
{	
		
	var sDsGbn,sInfsp,sUpfsp,sDefsp; //업데이트체크 ds구분, fsp주소, ds_input  
	//var TabGbn = Tab00.tabindex;
	var sInds = "";
	
	var sTest = cb_test.isChecked();	
	
	if(Tab00.tabindex == 0) {
		sDsGbn = comSys.isDsUpdateChk(ds_susuBasic_mst);
		sInds = "ds_input=ds_susuBasic_mst:U";	
		var chkExcel = ds_susuBasic_mst.getColumn(0,"자료구분");
	}
	
	if(Tab00.tabindex == 8) {
		var tabCont = Tab00.tabpage9.Tab00.tabindex;
		if (tabCont == 0) {
			sDsGbn = comSys.isDsUpdateChk(ds_susuBasic_mst10);
			sInds = "ds_input=ds_susuBasic_mst10:U";	
			var chkExcel = ds_susuBasic_mst10.getColumn(0,"자료구분");
		}else{
			return;
		}
	}

		//저장할(변경또는 추가) 데이터가 없으면 취소
		if (!sDsGbn)
		{
				comSys.showMsg("I0010","I"); 
				return;
			}
				
			//밸리데이션 체크
			if(!comValid.isValid(fv_Grid)) return;
			
			//var chkExcel = ds_susuBasic_mst.getColumn(0,"자료구분");
			
			
			
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{	
					fsp_clear();
					fsp_addSave(
						  "pay:"+fv_fspSave	// insert
						, "pay:"+fv_fspSave	// update
						, "pay:"+fv_fspDelete 		// delete
						, ""	// flag column 명
						, ""	// key sql id
						, 0	// key 증가 값
						, "" 
						, 0 
						, "N"	// 실행타입 //프로시저는 N:normal
					);
					// 서버 호출 
					
					
					fsp_callService(
						""
						,""
						,sInds 	// inDs
						,""	// outDs
						,"등록사원="+gv_userId	// args 
						,"fn_afterSave"
						,false
						,false
						,false
						,chkExcel			//TrID
					);
				
			}
	
}
//건별저장전 엑셀자료지우기
function fn_saveDexel()
{	
		
	var sInfsp,sUpfsp,sDefsp; //업데이트체크 ds구분, fsp주소, ds_input  
	//var TabGbn = Tab00.tabindex;
	var sInds = "";
	
	var sDsGbn = comSys.isDsUpdateChk(ds_susuBasic_mst10);
	var	sInds = "ds_input=ds_susuBasic_mst10:U";	
	var chkExcel = ds_susuBasic_mst10.getColumn(0,"자료구분");
	var cACCYYMM = ds_susuBasic_mst10.getColumn(0,"업적년월");
	var cDept = ds_susuBasic_mst10.getColumn(0,"점포코드");

	//저장할(변경또는 추가) 데이터가 없으면 취소
	if (!sDsGbn)
	{
		comSys.showMsg("I0010","I"); 
		return;
	}
				
	//밸리데이션 체크
	if(!comValid.isValid(fv_Grid)) return;

	//저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q"))
	{		

		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcDataPgm_save_deE", false);
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"" 	// inDs
			,""	// outDs
			,"업적년월="+cACCYYMM+" 점포코드="+cDept+ " 등록사원코드=" + gv_userId// args 
			,"fn_afterSave_DEXEL"
			,false
			,false
			,false
			//,chkExcel			//TrID
		);
	}

}
//건별저장
function fn_saveA()
{	
		
	var sInfsp,sUpfsp,sDefsp; //업데이트체크 ds구분, fsp주소, ds_input  
	//var TabGbn = Tab00.tabindex;
	var sInds = "";
	
	//var sDsGbn = comSys.isDsUpdateChk(ds_susuBasic_mst10);
	var	sInds = "ds_input=ds_susuBasic_mst10:A";	
	var chkExcel = ds_susuBasic_mst10.getColumn(0,"자료구분");

	//저장할(변경또는 추가) 데이터가 없으면 취소
	//if (!sDsGbn)
	//{
	//	comSys.showMsg("I0010","I"); 
	//	return;
	//}
				
	//밸리데이션 체크
	if(!comValid.isValid(fv_Grid)) return;
	

	//저장
	fsp_clear();
	fsp_addSave(
		"pay:FPInComeCalcDataPgm_save_iu"	// insert
		, "pay:FPInComeCalcDataPgm_save_iu"	// update
		, "" 		// delete
		, ""	// flag column 명
		, ""	// key sql id
		, 0	// key 증가 값
		, "" 
		, 0 
		, "N"	// 실행타입 //프로시저는 N:normal
	);
	// 서버 호출 
					
				
	fsp_callService(
		""
		,""
		,sInds 	// inDs
		,""	// outDs
		,"등록사원코드="+gv_userId	// args 
		,"fn_afterSave"
		,false
		,false
		,false
		,chkExcel			//TrID
	);

}

/**
 * 엑셀 업로드 데이터 반영
 */
function fn_uploadExcel2()
{

    var sOutds;
	var sDeptCd  = fn_ogranLastVal(); 
	 	fv_sDate = div_searchf1.cp_monthCal00.getData();
	var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
	
	ds_Einput.setColumn(0,"업적년월",fv_sDate);
	ds_Einput.setColumn(0,"점포코드",sDeptCd);
	ds_Einput.setColumn(0,"보험사코드",sInsure);
	ds_Einput.setColumn(0,"등록사원코드",gv_userId);	
	
	fsp_clear();
	fsp_addSingle("pay:"+fv_fspExcel, "", 0, "", "B");
	
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_Einput"	// inDs
		,""	// outDs
		,"" //args
		,"fn_afterSave"
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
// 		,false   //isNotShow
// 		,false   //isSync
// 		,"B1"	 //WORKNAME  //서비스요청 ID(작업명:INS(자료생성), DEL(자료삭제))
	);
}

 /**
 * 출력
 */

function fn_print(){
   this. print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	var sDSName;
	var sISRName=div_searchf1.cbo_Insure.text;
	var sType;
	
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrd_detail00;
	}
	
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrd_detail;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrd_detail;
	}
	if (tabGbn == 3){
	    GridNam = Tab00.tabpage4.exGrd_detail;
	}
	if (tabGbn == 4){
	    GridNam = Tab00.tabpage5.exGrd_detail;
	}
	
	if (tabGbn == 5){
	    GridNam = Tab00.tabpage6.exGrd_detail;
	}
	
	if (tabGbn == 6){
	    GridNam = Tab00.tabpage7.exGrd_detail;
	}
	
	if (tabGbn == 8){
	    GridNam = Tab00.tabpage9.Tab00.tabpage2.exGrid01;
	}
	
	//sOutds = exGrd_detail;
	//sDSName = exGrd_detail;
	sType = "FP수수료 정산자료(본사)";
	   
   if (GridNam.rowcount < 5000 ){
	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(GridNam, "","Sheet1",false);   
	   }	
   } else {
	   if(comSys.showMsg(" [속도향상] [CSV]화일로 내문서 폴더에 작업을 진행하시겠습니까?  [취소버튼] 선택시 [엑셀Export] 작업됩니다.","Q")){ 
	      excel_down_csv("FP수수료 정산자료(본사)_"+sISRName+"_"+sType,sOutds);		  
	   } else {
	     comSys.exportExcel2(GridNam, "","Sheet1",false);   
	   }
   }
}

//패턴저장
function fn_savePattern()
{
		
	fsp_clear();
	fsp_addSave(
		  "pay:FPInComeCalcDataPgm_pattern_i"	// insert
		, "pay:FPInComeCalcDataPgm_pattern_i"	// update
		, "pay:FPInComeCalcDataPgm_pattern_d"	// delete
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
		,"ds_input=ds_pattern:U"	// inDs
		,""// outDs
		,"등록사원="+gv_userId		// args 
		,"fn_afterSave_getPattern"
		,false
	);
}

//고능률저장
function fn_saveG()
{
	var sDeptCd = fn_ogranLastVal(); 
	var sDsGbn = comSys.isDsUpdateChk(ds_susuBasic_mst00);
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if (!sDsGbn){
		comSys.showMsg("I0010","I"); 
		return;
	}

	//저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q")){		
		fsp_clear();
		fsp_addSave(
			  "pay:FPInComeCalcDataPgm_high_i"	// insert
			, "pay:FPInComeCalcDataPgm_high_i"	// update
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
			,"ds_input=ds_susuBasic_mst00:U"	// inDs
			,""// outDs
			,"점포코드="+sDeptCd+" 등록사원="+gv_userId// args 
			,"fn_afterSave_high"
			,false
		);
	}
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

function fn_afterSearch1(ErrorCode, ErrorMsg) 
{
		//trace();
}

function fnc_getPattern(){ // 조회...패턴가져오기...보험사코드, 테이블명.. 

	var sDeptCd = fn_ogranLastVal(); 
	var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
    
	fsp_clear();
	fsp_addSearch("pay:FPInComeCalcDataPgm_pattern_pattern_s", false); // 업로드할 테이블 정보가져오기...
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_pattern=ds_output"	// outDs Multi...
		,"점포코드="+sDeptCd+" 테이블명="+tableGbn
		,"fn_afterSearch"  // fn_getUploadList
		,true
	);    
	
}  

//고능률조회(엑셀저장후)
function fn_getHigh (){

	Tab00.tabpage9.Tab00.tabindex=1;
	Tab00.tabpage9.Tab00.tabpage2.Radio00.value = "고능률";
	Tab00.tabpage9.Tab00.tabpage2.exGrid01.formatid = "고능률";
	var sDate = div_searchf1.cp_monthCal00.getData();
	
	fsp_clear();
	fsp_addSearch("pay:FPInComeCalcDataPgm_high_s", false); // 업로드할 테이블 정보가져오기...
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_susuBasic_mst11=ds_output"	// outDs Multi...
		,"업적년월="+sDate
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
	var tabId = Tab00.tabindex;
	
	if (tabId == 0 ) {
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==1) {
		Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==2) {
		Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==3) {
		Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==4) {
		Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==5) {
		Tab00.tabpage6.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==6) {
		Tab00.tabpage7.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	if (tabId ==7) {
		if (fv_gbn == 'M')	Tab00.tabpage8.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
		if (fv_gbn == 'D')	Tab00.tabpage8.Div00.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	
		gbSearch = true;
	}
	
	
	if (tabId ==8) {
		if(Tab00.tabpage9.Tab00.tabindex ==1){
			Tab00.tabpage9.Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_susuBasic_mst11);

			gbSearch = true;
		}
	}

	//btn_exSample.visible = true;
//	btn_loadFile.visible = true;
	
	//fn_ableCalc();
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg, TrId) 
{
	var RstMsg = "저장";  //Default Value
	
	if ( TrId == '성과마감' || TrId == '최종마감' || TrId == '최종마감취소' )
	{
		RstMsg = TrId;
	}
	
	if ( TrId == 'Bojong' )
	{
		RstMsg = "보종연결";
	}

     if(ErrorCode > -1) {   
		
		
		if (TrId == '엑셀')
		{
			fn_uploadExcel2();
			
		} else {		
			
			comSys.showMsg("[ " +RstMsg+ " ] 작업이 완료되었습니다. \n\n 대상건을 재조회 합니다.","I");
			fn_search();
		}		
 		
 	} else {
 	
		comSys.showMsg("[ " +RstMsg+ " ] 작업에 오류가 발생하였습니다.","E");
		
 	}
    
}

/**
 * 정산가능여부 콜백
 */
function fn_afterableCalc(ErrorCode, ErrorMsg)
{
	if(ErrorCode > -1)
	{
		fn_setAccountControlDisplay();
	}
}

//패턴저장콜백
function fn_afterSave_getPattern(ErrorCode, ErrorMsg) 
{ 

    if(ErrorCode == -1 )
    {
        comSys.showMsg("E0002","E",["추출패턴저장"]); 
        //alert(ErrorMsg);
    }
    else
    {        
        comSys.showMsg("I0004","I",["추출패턴저장"]);  
        ds_ExcelData.clearData();
        ds_susuBasic_mst10.clearData();
        ds_susuBasic_mst11.clearData();
        fnc_getPattern();    
    }
}


function fn_afterSave_DEXEL(ErrorCode, ErrorMsg) {
		
    if(ErrorCode > -1 )
    {
		fn_saveA();
    }
    else
    {        
		comSys.showMsg("E0002","E",["엑셀업로드"]); 
    }
}

function fn_afterSave_high(ErrorCode, ErrorMsg) {
	
    if(ErrorCode <= -1 )
    {
        comSys.showMsg("E0002","E",["엑셀업로드"]); 
    }
    else
    {        
		comSys.showMsg("고능률 엑셀업로드 작업이 완료되었습니다. \n\n 대상건을 재조회 합니다.","I");
		fn_getHigh();   
        //ds_susuBasic_mst10.clearData();
    }
}

function fn_afterFPaccountBatchAll(ErrorCode, ErrorMsg)
{

	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
    }
    else
    {	
		var objDate = new Date();
		eTime = objDate.toFormatString("%Y-%m-%d %H:%M:%S");
		
        comSys.showMsg("전체 배치 작업이 완료되었습니다.\n\n시작시간 : "+sTime+"\n\n종료시간 : "+eTime,"I");        
    }
    
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	ds_info.deleteAll();
	
	var oArgs = "" 
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonFPList_p01", oArgs);	
    
	if(!Base.isEmpty(rtn))
	{	
		ds_info.addRow();
		ds_info.setColumn(ds_info.rowposition,"NO_EMP",rtn[0]);
		ds_info.setColumn(ds_info.rowposition,"NM_EMP",rtn[1]);

	} 
}

function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_info.setColumn(0,'NO_EMP','');
	ds_info.setColumn(0,'NM_EMP','');
}



/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   try{
		var aData = div_searchf1.exOrg_dept_f1.getData();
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
   }catch(e){
		return '0000000001';
   }
            
   
 } 
 
//그리드 클리어
function GridClear(){ 
   var tabId = Tab00.tabindex;
   if (tabId == 0) {
		Tab00.tabpage1.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst.deleteAll();
   }
   
   if (tabId == 1) {
		Tab00.tabpage2.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst02.deleteAll();
   }
   
   if (tabId == 2) {
		Tab00.tabpage3.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst03.deleteAll();
   }
   if (tabId == 3) {
		Tab00.tabpage4.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst04.deleteAll();
   }
   if (tabId == 4) {
		Tab00.tabpage5.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst05.deleteAll();
   }
   
   if (tabId == 5) {
		Tab00.tabpage6.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst06.deleteAll();
   }
   
   if (tabId == 6) {
		Tab00.tabpage7.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst07.deleteAll();
   }
   
   if (tabId == 7) {
		Tab00.tabpage8.sta_gridListCnt.text = '[총 0건]';
		Tab00.tabpage8.Div00.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst08.deleteAll();
		ds_susuBasic_mst09.deleteAll();
   }
   
	if (tabId == 8) {
		Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.sta_gridListCnt1.text = '[총 0건]';
		Tab00.tabpage9.Tab00.tabpage1.Div02.sta_gridListCnt00.text = '[총 0건]';
		Tab00.tabpage9.Tab00.tabpage2.sta_gridListCnt.text = '[총 0건]';
		ds_susuBasic_mst10.deleteAll();
		ds_susuBasic_mst11.deleteAll();
		ds_susuBasic_mst00.deleteAll();
		ds_ExcelData.deleteAll();
		ds_pattern.deleteAll();
	

   }
}

//에러체크 
function ErrCheck(GBN)
{
  var rtnVal = 'TRUE';
  
  //--------------- ERROR CHECK (START) ---------------------//
  var sYYMM = div_searchf1.cp_monthCal00.getData();                    //업적년월
  sInsureCd = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);  //보험사코드 
    
  //보험사명 체크
  if( (Base.isEmpty(sInsureCd)) && GBN != '자료생성' && GBN != '자료삭제' )
  {
	if ( GBN != '타입연결' ) {
		 comSys.showMsg("보험사는 필수항목 입니다.","E");
		 rtnVal = 'F01';
		 return rtnVal;    
     }
  }
  
  //업적년월 체크
  if((Base.isEmpty(sYYMM))) 
  {
     comSys.showMsg("업적년월은 필수항목 입니다.","E");
     rtnVal = 'F02';
     return rtnVal;    
  } 
      
  //자료생성,자료삭제시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
  //추가로직 반영할 곳.
  //--------------- ERROR CHECK (END) ---------------------//
    
  return rtnVal;
} 

//[자료생성, 자료삭제] 집계작업 proc 호출 .. WORKCOMPANY(점포코드), WORKGBN(작업구분), WORKNAME(작업명:INS(자료생성), DEL(자료삭제))
function fn_FPIncomeCalc_Proc(WORKCOMPANY, WORKGBN, WORKNAME)
{
	var sInsure = div_searchf1.cbo_Insure.value;		
	var sDate_s = div_searchf1.cp_periodCal00.getData()[0];
	var sDate_e = div_searchf1.cp_periodCal00.getData()[1];
 	var sTime_s = comSys.transNullToEmpty(div_searchf1.edt_Time_s.text);
 	var sTime_e = comSys.transNullToEmpty(div_searchf1.edt_Time_e.text);    
    fv_sDate    = div_searchf1.cp_monthCal00.getData();
    //var sGbn    = div_searchf1.cbo_type.value;  //작업구분 ->00:전체,01:신계약/유지,02:환수,03:부활,04:일반/화재/일시납,05:자동차,06:엑셀자료
    
    if ( Base.isEmpty(sInsure) ) sInsure = 'ISR000';
    
    ds_Binput.setColumn(0,"업적년월",fv_sDate);
    ds_Binput.setColumn(0,"점포코드",WORKCOMPANY);
    ds_Binput.setColumn(0,"시작회차",sTime_s);
    ds_Binput.setColumn(0,"종료회차",sTime_e);
    ds_Binput.setColumn(0,"계약시작일자",sDate_s);
    ds_Binput.setColumn(0,"계약종료일자",sDate_e);
    ds_Binput.setColumn(0,"작업구분",WORKGBN);
    ds_Binput.setColumn(0,"보험사",sInsure);
    ds_Binput.setColumn(0,"작업자",gv_userId);
    
	fsp_clear();
	
	fsp_addSingle("pay:"+fv_fspBatch1, "", 0, "", "B");
	
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_Binput"	// inDs
		,""	// outDs
		,"" //args
		,"fn_afterSave"
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,"자료생성"	 //WORKNAME  //서비스요청 ID(작업명:INS(자료생성), DEL(자료삭제))
	);
	
}

//Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
function fn_allReset(tIdx) {

// 	fv_Dataset = ds_susuBasic_mst;
// 	fv_DatasetTxt = "ds_susuBasic_mst";
 	//fv_FspName = "SawonFPUpload_societyEntryErase";
// 			
// 	fv_Grid = exGrd_detail;
			
	fv_sampleDs = ds_sample1;
	fv_sampleGrd = grd_list00;
	fv_sampleTitle = "통합FP정산자료업로드용_양식";
			
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_susuBasic_mst);
	if (gbSearch == true)
	{
		//btn_exSample.visible = true;
		btn_loadFile.visible = true;
	}

}

// Excel Upload 함수
function fn_uploadExcel(upObj:Dataset) {

	upObj.clearData();
	fv_Dataset.clearData();
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    //this.setWaitCursor(true, true);
    
    fv_Grid.redraw(false);
	upObj.enableevent = false;
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
		
	for (var i=0; i<ds_susuBasic_mst.getRowCount(); i++) {
		
			sInsure = ds_susuBasic_mst.getColumn(i,"보험사코드");
			payMethod = ds_susuBasic_mst.getColumn(i,"납입방법");
			cStatus = ds_susuBasic_mst.getColumn(i,"계약상태");
			bojong = ds_susuBasic_mst.getColumn(i,"보종코드");
			var sDeptCd  = fn_ogranLastVal(); 
		
			if (!Base.isEmpty(sInsure)){	
				var nRow = ds_IS01.findRow("NM_CODE",sInsure);
				var pRow = ds_IS39.findRow("NM_CODE",payMethod);
				var cRow = ds_IS74.findRow("NM_CODE",cStatus);
				var bRow = ds_IS22.findRow("NM_CODE",bojong);
				
				ds_susuBasic_mst.setRowType(i,Dataset.ROWTYPE_INSERT);
				ds_susuBasic_mst.setColumn(i,"보험사코드",ds_IS01.getColumn(nRow,"CD_CODE"));
				ds_susuBasic_mst.setColumn(i,"자료구분","엑셀");  
				ds_susuBasic_mst.setColumn(i,"SEQ",""); 
				ds_susuBasic_mst.setColumn(i,"점포코드",sDeptCd); 
	// 			ds_susuBasic_mst.setColumn(i, "상품종류" ,"");
	//			ds_susuBasic_mst.setColumn(i, "자동차상세구분" ,"");
				ds_susuBasic_mst.setColumn(i,"납입방법",ds_IS39.getColumn(pRow,"CD_CODE"));
				ds_susuBasic_mst.setColumn(i,"계약상태",ds_IS74.getColumn(cRow,"CD_CODE"));
				ds_susuBasic_mst.setColumn(i,"보종코드",ds_IS22.getColumn(bRow,"CD_CODE"));
				
			}
		}

	fv_Grid.redraw(true);	 
	upObj.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
    
}


//버튼 표시 여부
function fn_setAccountControlDisplay()
{
		
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
 * 엑셀 양식받기
 */
function btn_exSample_onclick(obj:Button,  e:ClickEventInfo) {

	comSys.exportExcel2(fv_sampleGrd, fv_sampleTitle, fv_sampleTitle, false);
}

/**
 * 엑셀 업로드
 */
function btn_loadFile_onclick(obj:Button,  e:ClickEventInfo) {
	// 업로드 처리
	//fnc_exUpload(ds_sample1);
	return;
}


/**
 * 행삭제
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_susuBasic_mst.enableevent = false;
	ds_susuBasic_mst.deleteRow(ds_susuBasic_mst.rowposition);
	ds_susuBasic_mst.enableevent = true;
}


//자료생성
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var sInsure = div_searchf1.cbo_Insure.value;
	var sDeptCd = fn_ogranLastVal(); 
	var sGbn    = '자료생성';  //작업구분 ->자료생성,정산성적,자료삭제,지급타입
	fv_sDate    = div_searchf1.cp_monthCal00.getData();
		
	if ( Base.isEmpty(sInsure) ) sInsure = 'ISR000';
	
	
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('자료생성') != 'TRUE') 
    {
        return;    
    }
    //--------------- ERROR CHECK (END) ---------------------//	   
	
       sMsg = "[ "+fv_sDate+" ] 년월의 자료생성을 하시겠습니까?"
    
    
	//저장하시겠습니까 질의  
	// 코인스파트-KIC, CSLIFE, 직영파트-지점채널, 직영파트-지점2채널 만 정산
	
    if (sDeptCd == '0000000023' || sDeptCd == '0000000008' || sDeptCd == '0000000017' || sDeptCd == '0000001465'){
		if (Base.isEmpty(sInsure)) {
			alert("보험사를 선택해 주세요.");
			return;
		}
		
		if(comSys.showMsg(sMsg,"Q"))
		{
			//[자료생성, 자료삭제] 집계작업 proc 호출 ..  
			fn_FPIncomeCalc_Proc(sDeptCd, sGbn, 'INS');  //WORKCOMPANY(점포코드),WORKGBN(작업구분), WORKNAME(작업명:INS(자료생성), DEL(자료삭제))

		} else {
			comSys.showMsg("[자료생성] 작업을 취소하셨습니다.","I");        
			return;    
		}
	} else {
		comSys.showMsg("해당 지점은 사용할 수 없습니다.","I");        
		return;  
	}
}

//자료삭제
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	var sInsure = div_searchf1.cbo_Insure.value;
	var sDeptCd = fn_ogranLastVal(); 
	var sGbn    = '자료삭제';  //작업구분 ->자료생성,정산성적,자료삭제,지급타입
	fv_sDate    = div_searchf1.cp_monthCal00.getData();
		
	if ( Base.isEmpty(sInsure) ) sInsure = 'ISR000';
	
	
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('자료삭제') != 'TRUE') 
    {
        return;    
    }
    //--------------- ERROR CHECK (END) ---------------------//	   
	
       sMsg = "[ "+fv_sDate+" ] 년월의 자료삭제를 하시겠습니까?"
    
    
	//저장하시겠습니까 질의  
	// 코인스파트-KIC, CSLIFE, 직영파트-지점채널 만 정산
	
    if (sDeptCd == '0000000023' || sDeptCd == '0000000008' || sDeptCd == '0000000017' || sDeptCd == '0000001465'){
		if (Base.isEmpty(sInsure)) {
			alert("보험사를 선택해 주세요.");
			return;
		}
		
		if(comSys.showMsg(sMsg,"Q"))
		{
			//[자료생성, 자료삭제] 집계작업 proc 호출 ..  
			fn_FPIncomeCalc_Proc(sDeptCd, sGbn, 'INS');  //WORKCOMPANY(점포코드),WORKGBN(작업구분), WORKNAME(작업명:INS(자료생성), DEL(자료삭제))

		} else {
			comSys.showMsg("[자료삭제] 작업을 취소하셨습니다.","I");        
			return;    
		}
	} else {
		comSys.showMsg("해당 지점은 사용할 수 없습니다.","I");        
		return;  
	}	
}

function div_search_cbo_Insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	GridClear(); 
}


//지사수수료 분급대상건 분급대상 처리 및 타입클리어
function fn_divedpay_clear()
{
// 	if(Tab00.tabindex == 0)
//     {
		ds_susuBasic_mst.enableevent = false;

        for (var i = 0; i <= ds_susuBasic_mst.rowcount-1; i++)
        {
            if (ds_susuBasic_mst.getColumn(i, "지사수수료분급여부") == "T" &&
                ds_susuBasic_mst.getColumn(i, "분급대상") == "F" )
            {
                ds_susuBasic_mst.getColumn(i, "분급대상") = "T";
                ds_susuBasic_mst.getColumn(i, "정산지급타입") = "";
            }
        }

        ds_susuBasic_mst.enableevent = true;
 /*   }*/
}


//갱신건 대상 제외 처리
function fn_setTargetClearAll()
{

	if(comSys.showMsg("갱신건제외 처리를 하시겠습니까?","Q"))
	{
		var strACCYYMM = div_searchf1.cp_monthCal00.cal_Month.value;
		var sACCYYMM = new String(strACCYYMM);
		
		sACCYYMM = sACCYYMM.substring(0,6);
		
		fsp_clear();
		fsp_addSingle("pay:FPInComeCalcDataPgm_batch1", "", 0, "", "N");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sACCYYMM+" 작업자="+gv_userId //args
			,"fn_afterSave"
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,"B2"		 //
		);
	}
    

}

//정산할 자료 지급 타입 연결
function fn_getPayType()
{
	var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
	if ( Base.isEmpty(sInsure) ) sInsure = 'ISR000';
	
	//--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('타입연결') != 'TRUE') 
    {
        return;    
    }
    
    //--------------- ERROR CHECK (END) ---------------------//	

	if(comSys.showMsg("지급타입 연결처리를 하시겠습니까?","Q"))
	{
		var strACCYYMM = div_searchf1.cp_monthCal00.cal_Month.value;
		var sACCYYMM = new String(strACCYYMM);
		var sDeptCd  = fn_ogranLastVal();		
		
		sACCYYMM = sACCYYMM.substring(0,6);
		
		fsp_clear();
		fsp_addSingle("pay:FPInComeCalcDataPgm_batch2", "", 0, "", "N");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 보험사코드="+sInsure+" 작업자="+gv_userId //args
			,"fn_afterSave"
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,"B3"		 //
		);
	}
}

//전체배치
function btn_batch_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg("전체 배치는 시간이 많이 소요됩니다. \n\n진행하시겠습니까?","Q"))
    {
		 var sDeptCd  = fn_ogranLastVal();
		 var sDate = div_searchf1.cp_monthCal00.getData();
		
		var objDate = new Date();
		sTime = objDate.toFormatString("%Y-%m-%d %H:%M:%S");
		
		//타임아웃 설정 30분
		application.httptimeout = 1800;
		
		fsp_clear();
		fsp_addSingle("pay:FPInComeCalcPgm_batchAll_New", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""								// inDs
			,""								// outDs
			,"업적년월="+sDate+" 점포코드="+sDeptCd+" 사원코드="+gv_userId	// args
			,"fn_afterFPaccountBatchAll"
			,false
			,false
			,false
			);
    }
}

//정산 
function fn_calCulate()
{
	var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
	var renewal  = Tab00.tabpage1.CheckBox01.value; //갱신건 지급여부 
	if ( Base.isEmpty(sInsure) ) sInsure = 'ISR000';
	
	//--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('타입연결') != 'TRUE') 
    {
        return;    
    }
    //--------------- ERROR CHECK (END) ---------------------//	

	if(comSys.showMsg("정산을 하시겠습니까?","Q"))
	{
		var strACCYYMM = div_searchf1.cp_monthCal00.cal_Month.value;
		var sACCYYMM = new String(strACCYYMM);
		var sDeptCd  = fn_ogranLastVal();		
		
		sACCYYMM = sACCYYMM.substring(0,6);
		
		fsp_clear();
		fsp_addSingle("pay:"+fv_fspBatch4, "", 0, "", "N");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 보험사코드="+sInsure+" 갱신="+renewal+" 작업자="+gv_userId //args
			,"fn_afterSave"
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,"정산"		 //
		);
	}

}

function fn_getPayTypeJisa()
{
	if(comSys.showMsg("지사지급타입 연결처리를 하시겠습니까?","Q"))
	{
		var strACCYYMM = div_searchf1.cp_monthCal00.cal_Month.value;
		var sACCYYMM = new String(strACCYYMM);
		var sDeptCd  = fn_ogranLastVal();
		var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
		
		sACCYYMM = sACCYYMM.substring(0,6);
		
		if ( sInsure == '' && div_searchf1.cbo_Insure.text == '- 전체 -')
		{
			sInsure = 'ISR000';
		}
		
		fsp_clear();
		fsp_addSingle("pay:FPInComeCalcDataPgm_batch5", "", 0, "", "N");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 보험사코드="+sInsure+" 작업자="+gv_userId //args
			,"fn_afterSave"
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,"B6"		 //
		);
	}
}

//정산할 자료 [분급] 지급 타입 연결
function fn_setPayTypeDiv()
{
	return;
}

//확정및마감
function fn_setNoTarget(status)
{

	var sDeptCd = fn_ogranLastVal(); 
	var sMsg = '성과마감';
	
	if ( status == "최종마감" ) sMsg = '최종마감';
	
	if ( status == "최종마감취소" ) sMsg = '최종마감취소';
	
	
	//저장하시겠습니까 질의  
	// 코인스파트-KIC, CSLIFE, 직영파트-지점채널 만 정산
    if (sDeptCd == '0000000023' || sDeptCd == '0000000008' || sDeptCd == '0000000017' || sDeptCd == '0000001465'){
    
		if(comSys.showMsg(sMsg + " 처리를 하시겠습니까?","Q"))
		{
			var strACCYYMM = div_searchf1.cp_monthCal00.cal_Month.value;
			var sACCYYMM = new String(strACCYYMM);
			//var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
			
			sACCYYMM = sACCYYMM.substring(0,6);
				
			fsp_clear();
			fsp_addSingle("pay:"+fv_fspBatch5, "", 0, "", "N");
			
			// 서버 호출 
			fsp_callService(
				""
				,""
				,""	// inDs
				,""	// outDs
				,"구분=" + sMsg + " 업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 사원코드="+gv_userId //args
				,"fn_afterSave"
				,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
				,false   //isNotShow
				,true   //isSync
				,sMsg		 //
			);
		}
		else {
			comSys.showMsg(sMsg + " 작업을 취소하셨습니다.","I");        
			return;    
		}
	} else {
		comSys.showMsg("해당 지점은 사용할 수 없습니다.","I");        
		return;  
	}
}

// >>>>>>>>>>>>>>>>> 그리드 값 변경여부 표시 <<<<<<<<<<<<<<<<<
//	
function ds_tab_xx_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	
	
	if(obj.getColumn(e.row, e.col) != obj.getOrgColumn(e.row, e.col))
	{
		obj.setColumn(e.row, "변경여부", "T");
	} else {
		obj.setColumn(e.row, "변경여부", "F");
	}
	
	var TabGbn = Tab00.tabindex;
	
	if ( TabGbn == 3 )
	{
		if ( e.col == 24 || e.col == 29 || e.col == 31 )
		{		
			
			obj.setColumn(e.row,"공통지급액_일반일시납", Math.floor
                                                      (  obj.getColumn(e.row, "보험사지급액")
                                                      *  obj.getColumn(e.row, "공통지급율_일반일시납") / 100 ));
                                                      
            obj.setColumn(e.row,"추가지급액_일반일시납", Math.floor
                                                      (  obj.getColumn(e.row, "보험사지급액")
                                                      *  obj.getColumn(e.row, "추가지급율_일반일시납") / 100 ));
                                                      
            obj.setColumn(e.row,"총지급액_일반일시납", Math.floor
                                                      (  obj.getColumn(e.row, "공통지급액_일반일시납")
                                                      +  obj.getColumn(e.row, "추가지급액_일반일시납") ));
		}
	} else if ( TabGbn == 4 ) {
		if ( e.col == 24 || e.col == 26 )
		{		
			
			obj.setColumn(e.row,"PAY_CHARGE", Math.floor
                                                      (  obj.getColumn(e.row, "MON_PREMIUM")
                                                      *  obj.getColumn(e.row, "PAY_RATE") / 100 ));
                                                      
            obj.setColumn(e.row,"RST_CHARGE", Math.floor
                                                      (  obj.getColumn(e.row, "MON_PREMIUM")
                                                      *  obj.getColumn(e.row, "RST_RATE") / 100 ));
                                                      
            obj.setColumn(e.row,"TOT_CHARGE", Math.floor
                                                      (  obj.getColumn(e.row, "PAY_CHARGE")
                                                      +  obj.getColumn(e.row, "RST_CHARGE") ));
		}
	}
	
}
// >>>>>>>>>>>>>>>>>>>>>>>>  [끝]  <<<<<<<<<<<<<<<<<<<<<<<<<<<<<


// >>>>>>> 그리드 엔터 입력시 편집모드에서 포커스 상태로 전환 <<<<<<< 
function Tab00_tabpage_xx_exGrid00_onenterdown(obj:Grid, e:GridEditEventInfo)
{
	obj.showEditor(false);
}
// >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>  [끝]  <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<


function fn_setColumnEditable()
{
        //div_search00.visible = false;
        //btn_03.visible = false;
        btn_04.visible = false;
        btn_05.visible = false;
        btn_06.visible = false;       

}




function grd_copy_paste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	//복사(Ctrl + C), 붙여넣기(Ctrl + V) 키입력처리 공통함수 호출
	utlf_grdCopy_Paste(obj, e);
}

/**
* Grid/Excel간 Copy & Paste
* @param : obj	- Grid Object
* @param e		- Event Info
* @return : N/A
* @example : utlf_grdCopy_Paste(obj, e)
*/
function utlf_grdCopy_Paste(obj, e) {
	
	if(e.ctrlKey){
		if(e.keycode == 67){
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			
			var v_clip = "";
			var strSeperate = "	";
			for (var i=obj.selectstartrow;i<=obj.selectendrow;i++) {
				for (var j=obj.selectstartcol;j<=obj.selectendcol;j++) {
					if (j < obj.selectendcol) {
					
						v_clip += obj.getCellValue(i,j) + strSeperate;
						
					} else {
					
						v_clip += obj.getCellValue(i,j);	
					}
				}
				if (i < obj.selectendrow) {
					v_clip += "\r\n";
				}
			}
			v_clip += "\r\n";
			system.clearClipboard();
			system.setClipboard("CF_UNICODETEXT",v_clip);	
		}else if(e.keycode == 86){
			var bAddrow = true;
			if (!utlf_IsNull(utlf_grdCopy_Paste.arguments[2])) {
				bAddrow = utlf_grdCopy_Paste.arguments[2];
			}
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			//cell count
			var nGrdCellCnt = obj.getCellCount("body");
			//cell position
			var nGrdCellPos = obj.getCellPos();			
			//row position
			var nRowPos = eval(strGrdDsNm).rowposition;
			//arrText2 index
			var k = 0;
			//Dataset rowcount
			var nDsRowCnt = eval(strGrdDsNm).getRowCount();		

			
			var t_clip = system.getClipboard("CF_UNICODETEXT");
			var strText = new String(t_clip);
			var arrText = new Array();
			var arrText2 = new Array();
			arrText = strText.split("\r\n");
			if (nDsRowCnt < (arrText.length + nRowPos -1)) {
				if (bAddrow) {
					
				} else {
					return false;
				}			
			}			
			//복사한 Row만큼
			for (var i=0;i<arrText.length;i++) {
				if (utlf_IsNull(arrText[i])) {
					return;
				}
				arrText2 = arrText[i].split("	");

				//기존 dataset갯수보다 많은 경우
				if ( nDsRowCnt <= nRowPos) {
					var nAddrow = eval(strGrdDsNm).addRow();
				}
				
				var nLoopCnt = (nGrdCellPos + arrText2.length);
				if (nLoopCnt > nGrdCellCnt) {
					nLoopCnt = nGrdCellCnt;
				}
				//Dataset setcolumn
				for (var j=nGrdCellPos;j<nLoopCnt;j++) {	
					obj.setCellPos(j);
					obj.showEditor(true);
					obj.setEditText(arrText2[k]);
					k++;
					obj.showEditor(false);
				}				
				nRowPos++;
				eval(strGrdDsNm).rowposition = nRowPos;
				k = 0;
			}
			return true;
		}
	}
}

/**
* Null에 해당하는 값 체크.
* @param : sValue - Null 확인 밗
* @return : true/false
* @example : utlf_IsNull(sValue);
*/
function utlf_IsNull(sValue)
{
	if( new String(sValue).valueOf() == "undefined") 
		return true;
	if( sValue == null )
		return true;
	if( ("x"+sValue == "xNaN") && ( new String(sValue.length).valueOf() == "undefined" ) )
		return true;
	if( sValue.length == 0 )
		return true;
	return false;
}

//엑셀양식2
function div_searchf1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{	

	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrd_detail;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrd_detail;
	}
	
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrd_detail;
	}
	if (tabGbn == 3){
	    GridNam = Tab00.tabpage4.exGrd_detail;
	}
	
	if (tabGbn == 4){
	    GridNam = Tab00.tabpage5.exGrd_detail;
	}
	if (tabGbn == 5){
	    GridNam = Tab00.tabpage6.exGrd_detail;
	}
	if (tabGbn == 6){
	    GridNam = Tab00.tabpage7.exGrd_detail;
	}
	
// 	if (tabGbn == 9){
// 	    GridNam = Tab00.tabpage7.exGrd_detail;
// 	}

	 if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		 comSys.exportExcel2(GridNam, "FP수수료정산자료", "Sheet1", false);
	}
}

//보종연결
function fn_workBoJongMatch() {
	
// 	P_FPInComeCalcDataPgm_보종매칭_환산
// 	var oArgs, rtn;
// 	var rdoVal, fpGbn;
 	var theCheck = false;
// 	var copyDS = ds_susuBasic_mst00;
// 	copyDS.copyData(ds_susuBasic_mst, true);
// 	copyDS.filter("(보종코드 == '없음' || 보종코드 =='') && 상품명 <> ''");
// 			
	if ( BJMatchDone == false ) {
		theCheck = true;
	} else if ( BJMatchDone == true ) {
		theCheck = true;
	}
// 	
// 	if (theCheck == true) {
// 		oArgs = {
// 				  pv_sDataSet: copyDS
//  				, pv_sInsuCd:""
//  				, pv_sConGbn:""
// 				, pv_sFPGbn:fpGbn
// 			};
// 							
// 		rtn = comSys.openPopup("Contract::ContractUpload_BojongMatch_Ch.xfdl", "ContractUpload_BojongMatch_Ch", oArgs);
// 	}
	if(comSys.showMsg("보종연결 처리를 하시겠습니까?","Q"))
	{
		var sDeptCd  = fn_ogranLastVal(); 
			fv_sDate = div_searchf1.cp_monthCal00.getData();
		var sInsure  = comSys.transNullToEmpty(div_searchf1.cbo_Insure.value);
		
		if ( Base.isEmpty(sInsure) ) sInsure = 'ISR000';
		
		ds_input.setColumn(0,"업적년월",fv_sDate); 
		ds_input.setColumn(0,"점포코드",sDeptCd); 
		ds_input.setColumn(0,"보험사코드",sInsure);
				
		fsp_clear();
		fsp_addMulti("pay:"+fv_fspBatch2, "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input_ch=ds_input"
			, ""								// outDs
			, "등록사원코드=" + gv_userId	// args 
			, "fn_afterSave"
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,"Bojong"		 //
		);
	}
}

// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo) {
	
	ds_susuBasic_mst.clearData();
	var sDeptCd = fn_ogranLastVal(); 
	fv_sDate    = div_searchf1.cp_monthCal00.getData();

	// 코인스파트-KIC, CSLIFE, 직영파트-지점채널 만 정산
    if (sDeptCd == '0000000023' || sDeptCd == '0000000008' || sDeptCd == '0000000017' || sDeptCd == '0000001465'){
		fn_uploadExcel(ds_susuBasic_mst);
	} else {
		if (sDeptCd == '0000000001') {
			comSys.showMsg("지사 선택후 업로드 해 주세요\.","I");  
			return;  
		} else {
			comSys.showMsg("해당 지점은 사용할 수 없습니다.","I");        
			return;  
		}
	}
}

// 엑셀양식 다운로드
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Tab00.tabpage1.exGrd_detail00, "FP수수료정산장료 양식", "Sheet1", false);
}

//행복사 
function btn_copy_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_susuBasic_mst.rowcount == 0)
	{
		alert("복사할 행이 없습니다.")
		return;
	}	
    var rRow = ds_susuBasic_mst.rowposition;  // 현재위치  
	var nRow = rRow + 1;		     // 복사할위치
	ds_susuBasic_mst.insertRow(nRow);	
	ds_susuBasic_mst.copyRow(nRow,ds_susuBasic_mst,rRow);
	ds_susuBasic_mst.setColumn(nRow,"SEQ",0);    
	ds_susuBasic_mst.setColumn(nRow,"자료구분","수기");    
	ds_susuBasic_mst.rowposition = nRow;   
	

}

//행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var cdCode = div_searchf1.cbo_Insure.value;
	var yyMM = div_searchf1.cp_monthCal00.getData();
	
	if (Base.isEmpty(cdCode)) {
		alert("보험사를 선택 후 행추가해주세요.");
		return;
	}

	var nRow = ds_susuBasic_mst.addRow();
	ds_susuBasic_mst.rowposition = nRow;
	ds_susuBasic_mst.setColumn(nRow, "보험사코드" ,cdCode);
	ds_susuBasic_mst.setColumn(nRow, "업적년월" ,yyMM);
	ds_susuBasic_mst.setColumn(nRow, "계약상태" ,"C02");
	ds_susuBasic_mst.setColumn(nRow, "상품종류" ,"");
	ds_susuBasic_mst.setColumn(nRow, "자동차상세구분" ,"");
	ds_susuBasic_mst.setColumn(nRow, "납입회차" ,[1]);
	ds_susuBasic_mst.setColumn(nRow, "납입방법" ,"월납");
	ds_susuBasic_mst.setColumn(nRow, "보종코드" ,"없음");
	ds_susuBasic_mst.setColumn(nRow, "정산대상여부" ,"Y");
	ds_susuBasic_mst.setColumn(nRow, "마감여부" ,"N");
	ds_susuBasic_mst.setColumn(nRow, "자료구분" ,"수기");

}

//행삭제
function btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_susuBasic_mst.rowcount == 0) return;

	//행추가된 row만 삭제가능 
	if(ds_susuBasic_mst.getRowType(ds_susuBasic_mst.rowposition) == Dataset.ROWTYPE_INSERT) {
		ds_susuBasic_mst.enableevent = false;
		ds_susuBasic_mst.deleteRow(ds_susuBasic_mst.rowposition);
		ds_susuBasic_mst.enableevent = true;
	}

	//기존데이터는 정산여부 체크해제
	ds_susuBasic_mst.enableevent = false;
	ds_susuBasic_mst.setColumn(ds_susuBasic_mst.rowposition, "정산대상여부" ,"N");
	ds_susuBasic_mst.enableevent = true;
	
	//if(ds_susuBasic_mst.getRowType != Dataset.ROWTYPE_INSERT) return;
}

//그리드 사원찾기 
function exGrd_detail_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 8) {
		if (ds_susuBasic_mst.getRowType(ds_susuBasic_mst.rowposition) == Dataset.ROWTYPE_INSERT) {
			var oArgs = "";
			var rtn;
		
			rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
			if(!Base.isEmpty(rtn)) {
				ds_susuBasic_mst.setColumn(e.row, "본부명", rtn[6]);
				ds_susuBasic_mst.setColumn(e.row, "지사명", rtn[8]);
				ds_susuBasic_mst.setColumn(e.row, "지점명", rtn[10]);
				ds_susuBasic_mst.setColumn(e.row, "팀명", rtn[12]);
				ds_susuBasic_mst.setColumn(e.row, "사원코드", rtn[0]);
				ds_susuBasic_mst.setColumn(e.row, "사원명", rtn[1]);
				ds_susuBasic_mst.setColumn(e.row, "직상점포코드", rtn[25]);
			}
		}
	}
}

function ds_susuBasic_mst_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo)
{	
	var tabId = Tab00.tabindex;
	if (tabId == 0) {
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}
	
	if (tabId == 1) {
		Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}
	
	if (tabId == 2) {
		Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}
	
	if (tabId == 3) {
		Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}
	
	if (tabId == 4) {
		Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}
	
	if (tabId == 5) {
		Tab00.tabpage6.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}
	
	if (tabId == 6) {
		Tab00.tabpage7.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
	}

}

function btn_close_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_setNoTarget('최종마감');
}

function btn_closeCancel_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_setNoTarget('최종마감취소');
}


//tab건별 라디오버튼에 따른 조회 구분 
function div_search_Radio01_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fn_setFilter(obj.index);
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
	var dsName = "";
	var tabId = Tab00.tabindex;

	
// 	if (tabId == 1 ) {
// 		dsName = ds_susuBasic_mst00;
// 	}
// 	
// 	if (tabId == 2 ) {
// 		dsName = ds_susuBasic_mst01;
// 	}
	
	switch(idx) {
		case 0 : //전체

			fv_Dataset.filter ("보험사구분 == '' && 보험사명 == '' && 증권번호 == ''" );

			break;
		
		case 1 :  // 보험사구분
			fv_Dataset.filter ("보험사명 == '' && 증권번호 == ''" );
			
			break;
			
		case 2 : // 보험사 
			fv_Dataset.filter ("증권번호 == ''");
		
			break;
		case 3 : // 증권번호 
			fv_Dataset.filter ("");
		
			break;
	}
	
	if (tabId == 1 ) {
		Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 2 ) {
		Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 3 ) {
		Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 4 ) {
		Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 5 ) {
		Tab00.tabpage6.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 6 ) {
		Tab00.tabpage7.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 7 ) {
		Tab00.tabpage8.Div00.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	if (tabId == 8 ) {
		Tab00.tabpage9.Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(fv_Dataset);
	}
	
	//tabId.sta_gridListCnt.text = comSys.getGridRowCntText(dsName);
}



function Tab00_tabpage1_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	//
	if (Tab00.tabpage1.CheckBox00.isChecked()==true) {
		ds_susuBasic_mst.filter("정산성적 != 0");
	} else {
		ds_susuBasic_mst.filter("");
	}
	
}



function Tab00_tabpage8_exGrd_detail00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	fv_Dataset		= ds_susuBasic_mst09;
	fv_DatasetTxt	= "ds_susuBasic_mst09";
	fv_Grid			= Tab00.tabpage8.Div00.exGrd_detail;
		
	fv_sDataset		= ds_susuBasic_mst09;
	fv_sDatasetTxt	= "ds_susuBasic_mst09";
			
	fv_fspSearch	= "FPInComeCalcDataPgm_s2";//
	//fv_fspSave		= "ContractInsaExcptF_i2";
	//fv_fspDelete	= "ContractInsaExcptF_d2";
			
	fv_afterSearch	= "fn_afterSearch";
	fv_afterSave	= "fn_afterSave";
	fv_afterDelete	= "fn_afterDelete";
	fv_gbn			= "D";
	fn_search('D');
	
}

//tabpage9: 파일불러오기 
function div_search_Button00_onclick(obj:Button, e:ClickEventInfo)
{
	var sDeptCd  = fn_ogranLastVal(); 
	// 코인스파트-KIC, CSLIFE, 직영파트-지점채널 만 정산
	GridClear();
	Tab00.tabpage9.Tab00.tabpage1.div_search00.exGrid01.createFormat();
    if (sDeptCd == '0000000023' || sDeptCd == '0000000008' || sDeptCd == '0000000017' || sDeptCd == '0000001465'){
		fnc_getPattern(); 
		fn_datasetClear(); //clear
		//fn_uploadExcel3(Tab00.tabpage9.Tab00.tabpage1.div_search00.exGrid01, ds_ExcelData, ds_susuBasic_mst10);
		fn_uploadExcel3(ds_ExcelData);
	} else {
		if (sDeptCd == '0000000001') {
			comSys.showMsg("지사 선택후 업로드 해 주세요\.","I");  
			return;  
		} else {
			comSys.showMsg("해당 지점은 사용할 수 없습니다.","I");        
			return;  
		}
	}
}

function fn_datasetClear() 
{
	ds_ExcelData.deleteAll();
	ds_susuBasic_mst10.deleteAll();
	ds_susuBasic_mst00.deleteAll();

	for(var i=0 ; i < ds_ExcelData.colcount ; i++){
		Tab00.tabpage9.Tab00.tabpage1.div_search00.exGrid01.setCellProperty("head",i,"text","");
	}
	
	Tab00.tabpage9.Tab00.tabpage1.div_search00.exGrid01.autoSizeCol("col",-1);
}

function fn_uploadExcel3(upObj:Dataset) {
	
	var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    fv_Grid.redraw(false);
	upObj.enableevent = false;
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 1] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}

	Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.sta_gridListCnt1.text = comSys.getGridRowCntText(upObj);
	
	for (var i=0; i<upObj.getRowCount()-1; i++) {
		if (tableGbn == "건별") {
			ds_susuBasic_mst10.addRow();
		}
		if (tableGbn == "고능률") {
			ds_susuBasic_mst00.addRow();
		}
			
	}

	fv_Grid.redraw(true);	 
	upObj.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
	
	fn_GridToExcelAppend(Tab00.tabpage9.Tab00.tabpage1.div_search00.exGrid01, ds_ExcelData);
    
}

function fn_GridToExcelAppend(objGrid:Grid, objDS:Dataset)
{
		var nRowVal;
		var nSize;
	
		// HEAD - Title 셋팅 & Garbage - Data 삭제
		for(var i=0 ; i < objDS.colcount; i++){
			nRowVal = comSys.transNullToEmpty(objDS.getColumn(0,i));

			if (nRowVal == "") {
				objGrid.setCellProperty("head",i,"text","");					
			}
			else {
				objGrid.setCellProperty("head",i,"text",nRowVal);				
			}		
		
			nSize = objGrid.getFormatColSize(i);			
			objGrid.setRealColSize(i, nSize);
		} //end of for : Col
	
		objDS.deleteRow(0);
}


function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	fv_ePos   = e.col;                           // 위치값. 
	fv_fName  = obj.getCellProperty("head", e.col, "text");
	
	obj.setCellProperty("body",e.col,"background","bisque");
	obj.setCellProperty("body",e.col,"background2","bisque");

}

function Tab00_tabpage9_Tab00_tabpage1_Div02_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var x = fv_ePos;  	// 엑셀에서 클릭한 col
    var y = e.col;  	// 표준포맷에서 클릭한  col
    
	fv_outHeadName = obj.getCellProperty("head", y, "text");
	fv_outBodyName = obj.getCellProperty("body", y, "text").replace("bind:","");
	 
	var xNam = fv_fName;  // 엑셀에서 클릭한 col head 
      
    if(xNam!='') {
		fnc_moveExcelRow(x,y);
		fnc_setPattern(x,y,xNam); // 패턴셋팅     
    }
}

function fnc_moveExcelRow(x,y){   // 위치선정 data 추출..
	var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
	
	
	ds_susuBasic_mst00.enableevent=false;
	
	Tab00.tabpage9.Tab00.tabpage1.div_search01.exGrid00.redraw(false);
          
	for(var j=0; j < ds_ExcelData.rowcount;j++){ 								  
			 								
		//##  ' 제거하는 부분..
		var strText = ds_ExcelData.getColumn(j,x);
		if(strText == null || strText == ""){
										     
		} else {
			var v_ret = null;
			var sDeptCd  = fn_ogranLastVal(); 
			fv_sDate = div_searchf1.cp_monthCal00.getData();
			
			strText = comSys.transNullToEmpty(strText); // 공백제거...
			var v_regExp = new RegExp("'");
			v_ret = strText.replace(v_regExp, "");
			v_ret = v_ret.replace('[', ""); 
			v_ret = v_ret.replace(']', "");
			v_ret = v_ret.replace(',', ""); 
			if (tableGbn == "건별") {
				ds_susuBasic_mst10.setColumn(j,y,v_ret); 
				
				ds_susuBasic_mst10.setColumn(j,"자료구분","엑셀");
				ds_susuBasic_mst10.setColumn(j,"SEQ",""); 
				ds_susuBasic_mst10.setColumn(j,"점포코드",sDeptCd);
				ds_susuBasic_mst10.setColumn(j,"업적년월",fv_sDate);
			}
			if (tableGbn == "고능률") {
				ds_susuBasic_mst00.setColumn(j,y,v_ret); 
				ds_susuBasic_mst00.setColumn(j,"업적년월",fv_sDate);
			}
		}
	} // end of for 
		
		ds_susuBasic_mst10.enableevent=true;  
		ds_susuBasic_mst00.enableevent=true;
		Tab00.tabpage9.Tab00.tabpage1.div_search01.exGrid00.redraw(true);
		if (tableGbn == "건별") {
			Tab00.tabpage9.Tab00.tabpage1.Div02.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_susuBasic_mst10);
		}
		if (tableGbn == "고능률") {
			Tab00.tabpage9.Tab00.tabpage1.Div02.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_susuBasic_mst00);
		}
		fv_fName = '';
	//}	
}  

// 패턴셋팅...============================================================================
function fnc_setPattern(x,y,xNam){  // y:수납위치..
    
    var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
    var colName  ="";
	var sDeptCd = fn_ogranLastVal(); 
	if (tableGbn =="건별") {
		colName = Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01.getCellProperty("head",y,"text");  
	}
	if (tableGbn =="고능률") {
		colName = Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid00.getCellProperty("head",y,"text");  
	}

     // 먼저 등록된 패턴이 있는지 체크..
     var colNameYN = 'N';

     for(var i=0;i<ds_pattern.rowcount;i++){ 
        if (colName == ds_pattern.getColumn(i,'항목명')){
            ds_pattern.setColumn(i,'엑셀',x);
            ds_pattern.setColumn(i,'추출',y);
            ds_pattern.setColumn(i,'엑셀항목명',xNam);
			ds_pattern.setColumn(i,'테이블명',tableGbn);
            colNameYN = 'Y';
        }                
     }
     if(colNameYN == 'N') {
		 var nRow = ds_pattern.addRow(); 
		 ds_pattern.setColumn(nRow,'항목명',colName);       // 추출항목명
		 ds_pattern.setColumn(nRow,'엑셀',x);               // 엑셀좌표
		 ds_pattern.setColumn(nRow,'추출',y);               // 추출좌표   
		 ds_pattern.setColumn(nRow,'엑셀항목명',xNam);  
		 ds_pattern.setColumn(nRow,'점포코드',sDeptCd);  // 엑셀추출항목명
		 ds_pattern.setColumn(nRow,'테이블명',tableGbn);
     }
     
}

function div_search00_btn_15_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_ExcelData.rowcount > 0 && ds_pattern.rowcount > 0){
	   if(comSys.showMsg(" 일괄 패턴추출을 진행하시겠습니까?","Q")){   
		   
			this.setWaitCursor(true,true);
			
			// 다시, 패턴을 일괄로 추출하기 위해...작업.../////////////////////////////////////////
			// drag 를 위하여, 사전에 자리를 만들어 놓는다.      
			//fnc_out_pattern();
			//////////////////////////////////////////////////////////////////////////////////////		 
						
			//-- 패턴으로 내리는부분...
			fnc_filterData('Y');
			//this.setWaitCursor(false,true);
		}
	}
}


/* 패턴으로 추출... */
function fnc_filterData(sGbn) {  
	 var x;
     var y;
     var strNam;
     var strNam2;
     var strText;
     var bGbn=false;
     
      if(ds_ExcelData.rowcount == 0){
        alert("   엑셀파일을 먼저 불러오세요. ");
        return false;
      }  
     
     if(ds_pattern.rowcount == 0){
        alert("  등록된 추출 패턴이 없습니다! ");
        return false;
      }  
     
     if(sGbn=='Y'){
      //  if(comSys.showMsg(" 일괄 패턴추출을 진행하시겠습니까?","Q")){   
           bGbn = true;           
        }
        else {
           bGbn = false;
           return;
        }
     //}     
      
     for(var z=0;z < ds_pattern.rowcount;z++){
        strNam = ds_pattern.getColumn(z,'항목명');
        x = parseInt(ds_pattern.getColumn(z,'엑셀'),10); // int 변환...
        y = parseInt(ds_pattern.getColumn(z,'추출'),10);
        //strNam2 = ds_pattern00.getColumn(z,'엑셀항목명');
        strNam2 = ds_ExcelData.getColumn(0,x);
	    
	  	if(sGbn=='Y'){
			fnc_moveExcelRow(x,y);	
	  	}
	  	else {
			 if(confirm("    "+ strNam + " = "+strNam2+" (엑셀:"+x+"행)을 추출 하시겠습니까?", "Question", "question") ) {
			 // 추출해서 아래로 내리기...
			 fnc_moveExcelRow(x,y);		 	      
			 }
			 else {
			   return false;
			 }
		} 
	 }
	 this.setWaitCursor(false,true);
}

//tabpag9 패턴 그리드 행삭제
function div_search00_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_pattern.rowcount == 0) return;
	 ds_pattern.enableevent = false;
	 ds_pattern.deleteRow(ds_pattern.rowposition);
	 ds_pattern.enableevent = true;   
}

//tabpag9 파일업로드 그리드 행삭제
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_ExcelData.rowcount == 0) return;
		ds_ExcelData.enableevent = false;
		ds_ExcelData.deleteRow(ds_ExcelData.rowposition);
		ds_ExcelData.enableevent = true;   
	
		Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.sta_gridListCnt1.text = comSys.getGridRowCntText(ds_ExcelData);
		var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
		if (tableGbn =="건별") {
			Tab00.tabpage9.Tab00.tabpage1.Div02.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_susuBasic_mst10);
			ds_susuBasic_mst10.deleteRow(0);
		}
		if (tableGbn =="고능률") {
			Tab00.tabpage9.Tab00.tabpage1.Div02.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_susuBasic_mst00);  
			ds_susuBasic_mst00.deleteRow(0);
		}
		
		
}
//패턴저장
function div_search00_Div00_btn_13_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(ds_pattern.rowcount == 0) return;
		
	if( comSys.isDsUpdateChk(ds_pattern)==true ){
		if(comSys.showMsg("C0001","Q")){         
				  
			fn_savePattern();
		  
		} else { 
			comSys.showMsg("I0010","I");        
			return;
		}
	}
}



function Tab00_tabpage9_Tab00_tabpage1_div_search00_Div00_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var aData = div_searchf1.exOrg_dept_f1.getData();
	var sDeptCd = fn_ogranLastVal();
	
	if (obj.index == 0) {
		
		ds_ExcelData.clearData();
		ds_pattern.clearData();
		ds_susuBasic_mst10.clearData();
		ds_susuBasic_mst11.clearData();
		ds_susuBasic_mst00.clearData();
		Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01.visible = true;
		Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid00.visible = false;
		if (aData[1].code == '0000000006' || aData[0].code == '0000000006' || sDeptCd == '0000000023' || sDeptCd == '0000000008' || sDeptCd == '0000000017' || sDeptCd == '0000001465'){
			fnc_getPattern(); 
		} 
		Tab00.tabpage9.Tab00.tabpage2.Radio00.value = "건별";
	} 
	if (obj.index == 1)	{
		ds_ExcelData.clearData();
		ds_pattern.clearData();
		ds_susuBasic_mst10.clearData();
		ds_susuBasic_mst11.clearData();
		ds_susuBasic_mst00.clearData();
		if (aData[0].code == '0000000008' || sDeptCd=='0000000017'){
			fnc_getPattern(); 
		} 
		Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid00.visible = true;
		Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid01.visible = false;
		Tab00.tabpage9.Tab00.tabpage1.Div02.exGrid00.position2 ="absolute l:1 r:1 t:32 b:1"; 
		Tab00.tabpage9.Tab00.tabpage2.Radio00.value = "고능률";
	}
		
	
}
//추출데이터저장
function fn_extractSave(obj:Button,  e:ClickEventInfo)
{
	var tableGbn = Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value;
	
	if (tableGbn == "건별") {
		fn_saveDexel();
		//fn_saveA();
	} 
	
	if (tableGbn == "고능률") {
		fn_saveG();
	} 
	
}

function Tab00_tabpage9_Tab00_tabpage2_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var tableGbn = Tab00.tabpage9.Tab00.tabpage2.Radio00.value;
	ds_susuBasic_mst11.clearData();
	Tab00.tabpage9.Tab00.tabpage2.sta_gridListCnt.text = '[총 0건]';
	
	if (tableGbn == "건별") {
		Tab00.tabpage9.Tab00.tabpage2.exGrid01.formatid = "건별";
		Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value = "건별";
	} 
	
	if (tableGbn == "고능률") {
		Tab00.tabpage9.Tab00.tabpage2.exGrid01.formatid = "고능률";
		Tab00.tabpage9.Tab00.tabpage1.div_search00.Div00.Radio00.value = "고능률";
	} 
}

function cb_test_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	
	if ( cb_test.value == false )
	{
		fv_fspSearch	= "FPInComeCalcDataPgm_s";
		fv_fspSave		= "FPInComeCalcDataPgm_save_iu";
		fv_fspDelete	= "FPInComeCalcDataPgm_save_d";
		fv_fspBatch1	= "FPInComeCalcDataPgm_batch";
		fv_fspBatch2 	= "ContractUpload_BojongMatch_CH_i";
		fv_fspBatch3	= "FPInComeCalcDataPgm_batch2";
		fv_fspBatch4	= "FPInComeCalcDataPgm_calculate";
		fv_fspBatch5	= "FPInComeCalcDataPgm_batch6";
	} else {
		fv_fspSearch	= "FPInComeCalcDataPgm_s_test";
		fv_fspSave		= "FPInComeCalcDataPgm_save_iu_test";
		fv_fspDelete	= "FPInComeCalcDataPgm_save_d_test";
		fv_fspBatch1	= "FPInComeCalcDataPgm_batch_test";
		fv_fspBatch2 	= "ContractUpload_BojongMatch_CH_i_test";
		fv_fspBatch3	= "FPInComeCalcDataPgm_batch2_test";
		fv_fspBatch4	= "FPInComeCalcDataPgm_calculate_test";
		fv_fspBatch5	= "FPInComeCalcDataPgm_batch6_test";

	}
}


