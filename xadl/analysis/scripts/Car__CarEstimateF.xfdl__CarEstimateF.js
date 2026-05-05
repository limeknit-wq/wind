/* 데이터셋 설명
    ds_list : 비교견적 그리드 리스트
    ds_send : 비교견적
    ds_send2 : 비교견적 결과
    ds_bohum : 보험사
    ds_syCode : 사용인코드
    ds_opAndEtc : 특별요율(비교대상)
    ds_trffLog : 요율로그
    ds_estLog : 비교견적로그

    // 기본사항
    ds_insuType : 보험종목

    // 요율관련사항
    ds_gip : 가입경력
    ds_bw : 법규위반
    ds_hin : 할인할증
    ds_thal : 특별할증
    ds_thsago : 3년간사고요율
    ds_carGip : 차량가입경력
    ds_gip3 : 직전3년가입경력
    ds_bwCnt : 법규위반횟수, 2017-11-13 추가
    
    // 차량관련사항
    ds_carKind : 차종
    ds_caroption : 특별요율
    ds_etcbupum : 추가부속품
    ds_carInfo : 차량정보

    // 상담관련사항
    ds_planState : 설계상태

    // 담보관련사항
    ds_ageType : 연령한정
    ds_drType : 운전자한정
    ds_din : 대인2
    ds_damul : 대물배상
    ds_sinsang : 자손/자상
    ds_mubohum : 무보험차
    ds_jcar : 자차손해
    ds_mulsa : 물적할증
    ds_gcd : 긴급출동
    ds_mai : 마일리지할인
    ds_ykm : 연간주행거리
    ds_naType : 분납
*/

/********************************************************************************
 * Name			: CarEstimateF.xfdl
 * Title		: 자동차 비교견적등록
 * Desc			: 자동차 - 비교견적 등록
 * 작성자		: 임준용
 * 작성일		: 2017.09.05
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var gPATH_CAR = "FSPService::Car/"+gv_DB+"/";
var carAgent = gv_DB; // 비교견적전문 요청회사코드
carAgent = (carAgent == "mega2014") ? "mega" : carAgent; // 2020-06-05 메가 신전산 처리

var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var today = Base.date.getDate(); // 오늘
var preDay = Base.date.addMonth(today, -1); // 1개월 전
var nxtYear = Base.date.addMonth(today, 12); // 1년전

var bTrffChangeYN = false; // 요율 값 변경 여부 - true : 변경 후, false : 변경 전
var saveInfo = null; // 비교견적 수정 시 수정한 차량번호,비교견적일자,비교견적번호 저장

var gv_sawon_level = gds_userInfo.getColumn(0,'권한코드');
var gv_bonbu_code  = gds_userInfo.getColumn(0,'사업단');
var gv_bonbu_name  = gds_userInfo.getColumn(0,'사업단명');
var gv_jisa_code   = gds_userInfo.getColumn(0,'본부');
var gv_jisa_name   = gds_userInfo.getColumn(0,'본부명');
var gv_jijum_code  = gds_userInfo.getColumn(0,'지점');
var gv_jijum_name  = gds_userInfo.getColumn(0,'지점명');
var gv_EmpCode     = gds_userInfo.getColumn(0,'사원코드');
var gv_EmpName     = gds_userInfo.getColumn(0,'사원명');
var gv_orgLevelCode = gds_userInfo.getColumn(0,'조직권한코드');

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function form_load(obj:Form, e:LoadEventInfo)
{
    gfn_loadForm(obj); // 필수
    
    var strConvertLevel = gv_sawon_level.toUpperCase();
    
    if(strConvertLevel == "FP" || strConvertLevel == "개인"){
        strConvertLevel = "FC";
    }
    
    // FC 인 경우 본인것만 조회
    if(strConvertLevel == "FC" || gv_orgLevelCode >= "99"){
        div_search.edt_empCode.value = gv_EmpCode;
        div_search.edt_empName.value = gv_EmpName;
        div_search.btn_fndsawon.enable = false;
        div_search.btn_clearEmp.enable = false;
        
        // 2025.06.02 추가
        div_input.btn_fndsawon2.enable = false;
        div_input.btn_clearEmp2.enable = false;
    }
    
    // 문자 및 팩스
    // div_input.btn_comment16.position2.left = 587;
    // div_input.btn_fax.visible = false;
    // div_input.btn_mms.visible = false;
    
    // div_webPop.act_web.Navigate2("http://www.bss-a.co.kr/common_popup/card.html");
    div_webPop.act_web.Navigate2("https://www.bss-a.co.kr/common_popup/card.html");
    
    // 기본사항
    fn_getComCode("ds_bohum"); // 보험사코드
    fn_getComCode("ds_insuType"); // 보험종목
    
    // 차량관련 사항
    fn_getComCode("ds_carKind"); // 차종
    
    fn_getComCode("ds_opAndEtc"); // 특별요율
    fn_getComCode("ds_otype"); // 연료형태, 2020-01-19 추가
    fn_getComCode("ds_hm"); // 고가수리비, 2020-01-19 추가
    
    // 요율관련 사항
    fn_getComCode("ds_gip"); // 가입경력
    fn_getComCode("ds_bw"); // 법규위반
    fn_getComCode("ds_hin"); // 할인할증
    fn_getComCode("ds_thal"); // 특별할증
    fn_getComCode("ds_thsago"); // 3년간사고
    fn_getComCode("ds_carGip"); // 차량가입경력
    
    //fn_getComCode("ds_gip3"); // 직전3년가입경력 // 2025-12-12 수정 사용X
    
    fn_getComCode("ds_bwCnt"); // 법규위반홧수,2017-11-13 추가
    fn_getComCode("ds_thsago2"); // 3년간사고요율2, 2023-06-13 추가
    
    // 기타특약사항
    // fn_getComCode("ds_tmap"); // 티맵할인, 2022-10-24 추가, 2025.02.06 수정 : 티맵할인 입력
    // fn_getComCode("ds_childH"); // 자녀할인특약, 2023-10-31, innserDataset => 테이블로 변경, 2025.02.06 수정 : 자녀할인특약 변경
    
    // 상담관련사항
    fn_getComCode("ds_planState"); // 설계상태
    fn_getComCode("ds_self"); // 자사갱신여부    
    
    // 담보관련 사항
    fn_getComCode("ds_ageType"); // 연령한정
    fn_getComCode("ds_drType"); // 운전자한정
    fn_getComCode("ds_din"); // 대인
    fn_getComCode("ds_damul"); // 대물배상
    fn_getComCode("ds_sinsang"); // 자손자상
    fn_getComCode("ds_mubohum"); // 무보함차
    fn_getComCode("ds_jcar"); // 자차손해
    fn_getComCode("ds_mulsa"); // 물적사고
    fn_getComCode("ds_gcd"); // 긴급출동
    fn_getComCode("ds_mai"); // 마일리지할인
    fn_getComCode("ds_ykm"); // 연간주행거리
    fn_getComCode("ds_naType"); // 분납
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

/**
 * 조회
*/
function fn_search(){
    ds_send2.clearData();
	fn_select("searchList", "ds_list");
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

// transaction callback
function fn_callback(strSvcID, nErrorCode, strErrorMag){
    if(nErrorCode < 0){
        alert(strMsgSpace+"실패:"+strErrorMag);
        return;
    }
    
    // 공용코드 조회 - 보험사코드
    var idArray = strSvcID.split("_");
    if(idArray[0] == "searchComCode" && idArray[1] == "00022"){
        var ds = null;
        var codes = null; // 보험사코드
        
        // 요율 자동산출 시 소켓 연동이 완료된 보험사만 설정
        switch(gv_DB.toLowerCase()){
            case "mega" : // 메가
                codes = ["00018","00019","00022"]; // 현대해상,KB손보,동부화재
                div_input.cmb_self.enable = true; // 동부화재가 있는 경우 자사갱신여부 활성화
                break;
            case "mega2014" : // 메가 - 신전산
                codes = ["ISR207","ISR201","ISR202"]; // 현대해상,KB손보,DB손보
                div_input.cmb_self.enable = true; // 동부화재가 있는 경우 자사갱신여부 활성화
                break;
            case "vfc" : // 비엡시금용서비스
                codes = ["00018","00019"]; // 현대해상,KB손보
                break;
            case "abclife" : // ABC라이프
                codes = ["00018"]; // 현대해상
                break;
            case "koreaga" : // 한국GA금용서비스
                codes = ["00018"]; // 현대해상
                break;
            case "chamjoeun" : // 참좋은금용서비스
                codes = ["00018"]; // 현대해상
                break;
            case "mirae" : // 미래에셋금용서비스
                codes = ["00018"]; // 현대해상
                break;
            case "samsungkw" : // 삼성경원
                codes = ["00018"]; // 현대해상
                break;
            case "koinsnet" : // 한국보험금용(신전산)
                codes = ["ISR207","ISR202"]; // 현대해상,DB화제
                break;
            case "jkmembers" : // 제이케이멤버스(신전산)
                codes = ["ISR207"]; // 현대해상
                break;
            case "yours" : // 유어즈에셋
                codes = ["ISR207"]; // 현대해상
                break;
            default :
                return;
        } // End of switch
        
        ds = div_input.cmb_precompany.innerdataset; // 동의회사 innerdataset
        
        // 보험사 정보 생성
        for(var i = 0; i < codes.length; i++){
            var nRow = ds.addRow();
            ds.setColumn(nRow,"codecolumn",codes[i]);
            ds.setColumn(nRow,"datacolumn",ds_bohum.lookup("구분1",codes[i],"구분2"));
        } // End of for
        
        ds.insertRow(0);
        ds.setColumn(0,"codecolumn","");
        ds.setColumn(0,"datacolumn","");
    } // End of if
    
    // 연료형태
    if(idArray[0] == "searchComCode" && idArray[1] == "00034"){
        ds_otype.insertRow(0);
        ds_otype.setColumn(0,"상세코드","");
        ds_otype.setColumn(0,"상세명칭","선택");
    } // End of if
    
    // 3년간 사고요율2
    if(idArray[0] == "searchComCode" && idArray[1] == "00038"){
        ds_thsago2.keystring = "S:구분1+";
    } // End of if
    
    // 비교견적 상세 조회
    if(strSvcID == "searchDList"){
        fn_select("searchCarOption", "ds_caroption"); // 특별요율
        fn_select("searchEtcbupum", "ds_etcbupum"); // 추가부속품
        fn_select("searchEstList", "ds_send2"); // 비교견적 결과
        
        if(comSys.transNullToEmpty(ds_send.getColumn(0, "사고점수_1년간")) == "1"){
            div_input.cmb_fsPoint.value = "";
            div_input.cmb_fsPoint.index = 1;
        }
        
        if(comSys.transNullToEmpty(ds_send.getColumn(0, "사고점수_1년간")) == ""){
            div_input.cmb_fsPoint.value = "";
            div_input.cmb_fsPoint.index = 0;
        }
        
        if(comSys.transNullToEmpty(ds_send.getColumn(0, "사고점수_3년간")) == "1"){
            div_input.cmb_ssPoin.value = "";
            div_input.cmb_ssPoin.index = 1;
        }
        
        if(comSys.transNullToEmpty(ds_send.getColumn(0, "사고점수_3년간")) == ""){
            div_input.cmb_ssPoin.value = "";
            div_input.cmb_ssPoin.index = 0;
        }
        
        switch(div_input.cmb_bohumKind.index){
            case 2 : // 업무용법인
                div_input.mae_pjumin.mask = "";
                div_input.mae_pjumin.mask = "999-99-99999";
                
                ds_ageType.filter("상세코드 != '43' && 상세코드 != '48'");
                ds_drType.filter("상세코드 == '90' || 상세코드 == '99'");
                break;
            default : // 개인용/업무용개인
                div_input.mae_pjumin.mask = "";
                div_input.mae_pjumin.mask = "999999-9999999";
                
                ds_ageType.filter("");
                ds_drType.filter("상세코드 != '90'");
                
                // 2021-03-17 변경, 개인용인 경우도 임직원한정 허용
                if(div_input.cmb_bohumKind.index == 0){
                    ds_drType.filter("");
                }
                break;
        } // End of switch
        
        div_input.edt_age.value = fn_getAge(ds_send.getColumn(0,"피보험자번호"));
        div_input.enable = true;
    } // End of if
    
    switch(strSvcID){
        case "searchBohumKind" : // 공용코드 조회 - 보험종목조회
            var ds = null;
            var nRow = -1;
            var kindSelecter = null; // 검색조건 - 보험종목
            
            // 이륜차,영업용,책임,공동 삭제
            ds_insuType.deleteRow(0);
            ds_insuType.deleteRow(0);
            ds_insuType.deleteRow(0);
            // ds_insuType.deleteRow(0);
            
            kindSelecter = div_search.cmb_bohumKind;
            ds = kindSelecter.innerdataset;
            ds.copyData(ds_insuType);
            
            nRow = ds.insertRow(0);
            ds.setColumn(nRow, "상세코드", "");
            ds.setColumn(nRow, "상세명칭", "전체");
            
            kindSelecter.codecolumn = "상세코드";
            kindSelecter.datacolumn = "상세명칭";
            
            kindSelecter.index = 0;
            break; // End of case : searchBohumKind
            
        case "searchJason" : // 공용코드 조회 - 자손자상
            var ds = ds_sinsang;
            var nRowCount = ds.rowcount;
            
            for(var i = 1; i < nRowCount; i++){
                var strDeName = ds.getColumn(i, "상세명칭");
                var strGbn = ds.getColumn(i, "구분1");
                
                ds.setColumn(i, "상세명칭", "("+strGbn+") "+strDeName);
            } // End of for
            break; // End of case : searchJason
            
        case "searchList" : // 비교견적 리스트 조회
            ds_list.clearSelect(); // 리스트 그리드 선택된 행 해제
            div_input.enable = false;
            fn_clearData();
            div_list.grd_list.binddataset = ds_list; // 그리드 속도계선을 위해 바인딩 해제 - 다시 바인딩
            
            // 비교견적 저장 후 callbak에서 클릭이벤트 발생 시
            // 저장한 행 자동선택 PK 로 검색
            if(saveInfo != null){
                var nRow = ds_list.findRowExpr("차량번호 == '"+saveInfo[0]+"' && 비교견적일자 == '"+saveInfo[1]+"' && 비교견적번호 == '"+saveInfo[2]+"'");
                
                ds_list.selectRow(nRow);
                bTrffChangeYN = false;
                div_input.btn_tariffInit.click();
                div_input.btn_carInfoInit.click();
                fn_select("searchDList", "ds_send");
            }
            
            saveInfo = null;
            break; // End of case : searchList
            
        case "searchCarOption" : // 특별요율 조회	
			for (var i = ds_caroption.rowcount - 1; i >= 0; i--) {
				if (ds_caroption.getColumn(i, "속성01") == "첨단안전장치") {

					var aRow = ds_newSafetyDevice.addRow();
					var dCode = ds_caroption.getColumn(i, "상세코드");
					var dName = ds_caroption.getColumn(i, "상세명칭");
					
					ds_newSafetyDevice.setColumn(aRow, "보험사목록", ds_caroption.getColumn(i, "속성02"));
					ds_newSafetyDevice.setColumn(aRow, "상세코드", dCode);
					ds_newSafetyDevice.setColumn(aRow, "상세명칭", dName);
					
					switch (dCode) {
						case "ex3":  ds_newSafetyDevice.setColumn(aRow,"옵션명","cntd"); break;
						case "ex10": ds_newSafetyDevice.setColumn(aRow,"옵션명","acc");  break;
						case "ex16": ds_newSafetyDevice.setColumn(aRow,"옵션명","ldws"); break;
						case "ex18": ds_newSafetyDevice.setColumn(aRow,"옵션명","fcw");  break;
						case "ex25": ds_newSafetyDevice.setColumn(aRow,"옵션명","avm");  break;
						case "ex26": ds_newSafetyDevice.setColumn(aRow,"옵션명","absd"); break;
						case "ex27": ds_newSafetyDevice.setColumn(aRow,"옵션명","hud");  break;
						case "ex31": ds_newSafetyDevice.setColumn(aRow,"옵션명","pca");  break;
					}
					fn_concatNewSafetyDevice();

					ds_caroption.deleteRow(i);
				}
			}
            fn_concatCarOption(); // 특별요율 설정
            fn_sumAmt();
            break; // End of case : searchCarOption
        
        case "searchEtcbupum" : // 추가부속품 조회
            var ds = ds_etcbupum;
            var nRowCount = ds.rowcount;
            var nSumAmt = 0;
            var strValue = "";
            
            // 추가부속품 에디트 박스에 명칭 설정
            for(var i = 0; i < nRowCount; i++){
                var nAmt = parseInt(ds.getColumn(i, "AMT"));
                
                if(i == 0){
                    strValue = ds.getColumn(i, "상세명칭");
                    strValue = strValue + "("+nAmt+")";
                }else{
                    strValue = strValue+", "+ ds.getColumn(i, "상세명칭");
                    strValue = strValue + "("+nAmt+")";
                }
                
                nSumAmt = nSumAmt + nAmt;
            }
            
            div_input.edt_carbupum.value = strValue;
            
            //ds_send.setColumn(ds_send.rowposition, "부속품가액", nSumAmt);
            //fn_sumAmt();
            break; // End of case : searchEtcbupum
        
        case "searchCarInfo" : // 차량정보 조회
            var ds = ds_carInfo;
            var dsSend = ds_send;
            var nRow = 0;
            
            if(ds.rowcount == 0){
                alert(strMsgSpace+"설정된 보험기간에 맞는 차량정보가 없습니다.");
                return;
            }
            
            var carYear = dsSend.getColumn(nRow, "연식").substring(0, 4);
            var carMonth = dsSend.getColumn(nRow, "보험시작일자").substring(4, 6);
            
            dsSend.setColumn(nRow, "차량구분", ds.getColumn(nRow, "차량구분"));
            dsSend.setColumn(nRow, "년도", ds.getColumn(nRow, "년도"));
            dsSend.setColumn(nRow, "차량분기", ds.getColumn(nRow, "차량분기"));
            dsSend.setColumn(nRow, "등급", ds.getColumn(nRow, "차량등급"));
            dsSend.setColumn(nRow, "CC", ds.getColumn(nRow, "CC"));
            dsSend.setColumn(nRow, "톤_탑승자수", ds.getColumn(nRow, "톤_탑승자수"));
            dsSend.setColumn(nRow, "차종코드", ds.getColumn(nRow, "차종코드"));
            dsSend.setColumn(nRow, "차량명", ds.getColumn(nRow, "차량명"));
            dsSend.setColumn(nRow, "특별요율텍스트", ds.getColumn(nRow, "차량옵션"));
            dsSend.setColumn(nRow, "차량가액", ds.getColumn(nRow, "차량가액"));
            dsSend.setColumn(nRow, "연료형태", ds.getColumn(nRow, "연료형태"));
            dsSend.setColumn(nRow, "고가수리비", ds.getColumn(nRow, "고가수리비"));
            // 2025.09.17 추가 : 차량등록일 설정
            dsSend.setColumn(nRow, "차량등록일", carYear + carMonth + "01");
            
            fn_concatCarOption(); // 특별요율 설정
            fn_sumAmt();
            break; // End of case : searchCarInfo
    } // End of switch
    
    // 비교견적 저장
    if(strSvcID == "save"){
        alert(strMsgSpace+"비교견적이 저장되었습니다.");
        
        // 저장한 비교견적 정보 설정
        saveInfo = new Array();
        saveInfo[0] = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"차량번호"));
        saveInfo[1] = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"비교견적일자"));
        saveInfo[2] = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"비교견적번호"));
        
        if(saveInfo[2] == ""){
            saveInfo
        }
        
        fn_clearData(); // 초기화
        div_input.enable = false;
        
        fn_search();
    }
    
    // 비교견적 삭제
    if(strSvcID == "deleteData"){
        alert(strMsgSpace+"비교견적이 삭제되었습니다.");
        
        fn_clearData(); // 초기화
        div_input.enable = false;
        
        fn_search();
    }
    
    // 계약이관
    if(strSvcID == "saveConvertData"){
        alert(strMsgSpace+"계약체결이 완료되었습니다.");
        
        fn_clearData(); // 초기화
        div_input.enable = false;
    }
    
    // MMS
    if(strSvcID == "sendMMS"){
        alert(strMsgSpace+"발송요청완료");
        div_mms.visible = false;
    }
}

