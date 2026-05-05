/********************************************************************************
 * Name			: FPSuretyInsurance.xfdl
 * Title		: 재정보증관리
 * Desc			: 재정보증관리
 * 작성자		: 김진영
 * 작성일		: 2020.04.22
 * 변경사항	: 
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 5;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('지점');
var fv_NM_DEPT =    comSys.getUserInfo('지점명');
var fv_NO_EMP      = gv_userId;					// comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  = gv_userName;				// comSys.getUserInfo("NM_KORNAME");
var fv_OrgAuthCode	= comSys.getUserInfo('조직권한코드');
var fv_AuthCode	= comSys.getUserInfo('권한코드');

var gv_IsGridCheckAll = 0; // 그리드 전체 체크
var fv_TabGbn = 0; //탭 인덱스
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
var fv_fileDownloadPath = '';
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	
	
	//엑셀매칭에 필요한 정보 조회
	//fn_SawonData();
	
	//밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "사원코드|required^신청일자|required^가입방식|required^가입금액|required^가입구분|required^청약일|required^신용조회동의여부|required";
    
    //공통코드 설정
	var param ;
	 
	
	//if(fv_OrgAuthCode == "00"){
		param = [
			  {code:"IS86", dsName:"ds_IS86",selecttype:"A",targetObj:div_search.cbo_type}
			 ,{code:"IS85", dsName:"ds_IS85",selecttype:"A",notCd:["A","K"],targetObj:div_search.cbo_type00}
			 ,{code:"IS87", dsName:"ds_IS87",selecttype:"A",targetObj:div_search.cbo_type01} 
			 
			 ,{code:"IS85", dsName:"ds_IS85_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입방식",edit:"false"}
			 ,{code:"IS85", dsName:"ds_IS85_3",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"가입방식",edit:"false"}
			 ,{code:"IS91", dsName:"ds_IS91",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"사유",edit:"false"}	
			 ,{code:"IS84", dsName:"ds_IS84",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입구분",edit:"false"}
 			 ,{code:"IS87", dsName:"ds_IS87_1",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"보험계약상태",edit:"false"}
			 
// 			 ,{code:"IS98", dsName:"ds_IS98",  targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"신용조회동의여부",edit:"false"}
// 			 ,{code:"IS98", dsName:"ds_IS98_1",  targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"보증보험조회동의",edit:"false"}
// 			 ,{code:"IS98", dsName:"ds_IS98_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입가능여부",edit:"false"}
// 			 
			,{code:"IS86", dsName:"ds_IS86_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"심사상태",edit:"false"}
// 			 ,{code:"IS86", dsName:"ds_IS86_3",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"심사상태",edit:"false"}
// 			 
 			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"보험계약상태",edit:"false"}
			,{code:"IS89", dsName:"ds_IS89",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"연대보증인1_관계",edit:"false"}
			,{code:"IS89", dsName:"ds_IS89_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"연대보증인2_관계",edit:"false"}
			,{code:"IS89", dsName:"ds_IS89_3",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"연대보증인3_관계",edit:"false"}
// 			 
			,{code:"IS90", dsName:"ds_IS90",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"연대보증인1_내용",edit:"false"}
			,{code:"IS90", dsName:"ds_IS90_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"연대보증인2_내용",edit:"false"}
			,{code:"IS90", dsName:"ds_IS90_3",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"연대보증인3_내용",edit:"false"}
// 			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"보험상태",edit:"false"}
// 
				 
		];
	/*}else{
	
		param = [
			  {code:"IS86", dsName:"ds_IS86",selecttype:"A",targetObj:div_search.cbo_type}
			 ,{code:"IS85", dsName:"ds_IS85",selecttype:"A",targetObj:div_search.cbo_type00}
			 ,{code:"IS87", dsName:"ds_IS87",selecttype:"A",targetObj:div_search.cbo_type01} 
			 
			 ,{code:"IS85", dsName:"ds_IS85_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입방식",edit:"false"}
			 ,{code:"IS85", dsName:"ds_IS85_3",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"가입방식",edit:"false"}
			 ,{code:"IS85", dsName:"ds_IS85_4",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"가입방식",edit:"false"}
			 ,{code:"IS85", dsName:"ds_IS85_5",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"가입방식",edit:"false"}
			 //,{code:"IS85", dsName:"ds_IS85_6",targetObj:Tab00.tabpage5.exGrid00,bindcolumn:"가입방식",edit:"false"}
			// ,{code:"IS85", dsName:"ds_IS85_5",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"가입방식",edit:"false"}
			 
			 ,{code:"IS98", dsName:"ds_IS98",  targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"신용조회동의여부",edit:"false"}
			 ,{code:"IS98", dsName:"ds_IS98_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입가능여부",edit:"false"}
			 
			 ,{code:"IS86", dsName:"ds_IS86_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"심사상태",edit:"false"}
			 ,{code:"IS86", dsName:"ds_IS86_3",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"심사상태",edit:"false"}
			 
			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"보험상태",edit:"false"}
			 
			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"보험상태",edit:"false"}

			 ,{code:"IS10", dsName:"ds_IS10",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"직책",edit:"false"}
			 ,{code:"IS10", dsName:"ds_IS10_1",targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"직책",edit:"false"}
	 //
				 
		];
	}
	*/
		
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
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
	if(fv_OrgAuthCode == ("01" || "02" || "03" || "06" || "99")){ // 지점장, 지사장, 본부 사원만 보이기..
		 
		//Tab00.removeTabpage(2);
		//Tab00.removeTabpage(2);
		//Tab00.removeTabpage(2);
		Radio00.visible = false;
	}
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	//div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
	
	// 20170413 s 본사가 아닐 경우 체크 라인 삭제
	if(fv_OrgAuthCode != '00') Tab00.tabpage1.exGrid00.deleteContentsCol(26,false);
	
	//ds_IS85.filterstr = "STR_RELATION3=='T'";
	//ds_IS85_2.filterstr = "STR_RELATION3=='T'";
