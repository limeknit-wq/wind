
-- =============================================
-- Author:		박지영
-- Create date: 2020 02 21
-- Description:	
-- select * from 점포_임대료_통계
-- exec [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_통계집계] 'i', '202003', 'adnim'
-- =============================================

CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_통계집계]
(
  @구분         varchar(1) = 'i'
  , @산출년월     varchar(6) = ''
  , @등록사원코드 varchar(10) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'i'
	BEGIN
		 -- 기자료 삭제
		delete 점포_임대료_통계 where 산출년월 = @산출년월

		select c.사업단
			, sum(a.보증금) as 총임차보증금
			, sum(a.대출금) as 총대출금
			, count(c.사업단) as 총임차건수
			
		into #tmp_결과
		from 점포_임대료_마스터 a (nolock)
		INNER JOIN 점포마스터V C ON A.점포코드 = C.점포코드
		where @산출년월<계약종료일 
		group by c.사업단

		insert into 점포_임대료_통계(사업단_점포코드, 총임차보증금, 총대출금, 산출년월, 등록사원코드, 등록일자, 총임차건수)
		select distinct 사업단 , 총임차보증금, 총대출금, @산출년월, @등록사원코드, GETDATE(), 총임차건수 from #tmp_결과

	END

end


-- select * from 점포_임대료_통계