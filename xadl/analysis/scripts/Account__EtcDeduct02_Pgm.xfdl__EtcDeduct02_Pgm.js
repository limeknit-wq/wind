/********************************************************************************
 * Name			: EtcDeduct02_Pgm.xfdl
 * Title		: 기타공제2
 * Desc			: 기타공제2
 * 작성자		: 손혜진
 * 작성일		: 2016.04.07
 * 변경사항	: 2016.10.19 S.H.J 추가공제 항목관리 추가 + 엑셀업로드 추가
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_deptLevel = 3;
var fv_Date;
 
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
	
  	//밸리데이션 설정
 
  	Tab00.tabpage1.exGrid00.valid = "점포명|required^회차|required^상태|required";

  	Tab00.tabpage3.exGrid00.valid = "항목구분|required^지점명|required";
  	   
	//공통코드 설정
	var param = [
	
	         {code:"IS84", dsName:"ds_IS84", selecttype:"A",inCd:["S02","S05"], targetObj:div_search.cbo_status} // 상태
	         ,{code:"IS34", dsName:"ds_IS34_2", targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"상태",edit:"false"} // 상태
	         ,{code:"IS84", dsName:"ds_IS84_2",inCd:["S02","S05"], targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"상태",edit:"false"} // 상태

	         ,{code:"IS84", dsName:"ds_IS84_3", targetObj:Tab00.tabpage3.exGrid00, bindcolumn:"상태",edit:"false"} // 상태
	       
 

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
   // 기본적으로 전월 셋팅.////////////////////// 
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    //그리드에 뿌릴,점포리스트

    fnc_getDept();
    div_search.cp_monthCal00.setData(gv_LastMonth); // 전월셋팅..
    fn_itemCDSearch();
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

	var TabGbn  = Tab00.tabindex;
	var sDeptCd = fn_ogranLastVal();
		fv_Date = div_search.cp_monthCal00.getData();
	var sStatus = comSys.transNullToEmpty(div_search.cbo_status.value);
 	var sCount  = comSys.transNullToEmpty(div_search.edt_count.value);
	
	
	var sOutds;
	var sItemCD = "";
	 switch(TabGbn){
		case "0":
			sOutds = "ds_tab00=ds_output";
			break;
		case "1":
			sOutds = "ds_tab01=ds_output";
			break;
		case "2":
			sOutds = "ds_tab02=ds_output";
			sItemCD = "D002"
			break;
 
		default:;
		}
	
	
	
		ds_input.setColumn(0,"TABINDEX",TabGbn); 
		ds_input.setColumn(0,"CD_DEPT",sDeptCd);  
		ds_input.setColumn(0,"업적년월",fv_Date); 
		ds_input.setColumn(0,"상태",sStatus);  
		ds_input.setColumn(0,"회차",sCount);  
		ds_input.setColumn(0,"항목코드",sItemCD);  
	 
	 
	
		
		fsp_clear();
		fsp_addSearch("account:EtcDeduct02_Pgm_s", false);
		// connect the server 
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutds	// outDs
			,"" // args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	var sDsGbn,sInds; //업데이트체크 ds구분, fsp주소, ds_input  
	var TabGbn = Tab00.tabindex;
	 
	 switch(TabGbn){
		case "0":
			sDsGbn = comSys.isDsUpdateChk(ds_tab00);
			sInds = "ds_input=ds_tab00:U";	
			break;
		case "2":
			sDsGbn = comSys.isDsUpdateChk(ds_tab02);
			sInds = "ds_input=ds_tab02:U";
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
     switch(TabGbn){
		case "0":
			if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
			break;
		case "2":
			if(!comValid.isValid(Tab00.tabpage3.exGrid00)) return;
			break;
	 
		default:;
		}
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "account:EtcDeduct02_Pgm_iu"	// insert
			, "account:EtcDeduct02_Pgm_iu"	// update
			, "account:EtcDeduct02_Pgm_d" // delete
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
 
	//기본값 셋팅
	var nRow;
	
	var TabGbn = Tab00.tabindex;
	
	fv_Date = div_search.cp_monthCal00.getData();
	
	switch(TabGbn){
		case "0":		
			nRow = ds_tab00.addRow();
			ds_tab00.setColumn(nRow,"항목구분","D001001");
			ds_tab00.setColumn(nRow,"입력구분","본사");
			ds_tab00.setColumn(nRow,"업적년월",fv_Date);
			ds_tab00.setColumn(nRow,"회차",0);
			break;
		case "2":
			nRow = ds_tab02.addRow();
		 
			ds_tab02.setColumn(nRow,"업적년월",fv_Date);
			ds_tab02.setColumn(nRow,"입력구분","본사");
			ds_tab02.setColumn(nRow,"회차",0);

			break;
 
		default:;
		}	
}



/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case "0":
		
			ds_tab00.enableevent = false;
			ds_tab00.deleteRow(ds_tab00.rowposition);
			ds_tab00.enableevent = true;
			
			break;
		case "2":
		
			ds_tab02.enableevent = false;
			ds_tab02.deleteRow(ds_tab02.rowposition);
			ds_tab02.enableevent = true;
			break;
 
		default:;

	}

}

/**
 * 행복사
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_tab00.rowcount == 0)
        {
            alert("복사할 행이 없습니다.")
            return;
        }	
    var rRow = ds_tab00.rowposition;  // 현재위치  
	var nRow = rRow + 1;		     // 복사할위치
        ds_tab00.insertRow(nRow);	
	    ds_tab00.copyRow(nRow,ds_tab00,rRow); 
	    ds_tab00.setColumn(nRow,"일련번호","");    
	    ds_tab00.rowposition = nRow;   
}

/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_tab02);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "기타_양식", "기타_양식", false);
	//comSys.ExportMultSheet("설계사신용등록_양식", "Grid00::Sheet1::TITLE1,Grid01::참고::TITLE2"); //Sheet1 여러개일 때
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	var TabGbn = Tab00.tabindex;
	switch(TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case "2":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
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
        comSys.showMsg("I0004","I");
        
        fn_search();
        
    }
}

/**
 * 배치 콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg){
    
    
    
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("일괄배치 생성 오류발생 ","E"); 
    }
    else
    {
         comSys.showMsg(" 전월복사 자료 생성이 완료 되었습니다. "," "); 
         fn_search(); 
      
    }
}

/**
 * 항목코드 콜백
 */