// 팝업콜백
function fn_popupCallback(strID, variant){
    // 자돋차코드 선택 - 승용차 and 승합 / 화물차
    if(strID == "carSelecter" || strID == "carSelecter2" || strID == "carForeign"){
        var div = div_input;
        var ds = ds_send;
        var nRow = ds.rowposition;
        
        if(comSys.transNullToEmpty(variant) == ""){
            return;
        }
        
        // 초기화
        ds.setColumn(nRow, "차량코드", "");
        ds.setColumn(nRow, "연식", "");
        
        ds.setColumn(nRow, "차량코드", variant.carcode);
        ds.setColumn(nRow, "연식", variant.carYear);
        
        fn_getComCode("ds_carInfo"); // 차량정보 조회
    }
    
    // 임시코드 선택
    if(strID == "carStmpCodeSelecter"){
        var ds = ds_send;
        var nRow = ds.rowposition;
        var div = div_input;
        
        if(comSys.transNullToEmpty(variant) == ""){
            return;
        }
        
        // 초기화
        ds.setColumn(nRow, "년도", "");
        ds.setColumn(nRow, "차량분기", "");
        ds.setColumn(nRow, "차량코드", "");
        ds.setColumn(nRow, "등급", "");
        ds.setColumn(nRow, "CC", ""); // cc (톤)
        ds.setColumn(nRow, "연식", "");
        ds.setColumn(nRow, "차량명", "");
        ds.setColumn(nRow, "차종코드", "");
        ds.setColumn(nRow, "톤_탑승자수", ""); // 탑승자수
        ds.setColumn(nRow, "차량가액", "");
    
        // 값설정
        ds.setColumn(nRow, "차량구분", variant.차량구분);
        ds.setColumn(nRow, "차량코드", variant.차명코드);
        ds.setColumn(nRow, "등급", variant.등급);
        ds.setColumn(nRow, "차량명", variant.차량명);
        ds.setColumn(nRow, "고가수리비", variant.고가수리비); // 2020-12-09 추가
        
        fn_sumAmt(); // 차량합계
    }
    
    //특별요율 선택
    if(strID == "caroption"){
        if(comSys.transNullToEmpty(variant) == ""){
            div_input.edt_caroption.value = "";
            ds_caroption.clearData();
            
            fn_concatCarOption(); // 특별요율 텍스트 설정
            return;
        }
        
        ds_caroption.clear();
        ds_caroption.copyData(variant);
        fn_concatCarOption(); // 특별요율 텍스트 설정
    }
    
    // 추가부속품 선택
    if(strID == "carbupum"){
        var div = div_input;
        var ds = ds_etcbupum; // 추가부속품
        var strValue = "";
        
        if(comSys.transNullToEmpty(variant) == ""){
            div.edt_carbupum.value = "";
            ds_etcbupum.clearData();
            return;
        }
        
        ds.clear();
        ds.copyData(variant.ds);
        
        // 데이터 텍스트에 출력
        for(var i = 0; i < ds.rowcount; i++){
            var strItem = ds.getColumn(i, "상세명칭");
            
            if(i == 0){
                strValue = strItem+"("+ds.getColumn(i, "AMT")+")";
            }else{
                strValue = strValue+", "+strItem+"("+ds.getColumn(i, "AMT")+")";
            }
        }
        
        if(ds.rowcount == 0){
            div.edt_carbupum.value = "";
            ds_etcbupum.clearData();
        }else{
            div.edt_carbupum.value = strValue;
        }
        
        fn_concatCarOption(); // 특별요율과 동일한 부속품이 있는 경우 특별요율에 포함
        
        ds_send.setColumn(ds_send.rowposition, "부속품가액", variant.nSumAmt);
        
        fn_sumAmt(); // 차량합계
    }
    
    // 법규위반
    if(strID == "violationOfLaw"){
        ds_send.setColumn(ds_send.rowposition,"법규위반",variant.code);
    }
    
    // 특별할증 1
    if(strID == "extraSpecial_1"){
        ds_send.setColumn(ds_send.rowposition,"특별할증_1",variant.code);
    }
    
    // 특별할증 2
    if(strID == "extraSpecial_2"){
        ds_send.setColumn(ds_send.rowposition,"특별할증_2",variant.code);
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// 공용코드 조회
function fn_getComCode(strDsName){
    var strUrl = gPATH_CAR+"select_carComCode.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    var strSvcId = "searchComCode";
    
    switch(strDsName){
        // 기본사항
        case "ds_bohum" : // 보험사
            strValueList = "gbn=comCode masterCode=00022";
            strSvcId = strSvcId+"_00022";
            break;
        case "ds_insuType" : // 보험종목
            strValueList = "gbn=comCode masterCode=00019";
            strSvcId = "searchBohumKind";
            break;
        
        // 차량관련사항
        case "ds_carKind" : // 차종
            strValueList = "gbn=comCode masterCode=00001";
            strSvcId = strSvcId+"_00001";
            break;
        case "ds_opAndEtc" : // 특별요율+추가부속품 조회
            strValueList = "gbn=carOpAndEtc";
            strSvcId = strSvcId+"_cop";
            break;
        case "ds_carInfo" : // 차량정보 조회
            var strCarCode = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "차량코드"));
            var strCarYear = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "연식"));
            var strStartDate = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "보험시작일자"));
            
            ds_carInfo.clear();
            
            switch(""){
                case strStartDate : alert(strMsgSpace+"보험기간을 입력해주세요."); return;
                case strCarCode : alert(strMsgSpace+"차량코드를 입력해주세요."); return;
                case strCarYear : alert(strMsgSpace+"연식을 입력해주세요."); return;
                default : break;
            }
            
            strValueList = "gbn=carInfo carCode="+strCarCode+" carYear="+strCarYear+" startDate="+strStartDate;
            strSvcId = "searchCarInfo";
            break;
        
        // 상담관련사항
        case "ds_planState" : // 설계상태
            strValueList = "gbn=comCode masterCode=00026";
            strSvcId = strSvcId+"_00026";
            break;
        // 담보관련사항
        case "ds_ageType" : // 연령한정
            strValueList = "gbn=comCode masterCode=00017";
            strSvcId = strSvcId+"_00017";
            break;
        case "ds_drType" : // 연령한정
            strValueList = "gbn=comCode masterCode=00018";
            strSvcId = strSvcId+"_00018";
            break;
        case "ds_din" : // 대인
            strValueList = "gbn=comCode masterCode=00011";
            strSvcId = strSvcId+"_00011";
            break;
        case "ds_damul" : // 대물배상
            strValueList = "gbn=comCode masterCode=00012";
            strSvcId = strSvcId+"_00012";
            break;
        case "ds_gip" : // 가입경력
            strValueList = "gbn=comCode masterCode=00020";
            strSvcId = strSvcId+"_00020";
            break;
        case "ds_bw" : // 법규위반
            strValueList = "gbn=comCode masterCode=00006 codeYN=Y";
            strSvcId = strSvcId+"_00006";
            break;
        case "ds_hin" : // 할인할증
            strValueList = "gbn=comCode masterCode=00002";
            strSvcId = strSvcId+"_00002";
            break;
        case "ds_thal" : // 특별할증
            strValueList = "gbn=comCode masterCode=00003";
            strSvcId = strSvcId+"_00003";
            break;
        case "ds_thsago" : // 3년간사고
            strValueList = "gbn=comCode masterCode=00021 codeYN=Y";
            strSvcId = strSvcId+"_00021";
            break;
        case "ds_sinsang" : // 자손자상
            strValueList = "gbn=comCode masterCode=00013";
            strSvcId = "searchJason";
            break;
        case "ds_mubohum" : // 무보험차
            strValueList = "gbn=comCode masterCode=00014";
            strSvcId = strSvcId+"_00014";
            break;
        case "ds_jcar" : // 자차손해
            strValueList = "gbn=comCode masterCode=00015";
            strSvcId = strSvcId+"_00015";
            break;
        case "ds_mulsa" : // 물적사고
            strValueList = "gbn=comCode masterCode=00008";
            strSvcId = strSvcId+"_00008";
            break;
        case "ds_gcd" : // 긴급출동
            strValueList = "gbn=comCode masterCode=00016";
            strSvcId = strSvcId+"_00016";
            break;
        case "ds_mai" : // 마일리지
            strValueList = "gbn=comCode masterCode=00009";
            strSvcId = strSvcId+"_00009";
            break;
        case "ds_ykm" : // 연간주행거리
            strValueList = "gbn=comCode masterCode=00010";
            strSvcId = strSvcId+"_00010";
            break;
        case "ds_naType" : // 분납
            strValueList = "gbn=comCode masterCode=00007";
            strSvcId = strSvcId+"_00007";
            break;
        case "ds_carGip" : // 차량가입경력
            strValueList = "gbn=comCode masterCode=00029";
            strSvcId = strSvcId+"_00029";
            break;
        //case "ds_gip3" : // 직전3년가입경력  // 2025-12-12 수정 사용X
            //strValueList = "gbn=comCode masterCode=00030";
            //strSvcId = strSvcId+"_00030";
            break;
        case "ds_self" : // 자사갱신여부
            strValueList = "gbn=comCode masterCode=00031";
            strSvcId = strSvcId+"_00031";
            break;
        case "ds_bwCnt" : // 법규위반 횟수, 2017-11-13 추가
			strValueList = "gbn=comCode masterCode=00032";
            strSvcId = strSvcId+"_00032";
			break;
        case "ds_otype" : // 연료구분, 2020-01-19 추가
			strValueList = "gbn=comCode masterCode=00034";
            strSvcId = strSvcId+"_00034";
			break;
        case "ds_hm" : // 고가수리비, 2020-01-19 추가
			strValueList = "gbn=comCode masterCode=00035";
            strSvcId = strSvcId+"_00035";
			break;
        case "ds_tmap" : // 티맵할인, 2022-10-24 화면보이도록추가
			strValueList = "gbn=comCode masterCode=00036";
            strSvcId = strSvcId+"_00036";
			break;
        case "ds_thsago2" : // 3년간사고요율2
            strValueList = "gbn=comCode masterCode=00038";
            strSvcId = strSvcId+"_00038";
            break;
        case "ds_childH" : // 자녀할인특약, 2023-10-31, innerDataset => 테이블로 변경
            strValueList = "gbn=comCode masterCode=00033";
            strSvcId = strSvcId+"_00033";
            break;
        default : return;
    } // End of switch
    
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal(){
    var aData = div_search.exOrg_dept.getData();
    var sDeptCd = "";

    for(var i=0; i<aData.length; i++){
        if(!Base.isEmpty(aData[i].code)){
            sDeptCd = aData[i].code;
        } // End of if
    } // End of for
    
    if(Base.isEmpty(sDeptCd) || sDeptCd == ""){
        sDeptCd = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    }
    
    return sDeptCd;
}

// 조회
function fn_select(strSvcId, strDsName){
    var strUrl = gPATH_CAR + "select_carEstimate.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var ds = ds_list;
    var nRow = ds.rowposition;
    
    var strCarNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "차량번호"));
    var strSelectDate = comSys.transNullToEmpty(ds.getColumn(nRow, "비교견적일자")); 
    var strSelectNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "비교견적번호"));
    
    switch(strSvcId){
        case "searchFCInfo" : // 담당FC 휴대폰
            var strEmpCode = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "수금사원코드"));
            
            strUrl = gPATH_CAR + "select_sawon.jsp";
            strUrlParam = "gbn=02&find1="+strEmpCode;
            strOutputDsList = strDsName+"=ds_insureCode";
            bAsync = false;
            break;
        case "searchSyCode" : // 사용인코드 조회
            var strEmpCode = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "수금사원코드"));
            var strInsuCode = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "동의회사"));
            
            strUrlParam = "gbn=syCode&empCode="+strEmpCode+"&insuCode="+strInsuCode;
            
            ds_syCode.clear();
            
            bAsync = false;
            break;
        case "searchList": // 비교견적 리스트 조회
            var div = div_search;
            var strDateType = div.cmb_dateType.value; // 기준일자
            var strStartDate = comSys.transNullToEmpty(div.cp_sDate.getData()[0]); // 시작일자
            var strEndDate = comSys.transNullToEmpty(div.cp_sDate.getData()[1]); // 종료일자
            var strBohumKind = comSys.transNullToEmpty(div.cmb_bohumKind.value); // 보험종목
            var strSuEmpCode = comSys.transNullToEmpty(div.edt_empCode.value); // 수금사원코드
            var strFilter1 = comSys.transNullToEmpty(div.cmb_filter.value); // 조회조건1
            var strFilter2 = comSys.transNullToEmpty(div.edt_filter.value); // 조회조건2
            
            var strJCode = fn_ogranLastVal(); // 점포코드
            
            var firstcount = 100;
            var nextcount = 1000;
            var totalcount = 1000000;
            
            strUrl = gPATH_CAR + "select_carEstimate_split.jsp";

            // FirstRow
            ds_list.firefirstcount = firstcount;
            ds_list.firenextcount = nextcount;
            
            strValueList = "First="+firstcount
                            +" Next="+nextcount
                            +" Count="+totalcount;
                            
            div_list.grd_list.binddataset = null; // 그리드 속도계선을 위해 바인딩 해제
            
            // 검색조건 1이 없는 경우 검색조건 2 무시
            if(strFilter1 == ""){
                strFilter2 = "";
            }
            
            strUrlParam = "gbn=list"
                          +"&dateType="+strDateType
                          +"&startDate="+strStartDate
                          +"&endDate="+strEndDate
                          +"&empCode="+gv_EmpCode
                          +"&suEmpCode="+strSuEmpCode
                          +"&bohumKind="+strBohumKind
                          +"&filter1="+strFilter1
                          +"&filter2="+strFilter2
                          +"&jCode="+strJCode;
            break;
        case "searchDList": // 비교견적 상세 조회
            strUrlParam = "gbn=dti"
                            +"&carNumber="+strCarNumber
                            +"&selectDate="+strSelectDate
                            +"&selectNumber="+strSelectNumber;
            break;
        case "searchCarOption" : // 특별요율
            strUrlParam = "gbn=caro"
                            +"&carNumber="+strCarNumber
                            +"&selectDate="+strSelectDate
                            +"&selectNumber="+strSelectNumber;
            break;
        case "searchEtcbupum" : // 추가부속품
            strUrlParam = "gbn=extbp"
                            +"&carNumber="+strCarNumber
                            +"&selectDate="+strSelectDate
                            +"&selectNumber="+strSelectNumber;
            break;
        case "searchEstList" : // 비교견적 결과
            strUrlParam = "gbn=estList"
                            +"&carNumber="+strCarNumber
                            +"&selectDate="+strSelectDate
                            +"&selectNumber="+strSelectNumber;
            break;
        case "searchPrint" : // 견적출력 - 입력정보(Dataset)
            strUrlParam = "gbn=estReport"
                            +"&carNumber="+strCarNumber
                            +"&selectDate="+strSelectDate
                            +"&selectNumber="+strSelectNumber
                            +"&printYN=입력정보";
            
            fn_select("searchPrint2","ds_print2");
            bAsync = false;
            break;
        case "searchPrint2" : // 견적출력 - 견적결과(Dataset)
            strUrlParam = "gbn=estReport"
                            +"&carNumber="+strCarNumber
                            +"&selectDate="+strSelectDate
                            +"&selectNumber="+strSelectNumber
                            +"&printYN=견적결과";
            bAsync = false;
            break;
        default : return;
    } // End of switch
    
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 저장
function fn_save(strSvcId, strDsName){
    var strUrl = gPATH_CAR+"save_carEstimate.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = "ds_input="+strDsName+":A"; // input data
    var strOutputDsList = ""; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var ds = ds_send;
    var nRow = ds.rowposition;
    
    var strCarNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "차량번호"));
    var strSelectDate = comSys.transNullToEmpty(ds.getColumn(nRow, "비교견적일자")); 
    var strSelectNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "비교견적번호"));
    
    switch(strSvcId){
        case "save" : // 비교견적 저장
            strUrlParam = "gbn=estimateSave&empCode="+gv_EmpCode;
            strInputDsList = "ds_send=ds_send:a ds_caroption=ds_caroption:a ds_etcbupum=ds_etcbupum:a ds_send2=ds_send2:a ds_newSafetyDevice=ds_newSafetyDevice:a";            
            break;

        case "saveConvertData" : // 계약이관
            ds = ds_send2;
            nRow = -1;
            
            var strCompCode = ""; // 보험사코드
            var strJgNumber = ""; // 증권번호
                var strContractDate = ""; // 계약일자
            
            for(var i = 0; i < ds.rowcount; i++){
                var yn = ds.getColumn(i, "선택여부");
                
                if(yn == "Y" || yn == "1"){
                    nRow = i;
                }
            }
            
            strCarNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "차량번호"));
            strSelectDate = comSys.transNullToEmpty(ds.getColumn(nRow, "비교견적일자")); 
            strSelectNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "비교견적번호"));
            strCompCode = comSys.transNullToEmpty(ds.getColumn(nRow, "보험사코드"));
            strJgNumber = comSys.transNullToEmpty(pdv_convertData.edt_jgNumber.value); // 증권번호
            strContractDate = comSys.transNullToEmpty(pdv_convertData.cal_contractDate.value); // 계약일자
            
            // 필수값 검사
            if(strCarNumber == "" || strSelectDate == "" || strSelectNumber == "" || strCompCode == ""){
                alert(strMsgSpace+"비교견적 저장 후 계약체결이 가능합니다.");
                return;
            }
            
            if(strContractDate == ""){
                alert(strMsgSpace+"계약일자를 입력해주세요.");
                return;
            }
            
            if(!confirm(strMsgSpace+"선택하신 보험사("+comSys.transNullToEmpty(ds.getColumn(nRow, "보험사명"))+")로 계약체결을 진행하시겠습니까?")){
                return;
            }
            
            strUrlParam = "gbn=convertData&carNumber="+strCarNumber+"&selectDate="+strSelectDate+"&selectNumber="+strSelectNumber+"&compCode="+strCompCode+"&jgNumber="+strJgNumber+"&contractDate="+strContractDate+"&empCode="+gv_EmpCode;
            break;
         case "deleteData" : // 비교견적삭제
            if(!confirm(strMsgSpace+"선택하신 비교견적을 삭제하시겠습니까?")){
                return;
            }
            
            strUrlParam = "gbn=deleteData&carNumber="+strCarNumber+"&selectDate="+strSelectDate+"&selectNumber="+strSelectNumber;
            break;
        case "saveTrffLog" : // 요율정보 로그 저장
            strUrlParam = "gbn=trffLog&empCode="+gv_EmpCode;
            break;
        case "saveEstLog" : // 비교견적 로그 저장
            strUrlParam = "gbn=estLog&empCode="+gv_EmpCode;
            break;        
        case "sendMMS" : // MMS
            strUrl = gPATH_CAR + "save_sendSMS.jsp";
            strUrlParam = "EmpCode="+gv_EmpCode;
            break;      
        default :
            return;
    } // End of switch
    
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 데이터셋의 현재 행의 상태가 추가 또는 수정인 경우 true 를 그 외의 상태인 경우 false 를 반환
function fn_checkingData(){
    var state = false;
    var ds = ds_send;
    var rowType = ds.getRowType(ds.rowposition);
    
    switch(rowType){
        case Dataset.ROWTYPE_INSERT :
            alert(strMsgSpace+"견적저장 후 사용가능합니다.");
            break;
        case Dataset.ROWTYPE_UPDATE :
            state = confirm(strMsgSpace+"입력된 사항으로 작업을 진행하시겠습니까?");
            break;
        default :
            state = true;
            break;
    }// End of siwtch
    
    return state;
}

