




 

CREATE view [dbo].[사원마스터]
as 

select  
 사원코드
--, 주민번호
, 사원명
, 사원명_한자
, 사원명_영문
, 성별
, 실제생일
, 사진
, 출신회사
, 입사일자
, 위촉일자
, 퇴직일자
, 해촉일자
, 사원구분
, 재직구분
, 재직상세
, 입사구분
, 생보사
, 생보사자격
, 손보사
, 손보사자격
, 제3보자격 
, 변액자격
, 변액번호
, 변액일자 
, 변액자격증종류
, 사대보험가입일
, 이메일
, 주민등록지주소1
, 주민등록지주소2
, 주민등록지우편번호
, 현주소1
, 현주소2
, 현주소우편번호
, 전화번호
--, 휴대폰
--, 휴대폰1
--, 휴대폰2
--, 휴대폰3
, 직상점포
, 점포코드
, 직위코드
, 직책코드
, 직무코드
, 직군코드
, 계좌번호
, 은행
, 예금주
, 퇴직여부
, 계약시작일자
, 계약종료일자
, 외국인여부
, 국적
, 정산대상
, 분급대상여부
, 활동여부
, 협회등록상태
, 협회고유번호
, 소속지점협회코드
, 교육이수여부
, 생보모집정지대상
, 손보모집정지대상
, MLK사번
, 시드
, 특별위촉여부
, 회사코드
, 채널
, 본부
, 사업단
, 지사
, 지점
, 팀
, 점포코드01
, 점포코드02
, 점포코드03
, 점포코드04
, 최종조직변경일
, 도입자사원코드
, 도입자수수료지급여부
, 수수료대상여부
, 팀장등급
, 팀장등급적용년월
, 고유번호
, 논리삭제여부
, 삭제사유
, 과거조직코드
, 과거점포코드
, 자동퇴사처리일
, 수수료등급
, 자동차등급
, 일반등급
, 적립등급
, 유지등급
, 손보등급
, 손보유지등급
, 도입자사원코드 as 유치자코드
, 비고
, 사원아이디
, 등록사원코드
, 등록일자
, 수정사원코드
, 수정일자
, rowid
	  , CONVERT(varchar, DecryptByKeyAutoCert ( cert_ID('metlife_DBFieldCertificate') , convert(nvarchar,'metlifefs_0501_Cert') ,주민번호$$ )) AS 주민번호
	  , CONVERT(varchar, DecryptByKeyAutoCert ( cert_ID('metlife_DBFieldCertificate') , convert(nvarchar,'metlifefs_0501_Cert') ,휴대폰1$$ )) AS 휴대폰1
	  , CONVERT(varchar, DecryptByKeyAutoCert ( cert_ID('metlife_DBFieldCertificate') , convert(nvarchar,'metlifefs_0501_Cert') ,휴대폰2$$ )) AS 휴대폰2
	  , CONVERT(varchar, DecryptByKeyAutoCert ( cert_ID('metlife_DBFieldCertificate') , convert(nvarchar,'metlifefs_0501_Cert') ,휴대폰3$$ )) AS 휴대폰3
, 주민번호$$
, 휴대폰1$$
, 휴대폰2$$
, 휴대폰3$$
from 사원마스터$$(nolock)













