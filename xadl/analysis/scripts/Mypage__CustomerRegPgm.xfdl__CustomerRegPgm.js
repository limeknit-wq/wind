/********************************************************************************
 * Name			: CustomerRegPgm.xfdl
 * Title		: 고객등록/조회
 * Desc			: 고객등록/조회
 * 작성자		: S.H.J
 * 작성일		: 2016.02.19
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 

 var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
 var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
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
	
	//공통코드 설정
	var param = [
	
		{code:"IS88",	dsName:"ds_IS88", targetObj:div_detail00.Tab00.tabpage2.exGrid00,bindcolumn:"접수상태", edit:false}	// 조직
		,{code:"IS01",	dsName:"ds_IS01", targetObj:div_detail00.Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드", edit:false}	// 조직
		,{code:"HU48",  dsName:"_ds_HU48",targetObj:div_detail00.cboYangUm, edit: false}
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	//밸리데이션 설정
	// 20170119 s
	//exGrid_list.valid = "모집인코드|required^사원명|required";
	exGrid_list.valid = "고객명|required^취급자코드|required^휴대폰|required,minLength:11";
	//-----------------------------------------------
	//div_detail00.Div00.edt_pNM.valid = "required";
	//div_detail00.Div00.exTelNoMask04.valid = "required";
	
	//div_search.edt_FPemp.value = fv_NO_EMP;
	div_search.edt_FPemp.value = gv_userId;
	div_search.edt_FPnm.value = gv_userName;

	if(fv_OrgAuthCode == '99'){
		div_search.btn_recruitFP.visible = false;
		div_search.btn_recruitFP00.visible = false;
	}

	// 20170123 s div_search.exOrg_dept와의 싱크가 맞지 않아  Error: [file://D:/work/차세대ktams/kga_xp/lib/exOrgan.xjs][line:192] value'은(는) null이거나 객체가 필요합니다. (행: 192) 오류 발생
	fn_search();
}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

 /**
 * 조회
 */
 function fn_search()
{

	ds_tab00.enableevent = false;
	ds_tab00.clearData();
	ds_tab00.enableevent = true;
	
	ds_tab01.enableevent = false;
	ds_tab01.clearData();
	ds_tab01.enableevent = true;
	
	var FPemp = comSys.transNullToEmpty(div_search.edt_FPemp.value);
// 	var aData = div_search.exOrg_dept.getData();
// 	if (Base.isEmpty(aData[0].code)&&Base.isEmpty(FPemp))
//        {
//             alert("조직을 선택하세요");
//             return;
//         }
//  
	var sDeptCd = "";
 	var pNM = comSys.transNullToEmpty(div_search.edt_pNM.value);
 	if(FPemp == ""){	// 20170123 s fn_ogranLastVal 함수에서 나중에 데이터가 셋팅되는 값을 피하기 위해
		sDeptCd = fn_ogranLastVal();
 	} else {
		sDeptCd = "0000000001";
 	}
	ds_input.setColumn(0,"점포코드",sDeptCd); // CD_DEPT 담기
	ds_input.setColumn(0,"관리사원코드",FPemp);
	ds_input.setColumn(0,"고객명",pNM);
	
	// 20170119 s 둘중의 하나의 값을 선택하라
	if(FPemp == "" && sDeptCd == "0000000001" && pNM == ""){
		alert("조직 또는 설계사를 선택하십시오. 데이터가 너무 많습니다.");
		return;
	}
	
	trace(sDeptCd);
	trace(pNM);
	trace(FPemp);

	fsp_clear();
	fsp_addSearch("mypage:CustomerRegPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
	);   	 
}

/**
 * 신규
 */
function fn_new(obj:Button,  e:ClickEventInfo)
{	
	div_detail00.btn_fp.enable = true;
	div_detail00.btn_address.enable = true;
	div_detail00.btn_address2.enable = true;
	
	ds_list.addRow();
	
	div_detail00.edt_FPcd.value = gv_userId;
	div_detail00.edt_FPnm.value = gv_userName;
}