// 특별요율 코드로 변환
function fn_caroptionTextConvert(){
	var strCarNameText = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "차량명")); // 2025.09.17 추가
    var strCarOptionText = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "특별요율텍스트"));
    var carOptionArray = null;
    var ds = ds_opAndEtc;
    var nRowCount = ds.rowcount;
    var returnObj = {strCode:"", strValue:""};
    
    // 차량기본 옵션 변환
    if(comSys.transNullToEmpty(strCarOptionText) != ""){
        strCarOptionText = strCarOptionText.replace(/\s/gi, ""); // 정확한 비교를 위해 공백제거
    
        carOptionArray = strCarOptionText.split(",");
    
        for(var i = 0; i < carOptionArray.length; i++){
            for(var j = 0; j < nRowCount; j++){
                var strEqText = ds.getColumn(j, "상세명칭");
                var strNoSpaceEqText = "";
                
                // 명칭연결
                switch(strEqText.toUpperCase()){
                    case "에어백싱글" :
                        strEqText = "AIR-S";
                        break;
                    case "에어백듀얼" :
                        strEqText = "AIR-D";
                        break;
                    case "이모빌라이져" :
                        strEqText = "IM";
                        break;
                    default : strEqText; break;
                }
                
                // 탑차의 경우 냉동탑차,내장탑차등 탑차를 포함하는 text가 있기때문에 탑차를 찾은 후 "탑차" 로 통일설정
                if(String(carOptionArray[i]).indexOf("탑차") >= 0){
                    carOptionArray[i] = "탑차";
                }
                
                // 이모빌라이저 형식이 다른 케이스 ex) IM(~17.10.10), IM
                if(String(carOptionArray[i]).indexOf("IM") >= 0){
                    carOptionArray[i] = "IM";
                }
                
                strNoSpaceEqText = strEqText.replace(/\s/gi, ""); // 정확한 비교를 위해 공백제거
                
                //trace(carOptionArray[i].toUpperCase()+"   :   "+strEqText);
                
                if(carOptionArray[i].toUpperCase() == strEqText){
                    if(returnObj.strCode == ""){
                        returnObj.strCode = ds.getColumn(j, "상세코드");
                        returnObj.strValue = strEqText;
                    }else{
                        returnObj.strCode = returnObj.strCode +"-"+ ds.getColumn(j, "상세코드");
                        returnObj.strValue = returnObj.strValue +", "+ strEqText;
                    } // End of if
                    
                    break;
                } // End of if
            } // End of for
        } // End of for
    } // End of if else

    // 특별요율과 동일한 추부속품 변환
    for(var i = 0; i < ds_etcbupum.rowcount; i++){
        for(var j = 0; j < nRowCount; j++){
            var strEqText = ds.getColumn(j, "상세명칭");
            var strNoSpaceEqText = "";
            
            strNoSpaceEqText = strEqText.replace(/\s/gi, ""); // 정확한 비교를 위해 공백제거
            
            if(ds_etcbupum.getColumn(i, "상세명칭").toUpperCase() == strEqText){
                if(returnObj.strCode == ""){
                    returnObj.strCode = ds.getColumn(j, "상세코드");
                    returnObj.strValue = strEqText;
                }else{
                    returnObj.strCode = returnObj.strCode +"-"+ ds.getColumn(j, "상세코드");
                    returnObj.strValue = returnObj.strValue +", "+ strEqText;
                } // End of if
                
                break;
            } // End of if
        } // End of for
    } // End of for
    
    return returnObj;
}

// 특별요율 텍스트 설정
function fn_concatCarOption(){
    var ds = ds_caroption;
    var strValue = comSys.transNullToEmpty(fn_caroptionTextConvert().strValue);    
	
    // 데이터 텍스트에 출력
    for(var i = 0; i < ds.rowcount; i++){    
        if(strValue == ""){
            strValue = ds.getColumn(i, "상세명칭");
        }else{
            strValue = strValue+", "+ds.getColumn(i, "상세명칭");
        }
    }
    
    div_input.edt_caroption.value = strValue;
}

// 첨단안전장치 텍스트 설정
function fn_concatNewSafetyDevice(){
    var ds = ds_newSafetyDevice;
	var strValue = "";
    // 데이터 텍스트에 출력
    for(var i = 0; i < ds.rowcount; i++){    
        if(strValue == ""){
            strValue = ds.getColumn(i, "상세명칭");
        }else{
            strValue = strValue+", "+ds.getColumn(i, "상세명칭");
        }
    }
    
    div_input.edt_newSaferyDevice.value = strValue;
}

// 차량합계 계산
function fn_sumAmt(){
    var ds = ds_send;
    var nRow = ds.rowposition;

	var strAmt1 = comSys.transNullToEmpty(ds.getColumn(nRow, "차량가액"));
	var strAmt2 = comSys.transNullToEmpty(ds.getColumn(nRow, "부속품가액"));
	var nSum = 0;
	
	strAmt1 = (strAmt1 == "") ? 0 : parseInt(strAmt1);
	strAmt2 = (strAmt2 == "") ? 0 : parseInt(strAmt2);
	
	nSum = strAmt1+strAmt2;
	
	ds.setColumn(nRow, "차량합계", (nSum == 0) ? "" : nSum);
}

// 데이터 초기화
function fn_clearData(){
    div_input.edt_caroption.value = "";
    div_input.edt_carbupum.value = "";
    div_input.edt_newSaferyDevice.value = "";

	ds_send.clearData();
	ds_send2.clearData();
	ds_caroption.clearData();
	ds_etcbupum.clearData();
	ds_newSafetyDevice.clearData();
	
	fn_concatCarOption();
}

// 요율정보 자동입력 - GA파트너 Form 방식
function fn_getTariff(){
    var header = "Content-Type:application/x-www-form-urlencoded;charset=EUC-KR\r\n"; 
    // var url = application.services["FSPService"].url+"/Car/select_tariff.jsp";
    var url = "http://182.162.100.21:6010/fsp/Car/select_tariff.jsp";

    var sendData = "inputYn=Y&cmpCode=" + gv_DB + "&empCode=" + gv_EmpCode;
    var buffer = new Buffer();
    
    var ds = ds_send;
    var nRow = ds.rowposition;
    var company = comSys.transNullToEmpty(ds_bohum.lookup("구분1",ds.getColumn(nRow,"동의회사"),"상세코드")); // GA파트너 보험사코드
    var bohumKind = comSys.transNullToEmpty(ds.getColumn(nRow,"보험종목"));
    var carNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "차량번호"));
    var userCode = ""; // 해당 원수사에 등록된 사용인코드
    var jumin = ""; // 피보험자번호
    
    var paramArray = null; // 파라미터 생성용 변수
    
    var webAct = null;
    
    // 기존에 생성된 객체가 존재하는 경우 삭제
    if(this["act_tariff"] != null){
        var rmvObj = this.removeChild("act_tariff"); 
        rmvObj.destroy();
        rmvObj = null;
    }
    
    webAct = new ActiveX();
    webAct.init("act_tariff",0,0,0,0);
    webAct.windowed = true;
    webAct.name = "act_tariff";
    webAct.progid = "{8856F961-340A-11D0-A96B-00C04FD705A2}"; // 웹브라우저-IE
    webAct.NavigateError.addHandler(fn_navigateError); // 전문에러 발생 시 이벤트
    webAct.TitleChange.addHandler(fn_tariff_TitleChange); // 전문 성공 시 이벤트
    this.addChild(webAct.name,webAct);
    webAct.show();
    
    // 사용인코드 설정
    fn_select("searchSyCode", "ds_syCode");
    userCode = comSys.transNullToEmpty(ds_syCode.getColumn(0, "등록코드"));
    
    try{
        jumin = comSys.transNullToEmpty(ds.getColumn(nRow, "피보험자번호").replace(/\s/g, ""));
    }catch(error){
        jumin = "";
    } // End of try-catch
	
	switch(""){
        case bohumKind : alert(strMsgSpace+"보험종목을 선택해주세요."); return;
        case jumin : alert(strMsgSpace+"피보험자번호를 입력해주세요."); return;
        case carNumber : alert(strMsgSpace+"차량번호를 입력해주세요."); return;
        case company : alert(strMsgSpace+"개발원조회를 선택해주세요."); return;
        case userCode :
            var msg = strMsgSpace;
            var insuName = div_input.cmb_precompany.text; // 보험사명
            
            msg = msg + "개발원 요율조회를 위해서는 해당사("+insuName+")의 사용인코드(당당FC의 사용인코드)가 있어야 합니다.";
            msg = msg + "\n사원정보에 사용인코드가 올바르게 입력되었는지확인바랍니다.";
            
            alert(msg);
            return;
        default : break;
    } // End of switch
    
    if(comSys.transNullToEmpty(ds.getColumn(nRow, "보험종목")) == ""){
        alert(strMsgSpace+"보험종목을 선택해주세요.");
        return;
    } // End of if
    
    /*
    if(bohumKind == "1" && !comSys.isRsrno(strJumin)){
        alert(strMsgSpace+"피보험자번호가 잘못되었습니다.");
        return;
    } // End of if
    
    if(bohumKind == "2" && !comSys.isRsrno(strJumin)){
        alert(strMsgSpace+"피보험자번호가 잘못되었습니다.");
        return;
    } // End of if
    */
    
    if(bohumKind == "3" && !comSys.isCompRegNo(jumin)){
        alert(strMsgSpace+"사업자번호가 잘못되었습니다.");
        return;
    } // End of if
    
    // 파라미터 정보 설정
    paramArray = new Array();
    // paramArray.push({key:"agent", value:gv_DB}); // 회사구분
    paramArray.push({key:"agent", value:carAgent}); // 회사구분
    paramArray.push({key:"company", value:company}); // 선택회사
    paramArray.push({key:"user_code", value:userCode}); // 사용인코드
    paramArray.push({key:"jumin", value:jumin}); // 피보험자번호
    paramArray.push({key:"carnumber", value:carNumber}); // 차량번호
    paramArray.push({key:"caruse", value:bohumKind}); // 보험종목
    
    // 자사갱신여부 - 2017-04-02 기준 동부화재 요율구분
    paramArray.push({key:"selfcheck", value:comSys.transNullToEmpty(ds.getColumn(nRow,"자사갱신여부"))});
    
    // 로그 ds 초기화
    ds_trffLog.clearData();
    ds_trffLog.addRow();
    
    // 쿼리스트링 및 로그정보 생성
    for(var i = 0; i < paramArray.length; i++){
        var key = paramArray[i].key;
        var value = paramArray[i].value;
        
        sendData = sendData + "&"+key+"="+value;
        ds_trffLog.setColumn(0, key, value); // 로그 정보 설정
    } // End of for
    
    ds_trffLog.setColumn(0, "ret_url", url);
    fn_save("saveTrffLog", "ds_trffLog"); // 요율정보 로그 저장
    
    buffer.appendText(sendData,"EUC-KR"); // 쿼리스트링 인코딩
    webAct.Navigate2(url, "", "_self", buffer.data, header);
    // webAct.Navigate2(url, "", "_bleank", buffer.data, header);
    
    this.setWaitCursor(true);
    this.setTimer(1, 15000);
}

