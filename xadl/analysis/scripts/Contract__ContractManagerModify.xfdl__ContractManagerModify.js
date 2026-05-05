/********************************************************************************
 * Name			: ContractManagerModify.xfdl
 * Title		: 계약관리자 변경
 * Desc			: 계약관리자 변경
 * 작성자		: S.H.J
 * 작성일		: 2016.05.18
 * 변경사항	:  

	미완성..엑셀업로드시 계약관리자 변경이력 쌓기
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

var fv_Count = 0; // 엑셀 미매칭건..
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 밸리데이션 설정
	// grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";

	// div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
   
	// 공통코드 설정
	var param = [       
		{code:"IS39", dsName:"ds_IS39",  selecttype:"A",targetObj:div_search.cbo_type} //납입방법
		,{code:"IS01", dsName:"ds_IS01",targetObj:exGrid00,bindcolumn:"보험사코드",edit:"false"}
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -2);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	div_search.cp_periodCal00.setData(['20000101', today]);
	div_search.cp_monthCal00.setData(gv_LastMonth); // 전월셋팅..


	// 보험사 불러오기
	fn_InsureCD();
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
 
 //조회
function fn_search()
{
	fn_searchData("S");
}

function fn_searchData(sMod)
{
	var sDeptCd 	= fn_ogranLastVal();
	var sGbn 		= div_search.rdo_gbn.value; //관리구분
	var sInsure 	= comSys.transNullToEmpty(div_search.cbo_Insure.value); //보험사
	var sContNO 	= comSys.transNullToEmpty(div_search.edt_contNO.value); //증권번호
	var sFPcdM  	= comSys.transNullToEmpty(div_search.edt_FPcdM.value); //모집인
	var sFPcdO  	= comSys.transNullToEmpty(div_search.edt_FPcdO.value); //관리인
	var sFPcdS  	= comSys.transNullToEmpty(div_search.edt_FPcdS.value); //수금인
	var sContNM 	= comSys.transNullToEmpty(div_search.edt_contNM.value); //계약자
	var sInsuNM 	= comSys.transNullToEmpty(div_search.edt_InsuNM.value); //피보험자
	var sType   	= comSys.transNullToEmpty(div_search.cbo_type.value); //납방
	var sContNO_old = comSys.transNullToEmpty(div_search.edt_contNO_old.value); //구증권번호
	var sDate_DEPT = div_search.cp_monthCal00.getData(); //구증권번호

	ds_input.setColumn(0,"점포코드",sDeptCd); 
	ds_input.setColumn(0,"관리구분",sGbn); 
	ds_input.setColumn(0,"보험사코드",sInsure);  
	ds_input.setColumn(0,"증권번호",sContNO); 
	ds_input.setColumn(0,"시작일자",div_search.cp_periodCal00.getData()[0]); 
	ds_input.setColumn(0,"종료일자",div_search.cp_periodCal00.getData()[1]); 
	ds_input.setColumn(0,"모집사원코드",sFPcdM); 
	ds_input.setColumn(0,"수금사원코드",sFPcdS); 
	ds_input.setColumn(0,"관리사원코드",sFPcdO); 
	ds_input.setColumn(0,"계약자명",sContNM); 
	ds_input.setColumn(0,"주피보험자명",sInsuNM); 
	ds_input.setColumn(0,"납입주기",sType); 
	ds_input.setColumn(0,"구증권번호",sContNO_old);
	ds_input.setColumn(0,"조직소속기준",sDate_DEPT);

	fsp_clear();
	fsp_addSearch("contract:ContractManagerModify_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		,false
		,false
		,sMod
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
		var sDate = div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSave(
			"contract:ContractManagerModify_u"	// insert
			, "contract:ContractManagerModify_u"	// update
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
			,"기준마감년월="+sDate	// args 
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

	if(ds_list.rowcount == 0) return;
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

function fn_afterSearch(ErrorCode, ErrorMsg,TrId)
{
	if(ErrorCode > -1)
    {
		switch(TrId){
			case "S":
				sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
				break;
			case "A":
				fn_dataBatch();
				break;
		}
	 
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
        
        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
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
 * 보험사 불러오기
 */
 function fn_InsureCD()
 {
	fsp_clear();
	fsp_addSearch("common:Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_Insure=ds_output"	// outDs
		,"MOD=2"	// args 
		,"fn_afterSearch"
		,true
	);   	
 }
 