// 	//ds_IS85_3.filterstr = "STR_RELATION3=='T'";
// 	ds_IS85_4.filterstr = "STR_RELATION3=='T'";
// 	ds_IS85_5.filterstr = "STR_RELATION3=='T'";
	
}  

 
 
 
 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	ds_IS85_2.filter("STR_RELATION4 == '재정보증'");

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{

	var sOutds;
	ds_input.clearData();
	var nRow = ds_input.addRow();

	var inType = comSys.transNullToEmpty(div_search.cbo_type00.value); // 가입방식
	var insuType = comSys.transNullToEmpty(div_search.cbo_type01.value); // 보험상태
	var sTarget = comSys.transNullToEmpty(div_search.cp_monthCal_btn01.getData()); // 갱신대상
	//var sendYN = comSys.transNullToEmpty(div_search.cbo_send.value); // 송금여부
	var sTGbn = comSys.transNullToEmpty(div_search.chk_gbn.value); //갱신대상사용여부...
	var sSawonCd = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //청구기준년월
	//var sMonth = div_search.cp_monthCal00.getData();
	var sGbn = Tab00.tabindex;  //탭구분
	
	var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
    if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  	
// 	 ds_input.setColumn(nRow,"신청시작일자",div_search.cp_periodCal00.getData()[0]); // FROM_DATE 담기
// 	 ds_input.setColumn(nRow,"신청종료일자",div_search.cp_periodCal00.getData()[1]); // TO_DATE 담기
	 ds_input.setColumn(nRow,"점포코드",sCd_Dept); 
	 ds_input.setColumn(nRow,"보험상태",insuType); 
	 ds_input.setColumn(nRow,"가입방식",inType); 
	 ds_input.setColumn(nRow,"갱신대상",sTarget);
	 ds_input.setColumn(nRow,"갱신대상사용여부",sTGbn);
	 //ds_input.setColumn(nRow,"TABINDEX",fv_TabGbn);
	// ds_input.setColumn(nRow,"송금상태",sendYN);
	 ds_input.setColumn(nRow,"사원코드",sSawonCd);
	 ds_input.setColumn(nRow,"구분",sGbn);
	 
	 if (sGbn == 0){
		var ds = "ds_list";
	 }
	 else if (sGbn == 1){
		var ds = "ds_list2";
	 }
// 	 if(div_search.chk_Target00.value == "T"){
// 		ds_input.setColumn(0,"송금월",sDate);
// 	 }else{
// 		ds_input.setColumn(0,"송금월","");
// 	 }
	 
		
		fsp_clear();
		fsp_addSearch("10.metlife/insaorg:FPSuretyInsurance_02_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,ds+"=ds_output"//+" ds_org=ds_output" // outDs
			,""//+" NO_EMP="+empNo+" DOC_TYPE="+gbnType	// args 
			,"fn_afterSearch"
			,true
			);
		
		
		
}


/**
 * 저장 호출
 */
