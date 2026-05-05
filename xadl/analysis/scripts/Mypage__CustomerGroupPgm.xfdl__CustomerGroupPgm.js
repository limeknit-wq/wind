/********************************************************************************
 * Name			: CustomerGroupPgm.xfdl
 * Title			: 고객그룹관리
 * Desc			: 고객그룹관리
 * 작성자		: 손혜진
 * 작성일		: 2016.07.11
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	div_search.edt_FPcd.value = gv_userId;
	div_search.edt_FPnm.value = gv_userName;
	
	if(fv_OrgAuthCode == '99'){
		div_search.btn_FPsc.visible = false;
		div_search.btn_recruitFP00.visible = false;
 
	}

}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 조회 호출
 */
function fn_search()
{
	var sNo_emp = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	

	if(Base.isEmpty(sNo_emp)){
		alert("FP를 선택하세요.");
		return;
	}
	
	var sCust = div_search.edt_pNM.value;
	
	ds_input.setColumn(0,"NM_CUSTOMER",sCust);

	fsp_clear();
	fsp_addSearch("mypage:CustomerGroupPgm_s_m", false); 
	fsp_addSearch("mypage:CustomerGroupPgm_s_dt", false); 
	// connect the server 
	
	fsp_callService("",""
					,"ds_input_m=ds_input"
						+" ds_input_dt=ds_input"// inDs
					,"ds_list=ds_output_m"
						+" ds_detail=ds_output_dt"// outDs
					,"MOD=M NO_EMP="+sNo_emp//+" NM_CUSTOMER="+comSys.transNullToEmpty(sCust) 	// args 
					,"fn_afterSearch" //---- 콜백
					,true);
						
}


/**
 * 저장 호출
 */
function fn_save()
{	

	
    //데이터셋의 데이터가 없으면 취소
    if(ds_list.rowcount == 0) return;
    
    var sProcGbn = "";
    
    //==== 데이터셋 구분해주기
    if(comSys.isDsUpdateChk(ds_list))
    {	
        sProcGbn = "G";
    
    }else if(comSys.isDsUpdateChk(ds_detail))
    {	
		sProcGbn = "L";
	}
   
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sProcGbn))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
  
    
    var sInds = (sProcGbn == "G") ? "ds_input=ds_list:U" : "ds_input=ds_detail:U";    //== 데이터셋 구분해서 넣기
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"mypage:CustomerGroupPgm_i"	// insert
			, "mypage:CustomerGroupPgm_u"	// update
			, "mypage:CustomerGroupPgm_d"	// delete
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
			,sInds 	// inDs
			,""	// outDs
			,"GBN="+sProcGbn	// args 
			,"fn_afterSave"
			,false
		);
		
	}
}


/**
 * 행추가
 */
function fn_addBtn(obj:Button,  e:ClickEventInfo){

	var sNo_emp = div_search.edt_FPcd.value;
	
	
	if(Base.isEmpty(sNo_emp)){
	
		alert("설계사를 선택하세요.");
		return;
	}
	
	var	nRow = ds_list.addRow();
		
		ds_list.setColumn(nRow,"NO_EMP",sNo_emp);
 
}

/**
 * 행삭제
 */
function fn_delBtn(obj:Button,  e:ClickEventInfo)
{	
	
	if(obj.name == "btn_02"){

	
	//데이터셋의 데이터가 없으면 취소
    if(ds_detail.rowcount != 0){
		alert("상세에 데이터가 있습니다.");
		return;
	}
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
	}   
	
	if(obj.name == "btn_04"){
	
		ds_detail.enableevent = false;
		ds_detail.deleteRow(ds_detail.rowposition);
		ds_detail.enableevent = true;
		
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
   
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);     
								// ----------------- 그리드위 조회건수 표시
	fn_getGroup();						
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
 * 관리자용 원수사 가져오기
 */
function fn_getGroup(){

	var sNo_emp = div_search.edt_FPcd.value;

    fsp_clear();
	fsp_addSearch("mypage:CustomerGroupPgm_combo", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_group=ds_output"	// outDs
		,"NO_EMP="+sNo_emp	// args 
		,""
		,true
	);   	 
}


/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(){


	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

			
		if(!Base.isEmpty(rtn))
		{	
			div_search.edt_FPcd.value = rtn[0];
			div_search.edt_FPnm.value = rtn[1];
			fn_getGroup();
		}
						
		
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";

	fn_sawonSearch();
	
}

/**
 * 
 */
function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	if(comSys.isDsUpdateChk(ds_detail)==true){ 
		alert("수정중 이동 불가 ");
		return false;
	}
}

/**
 * 상세조회하기
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	ds_detail.filter( "SEQ_GROUP == '" + ds_list.getColumn(ds_list.rowposition,"SEQ_GROUP") + "'" );
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);     
}

/**
 * 그룹 적용
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0){
		alert("그룹리스트가 비어있습니다.");
		return;
	}

	
	var sSEQ_GROUP_v = Combo00.value;
	
	if(sSEQ_GROUP_v == 0){
		alert("그룹을 선택하세요.");
		return;
	}
	
	var sSEQ_GROUP_t = Combo00.text;
	
	
	
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sSEQ_GROUP_t+"'"+"로 그룹을 적용하시겠습니까?","Q"))
    {
		
		for (var i=0; i<ds_detail.getRowCount(); i++) {
		 
			var sCK = ds_detail.getColumn(i,"YN_CHECK");
		 
			if(sCK == 1){
				
				var sNO_CUSTOMER = ds_detail.getColumn(i,"NO_CUSTOMER");
				var sDELEGATEMPNO = ds_detail.getColumn(i,"DELEGATEMPNO");
				
				fsp_clear();
				fsp_addSingle("mypage:CustomerGroupPgm_batch", "", 0, "", "B");
				
				// 서버 호출 
				fsp_callService(
					""
					,""
					,""	// inDs
					,""	// outDs
					,"SEQ_GROUP="+sSEQ_GROUP_v+" NO_CUSTOMER="+sNO_CUSTOMER+" DELEGATEMPNO="+sDELEGATEMPNO	// args 
					,"fn_afterSave"
					,false
				);
			
			}
		}
    
		
	}
}

function div_search_btn_recruitFP00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";
}


