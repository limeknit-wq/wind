/********************************************************************************
 * Name			: frameTopMenu.xfdl
 * Title		: Top 화면 (대메뉴)
 * Desc			: Top 화면 (대메뉴)
 * 작성자		: 양경호
 * 작성일		: 2015.10.07
 * 변경사항	: 2016.02.23 S.H.J F5 던축키 자동로그인 추가
 *******************************************************************************/
 
include "lib::comLib.xjs"; //공통함수 호출

var fv_topMenuBtnPrFix = "btn_TopMenu_";
var fv_topMenuTop = 9;
var fv_topMenuBottom = 32;
var fv_topMenuCurLeft = 20;
var fv_topMenuGap = 15;
var fv_topMenuBtnFont = "";
/*===============================================================================
 * 1. Form 관련 Script
 *=============================================================================*/
/********************************************************************************
 * Event	: Form onload
 * Desc		: Form의 모든 컴포넌트가 생성되고, 모든 Object가 Load 되었을 때에
              발생하는 Event
 *******************************************************************************/
function frameTop_onload(obj:Form, e:LoadEventInfo)
{
	fn_setTopMenu();
}


/*===============================================================================
 * 2. Dataset 관련 Script
 *=============================================================================*/
 
 
/*===============================================================================
 * 3. Grid 관련 Script
 *=============================================================================*/


/*===============================================================================
 * 4. Component 관련 Script
 *=============================================================================*/
/********************************************************************************
 * Event	: Button onclick
 * Desc		: 버튼을 마우스로 버튼을 눌렀다가 떼었을 때 발생하는 Event
 *******************************************************************************/
function btn_TopMenu_onClick(obj:Button, e:MouseEventInfo)
{

	gv_leftFrame.form.fn_changeLeftMenu(obj.menuId);

    if(gv_statusLeft == "HIDE")
    {
       gfn_leftShowHide();
    }
}

/********************************************************************************
 * Event	: Button onclick (로고)
 * Desc		: 버튼을 마우스로 버튼을 눌렀다가 떼었을 때 발생하는 Event
 *******************************************************************************/
function stc_LogoBottom_onclick(obj:Static,  e:ClickEventInfo)
{
	afn_clickLogo();
}
 
/*===============================================================================
 * 5. User Function 관련 Script
 *=============================================================================*/
/********************************************************************************
 * Desc		: Top Menu Button 생성
 * Param	: 없음
 * Return	: 없음
 *******************************************************************************/
function fn_setTopMenu()
{
	
	//Global Dataset에서 1레벨 데이타만 가져온다.
	comSys.dsFilter(gds_menu,ds_topMenu,"NO_LEVEL == '1'");
	
    fv_topMenuBtnFont = comSys.getObjFont(10,"Gulim", true);
	//mnu_topMenu.innerdataset = ds_topMenu;
	
	fn_clearTopMenuBtn();
	
	for(var i=0; i<ds_topMenu.rowcount; i++)
	{
	    fn_createTopMenuBtn(i);
	}

}

function fn_clearTopMenuBtn()
{
    var oBtn;
    
    while(div_topMenu.components.length > 0)
    {
        oBtn = div_topMenu.components[0];
        div_topMenu.removeChild(oBtn.name);
        oBtn.destroy(); 
        oBtn = null;
    }
}



function fn_createTopMenuBtn(nRow)
{
    var sTopMenuText = ds_topMenu.getColumn(nRow,"NM_PROGRAM");
    var sTopMenuId = ds_topMenu.getColumn(nRow,"CD_PROGRAM");
    
    var oTextSize = comSys.getTextSize(this,sTopMenuText,fv_topMenuBtnFont);
    var nWidth = oTextSize.cx+25;
    var sTopBtnNm = fv_topMenuBtnPrFix+sTopMenuId;
    
    var oTopBtn = new Button(sTopBtnNm, fv_topMenuCurLeft, fv_topMenuTop, fv_topMenuCurLeft+nWidth, fv_topMenuBottom);
    
    div_topMenu.addChild(sTopBtnNm,oTopBtn);
    
    oTopBtn.text = sTopMenuText;
    oTopBtn.class = (nRow == 0) ? "btn_TF_MenuS" : "btn_TF_Menu"; 
    oTopBtn.menuId = sTopMenuId;
    oTopBtn.show();
    
    oTopBtn.onclick.addHandler(topMenuBtn_onclick);
    
    fv_topMenuCurLeft = fv_topMenuCurLeft+nWidth+fv_topMenuGap;
}


function fn_topMenuClassClear()
{
    var oTopBtn;
    for(var i=0; i<div_topMenu.components.length; i++)
    {
        oTopBtn = div_topMenu.components[i];
        oTopBtn.class = "btn_TF_Menu";
    }
}

function btn_logout_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg("I0114","Q"))
	{
	    application.exit();
	}
}



function topMenuBtn_onclick(obj,e)
{
    //탑메뉴 버튼 클래스 초기화
    fn_topMenuClassClear();
    
    obj.class = "btn_TF_MenuS";
    
    //레프트 메뉴 변경
	gv_leftFrame.form.fn_changeLeftMenu(obj.menuId);

    //레프트 메뉴가 접혀있는 상태라면 펼침으로 변경
    if(gv_statusLeft == "HIDE")
    {
       gfn_leftShowHide();
    }	    
    
    gv_leftFrame.form.btn_menu.click();
}


function Static00_onclick(obj:Static,  e:ClickEventInfo)
{
	if(gv_status == "WORK"){
		gv_status = "HOME";
				
        gv_VFrameSet.separatesize = "30,0,*";
        
        gv_homeFrame.form.setFocus();
        
       // obj.class = "btn_MDI_HomeS";
        
        //tab_MenuList.class = "tab_MDI_S";
       
	}
	
	 if(gv_statusLeft == "SHOW") gfn_leftShowHide();
	 
	  gv_homeFrame.form.reload();
}

/**
* 새로고침 이벤트
**/
function frameTopMenu_onkeydown(obj:Form, e:KeyEventInfo)
{
	if(e.keycode == '116'){ //F5 전체 새로고침
		
		//afn_loginProcess();
		if(comSys.showMsg("자동 재로그인 됩니다. 진행하시겠습니까?\n\n※재로그인시 작업중인 화면이 모두 닫힙니다. 확인 후 진행하세요.","Q"))
		{
			afn_formRefresh(gv_userId);
		}
// 		if(gv_status == "WORK"){ //화면별 새로고침 
// 			obj.parent.reload();
// 		}
		
	}
}
