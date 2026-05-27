-- =============================================
-- Author:		오종민
-- Create date: 2017.10.27
-- Description:	보류자관리 - 조회
 
-- select * from Pay_보류자관리v
-- exec P_PayDeferManage_보류자관리_조회 '0000000000', '', '', '202003'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayDeferManage_보류자관리_조회](
	@점포코드	varchar(10)	= ''
	, @사원코드	varchar(10)	= ''
	, @보류구분	varchar(2)	= ''
	, @기준년월 varchar(8) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	declare	@시작일자 varchar(8)
			, @종료일자 varchar(8)
	set @시작일자 = @기준년월+'01'
	set @종료일자 = convert(varchar(8), dateadd(m, 1, @기준년월+'01'),112)
	
	select @사원코드 = isnull(@사원코드, '')
	select @보류구분 = isnull(@보류구분, '')
	
	select	일련번호,사원코드, 사원명, 보류구분, 보류구분명, 보류시작일, 보류종료일
	        , case when 보류종료일 > convert(varchar(8),getdate(),112) then 'T' else 'F' end as 보류여부, 보류사유
			, a.사업단명, a.본부명, a.지점명, a.센터명
	from	Pay_보류자관리v as a (nolock)
			inner join F_ORG_TopDown(@점포코드) as b
			on a.직상점포코드 = b.점포코드
	where	(case when @사원코드 = '' then '1' else 사원코드	end)
	=		(case when @사원코드 = '' then '1' else @사원코드	end)

	 and	(case when @보류구분 = '' then '1' else 보류구분	end)
	 =		(case when @보류구분 = '' then '1' else @보류구분	end)
	
	and		보류시작일 between @시작일자 and convert(varchar(8),dateadd(d, -1, @종료일자),112)
END