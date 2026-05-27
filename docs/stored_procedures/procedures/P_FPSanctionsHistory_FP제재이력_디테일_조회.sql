

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
-- SELECT * from 사원_제재이력관리
-- select RM성명,* from 사원마스터v
-- exec P_FPSanctionsHistory_FP제재이력_디테일_조회 null
-- update 사원_제재이력관리 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_제재이력관리(접수일자, 사원코드, 세부사항, 제재양정, 위반세부) values ('20190121', '150930', '테스트데이터입니다.', '02', '02')
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSanctionsHistory_FP제재이력_디테일_조회]
	@일련번호		varchar(20)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

   -- FP재재이력,  상품정보 보기.
   -- 화면은 나머지 다 지우고, 현재 쿼리에 나오는것만 보여줄거.
   declare @증번 varchar(200)

   
   select @증번 = isnull(증권번호,'') from 사원_제재이력관리 where 일련번호 = @일련번호 -- 재제 일련번호 넣어주면 됨.
   select a.보험사명, a.증권번호, a.상품명, a.계약일자, a.보험기간, a.납입기간종류,
          a.원보험료, a.계약자명 , a.주피보험자명
    from 계약마스터v a
     inner join dbo.FN_SPLIT( @증번,',') b on a.증권번호 = b.VAL1
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