function fn_save()
{	
	var sDsGbn = "";
	var sInds ="";
	switch(fv_TabGbn){
		case "0":
			for(var i=0; i<ds_list.rowcount; i++){
				var sDate = ds_list.getColumn(i,"보험시작일");
				var eDate = ds_list.getColumn(i,"보험종료일");
				if(!Base.isEmpty(sDate) || !Base.isEmpty(eDate)){
					if(ds_list.getColumn(i,"가입방식")<>'B' && ds_list.getColumn(i,"심사상태")<>'S05'){
						alert("기간입력은 계약시작일과 계약종료일에만 입력해주세요.");
						return;
					}
					
				} //보험기간(보험시작, 종료일)이 입력되어있는경우 저장하지 않고 Alert으로 안내
			}
			
			sDsGbn = comSys.isDsUpdateChk(ds_list);
			sInds = "ds_input=ds_list:U";	
			break;
		case "1":
			
			sDsGbn = comSys.isDsUpdateChk(ds_list2);
			sInds = "ds_input=ds_list2:U";
			break; 

		default:;
	}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!sDsGbn)
	{
		comSys.showMsg("I0010","I"); 
		return;
	}	
    
    
    //밸리데이션 체크
	if(fv_TabGbn == 0){
		var sTabIdx = 3; //재정보증등록
		if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
	} 
	else if(fv_TabGbn == 1){
		var sTabIdx = 2;
	}
     //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		
		fsp_clear();
		fsp_addSave(
			  "10.metlife/insaorg:FPSuretyInsurance_IU2"	// insert
			, "10.metlife/insaorg:FPSuretyInsurance_IU2"	// update
			, "10.metlife/insaorg:FPSuretyInsurance_D" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0		// key 증가 값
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
			,"TABINDEX="+sTabIdx	//"TABINDEX="+fv_TabGbn	// args 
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
 // 오늘날짜 가져오기
	var objDate = new Date();
	
	var sDate = objDate.toFormatString("%Y%m%d");
	
	//기본값 셋팅
	var nRow; 	
		nRow = ds_list.addRow();
		ds_list.setColumn(nRow,"신청일자",sDate);
		ds_list.setColumn(nRow,"보험계약상태",'01');
		//ds_list.setColumn(nRow,"심사상태",'S01');
		
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	 
	
	if(fv_TabGbn == 0){
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	}
	else if(fv_TabGbn == 1){
	
// 	ds_list2.enableevent = false;
// 	ds_list2.deleteRow(ds_confirm.rowposition);
// 	ds_list2.enableevent = true;
	
	}
	

}

/**
 * 출력
 */
function fn_print(obj:Button,  e:ClickEventInfo)
{
	this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

 
	var sGrid	= "";
	
	switch(fv_TabGbn){
		case "0":
			sGrid = Tab00.tabpage1.exGrid00;

			break;
		case "1":
			sGrid = Tab00.tabpage2.exGrid01;
			break; 
		case "2":
			sGrid = Tab00.tabpage3.exGrid00;
			break; 
		case "3":
			sGrid = Tab00.tabpage4.exGrid00;
			break; 
		case "4":
			sGrid = Tab00.tabpage5.exGrid00;
			break; 
		}


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(sGrid, "","Sheet1",false);   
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
  
	switch(fv_TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
            ds_list.rowposition = -1;
            sStateGbn = 'F';
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list2);
			ds_list2.rowposition = -1;
			break; 
		case "2":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_send);
			ds_send.rowposition = -1;
			break; 
		case "3":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab04);
			ds_tab04.rowposition = -1;
			break; 
		case "4":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab05);
			ds_tab05.rowposition = -1;
			break; 
		}
      
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
		ds_list.updatecontrol = true;
		
        comSys.showMsg("I0004","I");
        
        fn_search();
        
    }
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
 
 /**
 * 엑셀 업로드시 사원 정보 가져오기
 */
function fn_SawonData()
{
	 
	fsp_clear();
	fsp_addSearch("insaorg:FPSuretyInsurance_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_excel=ds_output"	// outDs
		,""// args 
		,""
		,true   //isErrorNotCall
		);

}