function fn_afteritemCD(){
		
		ds_itemCD_s.filter(" 전체여부 == 'F' ");
		ds_itemCD_g.copyData(ds_itemCD_s, true);
		ds_itemCD_s.filter("");
		
}

/*=============================================================================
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
 
 
// 점포리스트 가져오기
function fnc_getDept(){

    fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_DeptList=ds_output"	// outDs
		,"구분=XX"	// args  //2016.10.19 정리된후 G1으로 바꾸기		 
		,""
		,true
		);
}		

// 공제항목코드 가져오기  
function fn_itemCDSearch(){

    fsp_clear();
	fsp_addSearch("account:EtcDeduct02_Pgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_itemCD_s=ds_output"	// outDs
		,"TABINDEX=C"	// args 		 
		,"fn_afteritemCD"
		,true
		);
}	


 
 // 조직조회 팝업
function fnc_searchOrg(inputObj:Dataset, jisaCD, jisaNM, jijumCD, jijumNM) {
	var oArgs = "";
	var nRow = inputObj.rowposition;
	var rtn = comSys.openPopup("Insaorg::OrgList_p02.xfdl", "OrgList_p02", oArgs);
 
		if(!Base.isEmpty(rtn)) {
			if(rtn[2] != "" && rtn[4] == "") {
				inputObj.setColumn(nRow,jisaCD, rtn[2]);
				inputObj.setColumn(nRow,jisaNM, rtn[3]);
			}
			
			else if(rtn[4] != "") {
				inputObj.setColumn(nRow, jijumCD, rtn[4]);
				inputObj.setColumn(nRow, jijumNM, rtn[5]);
			}else if (rtn[2] == ""){
			
				alert("지사이하 조직을 선택하세요.");
				
			}
		}
 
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
	    
	for (var i=0; i<ds_tab02.getRowCount(); i++) {
	
	 sCD_CODE = comSys.transNullToEmpty(ds_tab02.getColumn(i,"점포코드"));
	 
		
		if(!Base.isEmpty(sCD_CODE)){
			var sMoney = comSys.transNullToEmpty(ds_tab02.getColumn(i,"공제금액",''));
			if(Base.isEmpty(sMoney)){
			
				 ds_tab02.setRowType(i,Dataset.ROWTYPE_NORMAL);
				 
			}else{
				ds_tab02.setRowType(i,Dataset.ROWTYPE_INSERT);
				
				sYYMM_bf = ds_tab02.getColumn(i,"업적년월");
				sYYMM = gfn_dateReplace(sYYMM_bf);
				
				//ds_DeptList.filter( "과거조직코드 == '" + ds_tab02.getColumn(i,"점포코드") + "'" );//임시
				ds_DeptList.filter( "점포코드 == '" + ds_tab02.getColumn(i,"점포코드") + "'" );//정리후 점포코드로 매칭
				ds_itemCD_g.filter( "항목명 == '"+ds_tab02.getColumn(i,"항목구분")+"'");
				
				ds_tab02.setColumn(i,"업적년월",sYYMM);
				ds_tab02.setColumn(i,"점포코드",ds_DeptList.getColumn(0,"점포코드"));
				ds_tab02.setColumn(i,"점포명",ds_DeptList.getColumn(0,"점포명"));	
				ds_tab02.setColumn(i,"항목구분",ds_itemCD_g.getColumn(0,"항목코드"));	
			}
			
		}
	}
	ds_tab02.updatecontrol = true;
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 선지급/이자공제로 탭이동시 상태, 회차 숨기기
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{	
	switch(e.postindex){
	  case "0":
		div_search.sta_status.text = "상태";
		div_search.cbo_status.innerdataset = "ds_IS84";
		div_search.cbo_status.codecolumn = "CD_CODE";
		div_search.cbo_status.datacolumn = "NM_CODE";
		div_search.sta_status.visible = true;
		div_search.cbo_status.visible = true;
		div_search.sta_count.visible =  true;
		div_search.edt_count.visible =  true;
		btn_01.visible = true;         
		btn_02.visible = true;
		btn_03.visible = true;
		btn_04.visible = true;
		sta_gridListCnt.position2 = "absolute r:251 w:108 t:108 h:18";
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
		break;
	  case "1":	
		div_search.sta_status.visible = false;
		div_search.cbo_status.visible = false;
		div_search.sta_count.visible =  false;
		div_search.edt_count.visible =  false;
		btn_01.visible = false;        
		btn_02.visible = false;
		btn_03.visible = false;
		btn_04.visible = false;
		sta_gridListCnt.position2 = "absolute r:1 w:61 t:108 h:18";
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01); 
		break;
	  case "2": //case "3": case "4":	
		div_search.sta_status.visible = true;
		div_search.cbo_status.visible = true;
		div_search.sta_count.visible = true;
		div_search.edt_count.visible = true;
		btn_01.visible = true;
		btn_02.visible = true;
		btn_03.visible = false;
		btn_04.visible = false;
		sta_gridListCnt.position2 = "absolute r:125 w:61 t:108 h:18";
		
		div_search.sta_status.text = "항목";
		div_search.cbo_status.innerdataset = "ds_itemCD_s";
		div_search.cbo_status.codecolumn = "항목코드";
		div_search.cbo_status.datacolumn = "항목명";
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
		break;			
	}	
}




/**
 * 지사간 대체 공제 - 전월복사
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
    var sDate = div_search.cp_monthCal00.getData();
    var iTabIdx = Tab00.tabindex;
    var sDeptCd = fn_ogranLastVal();
    
	if(comSys.showMsg("지사간 대체 공제 - 전월복사를 생성하시겠습니까?","Q"))
     {	
		ds_tab00.clearData();		
		fsp_clear();
		fsp_addSearch("account:EtcDeduct02_Pgm_batch", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""  //,"ds_tab00=ds_input:A"	// inDs
			,"ds_tab00=ds_output"	// outDs
			,"TABINDEX="+iTabIdx+
			 " 점포코드="+sDeptCd+
			 " 업적년월="+sDate// args 
			,"fn_afterBatch"
			,true
			);
      }
}


/**
 * 수정시 탭이동 제한
 */
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{
	var dsGbn;
	
	switch(obj.tabindex){
		case "0":
			dsGbn = comSys.isDsUpdateChk(ds_tab00);		
			break;
		case "1":
			dsGbn = comSys.isDsUpdateChk(ds_tab01);		
			break;
		case "2":
			dsGbn = comSys.isDsUpdateChk(ds_tab02);
			break;
 
		default:;

	}

	if(dsGbn==true){ 
		alert("수정중 탭 이동 불가 ");
		return false;
	}
}

/**
 * 그리드 조직찾기 버튼클릭시
 */
function Tab00_tabpage3_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 4){
	
		fnc_searchOrg(ds_tab02, "점포코드", "점포명", "점포코드", "점포명");
	
	}
}

function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 3){
	
		fnc_searchOrg(ds_tab00, "점포코드", "점포명", "점포코드", "점포명");
	
	}
}
 
/**
 * 점포명 직접 입력 제한
 */
function Tab00_tabpage1_exGrid00_ontextchange(obj:Grid, e:GridEditTextChangeEventInfo)
{
	if(e.col == 2){
		fnc_searchOrg(ds_tab00, "점포코드", "점포명", "점포코드", "점포명");
		return false;
	}
}

function Tab00_tabpage3_exGrid00_ontextchange(obj:Grid, e:GridEditTextChangeEventInfo)
{
	if(e.col == 3){
		fnc_searchOrg(ds_tab02, "점포코드", "점포명", "점포코드", "점포명");
		return false;
	}
}
 
