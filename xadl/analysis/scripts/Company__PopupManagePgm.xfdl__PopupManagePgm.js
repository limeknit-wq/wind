/********************************************************************************
 * Name			: PopupManagePgm.xfdl
 * Title		: 팝업관리
 * Desc			: 팝업관리
 * 작성자		: S.H.J
 * 작성일		: 2016.11.17
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_today = Base.date.getDate();
 var fv_deptCd = "";
 /*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

    //밸리데이션 설정
   
   cp_webEditor00.setViewMode(true);
   
	//밸리데이션 설정
	
	 // 조회 조건 날짜 셋팅
	 
	var thisMonthFirstDate = Base.date.getFirstDate(fv_today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, fv_today]);
	
	Div00.cp_periodCal00.setData(["", ""]);
	  
	Div00.edt_title.valid = "required"; 		//제목
    Div00.cbo_type.valid = "required";  		//팝업종류
    Div00.cbo_close.valid = "required";			//닫기종류
    Div00.cbo_YN.valid = "required";			//사용유무
	
	//조회 사업단 셋팅
	fv_deptCd = (gv_orgAuthCode == '00' ? gv_DeptCode : gv_org1); // 전체 권한의 경우 회사코드, 아닌 경우 사업단코드로 조회
	 
    //공통코드 설정
	var param = [
			 {code:"IS98", dsName:"ds_IS98_G",targetObj:exGrid00,bindcolumn:"USEYN", edit:"false"}
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	channel_Gbn();
}

 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
   fn_boardSearch();

}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search()
{
	
	var sDateS = div_search.cp_periodCal00.getData()[0];
	var sDateE = div_search.cp_periodCal00.getData()[1];
	var sTitle = comSys.transNullToEmpty(div_search.edt_S_Title.value);
	var sYN = comSys.transNullToEmpty(div_search.cbo_S_YN.value);
	
	ds_input_POP.setColumn(0,"MOD",'S');
	ds_input_POP.setColumn(0,"시작일자",sDateS);
	ds_input_POP.setColumn(0,"종료일자",sDateE);
	ds_input_POP.setColumn(0,"제목",sTitle);
	ds_input_POP.setColumn(0,"사용유무",sYN);
	ds_input_POP.setColumn(0,"점포코드",div_search.cbo_org.value);

	fsp_clear();
	fsp_addSearch("company:PopupManagePgm_s", false);  //글정보 조회
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_POP=ds_input_POP"	// inDs
		,"ds_list=ds_output_POP"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
	);    
}


//저장처리
function fn_save()
{
	//데이터셋의 데이터가 없으면 취소
    if(ds_list.rowcount == 0) return;
 
	if(!comValid.isValid(Div00)) return;
	
	var sContent = cp_webEditor00.getData();
	 
	if(sContent == "<P></P>"){
		alert("내용을 입력하세요");
		return;
	}
	
	  //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		var sDate = Div00.cp_periodCal00.getData();
	 
		ds_list.setColumn(ds_list.rowposition,"EXPIRY_DT_FROM",sDate[0]);
		ds_list.setColumn(ds_list.rowposition,"EXPIRY_DT_TO",sDate[1]);
		ds_list.setColumn(ds_list.rowposition,"REG_CD_DEPT", gds_userInfo.getColumn(0,"사업단"));
		ds_list.setColumn(ds_list.rowposition,"CON1",sContent);	
		
		//로그인 사원 조직권한코드가 본사일경우
		if(gv_orgAuthCode == "00")
		{
			var gbnStat = "";
			var chk_Obj;
			
			if(Div00.chk_all.value == true)
			{
				ds_list.setColumn(ds_list.rowposition,"CD_DEPT","0000000000");
			}
			
			else{
				for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
					chk_Obj = eval("Div00.Div00.chkBox"+i);
					
					if (chk_Obj.value != false){           
					   if (gbnStat == "") 
					   {
						  gbnStat = chk_Obj.truevalue;
					   }   
					   else
					   {
					   gbnStat = gbnStat + ","+chk_Obj.truevalue;
					   }   
					}
				}
				ds_list.setColumn(ds_list.rowposition,"CD_DEPT",gbnStat);
			}
		}
 		fsp_clear();
 		fsp_addSave(
 			"company:PopupManagePgm_i"	// insert
 			, "company:PopupManagePgm_u"	// update
 			, ""	// delete
 			, ""	// flag column 명
 			, ""	// key sql id
 			, 0	// key 증가 값
 			, "" 
 			, 0 
 			, "N"	// 실행타입
 		);
 
 		// 서버 호출 
 		this.fsp_callService(
 			""
 			,""
 			,"ds_input_POP=ds_list:U"	// inDs
 			,""	// outDs
 			,""// args 
 			,"fn_afterSave"
 			,false
 		);
 		  
 		}
    
}

/**
 * 신규
 */