/**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	var oArgs = "" 
	/*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    
    
			if(!Base.isEmpty(rtn))
			{
				ds_list.setColumn(ds_list.rowposition,"사원코드",rtn[0]);
				ds_list.setColumn(ds_list.rowposition,"사원명",rtn[1]);
				ds_list.setColumn(ds_list.rowposition,"직책",rtn[4]);
			//	ds_list.setColumn(ds_list.rowposition,"소속지점코드",rtn[9]);
				ds_list.setColumn(ds_list.rowposition,"사업단명",rtn[46]);
				ds_list.setColumn(ds_list.rowposition,"본부명",rtn[6]);
				ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);
				ds_list.setColumn(ds_list.rowposition,"센터명",rtn[62]);
				ds_list.setColumn(ds_list.rowposition,"팀명",rtn[12]);
				ds_list.setColumn(ds_list.rowposition,"재직구분명",rtn[22]);
		//		ds_list.setColumn(ds_list.rowposition,"전화번호",rtn[17]);
				var sBirth = rtn[18].substring(0,6);
				ds_list.setColumn(ds_list.rowposition,"생년월일",sBirth);
			}
			
}


/**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
 
 
	var insuType = comSys.transNullToEmpty(div_search.cbo_type01.value);
	
	var sOrg = "";
	
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
 
	if(fv_TabGbn == 0){ //심사신청
		if(e.col == 22 && gv_IsGridCheckAll == 0){
			for(var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "심사상태", "S01");
			}
		} else if(e.col == 22 && gv_IsGridCheckAll == 1){
			for(var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "심사상태", "S02");
			}
		}
	}
	
	else if(fv_TabGbn == 1){ //청약승인
		if(e.col == 28 && gv_IsGridCheckAll==1){
			for(var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "심사상태", "S01");
			}
			
		} else if(e.col == 28 && gv_IsGridCheckAll == 0){
			for(var i=0; i<dsObj.getRowCount(); i++) {
					dsObj.setColumn(i, "심사상태", "S02");
			}
			
		} else if((e.col == 26) && gv_IsGridCheckAll==0){
			for(var i=0; i<dsObj.getRowCount(); i++) {
				sOrg = ds_confirm.getColumn(i,"org_보험");
				dsObj.setColumn(i, "보험상태", sOrg);
			}
		} else if((e.col == 26) && gv_IsGridCheckAll == 1){
			for(var i=0; i<dsObj.getRowCount(); i++) {
				sOrg = ds_confirm.getColumn(i,"보험상태");
				
				if(sOrg != "IS8702"){
					dsObj.setColumn(i, "보험상태",insuType);
				} 
			}
		}	
		
	}
	
	
	
}
 
 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	 upObj.clearData();
	//upObj.deleteAll();
    
	Div00.visible = true;
    
    Div00.Grid00.redraw(false);
	ds_se_upload.enableevent = false;
	
	
	//ds_se_upload.updatecontrol = false;
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    //this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    
    //if(upObj.rowcount > 0) {
	//	fn_excelMatching();
	//}
    
	Div00.Grid00.redraw(true);	 
	ds_se_upload.enableevent = true;
	
    //this.setWaitCursor(false, true);
    
     
    Div00.sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
}


/**
 * 엑셀 매칭
 */
function fn_excelMatching(){

	var sNo_Emp = '';
	
	Div00.visible = true;
	
	for (var i=0; i<ds_se_sample.getRowCount(); i++) {
	
	   // sNo_Emp = comSys.transNullToEmpty(ds_receive.getColumn(i,"사원코드"));
		
		//if(!Base.isEmpty(sNo_Emp)){

			ds_receive.setRowType(i,Dataset.ROWTYPE_INSERT);
			
		//	ds_excel.filter( "사원코드 == '" + ds_receive.getColumn(i,"사원코드") + "'" );
			 
			ds_se_upload.setColumn(i,"신청일자",        ds_se_sample.getColumn(0,"신청일자"));
			ds_se_upload.setColumn(i,"사원코드",        ds_se_sample.getColumn(0,"사원코드"));
			ds_se_upload.setColumn(i,"사원명",          ds_se_sample.getColumn(0,"사원명"));
			ds_se_upload.setColumn(i,"가입방식",        ds_se_sample.getColumn(0,"가입방식"));
			ds_se_upload.setColumn(i,"신청금액",    ds_se_sample.getColumn(0,"신청금액"));
			ds_se_upload.setColumn(i,"보험시작일",      ds_se_sample.getColumn(0,"보험시작일"));
			ds_se_upload.setColumn(i,"보험종료일",      ds_se_sample.getColumn(0,"보험종료일")); 
			ds_se_upload.setColumn(i,"심사상태","S02"); 
                             
			                   
		//}
	}
}

 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
    fn_SawonData();
    
	fnc_exUpload(ds_se_upload);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(grd_list00, "보증보험_양식", "가나다", true);
}


