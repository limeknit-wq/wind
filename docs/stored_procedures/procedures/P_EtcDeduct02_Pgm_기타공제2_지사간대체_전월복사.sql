 
-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	기타공제2 -  지사간대체, 전월복사

-- EXEC P_EtcDeduct02_Pgm_기타공제2_지사간대체_전월복사 '0','0000000001','201606'

-- DROP PROCEDURE P_EtcDeduct02_Pgm_기타공제2_지사간대체_전월복사 
-- =============================================
CREATE PROCEDURE [dbo].[P_EtcDeduct02_Pgm_기타공제2_지사간대체_전월복사]
 @TABINDEX	AS NVARCHAR(1)
,@CD_DEPT	AS NVARCHAR(10)
,@업적년월	AS NVARCHAR(6) 
,@등록사원코드 as nvarchar(10)
AS
BEGIN
	declare @전월 varchar(6)

	select @전월 = convert(varchar(6),dateadd(m,-1,@업적년월+'01'),112)

	-- select 업적년월,점포코드,항목구분,입력구분,회차,공제금액,공제내용,비고,상태,등록사원코드    
	--   delete  from 지사공제_기타공제2 where 업적년월 ='201606' and 항목구분 = 'D001'

	SET NOCOUNT ON;

    IF @TABINDEX = '0'
		BEGIN
		  
		  if not exists(select 'X' from 지사공제_기타공제2 where 업적년월 = @업적년월 and 항목구분 ='D001') begin
		    insert into 지사공제_기타공제2(
			        업적년월, 점포코드,    항목구분,     입력구분,     회차,공제금액,     공제내용,     비고,     상태,     등록사원코드,     등록일자,  수정사원코드,    수정일자)
			SELECT	@업적년월,ETC.점포코드,ETC.항목구분, ETC.입력구분, 0,   ETC.공제금액, ETC.공제내용, ETC.비고, ETC.상태, @등록사원코드,    getdate(), @등록사원코드,   getdate() 
			FROM	지사공제_기타공제2 ETC	INNER JOIN	F_ORG_TopDown(@CD_DEPT)	a	ON ETC.점포코드 = a.점포코드
											LEFT OUTER JOIN	점포마스터V				b	ON ETC.점포코드 = b.점포코드
										--	INNER JOIN	지사공제_기타공제_항목관리	c	ON c.공제_대분류코드 = 'D' AND c.공제_항목코드 = 'D001' AND c.공제_상세코드 = '*' AND ETC.항목구분 = c.공제_항목코드
			WHERE	ETC.업적년월 = @전월
         end
		END

/*
	IF @TABINDEX = '1'
		BEGIN
			SELECT		C.차입기준일, C.관리번호, A.점포코드, D.지점명, C.차입원금, A.차입상환일, A.상환, A.이자, A.금월공제액, A.비고, A.상태 
			FROM		지사공제_선지급상환등록_이자 A	INNER JOIN F_ORG_TopDown(@CD_DEPT)	B	ON A.점포코드 = B.점포코드
														INNER JOIN 지사공제_선지급등록		C	ON A.관리번호 = C.관리번호 
														INNER JOIN 점포마스터V				D	ON A.점포코드 = D.점포코드
			WHERE		C.차입기준일 LIKE @업적년월+'%' 
			--AND			A.상태 LIKE @상태 +'%'
			ORDER BY	D.순서1

		END

	IF @TABINDEX = '2'
		BEGIN
			SELECT	ETC.항목구분, ETC.업적년월, ETC.일련번호, ETC.점포코드, b.지점명, ETC.입력구분, ETC.회차, ETC.공제금액, ETC.공제내용, ETC.비고, ETC.상태 
			FROM	지사공제_기타공제2 ETC	INNER JOIN	F_ORG_TopDown(@CD_DEPT)	a	ON ETC.점포코드 = a.점포코드
											LEFT OUTER JOIN	점포마스터V				b	ON ETC.점포코드 = b.점포코드
											INNER JOIN	지사공제_기타공제_항목관리	c	ON c.공제_대분류코드 = 'D' AND c.공제_항목코드 = 'D002' AND c.공제_상세코드 = '*' AND ETC.항목구분 = c.공제_항목코드
			WHERE	ETC.업적년월 = @업적년월
			AND		ETC.상태 LIKE @상태 +'%'
			AND		ETC.회차 LIKE @회차 +'%'
		END

*/	


END

