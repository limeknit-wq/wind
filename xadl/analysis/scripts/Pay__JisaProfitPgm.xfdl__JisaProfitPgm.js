// /********************************************************************************
//  * Name			: FPSuretyInsurance.xfdl
//  * Title			: FP입보신청승인
//  * Desc			: FP입보신청승인
//  * 작성자		: S.H.J
//  * 작성일		: 2016.03.31
//  * 변경사항		:
  
//  
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 2;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('지점');
var fv_NM_DEPT =    comSys.getUserInfo('지점명');
var fv_NO_EMP      = gv_userId;					// comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  = gv_userName;				// comSys.getUserInfo("NM_KORNAME");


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
	
	//엑셀매칭에 필요한 정보 조회
	//fn_SawonData();
	
	//밸리데이션 설정
	//Tab00.tabpage1.exGrid00.valid = "사원코드|required^주민번호|required^가입방식|required^신청가입금액|required^보험시작일|required^보험종료일|required^계약시작일|required^계약종료일|required^신용조회동의여부|required";
    
    //공통코드 설정
// 	var param = [
// 			  {code:"IS86", dsName:"ds_IS86",selecttype:"A",targetObj:div_search.cbo_type}
// 			 ,{code:"IS85", dsName:"ds_IS85",selecttype:"A",targetObj:div_search.cbo_type00}
// 			 ,{code:"IS87", dsName:"ds_IS87",selecttype:"A",targetObj:div_search.cbo_type01} 
// 			 
// 			 ,{code:"IS85", dsName:"ds_IS85_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입방식",edit:"false"}
// 			 ,{code:"IS85", dsName:"ds_IS85_3",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"가입방식",edit:"false"}
// 			 ,{code:"IS85", dsName:"ds_IS85_4",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"가입방식",edit:"false"}
// 			 ,{code:"IS85", dsName:"ds_IS85_5",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"가입방식",edit:"false"}
// 			 ,{code:"IS85", dsName:"ds_IS85_6",targetObj:Tab00.tabpage5.exGrid00,bindcolumn:"가입방식",edit:"false"}
// 			 
// 			 ,{code:"IS98", dsName:"ds_IS98",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"신용조회동의여부",edit:"false"}
// 			 ,{code:"IS98", dsName:"ds_IS98_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"가입가능여부",edit:"false"}
// 			 
// 			 ,{code:"IS86", dsName:"ds_IS86_2",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"심사상태",edit:"false"}
// 			 ,{code:"IS86", dsName:"ds_IS86_3",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"심사상태",edit:"false"}
// 			 
// 			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험상태",edit:"false"}
// 			 
// 			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험상태",edit:"false"}

			// ,{code:"IS10", dsName:"ds_IS10",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"직책",edit:"false"}
			// ,{code:"IS10", dsName:"ds_IS10_1",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"직책",edit:"false"}
			// ,{code:"IS10", dsName:"ds_IS10_2",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"직책",edit:"false"}
				 
		//];
		
	//공통코드 가져오기
	//gfn_comCode(param);	
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	
	//div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
	
	//Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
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

	 fn_search_ALL('S');
		
		
}

/**
 * 저장 호출
 */