/**
 * 탭별 그리드내 사번찾기 버튼클릭시 
 */
  function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	var ds = ds_list;
	var nRowType = ds.getRowType(ds.rowposition);
	var Tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var nFileNM = ds_list.getColumn(ds_list.rowposition, "첨부파일명");
	if(Tooltip == "사원찾기" && nRowType == 2){
		fnc_grd_btn_click();
	}
	if(Tooltip == "가입완료" && nRowType <> 2){
		var sState =  ds.getColumn( ds.rowposition, "심사상태");
		var sYN =  ds.getColumn( ds.rowposition, "가입가능여부");
		var sReason =  ds.getColumn( ds.rowposition, "사유");
		var sGbn =  ds.getColumn( ds.rowposition, "가입구분");
		if(sState == 'S01'){
			if(comSys.transNullToEmpty(sYN) == ''){
				alert("심사를 위해서 가입가능여부 체크가 필요합니다.");
				return;
			}
			if(comSys.transNullToEmpty(sReason) == ''){
				alert("심사를 위해서 사유 입력이 필요합니다.");
				return;
			}
			
			if(comSys.showMsg("심사완료처리 하시겠습니까? 그리드 변경사항이 바로 저장됩니다.","Q")){
				var sInds = "ds_input=ds_list:U";	
				ds.setColumn(ds.rowposition, "심사상태",'S02');
				fsp_clear();
				fsp_addSave(
					  "10.metlife/insaorg:FPSuretyInsurance_IU2"	// insert
					, "10.metlife/insaorg:FPSuretyInsurance_IU2"	// update
					, "" // delete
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
					,""	//"TABINDEX="+fv_TabGbn	// args 
					,"fn_afterSave"
					,false
				);
			}
		} //s01
		else if (sState == 'S02'){
			
			//가입완료를 위한 팝업
			
				/*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
	             
	        if (sGbn=='S06' || sGbn=='S05'){
				var PopId = "FPSuretyInsurance_p02.xfdl";
				var oArgs = {pv_sNum:ds_list.getColumn(ds_list.rowposition,"일련번호")};
	        } 
	        else {
				var PopId = "FPSuretyInsurance_p01.xfdl";
				var oArgs = {pv_sNum:ds_list.getColumn(ds_list.rowposition,"일련번호"),
				pv_sCd:ds_list.getColumn(ds_list.rowposition,"사원코드")};
	        }
			var rtn = comSys.openPopup("Insaorg::"+PopId, PopId, oArgs);	
			if(!Base.isEmpty(rtn))
			{
				
			}
		
		} //s02
	} //Tooltip == "가입완료"
	if(Tooltip == "파일오픈"){
		
		if(Base.isEmpty(nFileNM)){
			return;
		}
		system.execBrowser(FV_DOCU_ROOT+"FILE/Insa/fpsurety/" + nFileNM);	
	} // tooltip == 파일첨부
	
	if(Tooltip == "파일첨부"){
		fnc_fileUpload();
	} // tooltip == 파일첨부
	if(Tooltip == "파일다운"){
		fn_fileDownload("file");
	} // tooltip == 파일다운
	
	if(Tooltip == "미환수금액찾기"){
// 		var nGridTop = Tab00.position2.top
// 		var nTop = e.clientY + parseInt(nGridTop);
// 		trace( nTop )
// 		Div01.position2 = "absolute r:0 w:358 t:"+nTop  +" h:40"
// 		Div01.visible = true;
		var sNum = ds_list2.getColumn(ds_list2.rowposition,"직상점포코드");
		var sSawonCd = ds_list2.getColumn(ds_list2.rowposition,"사원코드");
		//trace( sSawonCd )
		var PopId = "FPSuretyInsurance_p04.xfdl";
		var oArgs = {pv_sNum:sNum,pv_sSawonCd:sSawonCd};
		//trace(sSawonCd + " "+ sNum);
		var rtn = comSys.openPopup("Insaorg::"+PopId, PopId, oArgs);	
		if(!Base.isEmpty(rtn))
		{
			ds_list2.setColumn(ds_list2.rowposition, "보증보험_발생년월", rtn[0]);
			ds_list2.setColumn(ds_list2.rowposition, "보증보험_최종년월", rtn[1]);
			ds_list2.setColumn(ds_list2.rowposition, "보증보험_미환수금액", rtn[2]);
		}
		
	} // 미환수금액찾기
	
	if(Tooltip == "파일삭제"){
		var nRow	= ds_list.rowposition;
		ds
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg(" 첨부 파일을 삭제하시겠습니까?\n\n ※삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/Insa/fpsurety&FILE=" + nFileNM
					, "" //in
					, "out_ds=output" //out
					, "in_var2=2" //트랜잭션을 위한 인자값
					, "fn_callback_fileDel2" //결과 돌려줄 함수이름
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
	
	}
	
}

/*
   파일다운로드 
*/
function fn_fileDownload(oArgs) {
 
	
	var fileNm = ds_list.getColumn(ds_list.rowposition, "첨부파일명");
	var fileURL = ds_list.getColumn(ds_list.rowposition, "첨부파일경로");
	
	if(Base.isEmpty(fileNm)) {
		comSys.showMsg("첨부된 파일이 없습니다.","I");
		return;
	}
   
	fv_fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
	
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
            
			
	
			sFilePath = fv_fileDownloadPath;
			//trace("sFilePath==>"+sFilePath);
			vFile_down.open(sFilePath , VirtualFile.openWrite );
			/*strUrl = "http://121.78.144.56:4050/fsp/FileService/board_filedownload.jsp?cmpNam="+gv_DB+"&Bid="+boardID+"&file="+fileNm;*/
			  strUrl = "FSPService::FILE/FPDocufileDownload.jsp?cmpNam="+gv_DB+"&fileurl=Insa/fpsurety"+"&file="+fileNm;  
		
			 
			 var rtn = HttpObject00.download(strUrl,vFile_down,false); 		 
			 vFile_down.close();
			 
			 if(!rtn){
				 alert("다운로드중 오류 발생");
				 trace(strUrl);
				 return false;
			 }
			 
			
			comSys.showMsg("I0124","I");

		}
		
	}
}
// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	this.setWaitCursor(false);
	
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_list.setColumn(nRow,	"첨부파일명"	,	e.errormsg);
		ds_list.setColumn(nRow,	"첨부파일경로",	FV_DOCU_ROOT+"FILE/Insa/fpsurety/" + e.errormsg);
	} else if (e.errorcode == 0) {
		
	
	}else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");

	} 
}

