

CREATE PROC [dbo].[P_숫자로보는효상]
/*========================================================*/
-- 작성일	:	20180319
-- 작성자	:	BSPARK
-- 설명		:	
-- 변경이력	:	
-- EXEC P_숫자로보는효상 '전체','1000','1999'
-- EXEC P_숫자로보는효상 '','0000','9999','1716',''
-- EXEC P_숫자로보는효상 '','0000','9999','1716','7238'
/*========================================================*/
  @구분			 VARCHAR(10) = '',
  @시작			 VARCHAR(4) = '0000',
  @종료			 VARCHAR(4) = '9999',
  @숫자1         VARCHAR(4) = '',
  @숫자2         VARCHAR(4) = ''
AS


SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

BEGIN

	IF ( @구분 = '전체' )
	BEGIN

		select *
		from 숫자_결과
		where 결과 = 5
		and 숫자 between @시작 and @종료

	END
	ELSE IF ( @숫자1 <> '' and @숫자2 = '' )
	BEGIN

		select *
		from 숫자_결과
		where 숫자 like @숫자1 + '%'


	END
	ELSE IF ( @숫자1 <> '' and @숫자2 <> '' )
	BEGIN

		select *
		from 숫자_결과
		where 숫자 like @숫자1 + '%'

		union all

		select *
		from 숫자_결과
		where 숫자 like @숫자2 + '%'

	END
	

END