function fn_save()
{	
	var sDsGbn = "";
	var sInds =""; 
	var sFspNam_u = "";
	var sFspNam_d = "";
	var TabGbn = Tab00.tabindex;
	 
	 switch(TabGbn){
		case "0":
			sDsGbn = comSys.isDsUpdateChk(ds_susu);
			sInds = "ds_input=ds_susu:U";	
			sFspNam_u = "pay:JisaProfitPgm_u_01"
			sFspNam_d = "pay:JisaProfitPgm_d_01"
			break;
		case "1":
			sDsGbn = comSys.isDsUpdateChk(ds_promot);
			sInds = "ds_input=ds_promot:U";
			sFspNam_u = "pay:JisaProfitPgm_u_02"
			sFspNam_d = "pay:JisaProfitPgm_d_02"
			break; 
		case "2":
			sDsGbn = comSys.isDsUpdateChk(ds_profit);
			sInds = "ds_input=ds_profit:U"; 
			sFspNam_u = "pay:JisaProfitPgm_u_03"
			sFspNam_d = "pay:JisaProfitPgm_d_03"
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
   if(TabGbn == '0'){
	if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
	}
  

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, sFspNam_u	// update
			, sFspNam_d // delete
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
			,"TABINDEX="+TabGbn	// args 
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
		nRow = ds_receive.addRow();
		ds_receive.setColumn(nRow,"신청일자",sDate);
		ds_receive.setColumn(nRow,"보험료",0);
		ds_receive.setColumn(nRow,"가입가능금액",0);
		ds_receive.setColumn(nRow,"가입금액",0);
		ds_receive.setColumn(nRow,"심사상태","S01");
		ds_receive.setColumn(nRow,"송금상태","0");
		ds_receive.setColumn(nRow,"CK_심사","0");
		ds_receive.setColumn(nRow,"송금월",'');
		
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	
	if(TabGbn == 0){
	ds_receive.enableevent = false;
	ds_receive.deleteRow(ds_receive.rowposition);
	ds_receive.enableevent = true;
	}
	else if(TabGbn == 3){
	
	ds_tab04.enableevent = false;
	ds_tab04.deleteRow(ds_tab04.rowposition);
	ds_tab04.enableevent = true;
	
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

	var TabGbn	= Tab00.tabindex;   
	var sGrid	= "";
	
	switch(TabGbn){
		case "0":
			sGrid = Tab00.tabpage1.exGrid00;

			break;
		case "1":
			sGrid = Tab00.tabpage2.exGrid00;
			break; 
		case "2":
			sGrid = Tab00.tabpage3.exGrid00;
			break; 
		case "3":
			sGrid = Tab00.tabpage4.exGrid00;
			break; 
		}


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(sGrid, "","Sheet1",false);   
   }

}


function fnc_autoCalc(){
   Tab00.tabpage1.exGrid00.enableredraw= false;
        //ds_Master.clearData();
        //ds_Master.enableevent = false;
        //g_select = true;
        
        var idx = 0; 
        var sJisaYul =  comSys.transZeroToEmpty(Tab00.tabpage1.Edit00.value)  * 0.01;   // 지사지급율 
		var sJijumYul = comSys.transZeroToEmpty(Tab00.tabpage1.Edit01.value);  // 지점공제율 
			
        var BonsaAmt   = 0; // 본사수령수수료
        var JisaRecAmt = 0; // 지사수령수수료
        var JisaCarAmt = 0; // 지사자동차수수료
        var JisaTotAmt = 0; // 지사소계
        var JijumYul   = 0; // 지점공제율
        var JijumGongAmt=0; // 지점공제액
        var JijumBasAmt =0; // 지점기본공제액
        var JijumTotAmt =0; // 지점공제소계
        var JijumPayAmt =0; // 지점지급액
        var EtcAmt      =0; // 기타경비1
        var EtcAmtAdd   =0; // 추가경비1-수기
        var AfterTaxAmt =0; // 세후금액
        var EtcAmt2_bon =0; // 기타경비2
        var EtcAmt2Add  =0; // 추가경비2-수기 
        var EtcAmt2_im  =0; //  임차
        var FinalPayAmt =0; // 최종지급수수료                            

        for (var i = 0; i < ds_susu.rowcount; i++)
        {
          // 지사소계 ----------
           JisaRecAmt = Math.floor(ds_susu.getColumn(i,"본사수령수수료") * sJisaYul);
           ds_susu.setColumn(i,"지사수령수수료",JisaRecAmt);
           JisaCarAmt = ds_susu.getColumn(i,"지사자동차수수료");
           JisaTotAmt = JisaRecAmt + JisaCarAmt
           ds_susu.setColumn(i,"지사소계",JisaTotAmt);
           
          // 지점공제소계 => 지점지급액 ------------- 
           JijumYul     = ds_susu.getColumn(i,"지점공제율") * 0.01;
           JijumGongAmt = Math.floor(JisaTotAmt * JijumYul);
           ds_susu.setColumn(i,"지점공제액",JijumGongAmt);
           JijumBasAmt = ds_susu.getColumn(i,"지점기본공제액");
           JijumTotAmt = JijumGongAmt + JijumBasAmt;
           ds_susu.setColumn(i,"지점공제소계",JijumTotAmt);
           JijumPayAmt = JisaTotAmt - JijumTotAmt;
           ds_susu.setColumn(i,"지점지급액",JijumPayAmt);
           
          //  기타경비1 - 최종지급수수료
           EtcAmt = ds_susu.getColumn(i,"기타경비1");
           EtcAmtAdd = ds_susu.getColumn(i,"추가경비1");
           AfterTaxAmt = JijumPayAmt - EtcAmt - EtcAmtAdd; // 세후금액
           ds_susu.setColumn(i,"세후금액",AfterTaxAmt);
           EtcAmt2_bon = ds_susu.getColumn(i,"기타경비2");
           EtcAmt2Add  = ds_susu.getColumn(i,"추가경비2");
           //EtcAmt2_im  = ds_susu.getColumn(i,"임차");
           FinalPayAmt = AfterTaxAmt - EtcAmt2_bon - EtcAmt2Add;
           ds_susu.setColumn(i,"최종지급수수료",FinalPayAmt);
        }
   Tab00.tabpage1.exGrid00.enableredraw= true;         
}

// 2.시책부분 자동계산
function fnc_autoCalc_tab2(){
        Tab00.tabpage2.exGrid00.enableredraw= false;         
        var idx = 0; 
        var sJisaYul =  comSys.transZeroToEmpty(Tab00.tabpage2.Edit00.value)* 0.01; // 0.975   // 지사지급율 
		var sJijumYul = comSys.transZeroToEmpty(Tab00.tabpage2.Edit01.value)* 0.01; // 0.95 지점지급율 
			
        var SiTotAmt   = 0; // 1.시책총금액
        var JisaSiAmt  = 0; // 2.지사시상
        var JisaTotAmt = 0; // 3.지사수령액
        
        var JijumYul   = 0; // 4.지점지급율        
        var JijumAmt   = 0; // 5.지점수령액
        
        var LocalSiAmt = 0;  // 6.지역시상
        var FpSiAmt    = 0;  // 7.fp시상
        
        var JijumTotAmt = 0; // 8.지점지급총액
        var PrePayAmt   = 0; // 9.기지급액
        var FinalPayAmt = 0; // 10.최종지급액                        

        for (var i = 0; i < ds_promot.rowcount; i++)
        {
          // 지사소계 ----------
           SiTotAmt = ds_promot.getColumn(i,"시책총금액"); 
           JisaSiAmt = ds_promot.getColumn(i,"지사시상");
           
           // 3.지사수령액 (자동계산,필드수정불가)   
           if (JisaSiAmt > 0 ){    
             JisaTotAmt = Math.floor(JisaSiAmt * sJisaYul);     
             ds_promot.setColumn(i,"지사수령액",JisaTotAmt);
           } else {
             JisaTotAmt = 0;
           }  
           
           //5.지점수령액(자동계산, 필드수정불가)
           JijumYul = ds_promot.getColumn(i,"지점지급율")*0.01; 
           if (JisaTotAmt > 0 ){
             JijumAmt = Math.floor(JisaTotAmt * JijumYul);
             ds_promot.setColumn(i,"지점수령액",JijumAmt);
           } else {
             JijumAmt = 0;
           }  
           
           LocalSiAmt = ds_promot.getColumn(i,"지역시상");
           FpSiAmt    = ds_promot.getColumn(i,"FP시상");
           // 8.지점지급총액 (자동계산,필드수정불가)
           JijumTotAmt = JijumAmt + LocalSiAmt + FpSiAmt;       
           ds_promot.setColumn(i,"지점지급총액",JijumTotAmt);            
           
           // 10.세후지급액
           //AfterTaxAmt = Math.floor(JijumTotAmt - (JijumTotAmt * 0.033));
           //ds_promot.setColumn(i,"세후지급액",AfterTaxAmt);
           // 9.기지급액 
           PrePayAmt = ds_promot.getColumn(i,"기지급액");
           // 12.최종지급액             
           FinalPayAmt = JijumTotAmt - PrePayAmt;
           ds_promot.setColumn(i,"최종지급액",FinalPayAmt);
        }
   Tab00.tabpage2.exGrid00.enableredraw= true;         
}


// 3.손익부분 자동계산
function fnc_autoCalc_tab3(){

        Tab00.tabpage3.exGrid00.enableredraw= false;         
        var idx = 0; 
       // var sJisaYul =  comSys.transZeroToEmpty(Tab00.tabpage2.Edit00.value)* 0.01; // 0.975   // 지사지급율 
		//var sJijumYul = comSys.transZeroToEmpty(Tab00.tabpage2.Edit01.value); // 0.05 지점지급율 
			 
        var TotInAmt    =0;  // 5.수입총액 
        var FpPayAmt    =0;  // 6.FP수수료
        var FpSiAmt     =0;  // 7.FP시책수수료
        var FpCarAmt    =0;  // 8.FP자동차
        var EtcAmt1     =0;  // 9.기타경비1
        var TotPayAmt   =0;  //10.지급총계
        var JijumProAmt =0;  //11.지점1차수익
        var AfterTaxAmt =0;  //12.세후지급액
        var EtcAmt2     =0;  //13.기타경비2
        var FinalPayAmt =0;  //14.최종수익
        
        for (var i = 0; i < ds_profit.rowcount; i++)
        {
           // 5.수입총액
           TotInAmt = ds_profit.getColumn(i,"수입총액");
           // 6.FP수수료
           FpPayAmt = ds_profit.getColumn(i,"fp수수료");
           // 7.fp시책수수료
           FpSiAmt = ds_profit.getColumn(i,"fp시책수수료");
           // 8.fp자동차
           FpCarAmt = ds_profit.getColumn(i,"fp자동차");
           // 9.기타경비1
           EtcAmt1 = ds_profit.getColumn(i,"기타경비1");
           // 10.지급총계
           TotPayAmt = FpPayAmt + FpSiAmt + FpCarAmt + EtcAmt1;
           ds_profit.setColumn(i,"지급총계",TotPayAmt);
           // 11.지점1차수익
           JijumProAmt = TotInAmt - TotPayAmt;
           ds_profit.setColumn(i,"지점1차수익",JijumProAmt);
           
           // 12.세후지급액 = 10 - (10*3.3)) : ===>> 수수료부분의 세후금액
           // AfterTaxAmt = Math.floor(TotPayAmt - (TotPayAmt * 0.033));
           //ds_promot.setColumn(i,"세후지급액",AfterTaxAmt);
           AfterTaxAmt = ds_profit.getColumn(i,"세후지급액");
           
           //13.기타경비2
           EtcAmt2 = ds_profit.getColumn(i,"기타경비2");
           //14.최종수익
           FinalPayAmt =  AfterTaxAmt - EtcAmt2;
           ds_profit.setColumn(i,"최종수익",FinalPayAmt);
        }
   Tab00.tabpage3.exGrid00.enableredraw= true;         
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
  var TabGbn = Tab00.tabindex;   
	switch(TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_susu); 
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_promot);
			break; 
		case "2":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_profit);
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
		ds_susu.updatecontrol = true;
		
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
				ds_receive.setColumn(ds_receive.rowposition,"사원코드",rtn[0]);
				ds_receive.setColumn(ds_receive.rowposition,"사원명",rtn[1]);
				ds_receive.setColumn(ds_receive.rowposition,"직책",rtn[13]);
				ds_receive.setColumn(ds_receive.rowposition,"소속지점코드",rtn[9]);
				ds_receive.setColumn(ds_receive.rowposition,"점포명",rtn[10]);
				ds_receive.setColumn(ds_receive.rowposition,"주민번호",rtn[18]);
			}
			
}