// 첨부파일 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;
	var sInds = "ds_input=ds_list:U";	
	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(nRow,	"첨부파일명", "");
		ds_list.setColumn(nRow,	"첨부파일경로", "");
		
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "10.metlife/insaorg:FPSuretyInsurance_File_D"	// update
			, "" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0		// key 증가 값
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
			,"TABINDEX="+fv_TabGbn	//"TABINDEX="+fv_TabGbn	// args 
			,"fn_afterSave"
			,false
		);
	}
}

function fnc_fileUpload(){
	var fopendlg = new FileDialog;
	var objFileList	= fopendlg.open("File Upload", FileDialog.LOAD);
	
	var fileName = objFileList.filename;
	var filePath= objFileList.fullpath;
	
	// 파일 첨부를 취소한 경우
	if(Base.isEmpty(objFileList)) {
		return;
	}
	
	if(!Base.isEmpty(fileName)) {
		var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
		
		try {
			if(vFile_up) { //파일이 서버에 올라감
				this.setWaitCursor(true);
				var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/Insa/fpsurety&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
				comSys.showMsg("첨부파일을 올린 후 '저장'을 꼭 하시기 바랍니다.", "I");
			}
		} catch(ex) {
			this.setWaitCursor(false);
			trace("첨부파일 업로드 오류");
		}
	}

}


/**
 * 전체선택시
 */
function Tab00_tabpage1_exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 22) {
		gf_SetGridCheckAll(obj, e);
	} 
}

function Tab00_tabpage2_exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
 
	var sData = div_search.cbo_type01.value; //보험상태
 
	if(e.col == 26 &&  sData==''){
		
		alert("일괄처리할 보험상태를 먼저 선택하세요!");
		 
		Tab00.tabpage2.exGrid01.UseAllCheck = "false"; //전체체크 해제..
 
		return ;
	
	}else{
		 
		Tab00.tabpage2.exGrid01.UseAllCheck = "true";
	}

	if (e.col == 2 || e.col == 27 ) {
		gf_SetGridCheckAll(obj, e);
	}
}

/**
 * 개별선택시
 */
function ds_receive_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{	
	if(e.columnid == "CK_심사"){
		
		var sCK = ds_receive.getColumn(ds_receive.rowposition,"CK_심사");
		var sGbn;

		switch(sCK){
			case "1" :
				sGbn = "S02";
				break;
			case "0" :
				sGbn = "S01";
				break;
		}
			ds_receive.setColumn(ds_receive.rowposition,"심사상태",sGbn);
	}
	
	var sYN = ds_receive.getColumn(e.row,"가입방식");
	
	if(e.columnid == "보험시작일" && sYN == 'A'){
		var sDate = fn_autoDateSetting(e.newvalue,2);
		
		ds_receive.setColumn(ds_receive.rowposition,"보험종료일",sDate);
	}else if(e.columnid == "계약시작일" && sYN == 'A'){
		var sDate =  fn_autoDateSetting(e.newvalue,1);
		ds_receive.setColumn(ds_receive.rowposition,"계약종료일",sDate);
	}
	
}

/**
 * 이행보증 등록시 보험종료일, 계약종료일 자동 셋팅
 */
function fn_autoDateSetting(sDate,afterYear){

	var nYear = parseInt(sDate.substr(0, 4));
    var nMonth = parseInt(sDate.substr(4, 2));
    var nDate = parseInt(sDate.substr(6, 2)); 
    
	var objDate2 = new Date(nYear,nMonth-1,nDate-1);
		objDate2.addYear(afterYear);
	var date = objDate2.toFormatString("%Y%m%d");
	
	return date;
}

/**
 * 보험시작일, 계약시작일 입력 전 가입방식 먼저 입력
 */
