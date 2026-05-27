-- Type: SQL_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_TABLE_ISR112_PAYDATA_V5]
/*========================================================*/
-- 작성일	:	2016.03.07
-- 작성자	:	OH.J.S
-- 설명		:	증번별시트 당월입금회차-전월입금회차=산출값만큼 동일증번 ,환산성적,보험료 끌어가기
--				단,  회차는 전월입금회차 +1씩  증가표현
-- 변경이력	:	
-- SELECT * FROM OG_DEPT
-- SELECT * FROM DBO.UFN_GET_TABLE_ISR112_PAYDATA_V5 ('201605')
/*========================================================*/
(
 @업적년월				AS	NVARCHAR(6)
--,@S_PAIDTIMES			AS	SMALLINT
--,@E_PAIDTIMES			AS	SMALLINT
)
RETURNS @Return_Table TABLE 
(	업적년월		NVARCHAR(6)
,	점포코드		NVARCHAR(10)
,	증권번호		NVARCHAR(20)
,	회차			SMALLINT
,	계약관리자		nvarchar(10)
,	계약구분정보	varchar(20)
,	계약상세정보	varchar(100)
,	보험료			NUMERIC(18, 0)
,	환산성적		NUMERIC(18, 0)
,	보험사지급액	NUMERIC(18, 0)
)

BEGIN 
DECLARE	@CUR_업적년월			AS	NVARCHAR(6)
,		@CUR_점포코드			AS	NVARCHAR(10)
,		@CUR_증권번호			AS	NVARCHAR(20)
,		@CUR_회차				AS	SMALLINT
,		@CUR_계약관리자			AS	nvarchar(10)
,		@CUR_계약구분정보		AS	varchar(20)
,		@CUR_계약상세정보		AS	varchar(100)
,		@CUR_보험료				AS	NUMERIC(18, 0)
,		@CUR_환산성적			AS	NUMERIC(18, 0)
,		@CUR_보험사지급액		AS	NUMERIC(18, 0)
,		@CUR_입금건수			AS	SMALLINT
;


	/*---------------------------------------------------------------------------------------------------------------*/
	--횟수만큼 지급자료 다건 생성
	DECLARE ISR112CUR1 CURSOR FOR (	SELECT	A.업적년월,
											A.점포코드, 
											A.증권번호, 
											A.회차, 
											ISNULL(A.계약관리자,'')	   AS 계약관리자,
											'C02'                      AS 계약구분정보,  --ISNULL(A.계약구분정보,'')	AS 계약구분정보,
		        							ISNULL(A.계약상세정보,'')  AS 계약상세정보,
					   
											A.납입보험료		AS 보험료,
									--2014.11.26 이희정
											A.SC금액			AS 환산성적,
											ISNULL(A.모집FYC, 0)
										+	ISNULL(A.유지FYC, 0)
										+	ISNULL(A.GA모집Override금액, 0)
										+	ISNULL(A.GA유지Override금액, 0)	AS 보험사지급액,

											(A.회차 - A.전월입금회차)		AS 입금건수

									FROM	RAW_메트라이프생명_증번별	A (NOLOCK)
									WHERE	A.업적년월 = @업적년월
								 	 --AND ISNULL(계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액)	
									-- 이희정과장 요청(2016.08.03) : TAMS 조건과 동일
									--2016.03.23
									AND		A.최종납입년월 <= @업적년월
									--AND		ISNULL(CONVERT(SMALLINT, A.회차), 0) BETWEEN 0 AND 999	

									--2013.11.13	금혜옥
									--AND		ISNULL(A.MOJIPBC, 0) > 0
									AND		ISNULL(A.실효소멸일자, '') = ''
									AND		A.계약상태명 = '정상'
									--2013.11.21	김진숙
									AND		A.회차 <> A.전월입금회차
									AND		(
											A.모집BC >= 0
										OR	A.유지BC >= 0
										OR	A.유지BC2차년 >= 0
											)
									AND		(A.회차 - A.전월입금회차) > 1
									--2014.01.10(필수조건)_신시스템 적용 시작일
									--AND		B.CONTACTDT >= '20131201'

								)
	OPEN  ISR112CUR1

	FETCH NEXT FROM ISR112CUR1 INTO @CUR_업적년월
								,	@CUR_점포코드
								,	@CUR_증권번호
								,	@CUR_회차
								,	@CUR_계약관리자
								,	@CUR_계약구분정보
								,	@CUR_계약상세정보
								,	@CUR_보험료
								,	@CUR_환산성적
								,	@CUR_보험사지급액
								,	@CUR_입금건수

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--횟수만큼 생성
		WHILE(@CUR_입금건수 > 1)
		BEGIN
			INSERT INTO @Return_Table
			VALUES (	@CUR_업적년월
					,	@CUR_점포코드
					,	@CUR_증권번호
					,	@CUR_회차 - (@CUR_입금건수 -1)
					,	@CUR_계약관리자
					,	@CUR_계약구분정보
					,	@CUR_계약상세정보
					,	@CUR_보험료
					,	@CUR_환산성적
					,	@CUR_보험사지급액
					)
			;

			SET @CUR_입금건수 = @CUR_입금건수 - 1;
		END

		FETCH NEXT FROM ISR112CUR1 INTO @CUR_업적년월
									,	@CUR_점포코드
									,	@CUR_증권번호
									,	@CUR_회차
									,	@CUR_계약관리자
									,	@CUR_계약구분정보
									,	@CUR_계약상세정보
									,	@CUR_보험료
									,	@CUR_환산성적
									,	@CUR_보험사지급액
									,	@CUR_입금건수
	END

	CLOSE  ISR112CUR1
	DEALLOCATE  ISR112CUR1	

	RETURN
	
END