/**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{

	var TabGbn = Tab00.tabindex;   

	var insuType = comSys.transNullToEmpty(div_search.cbo_type01.value);
	
	var sOrg = "";
	
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
// 	
// 	switch(TabGbn){
// 		case "0":
// 			obj.setCellProperty( "Head", e.col-1, "expr", gv_IsGridCheckAll);
// 			break;
// 		case "1":
// 			obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);
// 			break; 
// 		}
	
	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	
	if(e.col == 25 && gv_IsGridCheckAll==0 && TabGbn == 0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "심사상태", "S01");
		}
		
	}
	
	if(e.col == 25 && gv_IsGridCheckAll == 1 && TabGbn == 0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "심사상태", "S02");
		}
		
	}
	
	if(e.col == 24 && gv_IsGridCheckAll==1 && TabGbn == 1){
		
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "심사상태", "S01");
		}
		
	}
	
	if(e.col == 24 && gv_IsGridCheckAll == 0 && TabGbn == 1){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "심사상태", "S02");
		}
		
	}
	
	if((e.col == 22) && gv_IsGridCheckAll==0){
		
		for (var i=0; i<dsObj.getRowCount(); i++) {
		sOrg = ds_confirm.getColumn(i,"org_보험");
		dsObj.setColumn(i, "보험상태", sOrg);
		}
	
	}
	
	if((e.col == 22) && gv_IsGridCheckAll == 1){
		if(Base.isEmpty(insuType)){
			alert("일괄처리할 보험상태를 선택하지않았습니다.");
			return;
		}
	
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "보험상태",insuType);
		}

	}	
	dsObj.enableevent = true;
		
		
}
 
 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();

	ds_receive.updatecontrol = false;
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
    
    
}


/**
 * 엑셀 매칭
 */
