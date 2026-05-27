
/*========================================================*/
-- 작성일	:	2022.3.17
-- 작성자	:	강지영
-- 설명		:	리스크감시지표
-- 변경이력	:	
-- EXEC SP_TABLESPEC '점포마스터v'
-- EXEC SP_TABLESPEC 'RMS_리스크관리'

/*========================================================*/

CREATE PROC [dbo].[P_RISK_리스크감시지표_조회]
 @점포코드		AS	NVARCHAR(10) = ''
,@기준년월		AS	NVARCHAR(8)  = ''

as
begin

	set nocount on;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare 
      @전월    varchar(6) = convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112),
	  @전전월  varchar(6) = convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112)

	select   B.기준년월
			,A.사업단명
			,A.본부명
			,A.지점명
			,A.개설일자
			,A.폐쇄일자
			,A.지역코드
			
	from 점포마스터v AS A 
	 	LEFT OUTER JOIN RMS_리스크관리 AS B 
		on A.본부명 = b.본부
				
	where	A.점포코드 = @점포코드
	and		b.기준년월 = @기준년월

		
end