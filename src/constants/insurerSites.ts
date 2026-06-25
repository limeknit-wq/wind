// 보험사 사이트 모음 (편의 기능).
// homepage = 보험회사 전산(공식 홈페이지/사이버창구), terms = 약관/상품공시 페이지.
// ⚠️ terms 가 비어 있으면 화면에서 homepage 로 폴백한다. 정확한 약관 deep-link 는 채워넣을 것.
// 로고는 공개 favicon 서비스로 표시(공식 로고 파일이 있으면 logo 필드에 경로 지정해 교체).

export interface InsurerSite {
  name: string;
  /** 보험회사 전산(공식 홈페이지) */
  homepage: string;
  /** 약관/상품공시 페이지 (없으면 homepage 폴백) */
  terms?: string;
  /** 공식 로고 이미지 경로(선택). 미지정 시 favicon 사용 */
  logo?: string;
  /** 로고 크기 배율(선택). 1=기본, 1.2=20%↑, 0.8=20%↓ — 특정 보험사 로고만 키우거나 줄일 때 */
  logoScale?: number;
  /** 연락처(선택) — 보험금 청구팩스 / 고객센터 / 인콜 모니터링 / 전산 헬프데스크 */
  contact?: {
    claimFax?: string;
    center?: string;
    monitoring?: string;
    helpdesk?: string;
    /** 보험금(치아) 청구팩스 — 일부 보험사 */
    dentalFax?: string;
  };
}