function fn_excelMatching(){

	var sNo_Emp = '';
	
	for (var i=0; i<ds_receive.getRowCount(); i++) {
	
	 sNo_Emp = comSys.transNullToEmpty(ds_receive.getColumn(i,"사원코드"));
		
		if(!Base.isEmpty(sNo_Emp)){

			ds_receive.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			ds_excel.filter( "사원코드 == '" + ds_receive.getColumn(i,"사원코드") + "'" );
			
			ds_receive.setColumn(i,"소속지점코드",ds_excel.getColumn(0,"점포코드"));
			ds_receive.setColumn(i,"점포명",ds_excel.getColumn(0,"점포명"));
			ds_receive.setColumn(i,"직책",ds_excel.getColumn(0,"직책"));
			ds_receive.setColumn(i,"보험료",0);
			ds_receive.setColumn(i,"가입가능금액",0);
			ds_receive.setColumn(i,"가입금액",0);
			ds_receive.setColumn(i,"심사상태","S01");
			ds_receive.setColumn(i,"CK_심사","0"); 
                             
			                   
		}
	}
}

function fn_search_ALL(sGbn)
{

    //지점선택필수
	var aData = div_search.exOrg_dept.getData();
	if(Base.isEmpty(aData[1].code))
		{
            alert(" 지사를 선택하세요 !");
            return;
        }
        
	var sOutds;
  	
	var sDate = div_search.cp_monthCal00.getData();
    var TabGbn = Tab00.tabindex;    
	var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
    if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  	
	 ds_input.setColumn(0,"처리구분",sGbn); // 처리구분...
	 ds_input.setColumn(0,"업적년월",sDate); // TO_DATE 담기
	 ds_input.setColumn(0,"점포코드",sCd_Dept); 
	 ds_input.setColumn(0,"탭구분",TabGbn);  
	 
	 var sJisaYul;
	 var sJijumYul;
	 
	 switch(TabGbn){
		case "0":
			sOutds = "ds_susu=ds_output";   // 수수료
			sJisaYul = comSys.transZeroToEmpty(Tab00.tabpage1.Edit00.value);
			ds_input.setColumn(0,"지사지급율",sJisaYul);
			sJijumYul = comSys.transZeroToEmpty(Tab00.tabpage1.Edit01.value);  
			ds_input.setColumn(0,"지점공제율",sJijumYul);  
			break;
		case "1":
			sOutds = "ds_promot=ds_output";  // 시책
			sJisaYul = comSys.transZeroToEmpty(Tab00.tabpage2.Edit00.value);
			ds_input.setColumn(0,"지사지급율",sJisaYul);
			sJijumYul = comSys.transZeroToEmpty(Tab00.tabpage2.Edit01.value);  
			ds_input.setColumn(0,"지점공제율",sJijumYul);  
			break;
		case "2":
			sOutds = "ds_profit=ds_output";    // 손익부분
			break; 
		default:;
		}
		
		
		fsp_clear();
		fsp_addSearch("pay:JisaProfitPgm_01", false);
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

 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_receive);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(grd_list00, "보증보험_양식", "Sheet1", false);
}


