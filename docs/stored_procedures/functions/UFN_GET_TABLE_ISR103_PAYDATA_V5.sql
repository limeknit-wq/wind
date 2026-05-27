-- Type: SQL_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_TABLE_ISR103_PAYDATA_V5]
/*========================================================*/
-- 작성일	:	2016.07.05
-- 작성자	:	
-- 설명		:	동양생명 13회 이상 강제 다건 생성
-- 변경이력	:	
-- SELECT * FROM OG_DEPT
-- SELECT * FROM DBO.UFN_GET_TABLE_ISR103_PAYDATA_V5 ('201603')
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
	DECLARE ISR103CUR1 CURSOR FOR (	SELECT	XX.업적년월,
											XX.점포코드, 
											XX.증권번호, 
											XX.회차, 
											ISNULL(XX.계약관리자,'')		AS 계약관리자,
											ISNULL(XX.계약구분정보,'')		AS 계약구분정보,
		        							ISNULL(XX.계약상세정보,'')		AS 계약상세정보,
					   
		        							ISNULL(XX.월납기준보험료, 0)    AS 보험료,          --계약마스터(INSURANCEFEE) 대체

                                            (CASE ISNULL(PS.CVT_GUBUN, 'A')
                                                  WHEN 'A' THEN XX.초년도환산첫회P
                                                  WHEN 'B' THEN XX.초년도환산첫회P
                                                  ELSE XX.초년도환산첫회P
                                                  END)                       AS 환산성적,

											0								 AS 보험사지급액,
											XX.입금건수
									FROM	RAW_동양생명_정산수금실적				XX WITH(INDEX=IX_RAW_동양생명_정산수금실적_업적년월_보험료구분, NOLOCK)
				                            --LEFT OUTER JOIN 계약마스터			YY (NOLOCK) ON	YY.보험사코드 = 'ISR103' AND XX.증권번호 = YY.증권번호
					                        LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK)	ON	PT.ISRCORPCD = 'ISR103' AND XX.증권번호 = PT.CONTACTNO
					                        LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE
									WHERE	XX.업적년월 = @업적년월
									  AND   ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 
									--신전산 로직상 기초자료 생성시 회차를 안보고 생성하여 원장 37회차에 대한 데이터가 FP수수료에 발생하여
									--담당자 이정임 대리와 협의하여 다건 생성을 36회차로 고정하여 생성하기로 함(생보는 36회차만 생성하므로 상관없음)
									--추후 36회차 이상이 필요한 경우에 수정 필요 2016.10.27 
									--AND		ISNULL(CONVERT(SMALLINT, A.LASTCOUNT), 0) BETWEEN @S_PAIDTIMES AND @E_PAIDTIMES
									AND		ISNULL(CONVERT(SMALLINT, XX.회차), 0) BETWEEN 2 AND 36
									AND		XX.입금건수 > 1
									-- 2016.12.01 이정임대리 보험료구분=3 인건 다건생성 제외, 6 추가
									AND		XX.보험료구분 NOT IN ('3','6')
								)
	OPEN  ISR103CUR1

	FETCH NEXT FROM ISR103CUR1 INTO @CUR_업적년월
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

		FETCH NEXT FROM ISR103CUR1 INTO @CUR_업적년월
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

	CLOSE  ISR103CUR1
	DEALLOCATE  ISR103CUR1	

	RETURN
	
END

