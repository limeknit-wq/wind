/********************************************************************************
 * Name			: frameLeftMenu.xfdl
 * Title		: 좌측 메뉴 화면
 * Desc			: 좌측 메뉴 화면
 * 작성자		: 양경호
 * 작성일		: 2015.10.06
 * 변경사항	: 2016.02.23 S.H.J F5 던축키 자동로그인 추가
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var F_lvl1Code;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function frameLeftMenu_onload(obj:Form, e:LoadEventInfo)
{
    fn_formInit(); 
}

function fn_formInit()
{	
	if (ds_menu.rowcount <= 0)
	{
		var cdPgm = gv_topFrame.form.ds_topMenu.getColumn(0, "CD_PROGRAM");
		//fn_selectedMenuIdx(menuCD);
		fn_changeLeftMenu(cdPgm);
	}
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 대메뉴에 따른 메뉴구성
 */
function fn_changeLeftMenu(Level1Code)
{
	if (F_lvl1Code != Level1Code)
	{
		F_lvl1Code = Level1Code;
		
		//var sMenuNm = gds_menu.lookup("CD_PROGRAM",Level1Code,"NM_PROGRAM");
		
		//sta_Menu_Title.text = sMenuNm;
		//선택된 메뉴 LEVEL2 명 표시
		var strFilter = "(CD_PROGRAM.toString().indexOf('"+Level1Code+"') > -1) && NO_LEVEL !='1'";
		
        comSys.dsFilter(gds_menu,ds_menu,strFilter);
		
		//그리드 트리 펼침
		grd_Menu.setTreeStatus(0, true);
		
		  //gds_menu.setColumn(1, 2, '김'+ String.fromCharCode(13)+String.fromCharCode(10)+'민');
		
// 		for (var i=0; i<ds_menu.rowcount; i++)
// 		{
// 			if (grd_Menu.getTreeChildCount(i) > 0)
// 				grd_Menu.setTreeStatus(i, true); // 펼쳐주기
// 		}
	}
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 그리드에서 보디 영역의 셀을 클릭했을 때 발생하는 이벤트
 */
function grd_Menu_oncellclick(obj:Grid, e:GridClickEventInfo)
{
    if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {
			var pgmId = ds_menu.getColumn(e.row, "CD_PROGRAM");
            var mUrl;  // url링크연동 => kcar
            var juminNo = gds_userInfo.getColumn(0,"주민번호");
             
		 if (!Base.isEmpty(pgmId))
			{
			   /*if(ds_menu.getColumn(e.row, "CD_PROGRAMGBN") == 'U'){// 자동차메뉴 처리
			   			     
			     var menuID = ds_menu.getColumn(e.row, "URL")
			     mUrl ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID="+menuID;
			     system.execBrowser(mUrl); 
			      
			   }
			   else { // 기존 메뉴...	
			   */		   
				gfn_openMenu(pgmId);
				
			   //}	
			}
		}
		else
		{
		    var nTreeRow = obj.getTreeRow(e.row);
		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;

	        obj.setTreeStatus(nTreeRow,bStatus);
		}
	}
}

/**
 * 버튼을 마우스로 버튼을 눌렀다가 떼었을 때 발생하는 Event
 */ 
function btn_Search_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_findMenu(edt_Search.text);
}

/**
 * Edit에 Focus가 있는 상태에서 키보드의 Key가 눌러졌을 때 발생하는 Event
 */ 
function edt_Search_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
		fn_findMenu(obj.text);
	}
}



function btn_showHide_onclick(obj:Button,  e:ClickEventInfo)
{
    gfn_leftShowHide();
}

function btn_fav_onclick(obj:Button,  e:ClickEventInfo)
{
	var sClass = obj.class;
	
	
	if(sClass == "btn_LF_Favorit")
	{
	    obj.class = "btn_LF_FavoritS";
	    btn_menu.class = "btn_LF_Menu";
	    grd_myMenu.visible = true;
	}
}

function btn_menu_onclick(obj:Button,  e:ClickEventInfo)
{
	var sClass = obj.class;
	
	
	if(sClass == "btn_LF_Menu")
	{
	    obj.class = "btn_LF_MenuS";
	    btn_fav.class = "btn_LF_Favorit";
	    grd_myMenu.visible = false;
	}	
}


function grd_myMenu_oncellclick(obj:Grid, e:GridClickEventInfo)
{
    var pgmId = gds_favorite.getColumn(e.row, "CD_PROGRAM");
    gfn_openMenu(pgmId);		
}

 
/**
* 새로고침 이벤트
**/ 
function frameLeftMenu_onkeydown(obj:Form, e:KeyEventInfo)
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