// 비교견적 산출 - GA파트너 Form 방식
function fn_estimate(){
    var buffer = new Buffer();
	var strHeader = "Content-Type:application/x-www-form-urlencoded;charset=EUC-KR\r\n"; 
    // var strUrl = application.services["FSPService"].url+"/Car/gasys.jsp";
    //var strUrl = "http://182.162.100.21:6010/fsp/Car/gasys.jsp";
    var strUrl = "https://ga.gasupport.co.kr/gasys/gapcar/gasys.jsp";
    
    var strSendData = "inputYn=Y&cmpCode=" + gv_DB + "&saCode=" + gv_EmpCode;
	
	var ds = ds_send;
	var nRow = ds.rowposition;
	var div = div_input;
	var paramArray = null;
	var nParamNameSize = 0;
	var dsCarOption = ds_caroption; // 특별요율
	var strCarOptionText = ""; // 특별요율 파라미터
    var dsEtcBupum = ds_etcbupum; // 추가부속품
    var strEtcBupumText = ""; // 추가부속품 파라미터
    
    var strJumin = ""; // 피보험자번호
    var gaipGBN = div_input.cmb_bohumKind.value;
    var strBohumKind = comSys.transNullToEmpty(ds.getColumn(nRow, "보험종목"));
    var strCarNumber = comSys.transNullToEmpty(ds.getColumn(nRow, "차량번호"));
    
    var optionList = ["fcw","ldws","absd","hud","avm","acc","cntd","pca"];
    var drType = comSys.transNullToEmpty(ds.getColumn(nRow, "운전자한정"));
    
    var webAct = null;
    
    // 기존에 생성된 객체가 존재하는 경우 삭제
    if(this["act_estimate"] != null){
        var rmvObj = this.removeChild("act_estimate"); 
        rmvObj.destroy();
        rmvObj = null;
    }
    
    webAct = new ActiveX();
    webAct.init("act_estimate",0,0,0,0);
    webAct.windowed = true;
    webAct.name = "act_estimate";
    webAct.progid = "{8856F961-340A-11D0-A96B-00C04FD705A2}"; // 웹브라우저-IE
    webAct.NavigateError.addHandler(fn_navigateError); // 전문에러 발생 시 이벤트
    webAct.TitleChange.addHandler(fn_act_estimate_TitleChange); // 전문 성공 시 이벤트
    this.addChild(webAct.name,webAct);
    webAct.show();
    
    //가입구분에 따른 번호 가공로직 추가 _ 2025-12-12
    try{
		if(gaipGBN == "3")//법인
		{
			strJumin = comSys.transNullToEmpty(ds.getColumn(nRow, "피보험자번호").replace(/\s/g, ""));
        }else{ //개인
			strJumin = ds.getColumn(nRow, "피보험자번호")
					  .replace(/\s/g, "")
					  .substring(0, 7) + "000000"
        }
    }catch(error){
        strJumin = "";
    }
    
    switch(""){
        case strBohumKind : alert(strMsgSpace+"보험종목을 선택해주세요."); return;
        case strJumin     : alert(strMsgSpace+"피보험자번호를 입력해주세요."); return;
        case strCarNumber : alert(strMsgSpace+"차량번호를 입력해주세요."); return;
        
        // 요율정보
        case comSys.transNullToEmpty(ds.getColumn(nRow, "가입경력")) :
            alert(strMsgSpace+"가입경력을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "법규위반")).replace("0","") :
            alert(strMsgSpace+"법규위반을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "할인할증")) :
            alert(strMsgSpace+"할인할증을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "특별할증_1")) :
            alert(strMsgSpace+"특별할증을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "특별할증_2")) :
            alert(strMsgSpace+"특별할증을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "사고건수_3년간")) :
            alert(strMsgSpace+"3년간사고요율을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "사고점수_1년간")).replace("0","").replace(".","") :
            alert(strMsgSpace+"1년간사고점수를 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "사고점수_3년간")) :
            alert(strMsgSpace+"3년간사고점수를 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "차량가입경력")) :
            alert(strMsgSpace+"차량가입경력을 선택해주세요.");
            return;
        case comSys.transNullToEmpty(ds.getColumn(nRow, "그외_보유차량")) :
            alert(strMsgSpace+"그외 보유차량을 선택해주세요.");
            return;
        /* 2025.02.06 주석 : 미사용
        case comSys.transNullToEmpty(ds.getColumn(nRow, "자녀할인특약")) :
            alert(strMsgSpace+"자녀할인특약을 선택해주세요.");
            return;
		*/
        
        default :
            break;
    } // End of switch
    
    /*
    if(strBohumKind == "1" && !comSys.isRsrno(strJumin)){
        alert(strMsgSpace+"피보험자번호가 잘못되었습니다.");
        return;
    }
    
    
    if(strBohumKind == "2" && !comSys.isRsrno(strJumin)){
        alert(strMsgSpace+"피보험자번호가 잘못되었습니다.");
        return;
    }
    */
    
    if(strBohumKind == "3" && !comSys.isCompRegNo(strJumin)){
        alert(strMsgSpace+"사업자번호가 잘못되었습니다.");
        return;
    }
    
    if(!fn_checkConnectedCar()) { // 커넥티드카 여부 확인
		return;
    } // End of if
    
    if(drType == "14" && comSys.transNullToEmpty(ds.getColumn(nRow,"최저운전자번호"))=="") //운전자한정이 자녀한정인경우 최저운전자번호 필수 값
    {
		alert(strMsgSpace+"운전자한정이 자녀한정인 경우 최저운전자번호는 필수 값 입니다.");
        return;
    }
    
    if(drType == "13" && comSys.transNullToEmpty(ds.getColumn(nRow,"지정1인번호"))=="") //운전자한정이 지정1인인경우 지정1인번호 필수 값
    {
		alert(strMsgSpace+"운전자한정이 지정1인인 경우 지정1인번호는 필수 값 입니다.");
        return;
    }
    
    if(drType == "20" && comSys.transNullToEmpty(ds.getColumn(nRow,"배우자번호"))=="") //운전자한정이 부부한정인경우 배우자번호 필수 값
    {
		alert(strMsgSpace+"운전자한정이 부부한정인 경우 배우자번호는 필수 값 입니다.");
        return;
    }
    
	// 로그 정보 초기화
	ds_estLog.clearData();
	ds_estLog.addRow();
	
	ds_send2.clearData();
	
	paramArray = new Array();
	
	// paramArray.push({strKey:"agent", strValue:gv_DB}); // 회사구분
	paramArray.push({strKey:"agent", strValue:carAgent}); // 회사구분
	
	
	
	// 기본정보
	paramArray.push({strKey:"caruse", strValue:strBohumKind}); // 보험종목
    paramArray.push({strKey:"jumin", strValue:strJumin}); // 피보험자번호
    paramArray.push({strKey:"idate", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "보험시작일자"))});
    paramArray.push({strKey:"idate_to", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "보험종료일자"))});
    
    // 차량정보
    paramArray.push({strKey:"carcode", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "차량코드"))});
    paramArray.push({strKey:"cargrade", strValue:comSys.transNullToEmpty(div.edt_carGrade.value)}); // 차량등급
    paramArray.push({strKey:"baegicc", strValue:comSys.transNullToEmpty(div.edt_cc.value)}); // 배기량
    paramArray.push({strKey:"car_kind", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "차종코드"))});
    paramArray.push({strKey:"caryear", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "연식"))});
    paramArray.push({strKey:"people_numcc", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "톤_탑승자수"))});
    paramArray.push({strKey:"carname", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "차량명"))});
    
    // 특별요율 파라미터 형식 : code-code-code......
    for(var i = 0; i < dsCarOption.rowcount; i++){
		
        if(i == 0){
            strCarOptionText = dsCarOption.getColumn(i, "상세코드");
        }else{
            strCarOptionText = strCarOptionText+"-"+dsCarOption.getColumn(i, "상세코드");
        }
    }
    
    if(strCarOptionText == ""){
        paramArray.push({strKey:"ext_bupum", strValue:fn_caroptionTextConvert().strCode}); // 특별요율
    }else{
        paramArray.push({strKey:"ext_bupum", strValue:comSys.transNullToEmpty(strCarOptionText)+"-"+fn_caroptionTextConvert().strCode}); // 특별요율
    }
    
    // 추가부속품 파라미터 형식 : code-code-code......
    for(var i = 0; i < dsEtcBupum.rowcount; i++){
        if(i == 0){
            strEtcBupumText = dsEtcBupum.getColumn(i, "상세코드");
        }else{
            strEtcBupumText = strEtcBupumText+"-"+dsEtcBupum.getColumn(i, "상세코드");
        }
    }
    paramArray.push({strKey:"add_bupum", strValue:comSys.transNullToEmpty(strEtcBupumText)}); // 추가부속품
    
    paramArray.push({strKey:"add_bupumprice", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "부속품가액"))}); // 추가부속품가액
    paramArray.push({strKey:"carprice1", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "차량가액"))}); // 차량가액
    paramArray.push({strKey:"carprice", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "일부가액"))}); // 일부가액
    
    //paramArray.push({strKey:"buy_type", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "구입형태"))}); // 2025-12-12 수정 사용X
    
    paramArray.push({strKey:"fuel", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "연료형태"))}); // 2020-01-21 추가
    paramArray.push({strKey:"hi_repair", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "고가수리비"))}); // 2020-01-21 추가
    
    // 요율정보
    paramArray.push({strKey:"guipcarrer", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "가입경력"))});
    paramArray.push({strKey:"traffic", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "법규위반"))});
    paramArray.push({strKey:"halin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "할인할증"))});
    paramArray.push({strKey:"special_code", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "특별할증_1"))});
    paramArray.push({strKey:"special_code1", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "특별할증_2"))});
    paramArray.push({strKey:"ncr_code", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "사고건수_3년간"))});
    paramArray.push({strKey:"ss_point", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "사고점수_1년간"))});
    paramArray.push({strKey:"ss_point3", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "사고점수_3년간"))}); // 2025.10.28 수정 : ss_poin3 -> ss_point3
    paramArray.push({strKey:"car_guip", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "차량가입경력"))});
    paramArray.push({strKey:"car_own", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "그외_보유차량"))});
    
    //paramArray.push({strKey:"careercode3", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "직전3년가입경력"))}); //// 2025-12-12 수정 사용X
    
    paramArray.push({strKey:"lawcodecnt", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "법규위반횟수"))}); // 2017-11-13 추가
    paramArray.push({strKey:"ncr_code2", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "사고건수_3년간2"))}); // 2023-06-13 추가
    
    // 2020-01-21 추가, 그외사고여부
    /* 2025.11.19 유정목 : 주석, GA파트너스 그외사고여부 항목 삭제
    if(comSys.transNullToEmpty(ds.getColumn(nRow, "그외사고여부")) == "Y"){
        paramArray.push({strKey:"otheracc", strValue:"1"});
    }else{
        paramArray.push({strKey:"otheracc", strValue:""});
    } // End of if
    */
    
    // 기타특이사항
    // 2025.02.06 자녀할인특약 수정
    // paramArray.push({strKey:"child_halin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "자녀할인특약"))});
    paramArray.push({strKey:"ijumin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "자녀생년월일"))});
    paramArray.push({strKey:"fetus", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "태아여부"))});
    paramArray.push({strKey:"child_cnt", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "자녀수"))});
    
    // 2025.02.06 추가
    paramArray.push({strKey: "ubi_type", strValue: comSys.transNullToEmpty(ds.getColumn(nRow, "UBI안전운전할인종류"))});
    
    // 2022-10-24 추가
    if(comSys.transNullToEmpty(ds.getColumn(nRow, "티맵운전할인")) == ""){
        paramArray.push({strKey:"tmap_halin", strValue:"0"});
    }else{
        paramArray.push({strKey:"tmap_halin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "티맵운전할인"))});
    } // End of if-else
    
    // 2020-01-21 추가, 종교단체할인
    if(comSys.transNullToEmpty(ds.getColumn(nRow, "종교단체할인")) == "Y"){
        paramArray.push({strKey:"religionchk", strValue:"1"});
    }else{
        paramArray.push({strKey:"religionchk", strValue:""});
    } // End of if

    // 기타정보
    if(!comSys.transNullToEmpty(ds.getColumn(nRow, "지정1인번호")) == ""){
        paramArray.push({strKey:"jjumin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "지정1인번호").substr(0,7))});
    }else{
    }
     
     if(!comSys.transNullToEmpty(ds.getColumn(nRow, "최저운전자번호")) == ""){
        paramArray.push({strKey:"lowestJumin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "최저운전자번호").substr(0,7))});
    }else{
    }
    
    if(!comSys.transNullToEmpty(ds.getColumn(nRow, "배우자번호")) == ""){
        paramArray.push({strKey:"c_jumin", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "배우자번호").substr(0,7))});
    }else{
    }

    
    paramArray.push({strKey:"divide_num", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "분납"))});
    
    // 답보정보
    paramArray.push({strKey:"dambo2", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "대인2"))});
    paramArray.push({strKey:"dambo3", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "대물배상"))});
    paramArray.push({strKey:"dambo4", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "자손자상"))});
    paramArray.push({strKey:"dambo5", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "무보험차"))});
    paramArray.push({strKey:"dambo6", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "자차손해"))});
    paramArray.push({strKey:"goout1", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "긴급출동"))});
    paramArray.push({strKey:"carfamily", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "운전자한정"))});
    paramArray.push({strKey:"carage", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "연령한정"))});
    paramArray.push({strKey:"muljuk", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "물적할증"))});
    paramArray.push({strKey:"MileGbn", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "마일리지할인"))});
    paramArray.push({strKey:"MileKm", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "연간주행거리"))});
    
    // 2025.07.14 추가 : 현대_월별안전운전점수_선할인_대상여부
    paramArray.push({strKey:"hd_ubisafe", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "현대_월별안전운전점수_선할인_대상여부"))});
    // 2025.09.17 추가 : 차량등록일
    paramArray.push({strKey:"cardate", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "차량등록일"))});
    // 2025.09.29 추가 : 동일증권여부
    paramArray.push({strKey:"samepolicy", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "동일증권여부"))});
    // 2025.11.19 추가 : 무사고갱신요율
    paramArray.push({strKey:"n_renewal", strValue:comSys.transNullToEmpty(ds.getColumn(nRow, "무사고갱신요율"))});
    
    // 2025.12.15 추가 : safety_authchk
    paramArray.push({strKey:"safety_autochk", strValue:div_input.rdo_newSaferyDevice.value});
    
    // 2025.12.15 추가 : CHARSET
    paramArray.push({strKey:"charset", strValue:comSys.transNullToEmpty("utf-8")});
    
    // 2025.12.15 추가 : 첨단안정장치 적용보험사
    for (var i = 0; i < optionList.length; i++)
	{
		var opt = optionList[i]; // fcw, ldws, absd...
		var row = ds_newSafetyDevice.findRow("옵션명", opt);

		var v = (row > -1) ? ds_newSafetyDevice.getColumn(row, "보험사목록") : "";
		if (!v) v = "";
		if (v !== "" && v.charAt(v.length - 1) !== ":") v += ":";

		paramArray.push({ strKey: opt, strValue: v });
	}
    
    nParamNameSize = paramArray.length;

//		파라미터조회
//    for (var i = 0; i < paramArray.length; i++) {
//		trace(
//			"paramArray[" + i + "] "
//			+ "key=" + paramArray[i].strKey
//			+ ", value=" + paramArray[i].strValue
//		);
//	}    
       
    for(var i = 0; i < nParamNameSize; i++){
        var strKey = paramArray[i].strKey;
        try{
			var strValue = paramArray[i].strValue.replace(/\s/g, "");
        }catch(ex){
			var strValue = "";
        }
        
        strSendData = strSendData + "&"+strKey+"="+strValue;
        
        ds_estLog.setColumn(0, strKey, strValue); // 로그정보 설정
    }
    
    ds_estLog.setColumn(0, "ret_url", strUrl);
    ds_estLog.setColumn(0, "charset", "utf-8");
    
    fn_save("saveEstLog", "ds_estLog"); // 비교견적 로그 저장
    
    buffer.appendText(strSendData,"EUC-KR");
    
    webAct.Navigate2(strUrl, "", "_self", buffer.data, strHeader);
    
    this.setWaitCursor(true);
    this.setTimer(1, 15000);
}

// 분납계산
function fn_setInstallments(){
    var division = 0.0;
    var ds = ds_send2;
    var insuGbn = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"보험종목"));
    var payType = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"분납"));
    
    if(payType == "0"){
        return;
    }
    
    for(var i = 0; i < ds.rowcount; i++){
        var insuCode = ds.getColumn(i,"보험사코드");
        var price = new Array(); // 계산항목
        
        
        if(insuCode == "00025" || insuCode == "ISR209"){ // 롯데손보
            if(insuGbn == "2" || insuGbn == "3"){ // 업무용
                switch(payType){
                    case "1" : division = 1.017; break; // 2회분납
                    case "2" : division = 1.008; break; // 연속2회납
                    case "3" : division = 1.015;break; // 연속3회납
                    case "4" : division = 1.02; break; // 연속4회납
                    case "5" : division = 1.03; break; // 연속5회납
                    case "6" : division = 1.03; break; // 연속6회납
                } // End of switch
            }else{ // 개인용
                switch(payType){
                    case "1" : division = 1.019; break; // 2회분납
                    case "2" : division = 1.01; break; // 연속2회납
                    case "3" : division = 1.015;break; // 연속3회납
                    case "4" : division = 1.02; break; // 연속4회납
                    case "5" : division = 1.03; break; // 연속5회납
                    case "6" : division = 1.03; break; // 연속6회납
                } // End of switch
            } // End of if
        }else{ // 나머지 보험사
            switch(payType){
                case "1" : division = 1.01; break; // 2회분납
                case "2" : division = 1.005; break; // 연속2회납
                case "3" : division = 1.005; break; // 연속3회납
                case "4" : division = 1.01; break; // 연속4회납
                case "5" : division = 1.01; break; // 연속5회납
                case "6" : division = 1.015; break; // 연속6회납
            } // End of switch
        } // End of if-else
        
        // price.push(Math.round(parseInt(ds.getColumn(i,"대인1")) * division / 10) * 10);
        price.push(parseInt(ds.getColumn(i,"대인1")));
        
        price.push(Math.round(parseInt(ds.getColumn(i,"대인2")) * division / 10) * 10);
        
        // price.push(Math.round(parseInt(ds.getColumn(i,"대물배상")) * division / 10) * 10);
        price.push(parseInt(ds.getColumn(i,"대물배상")));
        
        price.push(Math.round(parseInt(ds.getColumn(i,"자손")) * division / 10) * 10);
        price.push(Math.round(parseInt(ds.getColumn(i,"무보험차")) * division / 10) * 10);
        price.push(Math.round(parseInt(ds.getColumn(i,"자차손해")) * division / 10) * 10);
        
        /*
            00017 : 메리츠화재 | ISR205 : 메리츠화재
            00018 : 현대해상   | ISR207 : 현대해상
            00019 : KB손보     | ISR201 : KB손보
            00020 : 한화손보   | ISR206 : 한화손보
            00021 : 삼성화재   | ISR210 : 삼성화재
            00022 : DB손보     | ISR202 : DB손보
            00023 : 흥국화재   | ISR208 : 흥국화재
            00025 : 롯데손보   | ISR209 : 롯데손보
        */
        // 삼성화재,현대해상,롯데손보 긴급출동 계산 X
        if(insuCode == "00018" || insuCode == "00021" || insuCode == "00025"){
            price.push(parseInt(ds.getColumn(i,"긴급출동")));
        }else if(insuCode == "ISR207" || insuCode == "ISR210" || insuCode == "ISR209"){
            price.push(parseInt(ds.getColumn(i,"긴급출동")));
        }else{
            price.push(Math.round(parseInt(ds.getColumn(i,"긴급출동")) * division / 10) * 10);
        } // End of if-else
        
        ds.setColumn(i,"대인1",price[0]);
        ds.setColumn(i,"대인2",price[1]);
        ds.setColumn(i,"대물배상",price[2]);
        ds.setColumn(i,"자손",price[3]);
        ds.setColumn(i,"무보험차",price[4]);
        ds.setColumn(i,"자차손해",price[5]);
        ds.setColumn(i,"긴급출동",price[6]);
        ds.setColumn(i,"총보험료",price[0]+price[1]+price[2]+price[3]+price[4]+price[5]+price[6]);
    } // End of for
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

