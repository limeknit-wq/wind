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
	         {code:"IS10", dsName:"ds_IS10",  selecttype:"A",targetObj:div_search.cbo_jobres} 
// 	        ,{code:"OG25", dsName:"ds_OrgGbn",  selecttype:"S",targetObj:div_detail00.Combo00} // 점포분류
// 	        //,{code:"OG25", dsName:"ds_cdGbn2",  selecttype:"S",targetObj:div_detail01.Combo00,bindcolumn:"NO_SORT",edit:"false"} // 점포분류
// 	       // ,{code:"OG02", dsName:"ds_OG02",    selecttype:"S",targetObj:div_detail00.Combo01} // 점포레벨
// 	        
// 	        ,{code:"IS20", dsName:"ds_IS20",    selecttype:"S",targetObj:div_detail00.Combo03} // 지역..
// 	        ,{code:"IS21", dsName:"ds_IS21",    selecttype:"S",targetObj:div_detail01.Combo02,bindcolumn:"점포구분",edit:"false"}
// 	        ,{code:"IS65", dsName:"ds_IS65",    selecttype:"S",targetObj:div_detail01.Combo06,bindcolumn:"지사등급"}  // 지사등급
// 	        
// 	        ,{code:"IS159",dsName:"ds_IS159",   selecttype:"S",targetObj:div_detail01.Combo01,bindcolumn:"점포유형"}  
// 	        ,{code:"IS153",dsName:"ds_IS153",   selecttype:"S",targetObj:div_detail01.Combo07,bindcolumn:"평가공제율"}  
// 	        ,{code:"IS27" ,dsName:"ds_IS27",    selecttype:"S",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"ACC_ITEMCD"}  
// 	        ,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드"}  
// 	       //,{code:"OG25", dsName:"ds_OrgGbn", selecttype:"S"}
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
	
	var nRow = ds_input.addRow();
    ds_input.setColumn(0,"CD_DEPT",fv_deptCode);
    ds_input.setColumn(0,"사용여부","");
    ds_input.setColumn(0,"점포명","");
    ds_input.setColumn(0,"teamGBN",'6');
  
	fn_search();
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
     //fn_search();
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
  var chk = CheckBox00.value;
  
    
  ds_input.setColumn(0, "CD_DEPT", sCd_Dept);
  ds_input.setColumn(0, "teamGBN", "10");
  ds_input.setColumn(0, "폐쇄조직포함",chk );
  
  ds_list.enableevent=false;
  ds_list.clearData()
  ds_list.enableevent=true;
  
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_Tree_nm", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		//,"CD_DEPT="+sCd_Dept+
		//,"teamGBN=10" //+div_search.CheckBox01.value   // True=10 전체, false:6 팀안나오게...
		,""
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
	 grd_tree.setTreeStatus(0,true);
	 sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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
 * 변경전 팀원 조회
 */
