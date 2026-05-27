

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-28>
-- Description:	<Description,,>
-- SELECT 점포코드,* from 점포_임대료_마스터 where 직상점포코드 = '0000000002'
-- exec P_점포관리_임대료_마스터_조회 '', '', '','0000000001','in'
-- insert into 점포_임대료_마스터(점포코드, 건물명, 계약시작일, 계약종료일, 전월세구분, 월세, 보증금) values ('0000000002', '서울숲A타워', '20180701','20200701', '02', '1500000', '50000000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_점포관리_임대료_마스터_조회]
@점포코드		varchar(10)=''
, @기준년월		varchar(6)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT A.일련번호
			, C.사업단명 
			, C.본부명 
			, c.지점명
			, c.협회등록지점장명 AS 지점장명
			, A.보증금
			, A.임차료
			, A.정액관리비
			, A.계약시작일 
			, A.계약종료일
			, A.채권보전
			, A.계약면적
			, A.전용면적

			, A.인테리어업체명
			, A.인테리어비용
			, A.집기비품비용
			
			, A.건물명
			, A.주소
			, A.비고       
			,a.등록사원코드
	FROM 점포_임대료_마스터 a
	inner join 점포마스터V c on c.점포코드 = a.점포코드
	inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = a.점포코드

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	--WHERE a.점포코드 = @점포코드
	--AND c.협회지점번호 LIKE @협회번호 + '%'
	


END