// 요율정보(GA파트너) 결과 - 요율산출 성공 시
function fn_tariff_TitleChange(obj:ActiveX, e) {
	if(e.Text == "tariffSuccess") {
        var document = obj.Document;
		var strIdArray = null;
		var ds = ds_send;
		var nRow = ds.rowposition;
		var fSagopot = 0.0; // 1년간사고점수
		var div = div_input;
		var strCompName = div_input.cmb_company.text; // 선택회사명

		strIdArray = new Array();
		
		strIdArray.push({strColName:"보험시작일자", strParamName:"enddate"}); // 보험개시일
		
		strIdArray.push({strColName:"가입경력", strParamName:"guipcarrer"}); // 가입경력
		strIdArray.push({strColName:"법규위반", strParamName:"traffic"}); // 법규위반
		strIdArray.push({strColName:"할인할증", strParamName:"halin"}); // 할인할증
		strIdArray.push({strColName:"특별할증_1", strParamName:"special_code"}); // 특별할증_1
        strIdArray.push({strColName:"특별할증_2", strParamName:"special_code1"}); // 특별할증_2
        strIdArray.push({strColName:"사고건수_3년간", strParamName:"ncr_code"}); // 3년간사고건수
        strIdArray.push({strColName:"사고점수_1년간", strParamName:"sagopot"}); // 1년간사고점수
		strIdArray.push({strColName:"차량가입경력", strParamName:"c_guip"}); // 차량가입경력
		
		// 2022-08-26 기준, 차량정보는 현대해상만 처리됨
		if(comSys.transNullToEmpty(ds.getColumn(nRow,"동의회사")) == "ISR207"){
            strIdArray.push({strColName:"차량코드", strParamName:"hdCarcode"}); // 차량코드
            strIdArray.push({strColName:"연식", strParamName:"hdCarYear"}); // 연식
            
            // 2025.07.14 추가
            strIdArray.push({strColName:"현대_벤츠커넥티드", strParamName:"hdBenzCC"}); // 현대_벤츠커넥티드
			strIdArray.push({strColName:"현기차_동의여부", strParamName:"hdAgreeCheck"}); // 현기차_동의여부
			strIdArray.push({strColName:"현대_UBI할인_대상여부", strParamName:"hdUBI"}); // 현대_UBI할인_대상여부
			strIdArray.push({strColName:"현대_월별안전운전점수_선할인_대상여부", strParamName:"hdUBISAFE"}); // 현대_월별안전운전점수_선할인_대상여부
		} // End of if
		
		// 초기화
        div.cmb_gaipCode.value = "";
        div.cmb_bwCode.value = "";
        div.cmb_halinCode.value = "";
        div.cmb_specialCode1.value = "";
        div.cmb_specialCode2.value = "";
        div.cmb_ncrCode.value = "";
        div.cmb_fsPoint.value = "";
        div.cmb_ssPoin.value = "";
        div.cmb_carGuip.value = "";
        div.cmb_carOwn.value = "";
        
        bTrffChangeYN = true;
		
		for(var i = 0; i < strIdArray.length; i++){
            var strColName = strIdArray[i].strColName;
            var strParamName = strIdArray[i].strParamName;
		
            var strValue = comSys.transNullToEmpty(document.getElementById(strParamName).value).replace(/\s/g, "");
            
            // 차명코드 없는 경우는 설정안함
            if(strColName == "차량코드" && strValue == ""){
                continue;
            } // End of if
            
            // 연식 없는 경우는 설정안함
            if(strColName == "연식" && strValue == ""){
                continue;
            } // End of if
            
            switch(strColName){
                case "보험시작일자" : // 보험개시일이 존재하는 경우 "보험시작일자", "보험종료일자"(1년 후) 설정
                    if(strValue != ""){
                        alert(strMsgSpace+"보험개시일이 설정되었습니다, 보험기간을 확인하시기 바랍니다.");
                        ds.setColumn(nRow, "보험시작일자", strValue);
                        // ds.setColumn(nRow, "보험종료일자", gfn_addMonth(strValue,12));
                        ds.setColumn(nRow, "보험종료일자", Base.date.addMonth(strValue,12));
                    }
                    break;
                default :
                    ds.setColumn(nRow, strColName, strValue);
                    break;
            } // End of switch
		}
		
		// 요율정보가 잘못되었을 경우 - 개인용/업무용개인
		if(ds.getColumn(nRow, "보험종목") != "3" && ds.getColumn(nRow, "법규위반") == "0"){
           var strMsg = strMsgSpace;
            
            strMsg = strMsg + "개발원 보험 갱신율 데이터가 조회되지 않습니다.";
            strMsg = strMsg + "\n피보험자번호, 차량번호, 담당FC(산출 시 담당FC의 사용인정보를 사용) 재확인 또는 비교견적 및 계약체결을 위한 해당사("+strCompName+")에 사전조회동의 여부를 확인바랍니다.";
            alert(strMsg);
            
            this.killTimer(1);
            this.setWaitCursor(false);
            return;
		}
		
		// 요율정보가 잘못되었을 경우 - 업무용법인
		if(ds.getColumn(nRow, "보험종목") == "3" && ds.getColumn(nRow, "할인할증") == ""){
            var strMsg = strMsgSpace;
            
            strMsg = strMsg + "개발원 보험 갱신율 데이터가 조회되지 않습니다.";
            strMsg = strMsg + "\n피보험자번호, 차량번호, 담당FC(산출 시 담당FC의 사용인정보를 사용) 재확인 또는 해당사("+strCompName+") 전산에서 재확인 하시기 바랍니다.";
            
            alert(strMsg);
            
            this.killTimer(1);
            this.setWaitCursor(false);
            return;
		}
		
		// 2016.06.28 기준 - GA파트너에서 사고건수가 없는 경우 값을 리턴하지 않기 때문에 없는 경우 3년간무사고 처리
		if(ds.getColumn(nRow, "사고건수_3년간") == ""){
            ds.setColumn(nRow, "사고건수_3년간", "N");
		}
		
		// 데이터 형변환 - 1년간사고점수
		try{
            fSagopot = (ds.getColumn(nRow, "사고점수_1년간") == "") ? 0.0 : parseFloat(ds.getColumn(nRow, "사고점수_1년간"));
		}catch(error){
            fSagopot = 0.0;
		}
		
		// 2016.06.29 기준 - 3년간사고점수는 GA파트너에서 제공되지 않음, 사용자 직접선택 또는 1년간사고점수로 유추
		if(fSagopot <= 0.0){ // 1년간사고점수가 0.0인 경우 3년간사고점수 입력알림표시
            div_input.cmb_fsPoint.index = 0;

            if(comSys.transNullToEmpty(ds.getColumn(nRow, "사고건수_3년간")) == "N"){
                div_input.cmb_ssPoin.index = 0;
            }else{
                alert(strMsgSpace+"3년간사고점수를 선택해주세요.");
            }
		}else if(fSagopot > 0.0 && fSagopot <= 0.5){
            ds.setColumn(nRow, "사고점수_1년간", "1");
            ds.setColumn(nRow, "사고점수_3년간", "1");
		}else if(fSagopot > 0.5){
            ds.setColumn(nRow, "사고점수_1년간", "2");
            ds.setColumn(nRow, "사고점수_3년간", "2");
		} // End of if-else : 사고점수 설정
		
		// 2016.06.29 기준 - 그외_보유차량은 GA파트너에서 제공되지 않음, 차량가입경력에 따라 그외_보유차량 설정
		if(ds.getColumn(nRow, "차량가입경력") == ""){
            // 차량가입경력이 없는경우 가입경력을 기준으로 설정
            switch(comSys.transNullToEmpty(ds.getColumn(nRow, "가입경력"))){
                case "B1" : // 1년미만
                    ds.setColumn(nRow, "차량가입경력", "1");
                    break;
                case "B2" : // 2년미만
                    ds.setColumn(nRow, "차량가입경력", "2");
                    break;
                case "B3" : // 3년미만
                    ds.setColumn(nRow, "차량가입경력", "31");
                    break;
                default :
                    ds.setColumn(nRow, "차량가입경력", "4");
                    break;
            }
            
            ds.setColumn(nRow, "그외_보유차량", "1");
		}else{
            ds.setColumn(nRow, "그외_보유차량", "2");
		}
		
		// 업무용법인인 경우
		if(ds.getColumn(nRow, "보험종목") == "3"){
                ds.setColumn(nRow, "법규위반", "B171");
		}
		
		// 2025.07.14 추가 : 커넥티드카 UBI할인 대상여부
		if(ds.getColumn(nRow, "현대_UBI할인_대상여부") == "1") {
			div_input.cbo_ubiType.value = "cn";
			
			alert("UBI 안전운전점수 확인하여 입력해주세요.", "I");
		}
		
		// 2025.07.14 추가 : 커넥티드카 UBI 월별안전운전점수 선할인 대상여부 - UBI선할인
		if(ds.getColumn(nRow, "현대_월별안전운전점수_선할인_대상여부") == "1") {
			div_input.chk_addDiscount.value = "1";
		}
		
		this.killTimer(1);
		this.setWaitCursor(false);
		
		if(comSys.transNullToEmpty(ds.getColumn(nRow, "차량코드")) != "" && comSys.transNullToEmpty(ds.getColumn(nRow, "연식")) != ""){
            fn_getComCode("ds_carInfo");
		} // End of if
	} // End of if : 요율정보 검색
	
	// 2025.11.19 유정목 : 무사고갱신요율 자동 체크
	fn_validateNRenewalAutoCheck();
}

// 비교견적(GA파트너) 결과 - 견적결과산출 성공 시
function fn_act_estimate_TitleChange(obj:ActiveX, e) {
    if(e.Text == "DataSucc") {
        var document = obj.Document;
		var dsBohum = ds_bohum; // 보험사 정보
		var dsBohumCount = dsBohum.rowcount;
		var ds = ds_send2; // 비교견적결과
		
		var paramMatchArray = null; // 파라미터 정보
		var nParamCount = 0;
		
		// 파라미터 설정 및 파라미터별 DataSet 칼럼 연결
		paramMatchArray = new Array();
		paramMatchArray.push({strColName:"총보험료", strParam:"tot"});
		paramMatchArray.push({strColName:"대인1", strParam:"man1"});
		paramMatchArray.push({strColName:"대인2", strParam:"man2"});
		paramMatchArray.push({strColName:"대물배상", strParam:"mul"});
		paramMatchArray.push({strColName:"자손", strParam:"sin"});
		paramMatchArray.push({strColName:"무보험차", strParam:"mu"});
		paramMatchArray.push({strColName:"자차손해", strParam:"car"});
		paramMatchArray.push({strColName:"긴급출동", strParam:"goout"});
		paramMatchArray.push({strColName:"메세지", strParam:"msg"});
		nParamCount = paramMatchArray.length;
		
		ds.clearData();
		
		// 비교견적 결과 생성
		for(var i = 0; i < dsBohumCount; i++){
            // 보험사코드 - 0:GA파트너코드, 1:GA서포트코드
            var compCodeArray = [dsBohum.getColumn(i, "상세코드"), dsBohum.getColumn(i, "구분1")];
            var strCompName = dsBohum.getColumn(i, "구분2"); // 보험사명
            var nRow = ds.addRow();
            
            ds.setColumn(nRow, "선택여부", "1"); // 기본적으로 선택(체크)
            ds.setColumn(nRow, "보험사코드", compCodeArray[1]);
            ds.setColumn(nRow, "보험사명", strCompName);
            
            // 데이터 설정
            for(var j = 0; j < nParamCount; j++){
                var strColName = paramMatchArray[j].strColName;
                var strParamId = paramMatchArray[j].strParam;
                
                try{
					// id 형식 = 보험사코드_항목 - 2016.07.03 기준 GA파트너에서 보험사별로 파라미터 리턴
					var strValue = comSys.transNullToEmpty(document.getElementById(compCodeArray[0]+"_"+strParamId).value);
                }catch(error){
					var strValue = "";
                }
                
                if(strParamId != "msg"){
                    strValue = Math.round(strValue);
                }
                
                ds.setColumn(nRow, strColName, strValue);
            } // End of for
		} // End of for
		//첨단안전장치 자동반영일 때 초기화해주기
		if(div_input.rdo_newSaferyDevice.value == 1){
			ds_newSafetyDevice.clearData();
			var doc = obj.Document;
			var all = doc.all;

			for (var i = 0; i < all.length; i++) {
				
				var el = all.item(i);
				if (!el || !el.id) continue;

				if (el.id.indexOf("_auto") == -1) continue;

				var optionName = el.id.replace("_auto", "");

				var v = "";
				try {
					if (el.value !== undefined) {
						v = el.value;
					} else if (el.innerText !== undefined) {
						v = el.innerText;
					}
				} catch (e) {
					v = "";
				}

				if (v == "") continue;

				var nRow = ds_newSafetyDevice.addRow();
				switch (optionName) {
							case "cntd":  
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","커넥티드카");
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex3");
								break;
							case "acc": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","크루즈컨트롤");  
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex10");
								break;
							case "ldws": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","차선이탈"); 
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex16");
								break;
							case "fcw": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","전방충돌방지");  
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex18");
								break;
							case "avm": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","어라운드뷰모니터");  
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex25");
								break;
							case "absd": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","후측방"); 
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex26");
								break;
							case "hud": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","헤드업디스플레이");  
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex27");
								break;
							case "pca": 
								ds_newSafetyDevice.setColumn(nRow,"상세명칭","주차충돌방지");  
								ds_newSafetyDevice.setColumn(nRow,"상세코드","ex31");
								break;
						}
				ds_newSafetyDevice.setColumn(nRow, "옵션명", optionName);
				ds_newSafetyDevice.setColumn(nRow, "보험사목록", v);
			}
			
			fn_concatNewSafetyDevice();
		}
		
		fn_setInstallments(); // 분납
		
		ds.keystring = "";
		ds.keystring = "S:+총보험료+보험사명"; // 낮은 보험료 순 정렬
		
		// 2025.05.28 추가 : 강현미 팀장 요청, MG손보 결과 삭제
		ds.deleteRow(ds.findRow("보험사코드", "ISR203"));
		
		ds.selectRow(0);
		
		this.killTimer(1);
		this.setWaitCursor(false);
		alert(strMsgSpace+"견적결과는 견적저장을 이용해 저장해주셔야 정상반영됩니다.");
	} // End of if
}

// ActiveX 에러 발생 시 이벤트 발생
// 2016.07.02 기준 - GA파트너에서 에러코드 또는 에러메세지를 따로 리턴하지 않기때문에 에러처리를 정확하게 할 수 없음
function fn_navigateError(obj:ActiveX, e)
{
    var bError = false;
    
    this.setWaitCursor(false);
    this.killTimer(1);
    
    switch(e.StatusCode){
        case 403 : bError = !bError; break;
        case 404 : bError = !bError; break;
        case 500 : bError = !bError; break;
        default : return;
    }
    
    if(bError){
        alert(strMsgSpace+"필수항목(붉은색) 및 산출관련항목이 모두 입력 되었는지 확인해주세요.");
    }
}

// 팝업열기
function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo){
    var strService = "Car"; // 호출할 폼의 상대경로
    var strFormName = ""; // 팝업화면
    var objPopupParam = {strPopupId:"",strCallback:"fn_popupCallback"}; // 팝업 파라미터
    
    // 버튼별 설정
    switch(obj.name){
        case "btn_fndsawon" : // 수금사원 찾가 - 검색조건
            objPopupParam.strPopupId = "fndsawon";
            strService = "Insaorg";
            strFormName = "SawonList_p01";
            break;
        case "btn_fndsawon2" : // 수금사원 찾가 - 입력
            objPopupParam.strPopupId = "fndsawon2";
            strService = "Insaorg";
            strFormName = "SawonList_p01";
            break;
    
        case "btn_carSel" : // 승용차선택
            objPopupParam.strPopupId = "carSelecter";
            objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarSelecterF";
            break;
        case "btn_carSel2" : // 자동차코드 선택 - 승합 / 화물차
            objPopupParam.strPopupId = "carSelecter2";
            objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarSelecter2F";
            break;
        case "btn_tmpCodeSel" : // 임시코드 선택
            objPopupParam.strPopupId = "carStmpCodeSelecter";
            objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarTempCodeF";
            break;
        case "btn_exCarSel" : // 외제차 선택
            objPopupParam.strPopupId = "carForeign";
            objPopupParam.popStartDate = ds_send.getColumn(ds_send.rowposition,"보험시작일자");
            strFormName = "popCarForeignF";
            break;
        case "btn_extBupum" : // 특별요율 선택
            objPopupParam.strPopupId = "caroption";
            strFormName = "popCarUnicF2";
            objPopupParam.popDs = ds_caroption;
            break;
        case "btn_addBupum" : // 추가부속품
            objPopupParam.strPopupId = "carbupum";
            strFormName = "popCarEtcPartF";
            objPopupParam.popDs = ds_etcbupum;
            break;
        case "btn_searchVOL" : // 법규위반
            objPopupParam.strPopupId = "violationOfLaw";
            objPopupParam.popCode = ds_send.getColumn(ds_send.rowposition,"법규위반");
            strFormName = "popCarViolationOfLawF";
            break;
        case "btn_searchExtraSPC_1" : // 특별할증 1
            objPopupParam.strPopupId = "extraSpecial_1";
            objPopupParam.popCode = ds_send.getColumn(ds_send.rowposition,"특별할증_1");
            strFormName = "popCarExtraSpecialF";
            break;
        case "btn_searchExtraSPC_2" : // 특별할증 2
            objPopupParam.strPopupId = "extraSpecial_2";
            objPopupParam.popCode = ds_send.getColumn(ds_send.rowposition,"특별할증_2");
            strFormName = "popCarExtraSpecialF";
            break;
        case "btn_newSafetyDevice" : // 첨단안전장치
            objPopupParam.strPopupId = "newSafetyDevice_1";
            strFormName = "popCarNewSafetyDeviceF";
            objPopupParam.sendDs = ds_newSafetyDevice;
            objPopupParam.rdo_value = div_input.rdo_newSaferyDevice.value;
            break;
            
        case "btn_fax" : // fax 미리보기 화면 생성
            if(!fn_checkingData()){
                return;
            }
            
            objPopupParam.strPopupId = "carEstimateFax";
            strFormName = "popCarEstimateFaxF";
            
            objPopupParam.popCarNumber = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"차량번호"));
            objPopupParam.popSelectDate = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"비교견적일자"))
            objPopupParam.popSelectNumber = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition,"비교견적번호"))
            objPopupParam.popCarOption = comSys.transNullToEmpty(div_input.edt_caroption.value); // 특별요율
            objPopupParam.popAddBupum = comSys.transNullToEmpty(div_input.edt_carbupum.value); // 추가부속품
            break;
        default : return;
    } // End of switch
    
    var rtn = comSys.openPopup(
                    strService+"::"+strFormName+".xfdl"
                    ,objPopupParam.strPopupId
                    ,objPopupParam
              );
    
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    switch(objPopupParam.strPopupId){
        case "fndsawon" : // 수금사원 찾가 - 검색조건
            div_search.edt_empCode.value = rtn[0]; 
			div_search.edt_empName.value = rtn[1]; 
            break;
        case "fndsawon2" : // 수금사원 찾가 - 입력
            ds_send.setColumn(ds_send.rowposition, "수금사원코드", rtn[0]);
            ds_send.setColumn(ds_send.rowposition, "수금사원명", rtn[1]);
            break;
        case "newSafetyDevice_1" : // 첨단안전장치- 입력
		
		if(rtn.isChange == true && div_input.rdo_newSaferyDevice.value == 1){
			div_input.rdo_newSaferyDevice.value = 0;
		}
		
		var deviceArr = [];
		var ds = ds_newSafetyDevice;

		ds.clearData();

		var detailCodeMap = {
			fcw  : "ex18",
			ldws : "ex16",
			absd : "ex26",
			hud  : "ex27",
			avm  : "ex25",
			acc  : "ex10",
			pca  : "ex31",
			cntd : "ex3"
		};

		for (var key in rtn.options) {

			var opt = rtn.options[key];

			// 화면 표시용 옵션명
			deviceArr.push(opt.name);

			var row = ds.addRow();

			ds.setColumn(row, "옵션명", opt.code);        // fcw, ldws
			ds.setColumn(row, "보험사목록", opt.value);   // ss:sd:lg

			
			var detailCode = detailCodeMap[opt.code] || "";
			ds.setColumn(row, "상세코드", detailCode);
		}

		div_input.edt_newSaferyDevice.value = deviceArr.join(", ");

		break;
			

    } // End of switch
}