function fn_GetOrgDept(sCdDept){

	//var sJobres = comSys.transNullToEmpty(div_search.cbo_jobres.value);;
	
	var sRetire = comSys.transNullToEmpty(div_search.chk_retired.value);;
	var sDate = div_search.cp_monthCal00.getData();
	
	ds_input00.setColumn(0,"CD_DEPT",sCdDept);
	//ds_input00.setColumn(0,"CD_JOBRES",sJobres);
	ds_input00.setColumn(0,"YN_RETIRE",sRetire);
   	ds_input00.setColumn(0,"업적년월",sDate);
   	
    fsp_clear();
	fsp_addSearch("insaorg:OrgMove_emp_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input00"	// inDs
		,"ds_list=ds_output"	// outDs
		,""//"CD_DEPT="+sCdDept+" CD_JOBRES="+sJobres+" YN_RETIRE="+sRetire
		,"fn_afterSearch" // 데이터셋 후처리..
		,true
	);     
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
	        if(sLvl==2 || sLvl==4 || sLvl==5 || sLvl==6){   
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

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
    if (ds_list.rowcount == 0){
        comSys.showMsg("자료가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"선택") == "1"){	
			choice_count++;
		}
    }
    
    if(choice_count == 0){
		comSys.showMsg("이동할 사원을 선택하십시오.","E",["오류"]);
		return false;
    }
    
	var oArgs = {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Insaorg::OrgMove_p01.xfdl", "OrgList_5", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        //ds_person_mst.setColumn(0,"점포코드",rtn[4]);        
        ds_move.setColumn(0,"이동조직코드",rtn[0]);        
        
       // trace("0점포코드="+rtn[0]+" 1="+rtn[1]+" 2본부="+rtn[2]+" 3지사="+rtn[3]+" 4지점="+rtn[4]+" 5팀="+rtn[5]+" 6="+rtn[6]+" 7="+rtn[7]+" 8="+rtn[8]+" 9="+rtn[9]);
      
      // 선택된 사원만, 이동시키기...
      for (var i=0; i<ds_list.getRowCount(); i++) {
          if(ds_list.getColumn(i,"선택") == "1"){	
          	//trace("변경직상: "+rtn[0]); 
		    ds_list.setColumn(i, "변경조직명", rtn[1]);
		    ds_list.setColumn(i, "이동조직코드", rtn[0]);
		  }  
	  }
    }    
}

function fn_save(obj:Button,  e:ClickEventInfo)
{
  var chkYYMM =	div_search.cp_monthCal00.getData();
  if (chkYYMM==""){
     comSys.showMsg(" 업적기준 년월을 선택하세요! ","E");	
     return false;
  }
  else {
      if(!comSys.isDsUpdateChk(ds_list))
       {
         comSys.showMsg("I0010","I");
         return;
       }
       
     if(comSys.showMsg( "[" +chkYYMM+" ] 을 기준으로 조직이동을 저장하시겠습니까?","Q")){
      if(!comSys.isDsUpdateChk(ds_list))
       {
         comSys.showMsg("I0010","I");
         return;
       }
       else {
		    // P_사원점포변경이력(#GBN#,#사원코드#,#직상점포#,#최종조직변경일#,#등록사원코드#)
		    // 현재조직, 이동조직 찾기
		    
		    var nowOrg = '';
		    var moveOrg = '';
		    
		    ds_move.setColumn(0,"현재조직코드",ds_tree.getColumn(ds_tree.rowposition,"점포코드"));
		    
		    fsp_clear();
			fsp_addSave(
				  ""	// insert
				, "insaorg:OrgMove_master_i"	// update  OrgMove_i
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
				,"ds_input=ds_move:U" 	// inDs
				,""	// outDs
				,"GBN=M 최종조직변경일="+chkYYMM 	// args 
				,"fn_afterSave"
				,false
			);		
	    }
     }
  }
}

function fn_save_detail()  // 신청상세 저장...
{
  
            var chkYYMM    =	div_search.cp_monthCal00.getData();
            
          
		    // P_사원점포변경이력(#GBN#,#사원코드#,#직상점포#,#최종조직변경일#,#등록사원코드#)
		    fsp_clear();
			fsp_addSave(
				  ""	// insert
				, "insaorg:OrgMove_master_i"	// update  OrgMove_i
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
				,"ds_input=ds_list:U" 	// inDs
				,""	// outDs
				,"GBN=I 최종조직변경일="+chkYYMM 	// args 
				,"fn_afterSave_detail"
				,false
			);		
	    
    
}

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        fn_save_detail();  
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

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0){
        comSys.showMsg("자료가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"선택") == "1"){	
			choice_count++;
		}
    }
    
    if(choice_count == 0){
		comSys.showMsg("이동할 사원을 선택하십시오.","E",["오류"]);
		return false;
    }
    
	var oArgs = {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Insaorg::OrgMove_p01.xfdl", "OrgList_SPIN", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        //ds_person_mst.setColumn(0,"점포코드",rtn[4]);        
        ds_move.setColumn(0,"SPIN조직코드",rtn[0]);        
        
       // trace("0점포코드="+rtn[0]+" 1="+rtn[1]+" 2본부="+rtn[2]+" 3지사="+rtn[3]+" 4지점="+rtn[4]+" 5팀="+rtn[5]+" 6="+rtn[6]+" 7="+rtn[7]+" 8="+rtn[8]+" 9="+rtn[9]);
      
      // 선택된 사원만, 이동시키기...
      for (var i=0; i<ds_list.getRowCount(); i++) {
          if(ds_list.getColumn(i,"선택") == "1"){	
          	//trace("변경직상: "+rtn[0]); 
		    ds_list.setColumn(i, "SPIN조직명", rtn[1]);
		    ds_list.setColumn(i, "SPIN조직코드", rtn[0]);
		  }  
	  }
    }    
}

function CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	fn_search();
}