function ds_receive_cancolumnchange(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "보험시작일" || e.columnid == "계약시작일"){
		var sDate = ds_receive.getColumn(e.row,"가입방식");
		
		if(Base.isEmpty(sDate)){
			alert("가입방식을 선택하세요");
			
			return false; 
		}
	}
}

function ds_confirm_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
 
	if(e.columnid == "CK_심사"){
		var sCK = ds_confirm.getColumn(ds_confirm.rowposition,"CK_심사");
		var sGbn;

		switch(sCK){
			case "0" :
				sGbn = "S02";
				break;
			case "1" :
				sGbn = "S01";
				break;
		}
		
			ds_confirm.setColumn(ds_confirm.rowposition,"심사상태",sGbn);
	}

	else if(e.columnid == "CK_보험"){
		var sCK = ds_confirm.getColumn(ds_confirm.rowposition,"CK_보험");
		var insuType = comSys.transNullToEmpty(div_search.cbo_type01.value);
		var sGbn;
 
		switch(sCK){
			case "1" :
				sGbn = comSys.transNullToEmpty(div_search.cbo_type01.value);
				break;
			case "0" :
				sGbn = ds_confirm.getColumn(ds_confirm.rowposition,"org_보험");
				break;
		}
			ds_confirm.setColumn(ds_confirm.rowposition,"보험상태",sGbn);
	}
	
	else if(e.columnid == "청구여부" && ds_confirm.getColumn(ds_confirm.rowposition,"청구여부") == 1){
		// 오늘날짜 가져오기
	var objDate = new Date();
		
		var sDate = objDate.toFormatString("%Y%m%d");
	
		ds_confirm.setColumn(ds_confirm.rowposition,"최종청구일자",sDate);
	
	}else if(e.columnid == "청구여부" && ds_confirm.getColumn(ds_confirm.rowposition,"청구여부") == 0){
	
		ds_confirm.setColumn(ds_confirm.rowposition,"최종청구일자","");
	}
	
	
}

/**
 * 보험상태 미선택시 제어..
 */
function ds_confirm_cancolumnchange(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "CK_보험"){
		var insuType = comSys.transNullToEmpty(div_search.cbo_type01.value);
 
		if(Base.isEmpty(insuType)){
			alert("일괄처리할 보험상태를 먼저 선택하세요!");
			return false;
		}
	}
	 
}

/**
 * 송금월 체크
 */
function div_search_chk_Target00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	var sCK = div_search.chk_Target00.value;
	
	switch(sCK){
		case "T":
		//	div_search.cp_monthCal00.visible = "true";
			break;
		case "F":
			//div_search.cp_monthCal00.visible = "false";
			break;
	}
}

/**
 * 보험청구완료처리
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{

	if(ds_list2.rowcount == 0) return;
	
	var sYn ='';
	var sCount = 0;
	
	for (var i=0; i<ds_list2.getRowCount(); i++) {
		sYn = ds_list2.getColumn(i,"보증보험_청구여부");
		if(sYn == 1){
			sCount = sCount +1;
			
		}
	}
	 
	if(sCount==0){
		alert("보증보험청구 완료할 건이 없습니다.");
		return;
	}
	
 

	//저장하시겠습니까 질의
    if(comSys.showMsg("보증보험청구 완료 처리 하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "10.metlife/insaorg:FPSuretyInsurance_IU2"	// update
			, "" // delete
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
			,"ds_input=ds_list2:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}


/**
 *  탭이동시  
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{

	fv_TabGbn = Tab00.tabindex;   
	switch(fv_TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
		//	div_search.cp_monthCal00.enable = false;
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list2);
			//div_search.cp_monthCal00.enable = true;
			break; 
		}

}



/**
 *  일자조회조건 변경
 */