// 수금사원 초기화
function fn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(obj.name){
        case "btn_clearEmp" : // 수금사원 초기화 - 검색조건
            div_search.edt_empCode.value = "";
            div_search.edt_empName.value = "";
            break;
        case "btn_clearEmp2" : // 수금사원 최고화 - 입력
            ds_send.setColumn(ds_send.rowposition, "수금사원코드", gv_EmpCode);
            ds_send.setColumn(ds_send.rowposition, "수금사원명", gv_EmpName);
            break;
	}
}

// 견적출력
function fn_btn_report_onclick(obj:Button,  e:ClickEventInfo){
    var strService = "Car";
    var strFormName = "popCarReportViewerF"; // 팝업화면
    
    var objPopupParam = null; // 팝업 파라미터
    
    var strCarNumber = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "차량번호"));
    var strSelectDate = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "비교견적일자")); 
    var strSelectNumber = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "비교견적번호"))
    
    var strCarOption = comSys.transNullToEmpty(div_input.edt_caroption.value); // 특별요율
    var strCarbupum = comSys.transNullToEmpty(div_input.edt_carbupum.value); // 추가부속품

    if(!fn_checkingData()){
        return;
    }
    
    fn_select("searchPrint", "ds_print");
            
    objPopupParam = {
        popId:"carPrint"
        ,popTitle:"자동차보험 비교견적"
        ,popTitleDiv:true
        ,popJrfName:"megaNet/megaNet_carEstimate"
        ,popArgs:"carOption#"+strCarOption+"#"
                    +"etcbupum#"+strCarbupum+"#"
        ,popDataList:[ds_print,ds_print2]
    };
    
    var rtn = comSys.openPopup(
                    strService+"::"+strFormName+".xfdl"
                    ,objPopupParam.popId
                    ,objPopupParam
              );
}

// MMS 발송 기본메세지 생성 및 발송화면 출력
function fn_btn_createMMS(obj:Button,  e:ClickEventInfo){
	var strMsg = "";
	
	var ds = ds_send;
	var nRow = ds.rowposition;
	var textFomat = null;
	
	var mmsDs = ds_mmsAndFax;
	var mmsRow = -1;
	
	if(!fn_checkingData()){
        return;
    }
	
	mmsDs.clearData();
	mmsRow = mmsDs.addRow();
	
	fn_select("searchFCInfo","ds_fc"); // 담당FC 정보 조회
	
	mmsDs.setColumn(mmsRow, "송신번호", ds_fc.getColumn(0,"휴대폰"));
	mmsDs.setColumn(mmsRow, "송신자명", ds_fc.getColumn(0,"사원명"));
	mmsDs.setColumn(mmsRow, "수신번호", "");
	mmsDs.setColumn(mmsRow, "수신자명", ds.getColumn(nRow,"피보험자명"));
	mmsDs.setColumn(mmsRow, "제목", ds.getColumn(nRow,"피보험자명")+"님의 자동차보험입니다.");
	
	strMsg = strMsg + ds.getColumn(nRow,"피보험자명")+"님의";
	strMsg = strMsg + "\r\n자동차보험입니다.";
	
	// 날짜형식 설정
	strMsg = strMsg + "\r\n\r\n보험시작일";
	textFomat = new Calendar("textFomat", 10, 10, 100, 100);
    textFomat.dateformat = "yyyy-MM-dd";
    this.addChild(textFomat.name, textFomat); 
    textFomat.value = comSys.transNullToEmpty(ds.getColumn(nRow,"보험시작일자"));
    textFomat.show();
	strMsg = strMsg + "\r\n"+textFomat.text;
	this.removeChild(textFomat.name); 
    textFomat.destroy(); 
    textFomat = null;
	
	strMsg = strMsg + "\r\n"+ds.getColumn(nRow,"차량번호");
	strMsg = strMsg + "\r\n"+ds.getColumn(nRow,"차량명");
	strMsg = strMsg + "\r\n"+ds_ageType.lookup("상세코드", ds.getColumn(nRow,"연령한정"), "상세명칭");
	strMsg = strMsg + "\r\n"+ds_drType.lookup("상세코드", ds.getColumn(nRow,"운전자한정"), "상세명칭");

	// 보험료 생성
	strMsg = strMsg + "\r\n";
	strMsg = strMsg + "\r\n보험료 비교금액";
	// 보험료 콤마처리(,)를 위한 MaskEdit 생성
	textFomat = new MaskEdit("textFomat", 10, 10, 100, 100);
    textFomat.mask = "9,999";
    this.addChild(textFomat.name, textFomat); 
    textFomat.show();
    // 보험료 값 설정
	for(var i = 0; i < ds_send2.rowcount; i++){
        var insuName = ds_send2.getColumn(i,"보험사명");
        var selectInsu = ds_send2.getColumn(i,"선택여부");
        
        if(selectInsu == "1" || selectInsu == "Y"){
            textFomat.value = ds_send2.getColumn(i,"총보험료");
            strMsg = strMsg + "\r\n"+insuName+" "+textFomat.text+" 원";
        }else{
            textFomat.value = "";
        }
	}
	// 보험료 콤마처리(,)를 위한 MaskEdit 삭제
    this.removeChild(textFomat.name); 
    textFomat.destroy(); 
    textFomat = null;
    strMsg = strMsg + "\r\n";
	
	strMsg = strMsg + "\r\n담당자 "+div_input.edt_empName2.value+"입니다.";
	
	strMsg = strMsg + "\r\n* 비교견적보험료이며 실재 가입시";
	strMsg = strMsg + " 보험료가 상이하거나 보험 인수 거절이 될수 있습니다.";
	
	mmsDs.setColumn(mmsRow, "본문", strMsg);
	
	// div_mms.position2 = "absolute l:32.32% w:377 t:236 h:466";
	div_mms.position2 = "absolute l:32.32% w:393 t:236 h:466";
	
	div_mms.visible = true;
	div_mms.setFocus();
}

// 항목별 도움말
function btn_comment_onclick(obj:Button,  e:ClickEventInfo){
    var strTitle = ""; // 도움말 제목
    var strMsg = ""; // 메세지
    
    pdv_comment.closePopup();
    pdv_comment.div_search.stc_title.text = "";
    pdv_comment.tea_comment.value = "";
    
    switch(obj.name){
        //case "btn_comment" : // 구입형태 // 2025-12-12 수정 사용X
            //strTitle = "[ 차량 구입 형태 ]";

            //strMsg = strMsg + "※ 적용 원수사 및 보험종목 : 롯데 개인용";
            //strMsg = strMsg + "\n※ 적용 대상 : 피보험자 가입경력 1년이상이며 차량연식 7년이하 인 경우";
            //strMsg = strMsg + "\n※ 선택 방법 : 해당 차량의 구입 형태를 선택한다.";
            //break;
        case "btn_comment2" : // 1년간사고점수
            strTitle = "[ 1년간 사고점수 ]";

            strMsg = strMsg + "현대해상의 경우 \"직전 1년간 사고점수\"로 요율을 산정함.";
            strMsg = strMsg + "\n(2건이상 사고인 경우 최고 점수를 기준으로 함.)";
            strMsg = strMsg + "\n\n※ 개발원에서 제공되는 1년간 사고점수는 사고점수의 합이므로 주의요망 !!";
            break;
        case "btn_comment3" : // 3년간사고점수
            strTitle = "[ 3년간 사고점수 ]";

            strMsg = strMsg + "아래의 원수사는 3년간 사고점수의 합을 기준으로 요율 산정 함.(개발원 미제공)";
            strMsg = strMsg + "\n\n※ 적용 대상 원수사 : 동부, 롯데, KB, 한화, 삼성, 흥국";
            break;
        case "btn_comment4" : // 차량가입경력
            strTitle = "[ 차량 가입경력 ]";
            
            strMsg = strMsg + "적용대상 차량의 가입기간 으로 산정함.";
            strMsg = strMsg + "\n\n※ 적용대상 : 개인용, 업무용 개인 (단, 현대,흥국은 법인도 적용대상)";
            strMsg = strMsg + "\n※ 범례 : 신차 또는 중고차 구매후 보험 최초 가입시 해당 차량가입 경력은 1년미만임";
            strMsg = strMsg + "\n※ 단, 신규가입이 아닌 차량대체를 통한 배서가 발생한 경우, 기존 차량의 가입경력을 승계함";
            break;
        case "btn_comment5" : // 그 외 보유차량
            strTitle = "[ 그 외 보유차량 이란? ]";

            // strMsg = strMsg + "※ 피보험 대상 차량 외에 보유하고 있는 차량 여부와 종류를 선택한다.";
            // strMsg = strMsg + "\n※ 만약, 피보험 대상 차량 외에 보유하고 있는 차량 대수가 2대 이상이고";
            // strMsg = strMsg + "\n    \"승용, 업무용소형\" 과 \"1,2,3종 승합/화물\" 에 속하는 차량을";
            // strMsg = strMsg + "\n    모두 보유한 경우 \"승용, 업무용소형\"을 선택해야 한다.";
            // strMsg = strMsg + "\n\n* 업무용소형은 경화물, 경승합, 4종화물을 의미한다.";
            // 2022-11-21 수정
            strMsg = strMsg + "※ 피보험 대상 차량 외에 보유하고 있는 차량정보를 선택한다.";
            strMsg = strMsg + "\n※ 만약, 피보험 대상 차량 외에 보유하고 있는 차량 대수가 2대 이상이고";
            strMsg = strMsg + "\n  \"승용, 업무용소형\" 과 \"1,2,3종 승합/화물\" 에 속하는 차량을";
            strMsg = strMsg + "\n  모두 보유한 경우, 승용,업무용소형 차종의 보유대수를 확인 후";
            strMsg = strMsg + "\n  1대 / 2대이상을 구분하여 \"승용, 업무용소형\"을 선택한다.";
            strMsg = strMsg + "\n\n* 업무용소형은 경화물, 경승합, 4종화물을 의미한다.";
            break;
        case "btn_comment6" : // 자녀할인특약
            strTitle = "[ 자녀 할인 특약 ]";

            strMsg = strMsg + "※ 적용 대상 : 보험개시일 기준 만 6세 이하 부양자녀가 있는 고객";
            strMsg = strMsg + "\n※ 적용 보험 종목 : 개인용";
            break;
        case "btn_comment7" : // 지정1인번호
            strTitle = "[ 지정1인번호 ]";

            strMsg = strMsg + "※ 입력형식 : 주민등록번호 앞자리(6 자리)+주민등록번호 뒷자리 첫번째 숫자(1 자리)";
            break;
        case "btn_comment8" : // 최저운전자번호
            strTitle = "[ 최저운전자번호 ]";

            strMsg = strMsg + "※ 입력형식 : 주민등록번호 앞자리(6 자리)+주민등록번호 뒷자리 첫번째 숫자(1 자리)";
            break;
        case "btn_comment9" : // 배우자번호
            strTitle = "[ 배우자번호 ]";

            strMsg = strMsg + "※ 입력형식 : 주민등록번호 앞자리(6 자리)+주민등록번호 뒷자리 첫번째 숫자(1 자리)";
            break;
        case "btn_comment10" : // 배우자번호
            strTitle = "[ 차량정보 입력 ]";
            
            strMsg = strMsg + "※ 차량년식의 A, B 구분은 최근 6개월 이내에 출고된 차량은 A, 이후에 출고된 차량은 B로 구분 합니다.";
            strMsg = strMsg + "\n";
            strMsg = strMsg + "※ 차량가액은 (4)분기 별로 변경 됩니다.";
            strMsg = strMsg + "\n";
            strMsg = strMsg + "※ 차량코드 직접입력시";
            strMsg = strMsg + "\n    - 차량코드와 연식을 입력하고 엔터키를 누르면 해당하는 차량관련 사항이 적용됩니다.";
            break;
        case "btn_comment11" : // 담당FC 설명
            strTitle = "[ 요율자동산출 ]";
            strMsg = strMsg + "※ 요율자동산출시에 사원정보에 입력된 담당FC의 사용인코드로 조회가 이루어 집니다.";
            strMsg = strMsg + "\n\n※ 사용인정보에 입력된 사용인코드가 맞지 않는 경우 또는 담당FC가 원수사에 동의서를";
            strMsg = strMsg + "제출한 담당FC와 동일인이 아닌 경우 정상조회가 되지 않습니다.";
            break;
        case "btn_comment14" : // 동의회사 설명
            strTitle = "[ 개발원조회 ]";
            strMsg = strMsg + "※ 개발원 요율조회를 위해 동의서를 제출한 원수사 선택";
            strMsg = strMsg + "\n\n";
            strMsg = strMsg + "※ 개발원조회시 갱신적용평가기간을 이용하여 보험시기를";
            strMsg = strMsg + "\n 적용하고 있으나 일부 정확하지 않은 경우가 있어";
            strMsg = strMsg + "\n 반드시 원수사 전산에서 정확한 기간을 확인 부탁드립니다.";
            break;
        case "btn_comment15" : // 선택회사 설명
            strTitle = "[ 선택회사 ]";
            strMsg = strMsg + "※ 비교견적 후 최종선택된 회사를 표기하기위한 항목입니다";
            strMsg = strMsg + "\n (개발원조회시 또는 견적산출시 영향을 주는 항목이 아닙니다.)";
            break;
        case "btn_comment16" : // 선택회사 설명
            strTitle = "[ 견적결과 ]";
            
            strMsg = strMsg + "※ 견적출력";
            strMsg = strMsg + "\n 비교견적 출력시 보험사를 선택하여 출력하는경우";
            strMsg = strMsg + "\n 선택한 보험사를 선택후 저장을 한번 더 해주셔야만 ";
            strMsg = strMsg + "\n 정상적으로 선택 보험사가 반영됩니다.";
            break;
        //case "btn_comment17" : // 직전3년가입경력 설명 // 2025-12-12 수정 사용X
            //strTitle = "[ 직전3년가입경력 ]";
            
            //strMsg = strMsg + "※ 적용대상 : 동부화재 개인용  ";
            //strMsg = strMsg + "\n\n※ 내 용";
            //strMsg = strMsg + "\n- 동부 개인용의 경우, 3년간 사고요율을 평가하는 가입경력 기준을";
            //strMsg = strMsg + "\n   직전 3년 가입경력으로 함.";
            //strMsg = strMsg + "\n- 직전 3년 가입경력은 직전3년(세부기준은 아래와 같음) 동안";
            //strMsg = strMsg + "\n   실제로 보험에 가입한 기간 ";
            //strMsg = strMsg + "\n- 세부기준 : 할인할증 평가기준 과거3년의 평가기간 초일부터";
            //strMsg = strMsg + "\n   갱신계약 책임개시일까지  ";
            //strMsg = strMsg + "\n\n- 개발원에서 미제공 되는 데이터로 꼭 수동입력해야합니다. ";
            break;
		case "btn_comment18" : // 법규위반 횟수 설정
			strTitle = "[ 법규위반 횟수 ]";
			strMsg = strMsg + "※ 적용 원수사 : DB손보";
			strMsg = strMsg + "\n- 법규위반 2회,3회에 대한 구분이 있습니다. ";
			strMsg = strMsg + "\n\n※ 법규위반 횟수는 개발원에서 제공하지 않습니다.";
			break;
        case "btn_comment19" : // 특별요율 항목추가설명
			strTitle = "[ 특별요율 ]";
			strMsg = strMsg + "ABS - 잠김 방지 브레이크 시스템";
			strMsg = strMsg + "\nLDWS - 차선이탈 경보 시스템";
			strMsg = strMsg + "\nTPMS - 타이어 공기압 경보장치";
			break;
        case "btn_comment20" : // 3년간사고요율
            system.execBrowser(commentLink+"/common/ncrcodeQuestion.html");
            break;
        case "btn_comment21" : // 그외 사고여부 
            strTitle = "[ 그외 사고여부 ]";
			strMsg = strMsg + "- 적용대상 : DB손보 개인용";
			strMsg = strMsg + "\n- 가입경력 2년미만 또는 3년미만 이면서, 설계 중인 차량의 사고가";
			strMsg = strMsg + "\n  무사고 일때 피보험자가 소유하고있는 다른 차량의 사고 건수가";
			strMsg = strMsg + "\n  있을 경우, 체크해야합니다 ";
            break;
        case "btn_comment22" : // 주행거리선할인
            system.execBrowser(commentLink+"/common/ecoMileageQuestion.html");
            return;
        case "btn_comment23" : // 티맵안전운전할인
            // system.execBrowser(commentLink+"/common/tmaphalinQuestion.html");
            strTitle = "[ 티맵 안전운전 할인 ]";
			strMsg = strMsg + "※ 적용보험사 : DB손보, KB손보, 삼성화재 (개인용)";
			strMsg = strMsg + "\n※ 내      용";
			strMsg = strMsg + "\n  - 운전자 한정 중 기명피보험자, 부부한정 운전자 특약 만 가입 가능.";
			strMsg = strMsg + "\n  - 티맵 최종확정점수";
			strMsg = strMsg + "\n     DB:61점이상 / KB:65점이상 / 삼성:81점이상 가입가능";
			strMsg = strMsg + "\n  - 자세한 사항은 원수사에서 확인 바람.";
            break;
        case "btn_comment24" : // 종교단체특약
            strTitle = "[ 종교 단체 ]";
			strMsg = strMsg + "- 사업자번호 4~5번째자리 숫자가 '89'가 아닌 종교단체 법인 경우";
			strMsg = strMsg + "\n, 체크해야함  ";
			strMsg = strMsg + "\n- DB손보는 사업자번호 구분이 종교단체가 아니어도 종교단체로";
			strMsg = strMsg + "\n 판단되는 경우, 종교단체요율을 적용함. ";
            break;
        case "btn_comment25" : // 연료형태
            strTitle = "[ 연료 형태 ]";
			strMsg = strMsg + "- 적용 차량의 연료형태를 선택합니다.";
			strMsg = strMsg + "\n- 정규차명코드 적용시 자동 세팅됩니다. ";
			strMsg = strMsg + "\n- 임시차명코드 또는 수동으로 차량 정보 입력 시, 직접 입력 해야합니다. ";
            break;
        case "btn_comment26" : // 고가수리비
            strTitle = "[ 고가수리비 ]";
			strMsg = strMsg + "- 적용대상 : 개인용, 법인 승용 차량";
			strMsg = strMsg + "\n- 정규차명코드 적용시 자동 세팅됩니다. ";
			strMsg = strMsg + "\n- 임시차명코드 또는 수동으로 차량 정보 입력 시, 직접 입력 해야합니다. ";
			break;
        case "btn_comment28" : // 3년간사고요율2
            strTitle = "[ 3년간 사고요율2 ]";
			strMsg = strMsg + "- 해당차량 직전계약 가입시, 3년간 사고유무";
			strMsg = strMsg + "\n※ 적용보험사 : 삼성";
			strMsg = strMsg + "\n※ 개시일 2023년 7월 1일 이후 부터 적용됨.";
			strMsg = strMsg + "\n※ 해당 정보는 개발원에서 미제공";
			/*
			strMsg = strMsg + "\n";
			strMsg = strMsg + "\n- 직전계약 가입시, 3년간 무사고가 아니였으면 \"사고있음\"을 선택";
			strMsg = strMsg + "\n- 직전계약 가입시, 3년간 무사고 였으면 \"사고없음\"을 선택";
			*/
			strMsg = strMsg + "\n";
			strMsg = strMsg + "\n** 2025년 5월 6일 기준 해당 내용을 아래와 같이 변경함";
			strMsg = strMsg + "\n";
			strMsg = strMsg + "\n-직전계약 가입시(가입일시 기준으로 1년전 ~ 4년전), 3년간 사고가 있는경우인 경우 \"사고있음\"을 선택";
			strMsg = strMsg + "\n-직전계약 가입시(가입일시 기준으로 1년전 ~ 4년전), 3년간 무사고(N) 인경우 \"사고없음\"을 선택";
			strMsg = strMsg + "\n-직전계약 가입시(가입일시 기준으로 1년전 ~ 4년전), 최초 가입(ZZZ) 인경우 \"최초가입\"을 선택";
			break;
		case "btn_comment29" : // UBI선할인 (chk_addDiscount) - 2025.07.14 추가
            strTitle = "[ UBI 선할인 - 현대해상 월별 안전운전점수 할인 추가 특약 ]";
			strMsg = strMsg + "- UBI 커넥티드 안전운전 할인 특약을 가입한 대상자 중에";
			strMsg = strMsg + "\n보험가입일 직전 1년 동안 매월의 안전운전점수를 평가하여";
			strMsg = strMsg + "\n70점이상을 달성한 월이 9회이상인 경우 UBI커넥티드 안전운전할인요율이 적용되며";
			strMsg = strMsg + "\n추가로 할인이 되는 특약입니다.";
			break;
		case "btn_comment30" : // 차량등록일 (cardate) - 2025.09.17 추가
            strTitle = "[ 차량등록일 ]";
			strMsg = strMsg + "- 해당차량의 차량등록일을 입력합니다.";
			strMsg = strMsg + "\n- 차량연식 입력 시 개시일 기준으로 자동 세팅됩니다.";
			strMsg = strMsg + "\n- 차량연식과 등록일의 년도가 다를 경우, 별도로 수정해야합니다.";
			strMsg = strMsg + "\n- 차량등록일 기준으로 전방충돌방지, 차선이탈방지 특별요율을 적용합니다.";
			break;
		case "btn_comment31" : // 동일증권여부 (samepolicy) - 2025.09.29 추가
            strTitle = "[ 동일증권여부 안내문 ]";
			strMsg = strMsg + "- 적용대상 : 동일증권 가입가능 차량 (개인용, 업무용 개인소유 4종화물,경화물,경승합)";
			strMsg = strMsg + "\n- 다수차량을 한 보험증권에 종기일치하여 보험계약을 체결하는 경우에 적용";
			strMsg = strMsg + "\n- 동일증권으로 가입하고 그 외 보유차량(승합화물 1,2,3종 제외) 이 존재하면서 3년간 사고요율이 ZZZ 인 경우, 적용 필수.";
			break;
		case "btn_comment32" : // 무사고갱신요율 (n_renewal) - 2025.11.19 추가
            strTitle = "[ 무사고갱신우대요율 ]";
			strMsg = strMsg + "- 적용보험사 : 삼성(개인용)";
			strMsg = strMsg + "\n- 해당 계약의 전계약 가입당시 신규계약이고 현재 갱신설계의 3년사고요율이 무사고(N)이면서 가입경력이 3년이상인 경우 선택해야함.";
			strMsg = strMsg + "\n- 단, 전계약을 신규계약으로 가입당시 증차인 경우는 제외 (삼성에서 할인할증증차대상여부가 대상인 경우가 증차인 경우.)";
			strMsg = strMsg + "\n- 삼성화재 전산에서 요율정보 직접입력 버튼 클릭 시 호출되는 팝업의 \"무사고갱신우대요율\" 항목이 대상인 경우 체크해야함.";
			break;
		case "btn_comment33" : // 첨단안전장치 - 2025.12.22 추가
            strTitle = "[ 첨단안전장치 ]";
			strMsg = strMsg + "- 자동반영 : 보험료 계산 후 첨단안전장치 반영 항목을 자동 적용합니다.";
			strMsg = strMsg + "\n- 자동적용 대상 차명코드가 아닌 경우 적용되지 않습니다.";
			strMsg = strMsg + "\n- 직접선택 : 첨단안전장치를 사용자가 직접 선택하여 적용합니다.";
			break;
        default : return;
    }
    
    pdv_comment.div_search.stc_title.text = strTitle;
    pdv_comment.tea_comment.value = strMsg;
    pdv_comment.trackPopupByComponent(obj, 0, 20);
}