/**
 * 탭별 그리드내 항목별 상세보기... 
 */
function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
   var TabGbn = Tab00.tabindex; 
       
   fnc_getDetail(TabGbn,e.col);
}
function fnc_getDetail(TabGbn,iCol){
    var sFspName='';
    var sDate     = div_search.cp_monthCal00.getData(); // 업적년월 	
	
	var nRowType  = ds_susu.getRowType(ds_susu.rowposition);	
	var sbindDS;
	var sGbn; 
	
	ds_detail1.enableevent=false; 
    ds_detail1.clearData();
    ds_detail1.enableevent=true; 
    
	if(TabGbn == 0) { // 수수료
		switch(iCol){
				case "2" :      // 본사수령수수료 상세내용 
					sGbn = "1_수수료"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail1=ds_output_01";
					break;
				case "12" :
					sGbn = "1_기타경비1"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail1=ds_output_01";
					break;
				case "15" :
					sGbn = "1_기타경비2"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail1=ds_output_01";
					break;
		 } 
	     var sDeptCode = ds_susu.getColumn(ds_susu.rowposition,"지점");	// 지점코드
	}
	if(TabGbn == 1) { // 시책부분 
		switch(iCol){
				case "2" :      // 본사수령수수료 상세내용 
					sGbn = "2_시책총금액"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail2=ds_output_01";
					break;
				case "3" :      // 지사시상 상세내용 
					sGbn = "2_지사시상"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail2=ds_output_01";
					break;
				case "7" :
					sGbn = "2_지역시상"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail2=ds_output_01";
					break;		
				case "8" :
					sGbn = "2_FP시책비"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail2=ds_output_01";
					break;
		 }
		 var sDeptCode = ds_promot.getColumn(ds_promot.rowposition,"지점");	// 지점코드 
	}  
	if(TabGbn == 2) { // 손익부분
		switch(iCol){
		        case "2" :      // 본사수령수수료 상세내용 
					sGbn = "1_수수료"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail3=ds_output_01";
					break;
				case "7" :      // 시책총금액 상세...
					sGbn = "3_FP수수료"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail3=ds_output_01";
					break;
				case "8" :
					sGbn = "3_FP시책수수료"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail3=ds_output_01";
					break;
				case "10" :
					sGbn = "1_기타경비1"; 
					sFspName = "JisaProfitPgm_02s";
					sOutData = "ds_detail3=ds_output_01";
					break;
		 }
		 var sDeptCode = ds_profit.getColumn(ds_profit.rowposition,"지점");	// 지점코드 
	} 
	 ds_in_jisaprofit.setColumn(0,"항목구분",sGbn);  
	 ds_in_jisaprofit.setColumn(0,"업적년월",sDate);
	 ds_in_jisaprofit.setColumn(0,"지점코드",sDeptCode); 
	
	if (sFspName!=''){
		fsp_clear();
		fsp_addSearch("pay:"+sFspName, false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_01=ds_in_jisaprofit"	// inDs
			,sOutData	// outDs
			,""
			,"fn_afterGridClick"
			,true
			);
	 }
	 else { // 데이터셋 초기화
	    if(TabGbn == 0) { // 수수료 
	       ds_detail1.enableevent=false; 
	       ds_detail1.clear;
	       ds_detail1.enableevent=true; 
	       //Tab00.tabpage1.exGrid01.binddataset="ds_detail00"
	    }
	    if(TabGbn == 1) { // 시책
	       ds_detail2.enableevent=false; 
	       ds_detail2.clearData();
	       ds_detail2.enableevent=true; 
	    }
	    if(TabGbn == 2) { // 손익
	       ds_detail3.enableevent=false; 
	       ds_detail3.clearData();
	       ds_detail3.enableevent=true; 
	    }   
	 }
	
 }


