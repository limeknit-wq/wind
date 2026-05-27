-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	기타공제2 조회

-- EXEC P_EtcDeduct02_Pgm_기타공제2_조회 '2','0000000001','201602','','',''

-- DROP PROCEDURE P_EtcDeduct02_Pgm_기타공제2_조회

-- select * from 지사공제_기타공제2 where 항목구분 like 'd002%'

--delete from 지사공제_기타공제2 where 항목구분 like 'd002%'
-- 2016.10.18 추가공제 항목관리 추가 임선숙과장 요청..
-- =============================================
CREATE PROCEDURE [dbo].[P_EtcDeduct02_Pgm_기타공제2_조회]
@TABINDEX	AS NVARCHAR(1)
,@CD_DEPT	AS NVARCHAR(10)
,@업적년월	AS NVARCHAR(6)
,@상태		AS NVARCHAR(10) -- 추가공제탭에선 항목조회용..
,@회차		AS NVARCHAR(10)
,@항목코드	AS NVARCHAR(10)

AS

DECLARE @업적년월_선지급 NVARCHAR(6)

BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = 'C'
	BEGIN

		SELECT *
		FROM	(
				SELECT	'' AS 항목코드, '- 전체 -' AS 항목명, 0 AS 순서, 'T' AS 전체여부
				
				UNION ALL
				
				SELECT  공제_상세코드 AS 항목코드, 공제항목명 AS 항목명, 순서, 'F' AS 전체여부 
				FROM	지사공제_기타공제_항목관리

				WHERE	공제_대분류코드 = 'D'
				AND		공제_항목코드 = 'D002'
				AND		공제_상세코드 <> '*'
				AND		사용여부 = 'T'
				)DD
		ORDER BY 순서
				
	END


    ELSE IF @TABINDEX = '0'
		BEGIN
			SELECT	ETC.항목구분, ETC.업적년월, ETC.일련번호, ETC.점포코드, a.점포명, ETC.입력구분, ETC.회차, ETC.공제금액, ETC.공제내용, ETC.비고, ETC.상태 
			FROM	지사공제_기타공제2 ETC	
					INNER JOIN	지사공제_기타공제_항목관리	c	ON c.공제_대분류코드 = 'D' AND c.공제_항목코드 = 'D001' AND c.공제_상세코드 <> '*' AND ETC.항목구분 = c.공제_상세코드
					INNER JOIN	F_ORG_TopDown_과거시점조직연동(@CD_DEPT, @업적년월)	a	ON ETC.점포코드 = a.점포코드
											
			WHERE	ETC.업적년월 = @업적년월
			AND		isnull(ETC.상태,'') LIKE @상태 +'%'
			AND		ETC.회차 LIKE @회차 +'%'
		END

	ELSE IF @TABINDEX = '1'
		BEGIN
			
			SET @업적년월_선지급 = convert(varchar(6),dateadd(m,1,@업적년월+'01'),112) 
			
			SELECT		C.차입기준일, C.관리번호, A.점포코드, B.점포명, C.차입원금, A.차입상환일, A.상환, A.이자, A.금월공제액, A.비고, A.상태 
			FROM		지사공제_선지급상환등록_이자 A	INNER JOIN F_ORG_TopDown(@CD_DEPT)	B	ON A.점포코드 = B.점포코드
														INNER JOIN 지사공제_선지급등록		C	ON A.관리번호 = C.관리번호 
														
			WHERE		A.차입상환일 LIKE @업적년월_선지급+'%' 
			--AND			A.상태 LIKE @상태 +'%'
			ORDER BY	B.순서1

		END

	ELSE IF @TABINDEX in ('2','3','4')
		BEGIN
			SELECT	ETC.항목구분, ETC.업적년월, ETC.점포코드, a.점포명, ETC.입력구분, ETC.회차, ETC.공제금액, ETC.공제내용, ETC.비고, ETC.일련번호
			FROM	지사공제_기타공제2 ETC	
					INNER JOIN	지사공제_기타공제_항목관리	c	ON c.공제_대분류코드 = 'D' AND c.공제_항목코드 = 'D002' AND c.공제_상세코드 <> '*' AND ETC.항목구분 = c.공제_상세코드
					INNER JOIN	F_ORG_TopDown_과거시점조직연동(@CD_DEPT, @업적년월)	a	ON ETC.점포코드 = a.점포코드
											
			WHERE	ETC.업적년월 = @업적년월
			AND		ETC.항목구분 LIKE @상태 +'%'
			AND		ETC.회차 LIKE @회차 +'%'
		END

END