// DIV 닫기 - 버튼 클릭
function fn_btn_divCloase_onclick(obj:Button,  e:ClickEventInfo)
{
    obj.parent.parent.visible = false;
}

// DIV 닫기 - Focus out
function fn_div_cloase(obj:Div, e:KillFocusEventInfo){
    obj.visible = false;
}

// 보험종목 클릭 시
function fn_bohumKind_onitemchanged(){
    /*
    var div = div_input;
    
	switch(obj.index){
        case 0 : // 개인용
            div.btn_carSel.enable = true;
            div.btn_carSel2.enable = false;
            break;
        case 1 : // 업무용개인
            div.btn_carSel.enable = false;
            div.btn_carSel2.enable = true;
            break;
        case 2 : // 업무용법인
            div.btn_carSel.enable = true;
            div.btn_carSel2.enable = true;
            break;
    }
    */
    
    var nIndex = div_input.cmb_bohumKind.index;
    var ds = ds_send;
    var nRow = ds.rowposition;
    
    switch(nIndex){
        case 2 : // 업무용법인
            var strAgeType = ds.getColumn(nRow, "연령한정");
            var strDrType = ds.getColumn(nRow, "운전자한정");
            
            div_input.mae_pjumin.mask = "";
            div_input.mae_pjumin.mask = "999-99-99999";
            
            // 2025.09.09 유정목 수정 : GA파트너스 요청, 43~48세 이상 항목 보임 처리
            ds_ageType.filter("상세코드 != '22' && 상세코드 != '28'");
            ds_drType.filter("상세코드 == '90' || 상세코드 == '99'");
            
            if(strAgeType == "43" || strAgeType == "48" || strDrType != "90" || strDrType != "99"){
                div_input.cbo_carage.index = 0;
                div_input.cbo_cardrive.index = 1;
                alert(strMsgSpace+"연령한정, 운전자한정이 변경되었습니다.");
            }
            break;
        default : // 개인용/업무용개인
            div_input.mae_pjumin.mask = "";
            div_input.mae_pjumin.mask = "999999-9999999";
            
            ds_ageType.filter("");
            ds_drType.filter("상세코드 != '90'");
            
            // 2021-03-17 변경, 개인용인 경우에도 임직원한정 사용가능
            if(nIndex == 0){
                ds_drType.filter("");
            }
            
            if(ds.getColumn(nRow, "운전자한정") == "90"){
                div_input.cbo_cardrive.index = 0;
                alert(strMsgSpace+"운전자한정이 변경되었습니다.");
            }
            break;
    }
    
    if(bTrffChangeYN){
        if(confirm(strMsgSpace+"요율을 변경하시겠습니까?")){
            bTrffChangeYN = false;
            div_input.btn_tariffInit.click();
        }else{
            return;
        }
    }
    
    ds.setColumn(nRow, "가입경력", "B1");
    ds.setColumn(nRow, "할인할증", "11Z");
    ds.setColumn(nRow, "특별할증_1", "0");
    ds.setColumn(nRow, "특별할증_2", "0");
    ds.setColumn(nRow, "사고건수_3년간", "ZZZ");
    ds.setColumn(nRow, "사고점수_1년간", "1");
    ds.setColumn(nRow, "사고점수_3년간", "1");
    ds.setColumn(nRow, "차량가입경력", "1");
    ds.setColumn(nRow, "그외_보유차량", "1");
    ds.setColumn(nRow, "자녀할인특약", "0");
    
    switch(nIndex){
        case 2 : // 업무용법인
            ds.setColumn(nRow, "법규위반", "B171");
            break;
        default : // 개인용, 업무용개인
            ds.setColumn(nRow, "법규위반", "C012");
            break;
    }
}

// 만나이 산출
function fn_getAge(pjumin){
    var gijun = null; // 현재일자
    var yyyy = null; // 년
    var mm = null; // 월
    var dd = null; // 일
    var age = null; // 만 나이
    
    // 업무용법인인 경우 계산 하지 않음
    if(comSys.transNullToEmpty(ds_send.getColumn(0,"보험종목")) == "3"){
        return "";
    }
    
    pjumin = comSys.transNullToEmpty(pjumin);
    
    pjumin = pjumin.replace(" ","");
    
    if(pjumin.length < 7){
        return "";
    }
    
    gijun = today; // 현재일자를 기준으로 만나이 계산
    
    // 출생년도 4자리 산출
    switch(pjumin.substr(6,1)){
        case "1" : yyyy = "19"+pjumin.substr(0,2); break; // 1900년 남성 내국인
        case "2" : yyyy = "19"+pjumin.substr(0,2); break; // 1900년 여성 내국인
        case "3" : yyyy = "20"+pjumin.substr(0,2); break; // 2000년 남성 내국인
        case "4" : yyyy = "20"+pjumin.substr(0,2); break; // 2000년 여성 내국인
        case "5" : yyyy = "19"+pjumin.substr(0,2); break; // 1900년 남성 외국인
        case "6" : yyyy = "19"+pjumin.substr(0,2); break; // 1900년 여성 외국인
        case "7" : yyyy = "20"+pjumin.substr(0,2); break; // 2000년 남성 외국인
        case "8" : yyyy = "20"+pjumin.substr(0,2); break; // 2000년 여성 외국인
        default : return "";
    } // End of switch
    
    mm = pjumin.substr(2,2);
    dd = pjumin.substr(4,2);
    
    age = parseInt(gijun.substr(0,4))-parseInt(yyyy);
    
    if((gijun.substr(4,2)+gijun.substr(6,2)+"") < (mm+dd+"")){
        age = age - 1;
    } // End of if
    
    return age+"";
}

// 사고점수 동일데이터 강제변경
function fn_cmb_sPoin_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	if((e.postindex == 0 && e.preindex == 1) || (e.postindex == 1 && e.preindex == 0)){
        obj.value = "";
    }
}

function fn_btn_vscroll_move_onclick(obj:Button,  e:ClickEventInfo)
{
    switch(obj.name){
        case "btn_top" : div_input.vscrollbar.pos = div_input.vscrollbar.min; break;
        case "btn_bottom" : div_input.vscrollbar.pos = div_input.vscrollbar.max; break;
        default : break;
    } // End of switch
}

/**
 * UBI안전운전할인 특별요율 커넥티드카 체크
 */
function fn_checkConnectedCar() {
	var ubiType = div_input.cbo_ubiType.value; // cn : 커넥티드카, tm : 티맵
	var carOption = div_input.edt_newSaferyDevice.value; // 특별요율 텍스트
	var chkConnetedCar = comSys.transNullToEmpty(carOption).indexOf("커넥티드카");
	
	if(ubiType == "cn" && chkConnetedCar < 0) {
		comSys.showMsg("[UBI안전운절할인종류] - [커넥티드카] 설정 시\n[특별요율] - [커넥티드카]가 추가되어야 합니다.");
		
		div_input.cbo_ubiType.value = "";		
		div_input.btn_extBupum.setFocus();
		
		return false;
	} // End of if
	
	return true;
}

//운전자한정 값에따른 필수값 체크
function fn_checkData (){
	var data = ds_send.getColumn(0,"운전자한정");
	
	if(data == 13) //지정1인
	{
		var value = div_input.edt_joNumber.value;
	}
	else if(data == 20) // 부부한정
	{
		var value = div_input.edt_bhNumber.value;
	}
	else if(data == 14) // 자녀한정
	{
		var value = div_input.edt_cjNumber.value;
	}
}

/**
 * UBI선할인 선택 (현대_월별안전운전점수_선할인_대상여부) - 2025.07.14 추가
 */
function fn_tryAddDiscount() {
	var ubiType = div_input.cbo_ubiType.value;
	var tmap = div_input.edt_tmap.value;

	// 안내 문구
	var msg = "[UBI선할인 안내]"
	        + "\n1년간 월별 안전운전 점수가 70점 이상인 달이 9개월 이상인 경우,"
	        + "\nUBI커넥티드카 할인에 추가 할인이 적용됩니다."
	        + "\n이에 해당하는 경우만 '확인'을 누르고 적용하세요."
	        + "\n'취소' 시 체크해제 됩니다.";

	if(comSys.showMsg(msg, "Q")) {
		if(!(ubiType == "cn" && Number(tmap) >= 70)) {
			comSys.showMsg("커넥티드카 UBI이면서 70점 이상인 경우만 가입 가능합니다.", "I");
			div_input.chk_addDiscount.value = "0";
		} else {
			div_input.chk_addDiscount.value = "1";
		}// End of if-else : cn && 70
	} else {
		div_input.chk_addDiscount.value = "0";
	} // End of if : Q
}

/**
 * UBI안전운전할인 점수나 타입 변경 시 유효성 검사 - 2025.07.14 추가
 */
function fn_validateAddDiscount() {
	var chk_addDiscount = div_input.chk_addDiscount.value;
	var ubiType = div_input.cbo_ubiType.value;
	var tmap = div_input.edt_tmap.value;

	if(chk_addDiscount == "1") {
		if(!(ubiType == "cn" && Number(tmap) >= 70)) {
			// 조건 안 맞으면 자동 해제
			comSys.showMsg("UBI선할인은 커넥티드카 UBI이면서 70점 이상인 경우만 추가할인이 유지됩니다.", "I");
			div_input.chk_addDiscount.value = "0";
		} // End of if
	}
}

/**
 * 무사고갱신요율 자동체크 검사 - 2025.11.19 추가
 */