function fn_afterGridClick(ErrorCode, ErrorMsg)
{	 
    var TabGbn = Tab00.tabindex;    
    switch(TabGbn){
		case "0":
		    Tab00.tabpage1.exGrid01.binddataset="ds_detail1"
			Tab00.tabpage1.exGrid01.createFormat();  
			break;
		case "1":
			Tab00.tabpage2.exGrid01.binddataset="ds_detail2"
			Tab00.tabpage2.exGrid01.createFormat(); 
			break; 
		case "2":
			Tab00.tabpage3.exGrid01.binddataset="ds_detail3"
			Tab00.tabpage3.exGrid01.createFormat(); 
			break;  
		}

//  
//    
//     
//     
//      exGrid00.setFormatColProperty(1, "size",0); // 순서3 은 안나오게..   
//     
//     //exGrid00.setFormatRowProperty(3,"background", "papayawhip"); 
//     exGrid00.autofittype="col";
//     exGrid00.autosizingtype="col";
//     //ds_list.rowposition=-1;
// 	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
// 	//trace(exGrid00.getCurFormatString());
// 	
// 	 for(var i=0;i<ds_list.colcount;i++){ 
//         exGrid00.setCellProperty("body", i, "align", "right"); 
//      }
}

/**
 * 전체선택시
 */
