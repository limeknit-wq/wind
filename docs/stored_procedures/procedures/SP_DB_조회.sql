-- =============================================
-- Author:		오종민
-- Create date: 2016.10.12
-- Description:	유형별로 테이블, 프로시저, 뷰 검색
-- =============================================
CREATE PROCEDURE [dbo].[SP_DB_조회](
	@조회구분	varchar(20)		= ''
	, @조회문자	varchar(1000)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	-- xtype
	-- V : 뷰, TR : 트리거, P : 프로시저, U : 테이블
	-- IF, TF : 테이블 반환 함수, FN : 스칼라 반환 함수

	select @조회구분 =	case	when @조회구분 = '프로시저' or @조회구분 = 'P' then 'P'
								when @조회구분 = '뷰' then 'V'
								when @조회구분 = '테이블' then 'U'
						else	'' end

	select	distinct O.name as 프로시저명
	from	sys.sysobjects O
			join sys.syscomments C
			on O.id = C.id
	where	O.xtype = @조회구분 
	and		C.text like '%' + @조회문자 + '%'
	order by name
END