/**
 * 사원찾기 팝업창
 */
function fn_SawonSearch(sBtn)
{
	
	
		var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
		
	
			if(!Base.isEmpty(rtn))
			{	
				if(sBtn == "btn_FPsc00"){
					ds_info.setColumn(0,"모집사원코드",rtn[0]);
					ds_info.setColumn(0,"모집_사원명",rtn[1]);
				}
				
				else if(sBtn == "btn_FPsc01"){

					ds_info.setColumn(0,"관리사원코드",rtn[0]);
					ds_info.setColumn(0,"관리_사원명",rtn[1]);
				
				}
				
				else if(sBtn == "btn_FPsc02"){
				
					ds_info.setColumn(0,"수금사원코드",rtn[0]);
					ds_info.setColumn(0,"수금_사원명",rtn[1]);
					
				}
	
			} 
}

 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.enableevent = false;
	upObj.clearData();
	upObj.enableevent = true;

	upObj.enableevent = false;
	upObj.deleteAll();
	upObj.enableevent = true;
	

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		ds_list.updatecontrol = false;
		fn_SawonData();
	}
    
    this.setWaitCursor(false, true);
    
    
}


/**
 * 엑셀 업로드시 사원 정보 가져오기
 */
function fn_SawonData()
{
	var sNo_cont;
	var sInsureCD = div_search.cbo_Insure.value;
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
		sNo_cont = comSys.transNullToEmpty(ds_list.getColumn(i,"증권번호"));
		     	fsp_clear();
				fsp_addSearch("contract:ContractManagerModify_excel", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_excel=ds_output_excel"	// outDs
					,"증권번호="+sNo_cont+" 보험사명="+sInsureCD // args 
					,"fn_afterExcel"
					,true   //isErrorNotCall
					,false
					,true
					,i
					);
 
	}
}

function fn_afterExcel(ErrorCode, ErrorMsg, TrId){
 
	if(ds_excel.rowcount!=0){
		ds_list.setRowType(TrId,Dataset.ROWTYPE_INSERT);
		ds_list.setColumn(TrId,"증권번호",ds_excel.getColumn(0,"증권번호"));
		ds_list.setColumn(TrId,"보험사코드",ds_excel.getColumn(0,"보험사코드"));
		ds_list.setColumn(TrId,"모집_지점명",ds_excel.getColumn(0,"모집_지점명"));
		ds_list.setColumn(TrId,"모집사용인코드",ds_excel.getColumn(0,"모집사용인코드"));
		ds_list.setColumn(TrId,"모집사원코드",ds_excel.getColumn(0,"모집사원코드"));
		ds_list.setColumn(TrId,"모집_사원명",ds_excel.getColumn(0,"모집_사원명"));
		ds_list.setColumn(TrId,"수금_지점명",ds_excel.getColumn(0,"수금_지점명"));
		ds_list.setColumn(TrId,"수금사용인코드",ds_excel.getColumn(0,"수금사용인코드"));
		ds_list.setColumn(TrId,"수금사원코드",ds_excel.getColumn(0,"수금사원코드"));
		ds_list.setColumn(TrId,"수금_사원명",ds_excel.getColumn(0,"수금_사원명"));
		ds_list.setColumn(TrId,"관리_지점명",ds_excel.getColumn(0,"관리_지점명"));
		ds_list.setColumn(TrId,"관리인사용인코드",ds_excel.getColumn(0,"관리인사용인코드"));
		ds_list.setColumn(TrId,"관리사원코드",ds_excel.getColumn(0,"관리사원코드"));
		ds_list.setColumn(TrId,"관리_사원명",ds_excel.getColumn(0,"관리_사원명"));
		ds_list.setColumn(TrId,"원보험료",ds_excel.getColumn(0,"원보험료"));
		ds_list.setColumn(TrId,"총환산P",ds_excel.getColumn(0,"총환산P"));
		ds_list.setColumn(TrId,"계약일자",ds_excel.getColumn(0,"계약일자"));
		ds_list.setColumn(TrId,"계약자명",ds_excel.getColumn(0,"계약자명"));
		ds_list.setColumn(TrId,"상품명",ds_excel.getColumn(0,"상품명"));
		ds_list.setColumn(TrId,"매칭여부","T");
		
	}else{
		ds_list.setColumn(TrId,"매칭여부","F");
		fv_Count = fv_Count+1;
	}
	 
	if(TrId == ds_list.rowcount-1){
		
		ds_list.updatecontrol = true;
 
		if(fv_Count !=0){
			alert(fv_Count+" 건의 잘못된 계약정보가 있습니다.\n\n증권번호와 보험사코드 또는 계약관리변경 엑셀파일이 맞는지 확인하세요.");
		}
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
	var sInsureCD = div_search.cbo_Insure.value;
	if(Base.isEmpty(sInsureCD)){
		alert("업로드할 보험사를 선택하세요.");
		return;
	}
	
	fv_Count = 0; 
	fnc_exUpload(ds_list);
	
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "계약관리자변경대상증권번호_양식", "계약관리자변경대상증권번호", false);
}