export const INSURER_SITES: { life: InsurerSite[]; nonLife: InsurerSite[] } = {
  // 생명보험
  life: [
    { name: '삼성생명', homepage: 'https://connectplus.samsunglife.com:10443/gasso/login?contextType=external&username=string&password=secure_string&challenge_url=https%3A%2F%2Fconnectplus.samsunglife.com%3A10443%2Fgasso%2Flogin&request_id=-6348893303809460123&authn_try_count=0&locale=ko_KR&resource_url=https%253A%252F%252Fga.samsunglife.com%252Fjsp%252Fwebcube%252FwebCube.jsp%253Fticket%253D4474761706338444727', terms: 'https://www.samsunglife.com/individual/products/disclosure/sales/PDO-PRPRI010110M', logo: '/insurer-logos/samsung-life.png', logoScale: 0.65, contact: { claimFax: '고객센터에 전화', center: '1588-3114', monitoring: '1588-3115', helpdesk: '02-311-4500' } },
    { name: '한화생명', homepage: 'https://hmp.hanwhalife.com/online/solutions/websquare/websquare.html?w2xPath=/online/ui/uv/gmn/uvgmn010mvw.xml', terms: 'https://www.hanwhalife.com/main/disclosure/goods/disclosurenotice/DF_GDDN000_P10000.do?MENU_ID1=DF_GDGL000', logo: '/insurer-logos/hanwha-life.png', contact: { claimFax: '콜센터 가상번호 부여', center: '1588-6363', monitoring: '1800-6633', helpdesk: '02-1522-6379' } },
    { name: '교보생명', homepage: 'https://sso.kyobo.com:5443/3rdParty/certLoginFormPage.jsp?NONCE=7h150zHEdpMYcFSaEWxSBfcDqg9bZ3LjxiOYADvs1M4puktx1qn9jRSvwn0qZ925QErwMWSQr5LP8ubtiAxi2A%3D%3D&UURL=https%3A%2F%2Fsso.kyobo.com%3A5443%2Fnls3%2Ffcs', terms: 'https://www.kyobo.com/dgt/web/product-official/all-product/search', logo: '/insurer-logos/kyobo-life.png', logoScale: 1.3, contact: { claimFax: '고객센터에 전화', center: '1588-1001', monitoring: '1588-1636', helpdesk: '02-721-3130' } },
    { name: '메트라이프생명', homepage: 'https://metplus.metlife.co.kr/', terms: 'https://brand.metlife.co.kr/pn/paReal/insuProductDisclMain.do', logo: '/insurer-logos/metlife.png', logoScale: 0.7, contact: { claimFax: '02-3469-9428', center: '1588-9600', monitoring: '1588-9609', helpdesk: '1899-0751' } },
    { name: '미래에셋생명', homepage: 'https://www.loveageplan.com/', terms: 'https://life.miraeasset.com/micro/disclosure/product/PC-HO-080301-000000.do', logo: '/insurer-logos/miraeasset-life.png', logoScale: 1.15, contact: { claimFax: '고객센터에 전화', center: '1588-0220', monitoring: '1588-0220', helpdesk: '02-3271-5108' } },
    { name: 'DB생명', homepage: 'https://etopia.idblife.com/SSSCO00001M.mvc', terms: 'https://www.idblife.com/notice/product/sale', logo: '/insurer-logos/db-life.jpg', logoScale: 1.25, contact: { claimFax: '0505-129-3134', center: '1588-3131', monitoring: '02-6470-7663', helpdesk: '02-2119-5151' } },
    { name: '흥국생명', homepage: 'https://sales.heungkuklife.co.kr/main.html', terms: 'https://www.heungkuklife.co.kr/front/public/saleProduct.do?searchFlgSale=Y', logo: '/insurer-logos/heungkuk-life.jpeg', contact: { claimFax: '고객센터에 전화', center: '1588-2288', monitoring: '1877-7006', helpdesk: '031-786-8088' } },
    { name: 'NH농협생명', homepage: 'https://sfa.nhlife.co.kr:8443/', terms: 'https://www.nhlife.co.kr/ho/on/HOON0004M00.nhl', logo: '/insurer-logos/nh-life.svg', logoScale: 0.8, contact: { claimFax: '02-6971-6040', center: '1544-4000', monitoring: '1544-4422', helpdesk: '02-3786-8800' } },
    { name: '하나생명', homepage: 'https://ga.hanalife.co.kr/', terms: 'https://hanalife.co.kr/anm/product/allProduct.do?status=on', logo: '/insurer-logos/hana-life.png', logoScale: 0.8, contact: { claimFax: '고객센터에 전화', center: '1577-1112', monitoring: '1577-1112', helpdesk: '02-3709-8602~3' } },
    { name: 'KB라이프생명', homepage: 'https://esfa.kbli.co.kr/', terms: 'https://www.kblife.co.kr/insurance-product/searchProduct05.do?productType=0', logo: '/insurer-logos/kb-life.jpg', logoScale: 0.8, contact: { claimFax: '02-6220-9912', center: '1588-3374', monitoring: '1566-2730', helpdesk: '1899-3899' } },
    { name: 'BNP파리바 카디프생명', homepage: 'https://ga.cardif.co.kr/login/loginForm.do', terms: 'https://www.cardif.co.kr/disclosure/papag101.do', logo: '/insurer-logos/bnp-life.jpg', contact: { claimFax: '고객센터에 전화', center: '1688-1118', monitoring: '1688-1118', helpdesk: '1577-3435' } },
    { name: '신한라이프', homepage: 'https://ga.shinhanlife.co.kr/colgism001m.msv', terms: 'https://www.shinhanlife.co.kr/hp/cdhi0030.do', logo: '/insurer-logos/shinhan-life.svg', logoScale: 0.7, contact: { claimFax: '고객센터에 전화', center: '1588-5580', monitoring: '1522-2285', helpdesk: '02-3455-4119' } },
    { name: 'KDB생명', homepage: 'https://kss.kdblife.co.kr/', terms: 'https://www.kdblife.co.kr/ajax.do?scrId=HDLMA002M02P', logo: '/insurer-logos/kdb-life.png', logoScale: 0.55, contact: { claimFax: '02-2669-7930', center: '1588-4040', monitoring: '1588-4040', helpdesk: '02-6303-2771' } },
    { name: '라이나생명', homepage: 'https://ga.lina.co.kr/html/gap/GA/GAZ911M0.html', terms: 'https://www.lina.co.kr/disclosure/product-public-announcement/product-on-sales?key=0%3FproductState%3D01&productKind=01', logo: '/insurer-logos/lina-life.avif', logoScale: 0.85, contact: { claimFax: '02-6944-1200', center: '1588-0058', monitoring: '1588-2442', helpdesk: '1588-2215' } },
    { name: '동양생명', homepage: 'https://1004.myangel.co.kr/colgnsf001m.wqv', terms: 'https://pbano.myangel.co.kr/paging/WE_AC_WEPAAP020100L', logo: '/insurer-logos/dongyang-life.jpg', contact: { claimFax: '02-3289-4517', center: '1577-1004', monitoring: '080-899-1004', helpdesk: '02-728-9900' } },
    { name: 'ABL생명', homepage: 'https://ga.abllife.co.kr/ui2/login/login.jsp', terms: 'https://www.abllife.co.kr/st/pban/prdtPban/whlPrdt/whlPrdt1/whlPrdt11?page=index', logo: '/insurer-logos/abl-life.jpeg', logoScale: 1.25, contact: { claimFax: '고객센터에 전화', center: '1588-6500', monitoring: '1566-1002', helpdesk: '02-3787-8583' } },
    { name: '푸본현대생명', homepage: 'https://wsfa.fubonhyundai.com/GA/index_etc.jsp', terms: 'https://www.fubonhyundai.com/#CUSI150102010101', logo: '/insurer-logos/fubon-life.svg', logoScale: 0.8, contact: { claimFax: '0505-106-0311', center: '1577-3311', monitoring: '-', helpdesk: '080-860-1212' } },
    { name: 'AIA생명', homepage: 'https://imap.aia.co.kr/NBSE/aiaone/', terms: 'https://www.aia.co.kr/ko/our-products.html', logo: '/insurer-logos/aia-life.svg', contact: { claimFax: '02-2021-4540', center: '1588-9898', monitoring: '1588-2513', helpdesk: '02-3786-2777' } },
    { name: '처브라이프생명', homepage: 'https://esmart.chubblife.co.kr/index.do', terms: 'https://www.chubblife.co.kr/front/official/sale/list.do', logo: '/insurer-logos/chubb-life.jpg', contact: { claimFax: '02-3480-7801', center: '1599-4600', monitoring: '1599-4600', helpdesk: '1599-4646' } },
    { name: 'IBK연금보험', homepage: 'https://vpn.ibkinsu.co.kr/', terms: 'https://www.ibki.co.kr/process/HP_PBANO_PDT_SP_INDV', logo: '/insurer-logos/ibk-life.png', logoScale: 0.8, contact: { claimFax: '02-2270-1577', center: '1577-4117', monitoring: '02-2270-1661', helpdesk: '02-2270-1692' } },
    { name: 'iM라이프', homepage: 'https://fgs.dgbfnlife.com:8443/', terms: 'https://www.dgbfnlife.com/BA/BA_A020.do', logo: '/insurer-logos/im-life.jpg', logoScale: 0.7, contact: { claimFax: '0505-083-5420', center: '1588-4770', monitoring: '1588-4770', helpdesk: '02-2087-9594' } },
  ],
  // 손해보험
  nonLife: [
    { name: '삼성화재', homepage: 'https://login.samsungfire.com/nl/p/login/ui/SPGENLP00000', terms: 'https://www.samsungfire.com/vh/page/VH.HPIF0103.do', logo: '/insurer-logos/samsung-fire.svg', logoScale: 0.7, contact: { claimFax: '0505-162-0872', center: '1588-5114', monitoring: '1566-0553', helpdesk: '1899-5005' } },
    { name: '메리츠화재', homepage: 'https://nsso.meritzfire.com/LoginServer/AcessDenyInfo.jsp', terms: 'https://www.meritzfire.com/disclosure/product-announcement/product-list.do#!/', logo: '/insurer-logos/meritz-fire.png', contact: { claimFax: '0505-021-3400', center: '1566-7711', monitoring: '1577-7711', helpdesk: '02-3786-2777' } },
    { name: '현대해상', homepage: 'https://sp.hi.co.kr/websquare/websquare.html?w2xPath=/common/xml/Login.xml', terms: 'https://www.hi.co.kr/serviceAction.do', logo: '/insurer-logos/hyundai-marine.png', logoScale: 1.25, contact: { claimFax: '0507-774-6060', center: '1588-5656', monitoring: '1577-3223', helpdesk: '02-2628-4567' } },
    { name: 'DB손해보험', homepage: 'https://www.mdbins.com/chrome.html?ver=202606241552', terms: 'https://www.idbins.com/FWMAIV1534.do', logo: '/insurer-logos/db-sonbo.png', logoScale: 1.25, contact: { claimFax: '0505-181-4862', center: '1588-0100', monitoring: '1566-0757', helpdesk: '02-2262-1241' } },
    { name: 'KB손해보험', homepage: 'https://sales.kbinsure.co.kr/eus/newindex.jsp', terms: 'https://www.kbinsure.co.kr/CG802030001.ec', logo: '/insurer-logos/kb-sonbo.jpg', contact: { claimFax: '0505-136-6500', center: '1544-0114', monitoring: '1544-0019', helpdesk: '1544-8119' } },
    { name: '롯데손해보험', homepage: 'https://lottero.lotteins.co.kr/ncrmwebroot/webfw/html/nawlogon.jsp', terms: 'https://lotteins.co.kr/web/C/D/H/cdh190.jsp', logo: '/insurer-logos/lotte-sonbo.jpeg', contact: { claimFax: '0507-333-9999', center: '1588-3344', monitoring: '1600-5182', helpdesk: '1599-8260' } },
    { name: '흥국화재', homepage: 'https://sales.heungkukfire.co.kr/#/login', terms: 'https://www.heungkukfire.co.kr/FRW/announce/insGoodsGongsiSale.do', logo: '/insurer-logos/heungkuk-fire.png', logoScale: 1.4, contact: { claimFax: '0504-800-0700', center: '1688-1688', monitoring: '1688-6997', helpdesk: '031-786-8088' } },
    { name: 'NH농협손해보험', homepage: 'https://ss.nhfire.co.kr/smartweb_prj/index_t.jsp', terms: 'https://www.nhfire.co.kr/announce/productAnnounce/retrieveInsuranceProductsAnnounce.nhfire', logo: '/insurer-logos/nh-sonbo.jpg', contact: { claimFax: '0505-060-7000', center: '1644-9000', monitoring: '1644-9600', helpdesk: '1644-0090' } },
    { name: '한화손해보험', homepage: 'https://portal.hwgeneralins.com/3rdParty/loginFormPage.jsp?NONCE=Rgezn4wizRjtnJBKT%2B%2BRz9W20QFwgG%2F%2BpYiEH%2B5few1JQ5F1BT8Mu1bS4o0isRG4FieMa%2BSyF0xjQ8l31puMNQ%3D%3D&UURL=https%3A%2F%2Fportal.hwgeneralins.com%2Fnls3%2Ffcs', terms: 'https://www.hwgeneralins.com/notice/ir/product-ing01.do', logo: '/insurer-logos/hanwha-sonbo.jpg', contact: { claimFax: '0502-779-1004', center: '1566-8000', monitoring: '1670-1882', helpdesk: '02-316-0111' } },
    { name: 'MG손해보험', homepage: 'https://mganet.mggeneralins.com/jsp/loginIndex.jsp', terms: 'https://www.mggeneralins.com/PB031210DM.scp?menuId=MN0803006', logo: '/insurer-logos/mg-sonbo.jpg', contact: { claimFax: '0505-088-1646', center: '1588-5959', monitoring: '1577-3777', helpdesk: '02-3788-2261' } },
    { name: '하나손해보험', homepage: 'https://sfa.saleshana.com/install.do?&url=/', terms: 'https://www.hanainsure.co.kr/w/disclosure/product/saleProduct', logo: '/insurer-logos/hana-sonbo.webp', logoScale: 1.4, contact: { claimFax: '0504-3764-0765', center: '1566-3000', monitoring: '1566-3000 > 3', helpdesk: '-' } },
    { name: '라이나손해보험', homepage: 'https://buly.kr/FhMNBLU', terms: 'https://www.chubb.com/kr-kr/disclosure/product.html', logo: '/insurer-logos/lina-sonbo.png', logoScale: 0.8, contact: { claimFax: '02-6742-3992', center: '1566-5800', monitoring: '-', helpdesk: '-', dentalFax: '02-6742-3991~2' } },
    { name: 'AIG손해보험', homepage: 'https://sso.aig.co.kr/gaLogin/gaLogin.jsp', terms: 'https://www.aig.co.kr/wo/dpwot001.html?menuId=MS702', logo: '/insurer-logos/aig-sonbo.jpg', logoScale: 0.8, contact: { claimFax: '02-2011-4607', center: '1544-2792', monitoring: '1544-2792', helpdesk: '-' } },
  ],
};

/** homepage 호스트로 favicon URL 생성 (공식 로고 미지정 시) */
export function faviconUrl(homepage: string): string {
  try {
    const host = new URL(homepage).hostname;
    return `https://www.google.com/s2/favicons?domain=${host}&sz=128`;
  } catch {
    return '';
  }
}