function fn_validateNRenewalAutoCheck() {
	var guipCarrer = comSys.transNullToEmpty(ds_send.getColumn(0, "가입경력")); // 가입경력
	var carGuip    = comSys.transNullToEmpty(ds_send.getColumn(0, "차량가입경력")); // 차량가입경력
	var ncrCode    = comSys.transNullToEmpty(ds_send.getColumn(0, "사고건수_3년간")); // 3년간 사고
	var ncrCode2   = comSys.transNullToEmpty(ds_send.getColumn(0, "사고건수_3년간2")); // 3년간 사고2
	var carOwn     = comSys.transNullToEmpty(ds_send.getColumn(0, "그외_보유차량")); // 그외 보유차량

	// 테스트 출력
	/*
	trace("가입경력      : " + guipCarrer);
	trace("차량가입경력  : " + carGuip);
	trace("3년간 사고    : " + ncrCode);
	trace("3년간 사고2   : " + ncrCode2);
	trace("그외 보유차량 : " + carOwn);
	*/
	
	// 조건 체크
	var isGaipValid    = (guipCarrer != "B1" && guipCarrer != "B2" && guipCarrer != "B3"); // 3년이상 ~
	var isCarGuipValid = (carGuip == "2"); // 2년미만
	var isNcrValid     = (ncrCode == "N"); // 무사고
	var isNcr2Valid    = (ncrCode2 == "2"); // 최초가입
	var isCarOwnValid  = (carOwn == "1"); // 없음

	var isAllValid = isGaipValid &&
	                 isCarGuipValid &&
	                 isNcrValid &&
	                 isNcr2Valid &&
	                 isCarOwnValid;

	// 자동 체크
	if (isAllValid) {
		div_input.chk_n_renewal.value = 1;  // 자동 체크
	} else {
		div_input.chk_n_renewal.value = 0;  // 자동 해제
	} // End of if : isAllValid
}
/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 견적작성
function div_btnGroup_btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = -1;
	var ds = ds_send;
	var div = div_input;
	
	ds_list.clearSelect(); // 리스트 그리드 선택된 행 해제
	
	
	fn_clearData(); // 초괴화
	
	nRow = ds.addRow();
	
	ds.setColumn(nRow, "보험종목", "1");
	div_input.btn_tariffInit.click();
	
	ds.setColumn(nRow, "비교견적일자", today);
	ds.setColumn(nRow, "보험시작일자", today); // 시작일자
	ds.setColumn(nRow, "보험종료일자", nxtYear); // 종료일자
	
	ds.setColumn(nRow, "설계상태", "1"); // 신규로 설정
	
	//ds.setColumn(nRow, "구입형태", "1"); // 신차구입으로 설정 // 2025-12-12 수정 사용X
	
	//ds.setColumn(nRow, "직전3년가입경력", "1"); // 1년미만으로 설정 // 2025-12-12 수정 사용X
	
	ds.setColumn(nRow, "사고건수_3년간2", "0"); // 3년간사고요율2, 2023-06-13 추가, 사고없음으로 기본값 설정
	
	// 2025.02.06 주석 : 자녀할인특약 변경
	// ds.setColumn(nRow, "자녀할인특약", "0"); // 미가입으로 설정
	ds.setColumn(nRow, "자녀생년월일", ""); // 미가입으로 설정
	ds.setColumn(nRow, "태아여부", ""); // 미가입으로 설정
	ds.setColumn(nRow, "자녀수", ""); // 미가입으로 설정
	
	ds.setColumn(nRow, "UBI안전운전할인종류", ""); // 미선택으로 설정, 2025.02.18 추가
	ds.setColumn(nRow, "티맵운전할인", "0"); // 미가입으로 설정
	
	ds.setColumn(nRow, "연료형태", "");
	ds.setColumn(nRow, "고가수리비", "0"); // 미적용
	
	// 2025.07.14 추가 : 현대_월별안전운전점수_선할인_대상여부 설정 - UBI선할인
	ds.setColumn(nRow, "현대_월별안전운전점수_선할인_대상여부", "0");
	
	// 담당설정
	ds.setColumn(nRow, "담당", gv_EmpCode);
	ds.setColumn(nRow, "담당명", gv_EmpName);
	
	
	// 담당FC = 수금사원 설정
	ds.setColumn(nRow, "수금사원코드", gv_EmpCode);
	ds.setColumn(nRow, "수금사원명", gv_EmpName);
	
	ds.setColumn(nRow, "선택회사", "");
	ds.setColumn(nRow, "자사갱신여부", "1");
	
	// 소켓이 열린 회사가 하나인 경우
	if(div_input.cmb_precompany.innerdataset.rowcount == 1){
        div_input.cmb_precompany.index = 0;
	}else{
        ds_send.setColumn(nRow, "동의회사", "");
	}
	
	ds.setColumn(nRow, "사전동의", "99");
	
	div.edt_age.value = ""; // 만 나이 초기화
	
	// 담보관련사항 콤보 기초값 설정
	div.cbo_carage.index = 0; // 연령한정
	div.cbo_cardrive.index = 0; // 운전자한정
    div.cbo_man2.value = "1"; // 대물2
    div.cbo_mul.value = "90"; // 대물배상
    div.cbo_sin.value = "30"; // 자손자상
    div.cbo_mu.value = "1"; // 무보함차
    div.cbo_car.value = "94"; // 자차손해
    div.cbo_mulsago.value = "4"; // 물적할증
    div.cbo_sin00.index = "1"; // 긴급출동
    div.cmb_mai.index = 0; // 마일리지할인
    div.cbo_mileageK.index = 0; // 연간주행거리
    div.cmb_napType.index = 0; // 분납
    
    bTrffChangeYN = false;
    div_input.enable = true;
    
    switch(div.cmb_bohumKind.index){
        case 2 : // 업무용법인
            div_input.mae_pjumin.mask = "";
            div_input.mae_pjumin.mask = "999-99-99999";
            
            ds_ageType.filter("상세코드 != '43' && 상세코드 != '48'");
            ds_drType.filter("상세코드 == '90' || 상세코드 == '99'");
            
            break;
        default : // 개인용/업무용개인
            div_input.mae_pjumin.mask = "";
            div_input.mae_pjumin.mask = "999999-9999999";
            
            ds_ageType.filter("");
            ds_drType.filter("상세코드 != '90'");
            
            // 2021-03-17 변경, 개인용인 경우도 임직원한정 허용
            if(div.cmb_bohumKind.index == 0){
                ds_drType.filter("");
            }
            break;
    }
}

// 피보험자번호 입력 시 만나이 계산
function div_input_mae_pjumin_ontextchanged(obj:MaskEdit,  e:TextChangedEventInfo)
{
	div_input.edt_age.value = fn_getAge(obj.value);
}
function div_input_mae_pjumin_onkillfocus(obj:MaskEdit, e:KillFocusEventInfo)
{
	div_input.edt_age.value = fn_getAge(obj.value);
}

// 보험시작일자의 1년을 더한 값을 보험종료일자로 설정
function div_input_cal_startDate_onkillfocus(obj:Calendar, e:KillFocusEventInfo)
{
    var strDate = obj.text.replace("-", "");
    // div_input.cal_endDate.value = gfn_addMonth(strDate, 12);
    div_input.cal_endDate.value = Base.date.addMonth(strDate, 12);
}

// 요율초기화
function div_input_btn_tariffInit_onclick(obj:Button,  e:ClickEventInfo)
{
	var div = div_input;
	var nIndex = div.cmb_bohumKind.index;
	var ds = ds_send;
	var nRow = ds.rowposition;
	
	ds.setColumn(nRow, "동의회사", "");
	
	ds.setColumn(nRow, "가입경력", "B1");
    ds.setColumn(nRow, "할인할증", "11Z");
    ds.setColumn(nRow, "특별할증_1", "0");
    ds.setColumn(nRow, "특별할증_2", "0");
    ds.setColumn(nRow, "사고건수_3년간", "ZZZ");
    ds.setColumn(nRow, "사고점수_1년간", "1");
    ds.setColumn(nRow, "사고점수_3년간", "1");
    ds.setColumn(nRow, "차량가입경력", "1");
    ds.setColumn(nRow, "그외_보유차량", "1");
    ds.setColumn(nRow, "자녀할인특약", "0");
    ds.setColumn(nRow, "법규위반횟수", "0"); // 2017-11-13 추가
    
    switch(nIndex){
        case 2 : // 업무용법인
            ds.setColumn(nRow, "법규위반", "B171");
            break;
        default : // 개인용, 업무용개인
            ds.setColumn(nRow, "법규위반", "C012");
            break;
    }
    
    div.cmb_gaipCode.enable = false;
    div.cmb_bwCode.enable = false;
    div.cmb_halinCode.enable = false;
    div.cmb_specialCode1.enable = false;
    div.cmb_specialCode2.enable = false;
    div.cmb_ncrCode.enable = false;
    div.cmb_fsPoint.enable = false;
    //div.cmb_ssPoin.enable = false;
    //div.cmb_carGuip.enable = false;
    //div.cmb_carOwn.enable = false;
    div.btn_searchVOL.enable = false;
    div.btn_searchExtraSPC_1.enable = false;
    div.btn_searchExtraSPC_2.enable = false;
    
    bTrffChangeYN = false;
}

// 요율직접입력
function div_input_btn_sfTariff_onclick(obj:Button,  e:ClickEventInfo)
{
	var div = div_input;
	
	div.cmb_gaipCode.enable = true;
    div.cmb_bwCode.enable = true;
    div.cmb_halinCode.enable = true;
    div.cmb_specialCode1.enable = true;
    div.cmb_specialCode2.enable = true;
    div.cmb_ncrCode.enable = true;
    div.cmb_fsPoint.enable = true;
    div.cmb_ssPoin.enable = true;
    //div.cmb_carGuip.enable = true;
    div.cmb_carOwn.enable = true;
    
    div.btn_searchVOL.enable = true;
    div.btn_searchExtraSPC_1.enable = true;
    div.btn_searchExtraSPC_2.enable = true;
    
    bTrffChangeYN = true;
}

// 요율정보, 비교견적 산출(GA파트너) 응답없음 처리
function CarTariffF_ontimer(obj:Form, e:TimerEventInfo)
{
	this.setWaitCursor(false);
	this.killTimer(1);
	alert(strMsgSpace+"서버의 응답이 없습니다, 재시도 또는 요율직접입력을 이용해주시기 바랍니다.");
}

// 차량정보 초기화
function div_input_btn_carInfoInit_onclick(obj:Button,  e:ClickEventInfo)
{
	var ds = ds_send;
	var nRow = ds_send.rowposition;
	
	ds.setColumn(nRow,"차량코드","");
	ds.setColumn(nRow,"등급","");
	ds.setColumn(nRow,"CC","");
	ds.setColumn(nRow,"톤_탑승자수","");
	ds.setColumn(nRow,"연식","");
	ds.setColumn(nRow,"차종코드","");
	ds.setColumn(nRow,"차량명","");
	ds.setColumn(nRow,"차량가액","");
	ds.setColumn(nRow,"부속품가액","");
	ds.setColumn(nRow,"차량합계","");
	ds.setColumn(nRow,"일부가액","");
	ds.setColumn(nRow,"특별요율텍스트","");
	
	ds_caroption.clear(); // 특별요율
    ds_etcbupum.clear(); // 추가부속품
	ds_newSafetyDevice.clearData(); // 첨단안전장치
	
	fn_concatCarOption();
	div_input.edt_newSaferyDevice.value = ""; //첨단안전장치
	div_input.edt_carbupum.value = ""; // 추가부속품
}

// 비교견적 저장
function div_input_btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	var strJumin = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "피보험자번호"));
    var strBohumKind = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "보험종목"));
    var strCarNumber = comSys.transNullToEmpty(ds_send.getColumn(ds_send.rowposition, "차량번호"));
    var chkConnCar = fn_checkConnectedCar(); // 2025.02.18 추가 : UBI안전운전할인종류 커넥티드카 검사
    
    switch(""){
        case strBohumKind : alert(strMsgSpace+"보험종목을 선택해주세요."); return;
        case strJumin : alert(strMsgSpace+"피보험자번호를 입력해주세요."); return;
        case strCarNumber : alert(strMsgSpace+"차량번호를 입력해주세요."); return;
        default : break;
    }

    // 2025.02.18 추가
    if(!chkConnCar) {
		return;
    } // End of if

	if(ds_send2.rowcount == 0){
        alert(strMsgSpace+"비교견적산출 후 저장가능합니다.");
        return;
	}
	
	if(!confirm(strMsgSpace+"비교견적을 등록하시겠습니까?")){
        return;
	}
	
	fn_save("save", "ds_send");
}

// 비교견적 리스트 조회 - 검색조건 엔터
function div_search_edt_filter_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        fn_search();
	}
}

// 비교견적 상세 조회
function div_list_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
    bTrffChangeYN = false;
    fn_clearData();
    div_input.btn_tariffInit.click();
    div_input.btn_carInfoInit.click();
    fn_select("searchDList", "ds_send");
}

// 계약이관 팝업 열기
function div_input_btn_convertData_onclick(obj:Button,  e:ClickEventInfo)
{
	var nCount = 0;
	
	if(!fn_checkingData()){
        return;
	}
	
    for(var i = 0; i < ds_send2.rowcount; i++){
        var selectYN = ds_send2.getColumn(i,"선택여부");
        
        if(selectYN == "Y" || selectYN == "1"){
            nCount = nCount+1;
        } // End of if
    } // End of for
    
    if(nCount == 0){
        alert(strMsgSpace+"체결하실 보험사를 선택해주세요.");
        return;
    }else if(nCount != 1){
        alert(strMsgSpace+"체결하실 보험사는 하나만 선택가능합니다.");
        return;
    }
	
	pdv_convertData.edt_jgNumber.value = "";
	pdv_convertData.cal_contractDate.value = today;
	
	pdv_convertData.closePopup();
    pdv_convertData.trackPopupByComponent(obj, 0, 20);
}

// 계약이관
function pdv_convertData_btn_ok_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save("saveConvertData", "");
}

// 계약이관 팝업 닫기
function pdv_convertData_div_search_btn_cloase_onclick(obj:Button,  e:ClickEventInfo)
{
	pdv_convertData.closePopup();
}

// 도움말 팝업 닫기
function pdv_comment_div_search_btn_cloase_onclick(obj:Button,  e:ClickEventInfo)
{
	pdv_comment.closePopup();
}

// 비교견적 삭제
function div_btnGroup_btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	bTrffChangeYN = false;
	fn_save("deleteData", "");
}

// 보험사별 무이자 할부안내
function div_btnGroup_btn_web_onclick(obj:Button,  e:ClickEventInfo)
{
	div_webPop.position2.left = "22.07%";
	div_webPop.position2.top = "22.01%";
	div_webPop.visible = !div_webPop.visible;
}

// 차량코드 조회 - 입력
function div_input_edt_caryear_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        obj.updateToDataset();
        fn_getComCode("ds_carInfo");
	}
}

// 차량정보 조회 - 버튼
function div_input_btn_searchCarInfo_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_getComCode("ds_carInfo");
}

// 검색조건 1 변경 시
function div_search_cmb_filter_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	var strVal = e.postvalue;
	
	if(strVal == ""){
        div_search.edt_filter.enable = false;
        return;
	}else{
        div_search.edt_filter.enable = true;
	} // End of if-else
	
	switch(strVal){
        case "설계사원코드" : // 설계사원코드 선택 시 사원검색 팝업 호출
            div_search.btn_fndsawon3.click();
            break;
        default :
            break;
	} // End of switch
}

// MMS 발송
function div_mms_btn_ok_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!confirm(strMsgSpace+"발송을 진행하시겠습니까?")){
        return;
	}
	
	fn_save("sendMMS","ds_mmsAndFax");
}

function ds_send2_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{
	var isNext = false;
	var row = obj.rowposition;
	var sumCol = ["대인1","대인2","대물배상","자손","무보험차","자차손해","긴급출동"]; // 계산항목
	var sum = 0;
	
	for(var i = 0; i < sumCol.length; i++){
        if(e.columnid == sumCol[i]){
            isNext = true;
            break;
        } // End of if
	} // End of for
	
	// 계산칼럼이 아닌 경우는 계산로직 실행안함
	if(!isNext){
        return true;
	}
	
	for(var i = 0; i < sumCol.length; i++){
        sum = sum + parseInt(comSys.transZeroToEmpty(obj.getColumn(row,sumCol[i])));
	} // End of for
	
	obj.setColumn(row,"총보험료",sum);
}

/**
 * 안전운전할인 타입 변경 - 2025.07.14 추가
 */
function div_input_cbo_ubiType_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	// 커넥티드카 체크
	fn_checkConnectedCar();
	
	// UBI 선할인 체크
	fn_validateAddDiscount();
}

/**
 * 안전운전할인 점수 변경 - 2025.07.14 추가
 */
function div_input_edt_tmap_canchange(obj:Edit,  e:ChangeEventInfo) {
	// UBI 선할인 체크
	fn_validateAddDiscount();
}

/**
 * 가입경력 변경 이벤트
 */
function div_input_cmb_gaipCode_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fn_validateNRenewalAutoCheck(); // 무사고갱신요율 자동 체크
}

/**
 * 차량가입경력 변경 이벤트
 */
function div_input_cmb_carGuip_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fn_validateNRenewalAutoCheck(); // 무사고갱신요율 자동 체크
}

/**
 * 3년간 사고요율 변경 이벤트
 */
function div_input_cmb_ncrCode_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fn_validateNRenewalAutoCheck(); // 무사고갱신요율 자동 체크
}

/**
 * 3년간 사고요율2 변경 이벤트
 */
function div_input_ds_thsag2_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fn_validateNRenewalAutoCheck(); // 무사고갱신요율 자동 체크
}

/**
 * 그외 보유차량 변경 이벤트
 */
function div_input_cmb_carOwn_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	fn_validateNRenewalAutoCheck(); // 무사고갱신요율 자동 체크
}

/**
 * 첨단안전장치 라디오 변경 이벤트
 */
function div_input_rdo_newSaferyDevice_canitemchange(obj:Radio, e:ItemChangeEventInfo)
{
    if (e.prevalue == 0 && e.postvalue == 1) { // 자동반영 -> 직접선택
        var ok = comSys.showMsg(
            "선택된 첨단안전장치가 초기화됩니다.\n변경하시겠습니까?","Q"
        );

        if (!ok) {
            return false;
        }

        div_input.edt_newSaferyDevice.value = "";
        ds_newSafetyDevice.clearData();
    }

    return true;
}