/**
 * 사원찾기 버튼
 */
function fn_btnOnclick(obj:Button,  e:ClickEventInfo)
{	
	if(obj.name == "btn_FPsc00"){
		ds_info.setColumn(0,"모집사원코드","");
		ds_info.setColumn(0,"모집_사원명","");
	}
				
	if(obj.name == "btn_FPsc01"){

		ds_info.setColumn(0,"관리사원코드","");
		ds_info.setColumn(0,"관리_사원명","");
	
	}
	
	if(obj.name == "btn_FPsc02"){
	
		ds_info.setColumn(0,"수금사원코드","");
		ds_info.setColumn(0,"수금_사원명","");
					
	}
	
	fn_SawonSearch(obj.name);
}
 
/**
 * 전체일치
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0){
		alert("일치 시킬 건이 없습니다.");
		return;
	}
	
	var sInsure = comSys.transNullToEmpty(div_search.cbo_Insure.value); //보험사
 
	
	if(Base.isEmpty(sInsure) || sInsure == 'ISR100' || sInsure == 'ISR200'){
		alert("보험사를 선택하세요.");
		return;
	}
	
	fn_searchData("A");
	
}

/**
 * 전체일치
 */
function fn_dataBatch(){
	
	var sInsureNM = div_search.cbo_Insure.text;
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sInsureNM+"'"+" 수금인과 계약관리인이 상이한 건을 모두 동일하게 처리하시겠습니까?\n\n 처리 후 저장버튼을 눌러야 반영됩니다.","Q"))
    {	
    	var sGetFPcdO, sGetFPcdS, sGetUseCdS, sGetFPNmS, sGetFPDeS; //수금인,관리인 FP코드
		var sData =""; 
		for (var i=0; i<ds_list.getRowCount(); i++) {
			sData = ds_list.getColumn(i,"변경가능여부");
			if(sData == 'T'){
				sGetFPcdS = ds_list.getColumn(i,"수금사원코드");
				sGetUseCdS = ds_list.getColumn(i,"수금사용인코드");
				sGetFPNmS = ds_list.getColumn(i,"수금_사원명");
				sGetFPDeS = ds_list.getColumn(i,"수금_지점명");
				sGetFPcdO = ds_list.getColumn(i,"관리사원코드");
					
					if(sGetFPcdS != sGetFPcdO){
						ds_list.setColumn(i, "관리_지점명", sGetFPDeS);
						ds_list.setColumn(i, "관리인사용인코드", sGetUseCdS);
						ds_list.setColumn(i, "관리사원코드", sGetFPcdS);
						ds_list.setColumn(i, "관리_사원명", sGetFPNmS);
						
					 }
			}
		}
	
	}
}

function exGrid00_onkeydown(obj:exGrid, e:KeyEventInfo)
{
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