function fn_new()
{	
	if(btn_01.text == "취소"){
		alert("취소 또는 저장 후 추가하세요");
		return false;
	}

	Div00.chk_all.value = false;


	cp_webEditor00.setViewMode(false);
	Div00.enable = true;
	Div00.Div00.enable = true;
	btn_01.visible = false;
	
	if(gv_orgAuthCode == "00"){

		var chk_Obj;
		
		for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
			chk_Obj = eval("Div00.Div00.chkBox"+i);
			chk_Obj.value = chk_Obj.falsevalue;
		}
		
		for(var i=0 ;i<ds_channelGbn.getRowCount() ;i++)
		{
			chk_Obj = eval("Div00.Div00.chkBox"+i)
			chk_Obj.enable = true;
		}
	}
	
	var nRow = ds_list.addRow();
	
	Div00.cp_periodCal00.setData([fv_today, fv_today]);
	
	ds_list.setColumn(nRow,"POPUP_TYPE","01");
	ds_list.setColumn(nRow,"LINK_NO","0");
	ds_list.setColumn(nRow,"NO_SORT",1);
	ds_list.setColumn(nRow,"OPEN_WIDTH",0);
	ds_list.setColumn(nRow,"OPEN_HEIGHT",0);
	ds_list.setColumn(nRow,"USEYN","T");
	ds_list.setColumn(nRow,"CD_DEPT",fv_deptCd);
 
	
}

/**
 * 삭제
 */