/**
 * 삭제
 */
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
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
    
    exGrid_list.setCellProperty( "body", 1, "edittype", "normal");
	exGrid_list.setCellProperty( "body", 4, "edittype", "normal");
	exGrid_list.setCellProperty( "body", 5, "edittype", "normal");
   
	if(!comValid.isValid(exGrid_list)) return;
	
	exGrid_list.setCellProperty( "body", 1, "edittype", "none");
	exGrid_list.setCellProperty( "body", 4, "edittype", "none");
	exGrid_list.setCellProperty( "body", 5, "edittype", "none");

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"mypage:CustomerRegPgm_iu"	// insert
			, "mypage:CustomerRegPgm_iu"	// update
			, "mypage:CustomerRegPgm_d"	// delete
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
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg("계약정보 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(div_detail00.exGrid00, "","Sheet1",false);   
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

function fn_afterSearch(ErrorCode, ErrorMsg)
{
	if(ds_list.rowcount == 0){
		div_detail00.btn_fp.enable = false;
		div_detail00.btn_address.enable = false;
		div_detail00.btn_address2.enable = false;
	}else{
		div_detail00.btn_fp.enable = true;
		div_detail00.btn_address.enable = true;
		div_detail00.btn_address2.enable = true;
	}

    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

function fn_afterSearch2(ErrorCode, ErrorMsg)
{
	var TabGbn = div_detail00.Tab00.tabindex;
	
     switch(TabGbn){
		case 1:
			div_detail00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		default:
			 div_detail00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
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
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(obj:Button,  e:ClickEventInfo){

	var oArgs = "" 
	/*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    

			if(!Base.isEmpty(rtn))
			{
				switch(obj.name){
					case "btn_recruitFP":
						div_search.edt_FPemp.value = rtn[0];
						div_search.edt_FPnm.value = rtn[1];
						break;
					case "btn_fp":
						ds_list.setColumn(ds_list.rowposition,"관리사원코드",rtn[0]);
						ds_list.setColumn(ds_list.rowposition,"사원명",rtn[1]);
						break;
						
				}
				

			} 

	
}

/**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{

	
	var sOrg = "";
	
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", 0, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
	

	obj.setCellProperty( "Head", 0, "expr", gv_IsGridCheckAll);
	
	
	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	
// 	if(e.col == 25 && gv_IsGridCheckAll==0 && TabGbn == 0){
// 		for (var i=0; i<dsObj.getRowCount(); i++) {
// 		dsObj.setColumn(i, "심사상태", "S01");
// 		}
// 		
// 	}
// 	
	dsObj.enableevent = true;
		
		
}


function fn_enterSearch(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	}
}

 /**
 * 주소찾기 팝업
 */
function fn_addressPop(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	
    var oArgs = {};
    var sAddPost;
    var sAddress;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn))
    {
		 switch(obj.name){
			case "btn_address":
				div_detail00.Edit01.value = rtn.zipNo;
				div_detail00.Edit03.value = rtn.roadFullAddr;
				break;
			case "btn_address2":
				div_detail00.Edit10.value = rtn.zipNo;
				div_detail00.Edit12.value = rtn.roadFullAddr;
				break;
				
		 }
			 
			
	} 
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


/**
 * 계약정보 조회
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sInsertYN = ds_list.getRowType(e.newrow);
 
	if(sInsertYN == 2 ) return;

	var TabGbn = div_detail00.Tab00.tabindex;
	var sNo_emp = ds_list.getColumn(ds_list.rowposition,"관리사원코드");
	var sData = ds_list.getColumn(ds_list.rowposition,"고객번호");
	var sGogekNm = ds_list.getColumn(ds_list.rowposition,"고객명");
	
	fsp_clear();
	fsp_addSearch("mypage:CustomerRegPgm_ct0", false);
	fsp_addSearch("mypage:CustomerRegPgm_ct1", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_tab00=ds_output_ct0 ds_tab01=ds_output_ct1"	// outDs
		,"TABINDEX="+TabGbn+" 관리사원코드="+sNo_emp+" 고객번호="+sData+" 고객명="+sGogekNm	// args 
		,"fn_afterSearch2"
		,true
	);  
 
	
}


/**
 * 매칭
 */
function div_detail00_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_tab01.rowcount==0)return;

	//저장하시겠습니까 질의
    if(comSys.showMsg("선택 하신 건들을 매칭하시겠습니까?","Q"))
    {
		
		for (var i=0; i<ds_tab01.getRowCount(); i++) {
		 
			var sCK = ds_tab01.getColumn(i,"선택");
		 
			if(sCK == 1){
				
				var sNO_CUSTOMER = ds_list.getColumn(ds_list.rowposition,"고객번호");
				var sInsure = ds_tab01.getColumn(i,"보험사코드");
				var sConNO = ds_tab01.getColumn(i,"증권번호");
				
				fsp_clear();
				fsp_addSingle("mypage:CustomerRegPgm_ct_batch", "", 0, "", "B");
				
				// 서버 호출 
				fsp_callService(
					""
					,""
					,""	// inDs
					,""	// outDs
					,"고객번호="+sNO_CUSTOMER+" 보험사코드="+sInsure+" 증권번호="+sConNO//+" 계약일자="	// args 
					,""
					,false
				);
			
			}
			
		}
	
		div_detail00.Tab00.tabindex = 0;
		fn_search();	
    }
}


/**
 * 탭 변경시
 */
function div_detail00_Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	switch(e.postindex){
		case 1:
			div_detail00.sta_gridListCnt.visible = true;
			div_detail00.btn_05.visible = true;
			div_detail00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		default:
			div_detail00.sta_gridListCnt.visible = false;
			div_detail00.btn_05.visible = false;
			div_detail00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
	}		

}

function div_search_btn_recruitFP00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPemp.value = "";
	div_search.edt_FPnm.value = "";
}
 
 
