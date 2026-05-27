 
CREATE view RMS_리스크관리V
as
select
  a.기준년월
, a.사원코드

, b.사원명
, b.직책
, b.퇴직여부
, b.재직구분명
, b.재직구분
, b.사원구분
, b.본부
, b.본부명
, b.지사
, b.지사명
, b.지점
, b.지점명
, b.직상점포코드

, a.입사일자
, a.입사차월
, a.보증금액
, a.선지급한도
, a.당월신계약_월초P
, a.당월신계약_건수
, a.종신보험점유율_월초P
, a.종신보험점유율_월초율
, a.종신보험점유율_건수
, a.종신보험점유율_건수율
, a.말일자계약_월초P
, a.말일자계약_월초율
, a.말일자계약_건수
, a.말일자계약_건수율
, a.말일자종신_월초P
, a.말일자종신_건수
, a.기지급수수료_5
, a.기지급수수료_4
, a.기지급수수료_3
, a.기지급수수료_2
, a.기지급수수료_1
, a.직전3개월평균
, a.당월예상수수료
, a.수수료상승율
, a.수수료급등
, c.NM_CODE as 수수료급등명칭

, a.누계선지급
, a.한도초과액
, a.누계적립금

, a.증액보증여부
, d.NM_CODE as 증액보증여부명칭

, a.증액요청금액
, a.한도초과시적립율
, a.당월적립액
, a.당월지급예상액

, a.RISK등급
, e.NM_CODE as RISK등급명칭

, a.가중치_종신점유율
, a.가중치_말일자점유율
, a.가중치_말일자종신
, a.가중치_증액요청금액
, a.가중치_수수료급등
, a.가중치_합계
, a.가중치_장기근속우대

, a.가중치_유대적용등급
, f.NM_CODE as 가중치_유대적용등급명칭

, a.인사유의자여부
, a.유지수수료_직전3개월평균
, a.유지수수료_3
, a.유지수수료_2
, a.유지수수료_1
, a.비고
, a.등록사원코드
, a.등록일자
, a.수정사원코드
, a.수정일자
from RMS_리스크관리 a
 left outer join 사원마스터v b on a.사원코드 = b.사원코드 
 left outer join sy_hrcode c on a.수수료급등 = c.cd_code and c.cl_code = 'CRM004' and c.YN_USE = 'T'
 left outer join sy_hrcode d on a.증액보증여부 = d.cd_code and d.cl_code = 'CRM003' and d.YN_USE = 'T'
 left outer join sy_hrcode e on a.RISK등급 = e.cd_code and e.cl_code = 'CRM005' and e.YN_USE = 'T'
 left outer join sy_hrcode f on a.가중치_유대적용등급 = f.cd_code and f.cl_code = 'CRM016' and f.YN_USE = 'T'