function fn_delete()
{
	if(ds_list.rowcount == 0) return;

	  //저장하시겠습니까 질의
    if(comSys.showMsg("삭제하시겠습니까?","Q"))
    {	

		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
		
		cp_webEditor00.setViewMode(true);
		cp_webEditor00.fn_init();
   
		fsp_clear();
		fsp_addSave(
			""	// insert
			, ""	// update
			, "company:PopupManagePgm_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);

		// 서버 호출 
		this.fsp_callService(
			""
			,""
			,"ds_input_POP=ds_list:U"	// inDs
			,""	// outDs
			,""// args 
			,"fn_afterSave"
			,false
		);
		  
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	Div00.enable = false;
	btn_01.text = "편집";
	
	if(ds_list.rowcount !=0){
		btn_01.visible = true;
	}else{
		btn_01.visible = false;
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
		Div00.enable = false;
		btn_01.text = "편집";
		fn_search();
     
   }
}

//사업단 조회 콜백
function after_channelGbn(ErrorCode, ErrorMsg)
{ 
	ds_searchGbn.copyData(ds_channelGbn);
	
	var login_saup = gds_userInfo.getColumn(0,"사업단")
	var row = ds_searchGbn.insertRow(0);
	
	ds_searchGbn.setColumn(row,"점포코드","0000000005");
	ds_searchGbn.setColumn(row,"점포명","메가본사");
	
	if(login_saup == "0000000005"){
		div_search.cbo_org.index = 0; 
	}else{
		div_search.cbo_org.value = login_saup;
		div_search.cbo_org.enable = false;
	}
	
	
	
	if(gv_orgAuthCode == "00")
	{
		chk_set();
	}else{
		var sta = new Static();
		
		Div00.chk_all.visible = false;
		sta.init("sta_Gbn", 0, 20, 60, 33 );
		Div00.Div00.addChild( "sta_Gbn", sta); 
		sta.show();
		sta.text = gds_userInfo.getColumn(0,"사업단명");
	}
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 게시판 조회
 */

function fn_boardSearch(){
	
	fsp_clear();
	fsp_addSearch("company:PopupManagePgm_s", false);  //글정보 조회
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_board=ds_output_POP" 	// outDs
		,"MOD=C 레벨=1 점포코드="+fv_deptCd	// args 
		,""
		,true
	);   

}

/**
 * 내용불러오기
 */
function fn_detailSearch(){
	
	//cp_webEditor00.setViewMode(true);
	cp_webEditor00.setData(ds_list.getColumn(ds_list.rowposition,"CON1"));
}

/**
 *  사업단 조회
 */
function channel_Gbn()
{
	fsp_clear();
	fsp_addSearch("insaorg:DocumentMaster_Gbn", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_channelGbn=ds_output"	// outDs
		,"" // args 
		,"after_channelGbn"
		,true
		);
}

//본부코드일때 체크박스 셋팅
function chk_set()
{
	var sleft  = 120;
	var sRight = 260;
	var objChk = null;		
	var new_line = 0;
	
	for(var i=0 ;i<ds_channelGbn.getRowCount() ;i++)
	{
			
		objChk = new CheckBox();
		
		if(i == 7){
			new_line = 30;
			sleft  = 0;
			sRight = 80;
		}
		
		objChk.init("chkBox"+i, sleft, 5+new_line, sRight, 18+new_line );
		
		Div00.Div00.addChild( "chkBox"+i, objChk); 
		objChk.show();
		objChk.falsevalue = "";
		objChk.truevalue = ds_channelGbn.getColumn(i,"점포코드");
		objChk.value     = "";
		objChk.text      = ds_channelGbn.getColumn(i,"점포명");
		objChk.cursor 	 = 'hand';
		objChk.enable = false;
		objChk.onchanged.addHandler(Div00_chk_all_onchanged);
		sleft = sleft + 120;
		sRight = sRight + 200;
	}
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 수정시 이동제한
 */
function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{

	var nRowType = ds_list.getRowType(ds_list.rowposition);
	if(nRowType == 2){ 
		alert("저장 또는 삭제 후 이동하세요");
		return false;
	}
	if(btn_01.text == "취소"){
		alert("취소 또는 저장 후 이동하세요");
		return false;
	}
	
}

/**
 * 상세조회
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{	
	
		var nRowType = ds_list.getRowType(ds_list.rowposition);
		if(nRowType == 2) return;

		cp_webEditor00.setViewMode(true);
		
		var sDATE_s = ds_list.getColumn(ds_list.rowposition,"EXPIRY_DT_FROM");
		var sDATE_e = ds_list.getColumn(ds_list.rowposition,"EXPIRY_DT_TO");
 
		Div00.cp_periodCal00.setData([sDATE_s, sDATE_e]);
		
		cp_webEditor00.fn_init();
		
		
		var dept_cd = ds_list.getColumn(ds_list.rowposition,"CD_DEPT");
		var chk_Obj;
		
		if(gv_orgAuthCode == "00")
		{
			if(dept_cd=="0000000000"){
				Div00.chk_all.value = true;
				
				for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
					chk_Obj = eval("Div00.Div00.chkBox"+i);
					chk_Obj.value = chk_Obj.truevalue;
				}
			}else{
				Div00.chk_all.value = false;
				for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
					chk_Obj = eval("Div00.Div00.chkBox"+i);
					chk_Obj.value = chk_Obj.falsevalue;
				}
			
				var aAuthList = dept_cd.split(",");
				
				for(var i =0; i<aAuthList.length;i++){
					for(var j = 0; j < ds_channelGbn.getRowCount(); j++){
						chk_Obj = eval("Div00.Div00.chkBox"+j);
						if(chk_Obj.truevalue == aAuthList[i])
						{
							chk_Obj.value = chk_Obj.truevalue;
							break;
						}
					}
				}
			
			}
		}
	
		setTimer(1,200);	
}

/**
 * 내용 불러오기 타이머 설정..
 */
function JisaCalcPayRateExPgm_ontimer(obj:Form, e:TimerEventInfo)
{
	if( e.timerid == 1 ){
		var nRowType = ds_list.getRowType(ds_list.rowposition);
	
		if(nRowType != 2){

			fn_detailSearch();
		}
			killTimer(1);
	}
	
	else if(e.timerid == 2){
		cp_webEditor00.setData(ds_list.getColumn(ds_list.rowposition,"CON1"));

		if(btn_01.text == "편집"){
			Div00.enable = true;
			btn_01.text = "취소";
		}else{
			Div00.enable = false;
			btn_01.text = "편집";
		}
		killTimer(2);
	}
}

 /**
 * 편집 취소버튼
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(btn_01.text == "편집"){
		Div00.Div00.enable = true;
		
		if(gv_orgAuthCode == "00"){
			for(var i=0 ;i<ds_channelGbn.getRowCount() ;i++)
			{
				var chk_Obj;
				
				chk_Obj = eval("Div00.Div00.chkBox"+i)
				chk_Obj.enable = true;
			}
		}
		cp_webEditor00.setViewMode(false);
			
	}else{
	
		cp_webEditor00.setViewMode(true);
		cp_webEditor00.fn_init();
		
		ds_list.enableevent = false;
		ds_list.reset();
		ds_list.enableevent = true;

		
	}
	setTimer(2,400);
	
}

 /**
 * 연결커뮤니티 콤보선택시 사용중인것만..
 */
function Div00_cbo_rink_ondropdown(obj:Combo, e:EventInfo)
{
	ds_board.filter( " YN_USE == '1'" );
}

function Div00_cbo_rink_oncloseup(obj:Combo, e:ComboCloseUpEventInfo)
{
	ds_board.filter("");
}

//  /**
//  * 팝업경로 enable 처리
//  */
// function Div00_cbo_type_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
// {
// 	if(e.postvalue == "02"){
// 		Div00.edt_path.enable = true;
// 	}else{
// 		Div00.edt_path.enable = false;
// 	}
// }

function Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	//데이터셋의 데이터가 없으면 취소
    if(ds_list.rowcount == 0) return;
 
	if(!comValid.isValid(Div00)) return;
	
	var sContent = cp_webEditor00.getData();
	
	//var pv_BBS_ID = ds_board.getColumn(ds_list.getColumn(nRow,"BBS_NO")
	
	if(sContent == "<P></P>"){
		alert("내용을 입력하세요");
		return;
	}
	var nRow = ds_list.rowposition;
	var oArgs = {	pv_NSEQNO:	0,
					pv_TITLE:	ds_list.getColumn(nRow,"TITLE"),
					pv_BBS:		ds_list.getColumn(nRow,"BBS_NO"),  //ds_board.getColumn(ds_board.rowposition,"BOARD_ID"),
					pv_LINK:	ds_list.getColumn(nRow,"LINK_NO"),
					pv_OPEN:	ds_list.getColumn(nRow,"OPEN_TYPE"),
					pv_TYPE:	ds_list.getColumn(nRow,"POPUP_TYPE"),
					pv_PATH:	ds_list.getColumn(nRow,"POPUP_PATH"),
					pv_CON:		sContent,
					pv_NO_SORT:	ds_list.getColumn(nRow,"NO_SORT")
				};                          
	 
			var sWIDTH = ds_list.getColumn(nRow,"OPEN_WIDTH");
			var sHEIGHT = ds_list.getColumn(nRow,"OPEN_HEIGHT");
 
			var sTOP = 10;
			var sLEFT = 120;
			
				trace("sWIDTH==> "+sWIDTH);
				trace("sHEIGHT==> "+sHEIGHT);
	 
			var sOption = "autosize=false,resizable=true,modeless=true,width="+sWIDTH+",height="+sHEIGHT+",top="+sTOP+",left="+sLEFT;
			 
			var rtn = comSys.openPopup("Company::MainPopupOpen.xfdl", "MainPopupOpen", oArgs, sOption);
	
}

//체크박스 전체 체크
function Div00_chk_all_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	var chk_Obj;
	var cnt =0;
	
	if(obj.name == "chk_all")
	{
		if(Div00.chk_all.value == true)
		{
			for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
					chk_Obj = eval("Div00.Div00.chkBox"+i);
					chk_Obj.enableevent = false; 
					chk_Obj.value = chk_Obj.truevalue;
					chk_Obj.enableevent = true; 
				}
		}else{
			 for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
				chk_Obj = eval("Div00.Div00.chkBox"+i);
				chk_Obj.enableevent = false; 
				chk_Obj.value = chk_Obj.falsevalue;
				chk_Obj.enableevent = true;
			}
		}
	
	}// end of if
	else if( Div00.chk_all.value == true && obj.name.substring(0,6) == "chkBox"){
		Div00.chk_all.enableevent = false;
		Div00.chk_all.value = false;
		Div00.chk_all.enableevent = true;
	}
	

	for(var i = 0; i < ds_channelGbn.getRowCount(); i++){
				chk_Obj = eval("Div00.Div00.chkBox"+i);
				if(chk_Obj.value == false){
							break;
				}
				cnt++;
	}
	if(ds_channelGbn.getRowCount() == cnt)
	{
		Div00.chk_all.value = true;
	}
}