function div_search_chk_gbn_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
// 	if(obj.value == 'A'){
// 		div_search.sta_riceiveDT.text = "신청일자";
// 	}else{
// 		div_search.sta_riceiveDT.text = "계약일자";
// 	}
}


 /**
 * 주민번호 뒷자리 보기 닫기
 */
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	 
	if(obj.value == "A"){
	
		switch(fv_TabGbn){
		case "0":
			Tab00.tabpage1.exGrid00.setCellProperty( "body", 9, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break;
		case "1":
			Tab00.tabpage2.exGrid01.setCellProperty( "body", 9, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break; 
		case "2":
			Tab00.tabpage3.exGrid00.setCellProperty( "body", 7, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break; 
		case "3":
			Tab00.tabpage4.exGrid00.setCellProperty( "body", 9, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break; 
		case "4":
			Tab00.tabpage5.exGrid00.setCellProperty( "body", 7, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break; 
		}
	
	}else if(obj.value == "B"){
		
		switch(fv_TabGbn){
		case "0":
			Tab00.tabpage1.exGrid00.setCellProperty( "body", 9, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break;
		case "1":
			Tab00.tabpage2.exGrid01.setCellProperty( "body", 9, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break; 
		case "2":
			Tab00.tabpage3.exGrid00.setCellProperty( "body", 7, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break; 
		case "3":
			Tab00.tabpage4.exGrid00.setCellProperty( "body", 9, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break; 
		case "4":
			Tab00.tabpage5.exGrid00.setCellProperty( "body", 7, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break; 	
		}
	
	}

}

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
	if (tabGbn == 4){
	    GridNam = Tab00.tabpage5.exGrid00;
	}
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
// 			nDataset.setColumn(0, nSawonCD, rtn[0]);
// 			nDataset.setColumn(0, nSawonNM, rtn[1]);
			div_search.edt_sawon_cd.value= rtn[0];
			div_search.edt_sawon_nm.value= rtn[1];
		}
    } else {
// 		nDataset.setColumn(0, nSawonCD, "");
// 		nDataset.setColumn(0, nSawonNM, "");

			div_search.edt_sawon_cd.value= "";
			div_search.edt_sawon_nm.value= "";
    }
}
function Tab00_tabpage2_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	
}

function div_search_btn03_onclick(obj:Button,  e:ClickEventInfo)
{
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn != 1){
	    
	    alert(" 청약승인탭에서 조회가능합니다.");
		return;
		
	}
	else 
	    //fn_search_req();
}

function fn_search_req()  // 보증보험 청구대상자 조회...
{

	var sOutds;
 
	
	var sDate = div_search.cp_monthCal00.getData(); 
   
    var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
    if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  	 
	 ds_input.setColumn(0,"TABINDEX",'5');
	 ds_input.setColumn(0,"점포코드",sCd_Dept);
	 ds_input.setColumn(0,"청구기준년월",sDate); 
	  
	 
	 switch(fv_TabGbn){ 
		case "1":
			sOutds = "ds_confirm=ds_output";
			break; 
		default:;
		}
		
		
		fsp_clear();
		fsp_addSearch("insaorg:FPSuretyInsurance_01_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutds//+" ds_org=ds_output" // outDs
			,""//+" NO_EMP="+empNo+" DOC_TYPE="+gbnType	// args 
			,"fn_afterSearch"
			,true
			);
		
		
		
}

function Div00_btn00_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=false;
}

function Div00_btn03_onclick(obj:Button,  e:ClickEventInfo)
{
	 
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		
		fsp_clear();
		fsp_addMulti("insaorg:FPSuretyInsurance_upload");
		// 서버 호출 
				
		fsp_callService(
			""
			,""
			,"ds_input=ds_se_upload" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave2"
			,false
		);
	}
	
	
}

function fn_afterSave2(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
		//ds_receive.updatecontrol = true;
		
        comSys.showMsg("I0004","I");
        
        ds_se_upload.clearData();
        Div00.visible=false;
        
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
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}

}

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
		
		if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT && e.columnid == "가입방식"){
		
			ds_list.setColumn(ds_list.rowposition,'계약시작일',""); 
			ds_list.setColumn(ds_list.rowposition,'계약종료일',""); 
			ds_list.setColumn(ds_list.rowposition,'갱신일자',""); 
		}
		
		if (e.columnid == '계약시작일'){
		
			var sDate = new String(e.newvalue);
			var After3Years = Base.date.addMonth(sDate, 36);
			var After3Years_2 = Base.date.addDate(After3Years,-1);
			var After4Years = Base.date.addMonth (sDate, 48);
			var After4Years_2 = Base.date.addDate (After4Years,-1);
			if(obj.getColumn(obj.rowposition,"가입방식")=='B'){ //약속어음이면
// 				
// 				ds_list.setColumn(ds_list.rowposition,'보험종료일',After4Years_2); //보험종료일(갱신일-1)
// 				ds_list.setColumn(ds_list.rowposition,'보험시작일',e.newvalue); //계약시작일
				//2021.03.18 백지수 과장 요청: 약속어음만 날짜 자동 셋팅.
				ds_list.setColumn(ds_list.rowposition,'계약종료일',After3Years_2); //계약종료일(갱신일-1)
				ds_list.setColumn(ds_list.rowposition,'갱신일자',After3Years); //갱신일자
				
			}
// 			ds_list.setColumn(ds_list.rowposition,'계약종료일',After3Years_2); //계약종료일(갱신일-1)
// 			ds_list.setColumn(ds_list.rowposition,'갱신일자',After3Years); //갱신일자
		}
}

function div_search_edt_sawon_nm_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	
}
