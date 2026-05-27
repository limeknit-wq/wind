


CREATE view [dbo].[사원_계좌정보] 
as
  select  일련번호
		, 사원코드
		, 계좌구분
		, 관계
		, 시작일자
		, 종료일자
		, 은행코드 
		, 계좌번호$$
		, CONVERT(nvarchar, DecryptByKeyAutoCert ( cert_ID('metlife_DBFieldCertificate') , convert(nvarchar,'metlifefs_0501_Cert') ,계좌번호$$ )) AS 계좌번호
		, 예금주
		, 마감아이디
		, 비고
		, 등록사원코드
		, 등록일자
		, 수정사원코드
		, 수정일자
 from 사원_계좌정보$$