function Tab00_tabpage1_exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{

	if (e.col == 25) {
		gf_SetGridCheckAll(obj, e);
	}
}

function Tab00_tabpage2_exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 22 || e.col == 24 ) {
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
			
		if(Base.isEmpty(insuType) && sCK == "1"){
			alert("일괄처리할 보험상태를 먼저 선택하세요!");
			return;
		}
	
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
 * 송금월 체크
 */
function div_search_chk_Target00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	var sCK = div_search.chk_Target00.value;
	
	switch(sCK){
		case "T":
			div_search.cp_monthCal00.visible = "true";
			break;
		case "F":
			div_search.cp_monthCal00.visible = "false";
			break;
	}
}
 
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{ 
		   
	  if(comSys.showMsg("지사손익 [시책 부분] 집계를 하시겠습니까?","Q"))
		{
		 fn_search_ALL('I');
		} 
}


/**
 *  탭이동시 버튼 visible 설정
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{

	var TabGbn = Tab00.tabindex;   
	switch(TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_susu);

			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_confirm);
			break; 
		case "2":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_send);
			break; 
		case "3":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab04);
			break; 
		}

}

/**
 *  일자조회조건 변경
 */
function div_search_chk_gbn_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(obj.value == 'A'){
		div_search.sta_riceiveDT.text = "신청일자";
	}else{
		div_search.sta_riceiveDT.text = "계약일자";
	}
}
 
function Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
   
   if(comSys.showMsg("지사손익 [수수료 부분] 집계를 하시겠습니까?","Q"))
    {
	 fn_search_ALL('I');
	} 
}

function ds_susu_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{     
     // 컬럼명 찾아서..
    /*
     var sColId = Tab00.tabpage1.exGrid00.getBindCellIndex("Body", "본사수령수수료") 
    switch(sColId){
		case "2":
		    fnc_getDetail(sColId); 
			break;
		case "1":
			fnc_getDetail(sColId);
			break; 
		case "3":
			fnc_getDetail(sColId);
			break;  
		}    
	 */
}

function Tab00_tabpage3_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var TabGbn = Tab00.tabindex;   
    fnc_getDetail(TabGbn,e.col);
}

function Tab00_tabpage3_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Tab00.tabpage3.Grid00, "경비계좌_bizpay_업로드양식", "Sheet1", false);
}

function ds_susu_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	fnc_autoCalc();
}

function Tab00_tabpage2_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	 var TabGbn = Tab00.tabindex;   
     fnc_getDetail(TabGbn,e.col);
}

function Tab00_tabpage3_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
		   
	  if(comSys.showMsg("지사손익 [손익 부분] 집계를 하시겠습니까?","Q"))
		{
		 fn_search_ALL('I');
		} 
}

function ds_promot_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	fnc_autoCalc_tab2();
}

function ds_profit_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	fnc_autoCalc_tab3();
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
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
